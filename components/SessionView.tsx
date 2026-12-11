'use client';
import { useEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { sb } from '@/lib/supabase';
import { useLive, useSession, useTyping, type Artifact, type Chat, type Prompt, type Session, poke } from './data';
import Artifacts, { ArtButton, withoutDupes } from './Artifacts';
import { PlayModal } from './SeaTrial';
import { sound } from './sound';
import Cheers from './Cheers';
import { PublishForm } from './Publish';
import RichText, { Inline } from './RichText';
import { clock, dur, ago, pad2, prettyModel, useKeys, useMe, useNames, useTick, useUI, useFeedScroll, guestBlocked } from './ui';

type Props = {
  id: string;
  mode: 'watch' | 'build';
  /** Extra controls in the header (Publish, End…). */
  actions?: ReactNode;
  /** Watch mode: the bar with Up next and the Next button. */
  nextBar?: ReactNode;
};

export function Entry({ p, by, tone, flag, onFlag, arts, onOpenArt, onPlayArt, watch, credit }: {
  p: Prompt; name?: (id?: string | null) => string; by?: ReactNode; tone?: number;
  flag?: { note: string | null; by: string; quote?: string | null } | null;
  /** Artifacts made or changed by this prompt: big buttons under the answer that open them in the Artifacts tab. */
  arts?: Artifact[]; onOpenArt?: (a: Artifact) => void;
  /** A spotter's "look here" on this reply, and (for spotters) a way to add or clear one. */
  onFlag?: () => void;
  /** The newest prompt on a live stream: follow Claude's answer and steps live, straight off the broadcast. */
  watch?: boolean;
  /** Play a game this prompt made. */
  onPlayArt?: (a: Artifact) => void;
  /** Whose suggestion or sea trial this prompt came from. */
  credit?: { name: string; playtest: boolean } | null;
}) {
  const [open, setOpen] = useState(false);
  const [showSteps, setShowSteps] = useState(false);
  // Arrived while you were watching (not loaded with the page): it gets its entrance.
  const [fresh] = useState(() => Date.now() - new Date(p.created_at).getTime() < 20_000);
  const live = useLive(watch ? p.session_id : null);
  useTick(watch && p.status === 'working' ? 1000 : 0);
  // The broadcast copy of the answer is the freshest; the database copy catches up behind it.
  const lr = watch && live.reply && live.reply.n === p.n ? live.reply : null;
  const response = lr && (lr.text.length >= (p.response?.length ?? 0) || lr.done) ? lr.text : p.response;
  const done = p.status === 'done' || !!lr?.done;
  const model = lr?.model ?? p.model;
  const steps = watch && (!live.landed || live.landed.n === p.n || live.landed.n < p.n) ? live.steps : [];
  const phase = done ? 'done' : response ? 'writing' : live.activity ? 'tools' : 'thinking';
  const took = p.responded_at ? Math.max(1, Math.round((new Date(p.responded_at).getTime() - new Date(p.created_at).getTime()) / 1000)) : null;
  const words = response ? response.trim().split(/\s+/).length : 0;
  const long = (response?.length ?? 0) > 3200;
  // The moment the answer lands: a short glow (only for answers that finish while you're watching).
  const wasDone = useRef(done);
  const [justDone, setJustDone] = useState(false);
  useEffect(() => {
    if (done && !wasDone.current) { setJustDone(true); const t = setTimeout(() => setJustDone(false), 1600); wasDone.current = done; return () => clearTimeout(t); }
    wasDone.current = done;
  }, [done]);
  return (
    <div className={`entry ${tone !== undefined ? `tone t${tone % 4}` : ''} ${flag ? 'flagged' : ''} ph-${phase} ${justDone ? 'just-done' : ''} ${fresh ? 'fresh' : ''}`} data-prompt={p.id}>
      {flag && (
        <div className="flagnote">⚑ Look here{flag.note ? `: ${flag.note}` : ''} <span className="lbl">· {flag.by}</span>
          {flag.quote && <blockquote className="flagquote">“{flag.quote}”</blockquote>}
        </div>
      )}
      {by && <div className="by">{by}</div>}
      <div className="p">
        <span className="p-n">#{pad2(p.n)}</span>
        {p.held ? <span className="mute">Private prompt (held by the privacy filter)</span> : <Inline text={p.text} />}
      </div>
      {credit && <div className={`p-credit ${credit.playtest ? 'pt' : ''}`}><span aria-hidden>{credit.playtest ? '🧪' : '💡'}</span> <span className="pc-t">{credit.playtest ? `Thanks to ${credit.name}’s sea trial` : `${credit.name}’s suggestion`}</span></div>}
      <div className={`r ${response ? '' : 'r-wait'}`}>
        <div className="r-who">
          <span className={`r-mark ${!done ? 'chug' : ''}`} aria-hidden="true">{!done && <i />}</span>
          Claude{model ? <span className="lbl"> · {prettyModel(model)}</span> : null}
          <span className={`phase ph-${phase}`} role="status">
            {phase === 'thinking' && <>Thinking<span className="dots" aria-hidden /></>}
            {phase === 'tools' && <>Working: {live.activity}</>}
            {phase === 'writing' && <>Writing the answer · {words} words</>}
            {phase === 'done' && <>✓ Answered{took ? ` in ${took < 90 ? `${took}s` : `${Math.round(took / 60)}m`}` : ''}</>}
          </span>
          {!done && <span className="lbl r-clock">{clock(p.created_at)}</span>}
        </div>
        {steps.length > 0 && (
          <ol className={`csteps ${done && !showSteps ? 'folded' : ''}`} aria-label="What Claude did">
            {(done && !showSteps ? [] : steps).map((st, k) => {
              const cur = !done && k === steps.length - 1;
              return <li key={k} className={cur ? 'cur' : 'past'}><span aria-hidden>{cur ? '◐' : '✓'}</span> {st.text}</li>;
            })}
            {done && <li><button className="more" onClick={() => setShowSteps(!showSteps)}>{showSteps ? 'Hide' : `Claude took ${steps.length} step${steps.length === 1 ? '' : 's'}`}</button></li>}
          </ol>
        )}
        {response ? (
          <>
            <div className={`rich ${long && !open ? 'clip' : ''} ${!done ? 'streaming' : ''}`}><RichText text={response} /></div>
            {long && <button className="more" onClick={() => setOpen(!open)}>{open ? 'Show less' : 'Read the whole answer'}</button>}
          </>
        ) : !done ? <div className="r-think" aria-hidden><span /><span /><span /></div> : null}
      </div>
      <div className="meta">{ago(p.created_at)}
        {onFlag && <button className="flagbtn" onClick={onFlag}>{flag ? 'Clear flag' : '⚑ Flag'}</button>}
      </div>
      {!!arts?.length && onOpenArt && (
        <div className="artbtns">{arts.map((a) => <ArtButton key={a.id} a={a} onOpen={onOpenArt} onPlay={onPlayArt} />)}</div>
      )}
    </div>
  );
}

/**
 * What's on its way for a live stream: the prompt the moment it leaves the message box ("sending to Claude"),
 * shown until the real one lands in the feed.
 */
export function Incoming({ sessionId, lastN, by, tone }: { sessionId: string; lastN: number; by?: ReactNode; tone?: number }) {
  const live = useLive(sessionId);
  useTick(live.sending || live.landed ? 1000 : 0);
  const pending = live.sending && Date.now() - live.sending.at < 45_000 ? live.sending : live.landed && live.landed.n > lastN ? { text: live.landed.text, held: live.landed.held, at: live.landed.at } : null;
  if (!pending) return null;
  return (
    <div className={`entry incoming ${tone !== undefined ? `tone t${tone % 4}` : ''}`} aria-live="polite">
      {by && <div className="by">{by}</div>}
      <div className="p sending">
        <span className="p-n">{live.landed && live.landed.n > lastN ? `#${pad2(live.landed.n)}` : 'Sending to Claude…'}</span>
        {pending.held ? <span className="mute">Private prompt (held by the privacy filter)</span> : <Inline text={pending.text} />}
      </div>
      {(() => {
        const n = live.landed && live.landed.n > lastN ? live.landed.n : null;
        const r = n && live.reply && live.reply.n === n ? live.reply : null;
        const steps = n ? live.steps : [];
        return (
          <div className={`r ${r ? '' : 'r-wait'}`}>
            <div className="r-who"><span className={`r-mark ${r?.done ? '' : 'chug'}`} aria-hidden="true">{!r?.done && <i />}</span>Claude{r?.model ? <span className="lbl"> · {prettyModel(r.model)}</span> : null}
              <span className={`phase ${r ? (r.done ? 'ph-done' : 'ph-writing') : live.activity && n ? 'ph-tools' : 'ph-thinking'}`}>
                {r ? (r.done ? '✓ Answered' : `Writing the answer · ${r.text.trim().split(/\s+/).length} words`) : live.activity && n ? `Working: ${live.activity}` : <>{n ? 'Thinking' : 'Reading your prompt'}<span className="dots" aria-hidden /></>}
              </span>
              <span className="lbl r-clock">{clock(pending.at)}</span>
            </div>
            {steps.length > 0 && <ol className="csteps">{steps.map((st, k) => <li key={k} className={k === steps.length - 1 && !r?.done ? 'cur' : 'past'}><span aria-hidden>{k === steps.length - 1 && !r?.done ? '◐' : '✓'}</span> {st.text}</li>)}</ol>}
            {r ? <div className={`rich ${r.done ? '' : 'streaming'}`}><RichText text={r.text} /></div> : <div className="r-think" aria-hidden><span /><span /><span /></div>}
          </div>
        );
      })()}
    </div>
  );
}

type ChatTarget = { session_id: string } | { build_id: string };

/**
 * Chat with prompt suggestions. In a session, the builder uses suggestions and everyone else suggests.
 * On a Voyage, anyone aboard can suggest, and anyone on deck can use one.
 */
export function ChatRail({ target, chat, canUse, canSuggest, canPin = false, title = 'Chat' }: { target: ChatTarget; chat: Chat[]; canUse: boolean; canSuggest: boolean; canPin?: boolean; title?: string }) {
  const me = useMe();
  const { toast } = useUI();
  const name = useNames(chat.map((m) => m.user_id));
  const [suggest, setSuggest] = useState(false);
  const [text, setText] = useState('');
  const input = useRef<HTMLTextAreaElement>(null);
  const feed = useRef<HTMLDivElement>(null);
  useEffect(() => { feed.current?.scrollTo({ top: feed.current.scrollHeight }); }, [chat.length]);

  const focus = () => setTimeout(() => input.current?.focus(), 0);
  const use = async (m: Chat) => {
    try { await navigator.clipboard.writeText(m.body); } catch { /* clipboard may be blocked */ }
    const { error } = await sb().rpc('use_suggestion', { p_message_id: m.id });
    poke();
    toast(error ? (/go live|on deck|helm/i.test(error.message) ? 'Attach your tug to this Voyage to use suggestions' : `Couldn’t mark it used: ${error.message}`) : `Copied. Paste it into Claude. ${m.user_id === me?.id ? '' : name(m.user_id) + ' gets the assist once you send it.'}`);
  };
  useKeys(
    {
      '/': focus,
      ...(canUse ? { u: () => { const m = [...chat].reverse().find((x) => x.is_suggestion && !x.used); m ? use(m) : toast('No unused suggestions yet'); } } : {}),
      ...(canSuggest ? { s: () => { setSuggest(true); focus(); } } : {}),
    },
    [chat, canUse, canSuggest],
  );

  const send = async () => {
    const body = text.trim();
    if (!body || !me) return;
    if (guestBlocked('chat with the crew')) return;
    setText('');
    if (input.current) input.current.style.height = 'auto';
    const { error } = await sb().from('chat_messages').insert({ ...target, user_id: me.id, body, is_suggestion: canSuggest && suggest });
    if (error) { setText(body); toast(`Couldn’t send: ${error.message}`); return; }
    poke();
    if (suggest) { setSuggest(false); toast('Suggestion sent. Whoever’s on the line can use it with one click.'); }
  };

  return (
    <aside className="rail">
      <div className="rhead"><span>{title}</span><span className="lbl">{canUse ? 'Suggestions show a Use button' : 'Bulb = suggest a prompt'}</span></div>
      <div className="feed" ref={feed}>
        {chat.length === 0 && <div className="mute">No messages yet. Say hi.</div>}
        {/* Pinned messages stay at the top, where whoever's on the line will see them. */}
        {[...chat.filter((m) => m.pinned && !m.used), ...chat.filter((m) => !(m.pinned && !m.used))].map((m) => {
          const pinBtn = canPin && !m.used && (
            <button className="btn sm ghost pinbtn" title={m.pinned ? 'Unpin' : 'Pin to the top'} onClick={async () => {
              const { error } = await sb().rpc('pin_message', { p_message: m.id, p_on: !m.pinned });
              if (error) toast(/spot|captain|permission/i.test(error.message) ? 'Only the Captain or a spotter can pin' : `Couldn’t pin: ${error.message}`);
              else { poke(); toast(m.pinned ? 'Unpinned' : 'Pinned to the top of the chat'); }
            }}>{m.pinned ? 'Unpin' : '📌 Pin'}</button>
          );
          return (
            <div key={m.id} className={`msg ${m.is_suggestion ? 'sug' : ''} ${m.source === 'playtest' ? 'pt' : ''} ${m.pinned && !m.used ? 'pinned' : ''}`}>
              {m.is_suggestion ? (
                <div className="sl">
                  <span>{m.pinned && !m.used ? '📌 Pinned suggestion' : m.source === 'playtest' ? '🧪 Sea-trial note' : 'Suggested prompt'}</span>
                  {m.used ? <span className="used">Used ✓</span> : canUse ? <button className="btn sm" onClick={() => use(m)} title="U uses the newest one">Use prompt <kbd>U</kbd></button> : null}
                  {pinBtn}
                </div>
              ) : m.pinned ? <div className="sl"><span>📌 Pinned</span>{pinBtn}</div> : null}
              <b>{name(m.user_id)}</b> {m.body}
              {!m.is_suggestion && !m.pinned && pinBtn && <span className="msg-pin">{pinBtn}</span>}
            </div>
          );
        })}
      </div>
      <form className="compose" onSubmit={(e) => { e.preventDefault(); send(); }}>
        {suggest && <span className="lbl" style={{ color: 'var(--acc)' }}>Suggest mode: whoever’s on the line can use this with one click, and you get the assist.</span>}
        <label className="lbl" htmlFor="chatIn">{suggest ? 'Suggest a prompt' : 'Chat'} <kbd>/</kbd></label>
        <div className="crow">
          {canSuggest && (
            <button type="button" className="btn bulb" aria-pressed={suggest} aria-label="Suggest a prompt (S)" onClick={() => { setSuggest(!suggest); focus(); }}>
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" aria-hidden="true"><path d="M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.3 1 2.1V17h6v-.2c0-.8.4-1.6 1-2.1A7 7 0 0 0 12 2z" /></svg>
            </button>
          )}
          <textarea
            id="chatIn" ref={input} className="field grow" autoComplete="off" maxLength={2000} value={text} rows={1}
            placeholder={suggest ? 'e.g. Add a dark mode toggle' : 'Say something'}
            onChange={(e) => {
              setText(e.target.value);
              // Grow with the message (up to about ten lines), so long prompts stay readable while you write them.
              const el = e.target; el.style.height = 'auto'; el.style.height = `${Math.min(el.scrollHeight, 240)}px`;
            }}
            onKeyDown={(e) => {
              if (e.key === 'Escape') { setSuggest(false); e.currentTarget.blur(); }
              // Enter sends; Shift+Enter starts a new line.
              if (e.key === 'Enter' && !e.shiftKey && !e.nativeEvent.isComposing) { e.preventDefault(); e.currentTarget.form?.requestSubmit(); }
            }}
          />
          <button className="btn" type="submit">Send <kbd>⏎</kbd></button>
        </div>
      </form>
    </aside>
  );
}

export function Stats({ s }: { s: Session }) {
  return (
    <div className="stats">
      <div><span className="lbl">{s.wpm_source === 'keystrokes' ? 'Typing speed' : 'Typing speed (est.)'}</span><span className="stat">{s.wpm ?? '—'} <small>wpm</small></span></div>
      <div><span className="lbl">Session prompts</span><span className="stat">{s.prompt_count}</span></div>
      <div><span className="lbl">Model</span><span className="stat word">{prettyModel(s.model)}</span></div>
    </div>
  );
}

export default function SessionView({ id, mode, actions, nextBar }: Props) {
  useTick(15000);
  const { session: s, prompts, artifacts, chat, loaded, isFresh } = useSession(id);
  const { draft, activity } = useTyping(id);
  const me = useMe();
  const { modal } = useUI();
  // Record that you watched, so you can star what comes out of it.
  useEffect(() => {
    if (!me || mode !== 'watch') return;
    const beat = () => sb().from('session_views').upsert({ session_id: id, user_id: me.id, last_seen: new Date().toISOString() }, { onConflict: 'session_id,user_id', ignoreDuplicates: false });
    beat();
    const t = setInterval(beat, 20_000); // also tells your Mac helper which stream to listen along with
    return () => {
      clearInterval(t);
      // Leaving: let listen-along stop right away instead of after it times out.
      sb().from('session_views').update({ last_seen: new Date(Date.now() - 10 * 60_000).toISOString() }).eq('session_id', id).eq('user_id', me.id).then(() => {});
    };
  }, [id, me, mode]);
  const [listen, setListen] = useState<boolean | null>(null);
  useEffect(() => {
    if (!me) return;
    sb().from('profiles').select('listen_along').eq('id', me.id).maybeSingle().then(({ data }) => setListen(data?.listen_along ?? true));
  }, [me]);
  const toggleListen = async () => {
    if (!me || listen === null) return;
    setListen(!listen);
    await sb().from('profiles').update({ listen_along: !listen }).eq('id', me.id);
  };
  const name = useNames([s?.builder_id]);
  const [tab, setTab] = useState<'feed' | 'arts'>('feed');
  const [newArts, setNewArts] = useState(0);
  const seenArts = useRef<number | null>(null);
  const log = useRef<HTMLDivElement>(null);
  useEffect(() => { setTab('feed'); }, [id]);
  // Each artifact shows up in the feed under the prompt that last made or changed it.
  const arts = useMemo(() => withoutDupes(artifacts), [artifacts]);
  const artsByPrompt = useMemo(() => {
    const m = new Map<number, Artifact[]>();
    for (const a of arts) if (a.last_prompt_n) m.set(a.last_prompt_n, [...(m.get(a.last_prompt_n) ?? []), a]);
    return m;
  }, [arts]);
  const [artFocus, setArtFocus] = useState<{ id: string; at: number } | null>(null);
  const openArt = (a: Artifact) => { setArtFocus({ id: a.id, at: Date.now() }); setTab('arts'); };
  useFeedScroll(log, [prompts.length, prompts.at(-1)?.response, tab], [tab, id]);
  useKeys({ f: () => setTab('feed'), a: () => setTab('arts'), h: () => mode === 'watch' && toggleListen() }, [mode, listen, me]);
  // New file from Claude while you're watching the Feed: the Shipyard tab lights up until you look.
  useEffect(() => { seenArts.current = null; setNewArts(0); }, [id]);
  useEffect(() => {
    if (!loaded) return;
    const total = artifacts.reduce((n, a) => n + a.edits, 0);
    if (seenArts.current !== null && total > seenArts.current && tab !== 'arts') setNewArts((n) => n + (total - seenArts.current!));
    seenArts.current = total;
  }, [artifacts, loaded, tab]);
  useEffect(() => { if (tab === 'arts') setNewArts(0); }, [tab]);

  // Sounds: a horn as you drop in, key clicks as the builder types, a thunk when a prompt fires, a chime when Claude is done.
  useEffect(() => { if (mode === 'watch') sound.horn(); }, [id, mode]);
  const typed = useRef(0);
  useEffect(() => {
    const n = draft?.pasting ? typed.current : (draft?.text ?? '').length;
    const d = n - typed.current;
    if (mode === 'watch' && d > 0 && d <= 12) sound.keys(d);
    typed.current = n;
  }, [draft?.text, draft?.pasting, mode]);
  const heard = useRef<{ n: number; working: boolean } | null>(null);
  useEffect(() => {
    if (!loaded) return;
    const now = { n: prompts.length, working: prompts.some((p) => p.status === 'working') };
    const was = heard.current;
    if (was) {
      if (now.n > was.n) sound.send();
      else if (was.working && !now.working) sound.done();
    }
    heard.current = now;
  }, [prompts, loaded]);
  useEffect(() => { heard.current = null; typed.current = 0; }, [id]);

  if (!loaded) return <div className="wrap"><section className="stage"><div className="empty"><p>Loading…</p></div></section></div>;
  if (!s) return <div className="wrap"><section className="stage"><div className="empty"><h2>This session isn&apos;t available</h2><p>It may have ended, or it&apos;s a private project you weren&apos;t invited to.</p></div></section></div>;

  const cur = prompts.find((p) => p.status === 'working');
  const np = s.now_playing && s.now_playing_at && Date.now() - Date.parse(s.now_playing_at) < 120_000 ? s.now_playing : null;
  const music = np ? (
    <span className="np">
      <span className={`np-eq ${np.playing ? 'on' : ''}`} aria-hidden="true"><i /><i /><i /></span>
      <a href={`https://open.spotify.com/${np.track.split(':')[1]}/${np.track.split(':')[2]}`} target="_blank" rel="noopener noreferrer">{np.name}</a>
      <span className="mute"> · {np.artist}</span>
      {mode === 'watch' && listen !== null && (
        <button className={`btn sm ${listen ? 'pri' : ''}`} onClick={toggleListen} aria-pressed={listen}
          title="Plays the same song, at the same spot, in your Spotify app (needs the Tugboat Helper on your Mac)">
          🎧 Listen along {listen ? 'on' : 'off'} <kbd>H</kbd>
        </button>
      )}
    </span>
  ) : s.playlist_name
    ? s.playlist_url ? <a href={s.playlist_url} target="_blank" rel="noopener noreferrer">♪ {s.playlist_name}</a> : <span>♪ {s.playlist_name}</span>
    : <span>No music</span>;

  return (
    <div className="wrap">
      <section className="stage slide" key={id}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'flex-end', flexWrap: 'wrap' }}>
          <div style={{ flex: 1, minWidth: 240 }}>
            <span className="kicker">
              {s.live ? <><span className="live" /> {mode === 'build' ? "You're on deck" : 'On deck'} · {dur(s.started_at)}</> : <>Ended {ago(s.updated_at)}</>}
              <span className="pill">{s.visibility === 'private' ? 'Private' : 'Public'}</span>
              {s.dark && <span className="pill dark">Dark: typing hidden</span>}
            </span>
            <h1>{s.title}</h1>
            <span className="mute">{name(s.builder_id)}</span>
            {s.build_id && mode !== 'build' && <> · <a href={`/v/${s.build_id}`} className="rt-link">Project page</a></>}
            {!s.live && <> · <a href={`/s/${id}/replay`} className="rt-link">Watch the replay</a></>}
          </div>
          {actions}
        </div>
        <Stats s={s} />
        {mode === 'build' && s.held_count > 0 && (
          <p className="note" style={{ margin: 0 }}>{s.held_count} prompt{s.held_count > 1 ? 's were' : ' was'} held by the privacy filter: viewers see &quot;Private prompt&quot; instead.</p>
        )}
        <div className="screen">
          <div className="sbar">
            <div className="stabs" role="tablist">
              <button role="tab" aria-selected={tab === 'feed'} onClick={() => setTab('feed')}>Feed - {prompts.length} <kbd>F</kbd></button>
              <button role="tab" aria-selected={tab === 'arts'} className={newArts ? 'pulse' : undefined} onClick={() => setTab('arts')}>
                Shipyard - {arts.length}{newArts > 0 && <span className="newdot">+{newArts}</span>} <kbd>A</kbd>
              </button>
            </div>
            {music}
          </div>
          {cur && <div className="run" />}
          {tab === 'feed' && s?.live && <Cheers topic={s.id} />}
          {tab === 'feed' ? (
            <div className="log" ref={log}>
              {prompts.length ? prompts.map((p, k) => (
                <Entry key={p.id} p={p} name={name} arts={artsByPrompt.get(p.n)} onOpenArt={openArt} watch={!!s?.live && k === prompts.length - 1}
                  onPlayArt={(a) => modal(<PlayModal title={a.path.split('/').pop() || a.path} content={a.content} artifactId={a.id} sessionId={a.session_id} builderId={s.builder_id} />)} />
              )) : (
                <div className="mute">{mode === 'build' ? 'Prompt Claude Code as usual. Your prompts and its answers show up here.' : 'No prompts yet. The first one will show up here.'}</div>
              )}
              {s?.live && <Incoming sessionId={s.id} lastN={prompts.length ? prompts[prompts.length - 1].n : 0} />}
            </div>
          ) : (
            <Artifacts
              items={arts}
              isFresh={isFresh}
              focus={artFocus}
              onPublish={s.builder_id === me?.id ? (a) => modal(<PublishForm file={a} sessionId={id} defaultPrivate={s.visibility === 'private'} />) : undefined}
              onPublishLink={s.builder_id === me?.id ? () => modal(<PublishForm sessionId={id} defaultPrivate={s.visibility === 'private'} />) : undefined}
              onPlay={(a) => modal(<PlayModal title={a.path.split('/').pop() || a.path} content={a.content} artifactId={a.id} sessionId={a.session_id} builderId={s.builder_id} />)}
            />
          )}
          {!cur && tab === 'feed' && (draft || s.dark) && (
            <div className="l3 typing">
              <div className="tag"><span>{s.dark ? 'Dark' : 'Typing'}</span><b>{s.dark ? '— —' : `#${pad2(prompts.length + 1)}`}</b></div>
              <div className="txt">
                <span className="lbl">{name(s.builder_id)} · live</span>
                <div className="draft" aria-live="polite">
                  <div>
                    {s.dark ? 'Typing is hidden for a moment.' : draft?.pasting ? 'Pasting… shown once it’s sent and scrubbed.' : <Inline text={draft?.text ?? ''} />}
                    {!s.dark && <span className="caret" aria-hidden="true" />}
                  </div>
                </div>
              </div>
            </div>
          )}
          {cur && tab === 'feed' && (
            <div className="l3" key={cur.id}>
              <div className="tag"><span>{cur.response ? 'Working' : 'Prompt'}</span><b>#{pad2(cur.n)}</b></div>
              <div className="txt">
                <span className="lbl">{name(s.builder_id)} · {dur(cur.created_at)}{activity ? ` · ${cur.held ? 'Private prompt' : cur.text}` : ''}</span>
                <span>{activity ? <span className="activity">{activity}</span> : cur.held ? 'Private prompt' : cur.text}</span>
              </div>
            </div>
          )}
        </div>
        {nextBar}
      </section>
      <ChatRail target={{ session_id: id }} chat={chat} canUse={mode === 'build'} canSuggest={mode !== 'build'} />
    </div>
  );
}
