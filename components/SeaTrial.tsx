'use client';
/**
 * Sea trials: play a game while it's being built, tell the captain what you found, get credited.
 *
 * A game talks to Tugboat through a few calls Tugboat adds to the page when you press Play:
 *   Tugboat.score(points)                 the score so far (Tugboat.score(secs, { lowerIsBetter: true }) for times)
 *   Tugboat.died('level 2: hit a spike')  the player died, and where or why
 *   Tugboat.event('level', 'reached 3')   anything else worth knowing
 *   Tugboat.over(finalScore)              game over
 * Crashes and errors are caught on their own, so even a game that calls none of these sends useful notes.
 *
 * Multiplayer: everyone who presses Play on the same game can share a live room (see MULTIPLAYER_PROMPT).
 *   const room = Tugboat.room()           join the game's room (Tugboat.room('red-team') for another one)
 *   room.on('players', list => …)         who's in: [{ id, name, color, host }], first in is the host
 *   room.send('move', { x, y })           to everyone else; they get room.on('move', (data, from) => …)
 *   room.setState({ x, y })               your own shared state; others get room.on('state', (state, from) => …)
 *   room.isHost()                         run the shared logic (spawns, timers, scoring) on one machine
 * The game can't reach the internet from its sandbox: Tugboat's page carries its messages on a private channel.
 */
import Link from 'next/link';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { sb } from '@/lib/supabase';
import { sound } from './sound';
import { poke } from './data';
import { Avatar, ago, useMe, usePeople, useTick, useUI, guestBlocked } from './ui';
import { usePaywall } from './Paywall';
import { FREE_ROOM, ROOMS } from './catalog';

type Ev = { kind: string; note: string; at: number };
type Run = { score: number | null; lower: boolean; deaths: number; errors: number; events: Ev[]; over: boolean };
type Row = { user_id: string; best: number | null; seconds: number; runs: number; lower_is_better: boolean; last_played: string };

/** The prompt that makes a game report to Tugboat. */
export const READY_PROMPT =
  'Make this game Tugboat-ready, without changing how it plays: whenever the score changes call window.Tugboat?.score(points) ' +
  '(for a time where lower wins, call window.Tugboat?.score(seconds, { lowerIsBetter: true })); when the player dies call ' +
  "window.Tugboat?.died('where and why, e.g. level 2: fell off the moving platform'); when the game ends call window.Tugboat?.over(finalScore).";

/** The prompt that makes a game multiplayer through Tugboat rooms. */
export const MULTIPLAYER_PROMPT =
  'Make this game multiplayer using Tugboat rooms (the page runs inside Tugboat, which provides window.Tugboat; there is no server to write). ' +
  'API: const room = Tugboat.room(); room.on("players", list => …) gives everyone in the room as [{ id, name, color, host }] (also on join and leave); ' +
  'room.me is you; room.isHost() is true on exactly one player, so run shared logic (spawning, timers, scoring, the ball) only there and send the results; ' +
  'room.send(type, data) sends to everyone else and they receive it with room.on(type, (data, from) => …); ' +
  'room.setState(obj) shares your own state (position, facing, score) up to 20 times a second and others receive room.on("state", (state, from) => …); room.states holds everyone\'s latest. ' +
  'Keep messages small (under 8 KB). Draw each player in their color with their name. It must still work alone if nobody else joins. Keep calling Tugboat.score and Tugboat.died as before.';

export const isMultiplayer = (html: string) => /Tugboat\s*\?*\.\s*room\s*\(/.test(html);
export const isTugboatReady = (html: string) => /Tugboat\s*\?*\.\s*(score|died|over|event)\s*\(/.test(html);
export const isGame = (path: string | null | undefined) => !!path && /\.html?$/i.test(path);

const SDK = `<script>/* Tugboat sea trials + rooms */(function(){
var post=function(m){try{m.tugboat=1;parent.postMessage(m,'*')}catch(e){}};
var s=function(v,n){return v==null?'':String(v).slice(0,n)};
var rooms={},readyCbs=[];
var T=window.Tugboat={
 me:null,
 score:function(n,o){var x=Number(n);if(isFinite(x))post({type:'score',score:x,lower:!!(o&&o.lowerIsBetter)})},
 died:function(note){post({type:'event',kind:'died',note:s(note,200)})},
 event:function(k,note){post({type:'event',kind:s(k,40)||'event',note:s(note,200)})},
 over:function(score){if(score!=null)T.score(score);post({type:'over'})},
 onReady:function(cb){if(T.me)cb(T.me);else readyCbs.push(cb)},
 room:function(name){
  name=s(name||'main',40);
  if(rooms[name])return rooms[name];
  var subs={},r=rooms[name]={name:name,players:[],states:{},me:T.me,
   on:function(t,f){(subs[t]=subs[t]||[]).push(f);if(t==='players'&&r.players.length)f(r.players);return r},
   off:function(t,f){subs[t]=(subs[t]||[]).filter(function(g){return g!==f});return r},
   send:function(t,d){post({type:'room.send',room:name,event:s(t,40),data:d})},
   setState:function(st){if(T.me)r.states[T.me.id]=st;post({type:'room.state',room:name,state:st})},
   isHost:function(){var h=r.players.filter(function(p){return p.host})[0];return !h||!!(T.me&&h.id===T.me.id)},
   leave:function(){post({type:'room.leave',room:name});delete rooms[name]},
   _emit:function(t,a,b){(subs[t]||[]).slice().forEach(function(f){try{f(a,b)}catch(e){setTimeout(function(){throw e})}})}
  };
  post({type:'room.join',room:name});
  return r;
 }
};
window.addEventListener('message',function(e){
 if(e.source!==parent)return;var d=e.data;if(!d||d.tugboat!==1)return;
 if(d.type==='me'){var first=!T.me;T.me=d.me;for(var k in rooms){rooms[k].me=d.me;post({type:'room.join',room:k})}if(first){var c=readyCbs;readyCbs=[];c.forEach(function(f){f(d.me)})}return}
 var r=rooms[d.room];if(!r)return;
 if(d.type==='room.players'){var before={};r.players.forEach(function(p){before[p.id]=p});var now={};d.players.forEach(function(p){now[p.id]=p});
  r.players=d.players;
  d.players.forEach(function(p){if(!before[p.id]&&!(T.me&&p.id===T.me.id))r._emit('join',p)});
  Object.keys(before).forEach(function(id){if(!now[id]){delete r.states[id];r._emit('leave',before[id])}});
  r._emit('players',r.players);return}
 var from=r.players.filter(function(p){return p.id===d.from})[0]||{id:d.from,name:'Player',color:'#888'};
 if(d.type==='room.state'){r.states[d.from]=d.state;r._emit('state',d.state,from);return}
 if(d.type==='room.msg')r._emit(d.event,d.data,from);
});
window.addEventListener('error',function(e){post({type:'error',note:s(e.message||'Error',160)+(e.lineno?' (line '+e.lineno+')':'')})});
window.addEventListener('unhandledrejection',function(e){post({type:'error',note:'Unhandled: '+s(e.reason&&e.reason.message||e.reason,160)})});
post({type:'hello'});
})();</script>`;

/** The game's page with Tugboat's calls added first, so its own scripts (and their crashes) are covered. */
export function withSdk(html: string) {
  const m = html.match(/<head[^>]*>/i);
  if (m && m.index !== undefined) return html.slice(0, m.index + m[0].length) + SDK + html.slice(m.index + m[0].length);
  const d = html.match(/<!doctype[^>]*>/i);
  if (d && d.index !== undefined) return html.slice(0, d.index + d[0].length) + SDK + html.slice(d.index + d[0].length);
  return SDK + html;
}

const fmt = (n: number | null, lower: boolean) => (n == null ? '—' : lower ? `${Math.round(n * 10) / 10}s` : Math.round(n).toLocaleString());
const mmss = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;

/** What happened in a run, as a prompt the captain can use as-is. */
function draftNote(run: Run, secs: number) {
  const bits: string[] = [];
  const errs = run.events.filter((e) => e.kind === 'error');
  if (errs.length) bits.push(`The game hit ${errs.length === 1 ? 'an error' : `${errs.length} errors`}: ${[...new Set(errs.map((e) => e.note))].slice(0, 2).join('; ')}. Please fix ${errs.length === 1 ? 'it' : 'them'}.`);
  const deaths = run.events.filter((e) => e.kind === 'died');
  if (deaths.length) {
    const where = new Map<string, number>();
    deaths.forEach((d) => d.note && where.set(d.note, (where.get(d.note) ?? 0) + 1));
    const top = [...where.entries()].sort((a, b) => b[1] - a[1])[0];
    bits.push(`I died ${deaths.length} time${deaths.length === 1 ? '' : 's'} in ${mmss(secs)}${top ? `, mostly at "${top[0]}"${top[1] > 1 ? ` (${top[1]}×)` : ''}` : ''}.`);
  }
  return bits.join(' ');
}


const COLORS = ['#e0533f', '#1b679a', '#24744a', '#c8921f', '#a83a52', '#6b4fbb', '#0f8a8a', '#d9661f'];
const colorFor = (id: string) => COLORS[[...id].reduce((h, c) => (h * 31 + c.charCodeAt(0)) >>> 0, 7) % COLORS.length];
type Player = { id: string; name: string; color: string; host: boolean };

/**
 * The game's radio: carries Tugboat.room() traffic between the sandboxed game and a private live channel per room.
 * Moves are broadcasts; who's in the room is presence (the first one in is the host).
 */
function useGameRooms(frame: React.RefObject<HTMLIFrameElement | null>, game: string | null, round: number) {
  const me = useMe();
  const [rooms, setRooms] = useState<Record<string, Player[]>>({});
  useEffect(() => {
    if (!game || !me) return;
    const db = sb();
    const meP = { id: me.id, name: (me.name || 'Player').split(' ')[0], color: colorFor(me.id) };
    const chans = new Map<string, ReturnType<typeof db.channel>>();
    const toGame = (m: Record<string, unknown>) => frame.current?.contentWindow?.postMessage({ tugboat: 1, ...m }, '*');
    // gentle limits, so one busy game can't flood the channel: 30 messages a second, state 20 times a second (newest wins)
    const sent: number[] = [];
    const pendingState = new Map<string, unknown>();
    const flush = setInterval(() => {
      pendingState.forEach((state, room) => chans.get(room)?.send({ type: 'broadcast', event: 'st', payload: { from: me.id, state } }));
      pendingState.clear();
    }, 50);
    const join = async (room: string) => {
      if (chans.has(room) || chans.size >= 3) return;
      await db.realtime.setAuth();
      const joinedAt = Date.now();
      const ch = db.channel(`game:${game}:${room}`, { config: { private: true, broadcast: { self: false }, presence: { key: me.id } } });
      chans.set(room, ch);
      const sync = () => {
        const st = ch.presenceState() as Record<string, { name: string; color: string; joined_at: number }[]>;
        const list = Object.entries(st).map(([id, metas]) => ({ id, name: metas[0]?.name ?? 'Player', color: metas[0]?.color ?? '#888', at: Math.min(...metas.map((m) => m.joined_at ?? 0)) }))
          .sort((a, b) => a.at - b.at || a.id.localeCompare(b.id));
        if (!list.some((p) => p.id === me.id)) list.unshift({ ...meP, at: joinedAt });
        const players: Player[] = list.map((p, i) => ({ id: p.id, name: p.name, color: p.color, host: i === 0 }));
        setRooms((r) => ({ ...r, [room]: players }));
        toGame({ type: 'room.players', room, players });
      };
      ch.on('presence', { event: 'sync' }, sync)
        .on('broadcast', { event: 'm' }, ({ payload }) => toGame({ type: 'room.msg', room, event: payload.event, data: payload.data, from: payload.from }))
        .on('broadcast', { event: 'st' }, ({ payload }) => toGame({ type: 'room.state', room, state: payload.state, from: payload.from }))
        .subscribe(async (status) => {
          if (status === 'SUBSCRIBED') { await ch.track({ name: meP.name, color: meP.color, joined_at: joinedAt }); sync(); }
        });
      sync();
    };
    const on = (e: MessageEvent) => {
      if (e.source !== frame.current?.contentWindow) return;
      const d = e.data as { tugboat?: number; type?: string; room?: string; event?: string; data?: unknown; state?: unknown };
      if (!d || d.tugboat !== 1 || !d.type) return;
      const room = String(d.room ?? 'main').slice(0, 40).replace(/[^\w-]/g, '') || 'main';
      if (d.type === 'hello') toGame({ type: 'me', me: meP });
      else if (d.type === 'room.join') join(room);
      else if (d.type === 'room.leave') { const ch = chans.get(room); if (ch) { db.removeChannel(ch); chans.delete(room); setRooms((r) => { const n = { ...r }; delete n[room]; return n; }); } }
      else if (d.type === 'room.send') {
        const now = Date.now();
        while (sent.length && now - sent[0] > 1000) sent.shift();
        if (sent.length >= 30) return;
        let size = 0; try { size = JSON.stringify(d.data ?? null).length; } catch { return; }
        if (size > 8000) return;
        sent.push(now);
        chans.get(room)?.send({ type: 'broadcast', event: 'm', payload: { from: me.id, event: String(d.event ?? '').slice(0, 40), data: d.data ?? null } });
      } else if (d.type === 'room.state') {
        try { if (JSON.stringify(d.state ?? null).length > 8000) return; } catch { return; }
        pendingState.set(room, d.state ?? null);
      }
    };
    window.addEventListener('message', on);
    toGame({ type: 'me', me: meP }); // in case the game said hello before we were listening
    return () => { window.removeEventListener('message', on); clearInterval(flush); chans.forEach((ch) => db.removeChannel(ch)); setRooms({}); };
  }, [game, me, round]); // eslint-disable-line react-hooks/exhaustive-deps
  return rooms;
}

/** Play a game. Your run is saved as you go; the leaderboard and your notes to the captain sit beside it. */
export function PlayModal(props: { title: string; content: string; artifactId?: string; publishedId?: string; sessionId?: string | null; builderId?: string | null }) {
  const { modal } = useUI();
  return <PlayScreen {...props} onClose={() => modal(null)} />;
}

export function PlayScreen({ title, content, artifactId, publishedId, sessionId, builderId, onClose, night }: {
  title: string; content: string; artifactId?: string; publishedId?: string; sessionId?: string | null; builderId?: string | null; onClose?: () => void;
  /** A Boardwalk night: the room is an Ocean Liner on the house, so everyone who shows up gets in. */
  night?: boolean;
}) {
  const me = useMe();
  const { toast } = useUI();
  const frame = useRef<HTMLIFrameElement>(null);
  const [run, setRun] = useState<Run>({ score: null, lower: false, deaths: 0, errors: 0, events: [], over: false });
  const runRef = useRef(run); runRef.current = run;
  const [secs, setSecs] = useState(0);
  const secsRef = useRef(0);
  const playId = useRef<string | null>(null);
  const [round, setRound] = useState(0);
  const [note, setNote] = useState('');
  const [sent, setSent] = useState(0);
  const [board, setBoard] = useState(0);
  const src = useMemo(() => withSdk(content), [content]);
  const ready = isTugboatReady(content);
  const multi = isMultiplayer(content);
  const rooms = useGameRooms(frame, artifactId ? `a:${artifactId}` : publishedId ? `p:${publishedId}` : null, round);
  const crowd = Object.values(rooms)[0] ?? [];
  // Free rooms (a Dinghy) hold FREE_ROOM players; whoever arrives after that meets the upgrade.
  const pay = usePaywall();
  const myPlace = crowd.findIndex((p) => p.id === me?.id);
  const [waved, setWaved] = useState(false);
  const cap = night ? 50 : FREE_ROOM;
  const overfull = multi && myPlace >= cap && !waved;
  const upgrade = (context: string) => { const r = ROOMS[1]; pay({ ...r, context, preview: <span className="ch-icon">{r.icon}</span> }); };
  const invite = async () => {
    const url = `${location.origin}/play/${artifactId ? 'a' : 'p'}/${artifactId ?? publishedId}`;
    try { await navigator.clipboard.writeText(url); toast(multi ? 'Link copied. Everyone who opens it lands in this room.' : 'Link copied. Send it to a friend to play.'); } catch { toast(url); }
  };
  const mine = !!me && me.id === builderId;
  const [target, setTarget] = useState<{ build_id: string } | { session_id: string } | null>(null);

  // where notes go: the Voyage's crew chat, or the session's chat
  useEffect(() => {
    if (!sessionId) return;
    sb().from('sessions').select('build_id').eq('id', sessionId).maybeSingle().then(({ data }) =>
      setTarget(data?.build_id ? { build_id: data.build_id } : { session_id: sessionId }));
  }, [sessionId]);

  // a run starts when you press Play (and again on Play again)
  useEffect(() => {
    if (!me) return;
    let gone = false;
    playId.current = null;
    sb().from('plays').insert({ user_id: me.id, artifact_id: artifactId ?? null, published_id: publishedId ?? null }).select('id').single()
      .then(({ data }) => { if (!gone && data) playId.current = data.id; });
    return () => { gone = true; };
  }, [me, artifactId, publishedId, round]);

  const save = useCallback(async (playing: boolean) => {
    const id = playId.current; if (!id) return;
    const r = runRef.current;
    await sb().from('plays').update({
      score: r.score, lower_is_better: r.lower, seconds: secsRef.current, deaths: r.deaths, errors: r.errors,
      events: r.events.slice(-60).map((e) => ({ kind: e.kind, note: e.note, at: e.at })), playing,
    }).eq('id', id);
  }, []);

  // the clock runs while you're looking at the game; the run is saved every few seconds and when you close
  useEffect(() => {
    const t = setInterval(() => { if (document.visibilityState === 'visible' && !runRef.current.over) { secsRef.current += 1; setSecs(secsRef.current); } }, 1000);
    const s = setInterval(() => { if (!runRef.current.over) save(true); }, 5000);
    return () => { clearInterval(t); clearInterval(s); save(false); };
  }, [save]);

  // messages from the game
  useEffect(() => {
    const on = (e: MessageEvent) => {
      if (e.source !== frame.current?.contentWindow) return;
      const d = e.data as { tugboat?: number; type?: string; score?: number; lower?: boolean; kind?: string; note?: string };
      if (!d || d.tugboat !== 1) return;
      const at = secsRef.current;
      setRun((r) => {
        if (d.type === 'score' && typeof d.score === 'number') {
          const lower = !!d.lower;
          const best = r.score == null ? d.score : lower ? Math.min(r.score, d.score) : Math.max(r.score, d.score);
          return { ...r, score: best, lower };
        }
        if (d.type === 'event') return { ...r, deaths: r.deaths + (d.kind === 'died' ? 1 : 0), events: [...r.events, { kind: String(d.kind), note: String(d.note ?? ''), at }].slice(-60) };
        if (d.type === 'error') {
          if (r.events.some((x) => x.kind === 'error' && x.note === d.note)) return { ...r, errors: r.errors + 1 };
          return { ...r, errors: r.errors + 1, events: [...r.events, { kind: 'error', note: String(d.note ?? 'Error'), at }].slice(-60) };
        }
        if (d.type === 'over') return { ...r, over: true };
        return r;
      });
    };
    window.addEventListener('message', on);
    return () => window.removeEventListener('message', on);
  }, []);
  useEffect(() => { if (run.over) { save(false); setBoard((b) => b + 1); } }, [run.over, save]);

  const again = () => {
    save(false); // reads this run before it's cleared
    setBoard((b) => b + 1);
    secsRef.current = 0; setSecs(0);
    runRef.current = { score: null, lower: false, deaths: 0, errors: 0, events: [], over: false };
    setRun(runRef.current);
    setRound((n) => n + 1); // a fresh run, and a fresh copy of the game
  };

  const auto = draftNote(run, secs);
  const send = async () => {
    if (!me || !target) return;
    const own = note.trim();
    if (!own && !auto) return toast('Say what you found first');
    if (guestBlocked('send notes to the captain')) return;
    const first = (me.name || 'A crewmate').split(' ')[0];
    const body = `Sea-trial note from ${first} on ${title}${run.score != null ? ` (score ${fmt(run.score, run.lower)})` : ''}: ${[own, auto].filter(Boolean).join(' ')}`.slice(0, 500);
    const { error } = await sb().from('chat_messages').insert({ ...target, user_id: me.id, body, is_suggestion: true, source: 'playtest', artifact_id: artifactId ?? null, play_id: playId.current });
    if (error) return toast(`Couldn’t send: ${error.message}`);
    poke(); sound.cheer('bell');
    setNote(''); setSent((n) => n + 1);
    toast(mine ? 'Added to the crew chat as a suggestion' : 'Sent to the captain. If they use it, you’re in the credits.');
  };

  return (
    <div className="seatrial">
      <div className="st-game">
        <div className="st-bar">
          <span className="st-title"><span className="st-dot" aria-hidden /> Sea trial · <b>{title}</b></span>
          <span className="st-stats">
            <span title="Your best this run">★ {fmt(run.score, run.lower)}</span>
            <span title="Deaths">☠ {run.deaths}</span>
            {run.errors > 0 && <span className="st-err" title="Errors the game hit">⚠ {run.errors}</span>}
            <span className="mono">{mmss(secs)}</span>
          </span>
          <span style={{ display: 'flex', gap: 6 }}>
            <button className="btn sm" onClick={invite} title="Copy a link to this game">Invite</button>
            <button className="btn sm" onClick={again}>Play again</button>
            {onClose && <button className="btn sm ghost" onClick={onClose}>Close <kbd>Esc</kbd></button>}
          </span>
        </div>
        <iframe key={round} ref={frame} className="st-frame" title={`Play ${title}`} sandbox="allow-scripts allow-pointer-lock allow-modals" srcDoc={src} />
        {overfull && (
          <div className="st-full">
            <span className="st-full-ic">⛴</span>
            <b>This room is full</b>
            <span>Free rooms are a Dinghy: {FREE_ROOM} players. {crowd.length} are aboard. A Ferry room fits 12, so the whole crew can play.</span>
            <div className="pw-acts"><button className="btn pri" onClick={() => upgrade(mine ? 'room-full-captain' : 'room-full')}>Upgrade to a Ferry · ${ROOMS[1].price}/mo</button>
              <button className="btn" onClick={() => setWaved(true)}>Play solo for now</button></div>
          </div>
        )}
        {run.over && <div className="st-over">Game over · {fmt(run.score, run.lower)} <button className="btn sm pri" onClick={again}>Play again</button></div>}
      </div>
      <aside className="st-side">
        {multi && (
          <div className="st-room">
            <span className="lbl st-room-head">In the room{crowd.length ? ` · ${crowd.length}/${cap}` : ''} {night
                ? <span className="st-room-size" title="Boardwalk night: the big room is on the house">🎡 Boardwalk night · 50 aboard</span>
                : <button className="st-room-size" onClick={() => upgrade(mine ? 'room-panel-captain' : 'room-panel')} title="Room sizes">🛶 Dinghy · upgrade</button>}</span>
            {crowd.length <= 1 ? <p className="mute" style={{ margin: 0 }}>Just you so far. <button className="btn sm" onClick={invite}>Invite a friend</button></p> : (
              <ul>{crowd.map((p) => <li key={p.id}><span className="st-swatch" style={{ background: p.color }} /> {p.id === me?.id ? 'You' : p.name}{p.host ? <span className="lbl"> · host</span> : null}</li>)}</ul>
            )}
          </div>
        )}
        <Leaderboard artifactId={artifactId} publishedId={publishedId} refresh={board} />
        {mine && ready && !multi && (
          <div className="st-hint">
            <b>Make it multiplayer.</b> Give Claude this prompt and everyone who presses Play lands in the same live match. No server needed.
            <button className="btn sm" onClick={async () => { try { await navigator.clipboard.writeText(MULTIPLAYER_PROMPT); toast('Copied. Paste it into Claude.'); } catch { toast('Couldn’t copy'); } }}>Copy the multiplayer prompt</button>
          </div>
        )}
        {!ready && (
          <div className="st-hint">
            {mine ? (
              <>
                <b>Scores aren’t hooked up yet.</b> Times and crashes still count. To get scores and deaths, give Claude this prompt:
                <button className="btn sm" onClick={async () => { try { await navigator.clipboard.writeText(READY_PROMPT); toast('Copied. Paste it into Claude.'); } catch { toast('Couldn’t copy'); } }}>Copy the hook-up prompt</button>
              </>
            ) : <>This game doesn’t report scores yet, so the board ranks time played. Crashes still reach the captain.</>}
          </div>
        )}
        {target && (
          <div className="st-note">
            <span className="lbl">{mine ? 'Note to self' : 'Send to captain'}</span>
            {auto && <p className="st-auto">From your run: {auto}</p>}
            <textarea className="field" rows={3} maxLength={400} value={note} onChange={(e) => setNote(e.target.value)}
              placeholder={'What should change? e.g. "The first jump is too far" or "Add a double jump"'}
              onKeyDown={(e) => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) { e.preventDefault(); send(); } }} />
            <button className="btn pri" onClick={send} disabled={!note.trim() && !auto}>{mine ? 'Add to crew chat' : 'Send to captain'} <kbd>⌘⏎</kbd></button>
            <span className="lbl">{sent ? `${sent} sent. ` : ''}It lands as a ready-to-use prompt; if it’s used, you’re in the game’s credits.</span>
          </div>
        )}
        {run.events.length > 0 && (
          <div className="st-log">
            <span className="lbl">This run</span>
            <ol>{run.events.slice(-8).reverse().map((e, i) => <li key={i} className={`ev-${e.kind}`}><span className="mono">{mmss(e.at)}</span> {e.kind === 'died' ? '☠' : e.kind === 'error' ? '⚠' : '•'} {e.note || e.kind}</li>)}</ol>
          </div>
        )}
      </aside>
    </div>
  );
}

/** Each player's best. Updates when anyone finishes a run. */
export function Leaderboard({ artifactId, publishedId, refresh = 0, compact = false }: { artifactId?: string; publishedId?: string; refresh?: number; compact?: boolean }) {
  const me = useMe();
  const [rows, setRows] = useState<Row[] | null>(null);
  const [tick, setTick] = useState(0);
  const people = usePeople(rows?.map((r) => r.user_id) ?? []);
  useEffect(() => {
    sb().rpc('game_leaderboard', { p_artifact: artifactId ?? null, p_published: publishedId ?? null, p_limit: compact ? 5 : 10 })
      .then(({ data }) => setRows((data as Row[]) ?? []));
  }, [artifactId, publishedId, refresh, tick, compact]);
  useEffect(() => {
    const col = artifactId ? 'artifact_id' : 'published_id';
    const val = artifactId ?? publishedId;
    if (!val) return;
    const ch = sb().channel(`plays:${val}:${Math.random().toString(36).slice(2, 8)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'plays', filter: `${col}=eq.${val}` }, () => setTick((t) => t + 1))
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [artifactId, publishedId]);
  if (!rows) return <div className="st-board"><span className="lbl">High scores</span><p className="mute">Loading…</p></div>;
  const scored = rows.some((r) => r.best != null);
  return (
    <div className="st-board">
      <span className="lbl">{scored ? 'High scores' : 'Longest runs'}</span>
      {rows.length === 0 ? <p className="mute" style={{ margin: 0 }}>No runs yet. Be the first on the board.</p> : (
        <ol>
          {rows.map((r, i) => { const p = people(r.user_id); return (
            <li key={r.user_id} className={r.user_id === me?.id ? 'me' : ''}>
              <span className="st-rank">{i === 0 ? '🏆' : i + 1}</span>
              <Avatar p={p} size={20} />
              <span className="st-name">{r.user_id === me?.id ? 'You' : p.name.split(' ')[0]}</span>
              <span className="st-best mono">{scored ? fmt(r.best, r.lower_is_better) : mmss(r.seconds)}</span>
              {!compact && <span className="lbl">{r.runs} run{r.runs === 1 ? '' : 's'}</span>}
            </li>
          ); })}
        </ol>
      )}
    </div>
  );
}

type Live = { id: string; user_id: string; artifact_id: string | null; score: number | null; lower_is_better: boolean; seconds: number; deaths: number; errors: number; events: Ev[]; playing: boolean; updated_at: string };

/**
 * For the captain: who's playing your games right now, and how it's going. Recent runs stay for a while.
 * `files` names the games (and lets you jump into one yourself).
 */
export function SeaTrialsLive({ sessionIds, files, onPlay }: { sessionIds: string[]; files: { id: string; path: string }[]; onPlay?: (artifactId: string) => void }) {
  const [rows, setRows] = useState<Live[]>([]);
  const [tick, setTick] = useState(0);
  useTick(15000);
  const people = usePeople(rows.map((r) => r.user_id));
  const key = sessionIds.join(',');
  // High scores: the best seen per game; beating it while the crew is watching sets off a celebration.
  const bests = useRef<Map<string, { score: number; lower: boolean }> | null>(null);
  const [cheer, setCheer] = useState<{ who: string; game: string; score: string; at: number } | null>(null);
  useEffect(() => {
    if (!rows.length) return;
    const first = bests.current === null;
    const m = bests.current ?? new Map<string, { score: number; lower: boolean }>();
    for (const r of [...rows].reverse()) {
      if (r.score == null || !r.artifact_id) continue;
      const b = m.get(r.artifact_id);
      const better = !b || (r.lower_is_better ? r.score < b.score : r.score > b.score);
      if (!better) continue;
      m.set(r.artifact_id, { score: r.score, lower: r.lower_is_better });
      if (!first && b) { // a record broken, not just a first score
        setCheer({ who: r.user_id, game: files.find((f) => f.id === r.artifact_id)?.path.split('/').pop() ?? 'a game', score: fmt(r.score, r.lower_is_better), at: Date.now() });
        sound.cheer('bell');
      }
    }
    bests.current = m;
  }, [rows]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => { if (!cheer) return; const t = setTimeout(() => setCheer(null), 7000); return () => clearTimeout(t); }, [cheer]);
  useEffect(() => {
    if (!sessionIds.length) return;
    const since = new Date(Date.now() - 6 * 3600_000).toISOString();
    sb().from('plays').select('id, user_id, artifact_id, score, lower_is_better, seconds, deaths, errors, events, playing, updated_at')
      .in('session_id', sessionIds).gte('updated_at', since).order('updated_at', { ascending: false }).limit(12)
      .then(({ data }) => setRows((data as Live[]) ?? []));
  }, [key, tick]); // eslint-disable-line react-hooks/exhaustive-deps
  useEffect(() => {
    if (!sessionIds.length) return;
    const ch = sb().channel(`seatrials:${key.slice(0, 80)}:${Math.random().toString(36).slice(2, 8)}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'plays', filter: `session_id=in.(${sessionIds.join(',')})` }, () => setTick((t) => t + 1))
      .subscribe();
    return () => { sb().removeChannel(ch); };
  }, [key]); // eslint-disable-line react-hooks/exhaustive-deps
  if (!rows.length) return null;
  const name = (id: string | null) => files.find((f) => f.id === id)?.path.split('/').pop() ?? 'a game';
  const banner = cheer && (
    <div className="st-cheer" key={cheer.at} role="status">
      {['#e0533f', '#f6c945', '#24744a', '#1b679a', '#a83a52', '#f6c945', '#9ad67f'].map((c, i) => <i key={i} style={{ left: `${8 + i * 13}%`, background: c, animationDelay: `${i * 0.08}s` }} />)}
      <span style={{ fontSize: 22 }}>🏆</span>
      <span><b>New high score</b><br />{people(cheer.who).name.split(' ')[0]} hit {cheer.score} on <span className="mono">{cheer.game}</span></span>
    </div>
  );
  // one card per player and game: their newest run
  const seen = new Set<string>();
  const cards = rows.filter((r) => { const k = `${r.user_id}:${r.artifact_id}`; if (seen.has(k)) return false; seen.add(k); return true; });
  return (
    <div className="st-live" aria-label="Sea trials">
      {banner}
      <span className="lbl">Sea trials</span>
      {cards.slice(0, 6).map((r) => {
        const p = people(r.user_id);
        const fresh = r.playing && Date.now() - new Date(r.updated_at).getTime() < 20_000;
        const last = [...(r.events ?? [])].reverse().find((e) => e.kind === 'died' || e.kind === 'error');
        return (
          <div key={r.id} className={`st-card ${fresh ? 'on' : ''}`}>
            <Avatar p={p} size={22} />
            <span className="st-card-txt">
              <b>{p.name.split(' ')[0]}</b> {fresh ? 'is playing' : 'played'} <span className="mono">{name(r.artifact_id)}</span>
              <span className="lbl">
                {r.score != null ? `★ ${fmt(r.score, r.lower_is_better)} · ` : ''}{mmss(r.seconds)}{r.deaths ? ` · ☠ ${r.deaths}` : ''}{r.errors ? ` · ⚠ ${r.errors}` : ''}{fresh ? '' : ` · ${ago(r.updated_at)}`}
              </span>
              {last && <span className={`st-last ev-${last.kind}`}>{last.kind === 'died' ? '☠' : '⚠'} {last.note}</span>}
            </span>
            {onPlay && r.artifact_id && <button className="btn sm ghost" onClick={() => onPlay(r.artifact_id!)} title="Play it yourself">▶</button>}
          </div>
        );
      })}
    </div>
  );
}

const ROLES: Record<string, { label: string; blurb: string }> = {
  captain: { label: 'Captain', blurb: 'built it' },
  crew: { label: 'Crew', blurb: 'prompts the captain used' },
  tester: { label: 'Sea trials', blurb: 'played it while it was being built' },
  inspector: { label: 'Inspected', blurb: 'signed off the launch' },
};

/** The credits roll: everyone who shaped a launched release. */
export function Credits({ publishedId }: { publishedId: string }) {
  const [rows, setRows] = useState<{ user_id: string; role: string; n: number }[] | null>(null);
  const people = usePeople(rows?.map((r) => r.user_id) ?? []);
  useEffect(() => { sb().rpc('vessel_credits', { p_published: publishedId }).then(({ data }) => setRows(data ?? [])); }, [publishedId]);
  if (!rows || rows.length <= 1) return null;
  return (
    <section className="credits" aria-label="Credits">
      <span className="kicker">Credits</span>
      {Object.entries(ROLES).map(([role, r]) => {
        const who = rows.filter((x) => x.role === role).sort((a, b) => Number(b.n) - Number(a.n));
        if (!who.length) return null;
        return (
          <div key={role} className="cr-row">
            <span className="cr-role">{r.label}<span className="lbl">{r.blurb}</span></span>
            <span className="cr-names">
              {who.map((x) => { const p = people(x.user_id); return (
                <Link key={x.user_id} href={p.handle ? `/u/${p.handle}` : '#'} className="cr-name"><Avatar p={p} size={22} /> {p.name}
                  {role === 'crew' && Number(x.n) > 1 && <span className="lbl"> ×{x.n}</span>}
                  {role === 'tester' && <span className="lbl"> · {x.n} run{Number(x.n) === 1 ? '' : 's'}</span>}
                </Link>
              ); })}
            </span>
          </div>
        );
      })}
    </section>
  );
}
