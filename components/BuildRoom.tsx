'use client';
/**
 * A Vessel: one project, its crew and everyone aboard watching. Faces light up when they're here, the Captain
 * is marked, everyone on deck lands in one feed, and you see each of them typing or Claude working for them.
 */
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { Fragment, useEffect, useMemo, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import Artifacts, { withoutDupes } from './Artifacts';
import { useBuild, useRoom, useTyping, type Artifact, type Build, type Crew, type Prompt, type Session } from './data';
import Todos from './Todos';
import { MatePanel, useLastAboard, WhileAway } from './FirstMate';
import { PickItUp } from './PickItUp';
import { PublishForm } from './Publish';
import { Inline } from './RichText';
import { ChatRail, Entry } from './SessionView';
import { sound } from './sound';
import { ago, Avatar, dur, NotConfigured, useKeys, useMe, usePeople, useStopStreaming, useTick, useUI, useFeedScroll } from './ui';

type Person = { name: string; handle: string | null; avatar: string | null };

/** One crew member on deck: what they're typing, or what Claude is doing for them. */
function Lane({ s, who, tone, mine, prompts }: { s: Session; who: Person; tone: number; mine: boolean; prompts: Prompt[] }) {
  const { draft, activity } = useTyping(s.id);
  const cur = prompts.find((p) => p.session_id === s.id && p.status === 'working');
  const typed = useRef(0);
  useEffect(() => {
    const n = draft?.pasting ? typed.current : (draft?.text ?? '').length;
    const d = n - typed.current;
    if (!mine && d > 0 && d <= 12) sound.keys(d);
    typed.current = n;
  }, [draft?.text, draft?.pasting, mine]);
  const state = s.dark ? 'dark' : cur ? 'working' : draft?.text || draft?.pasting ? 'typing' : 'idle';
  return (
    <div className={`lane t${tone % 4} ${state}`}>
      <Avatar p={who} size={28} />
      <div className="lane-txt">
        <span className="lbl">{mine ? 'You' : who.name} · {state === 'working' ? `Claude is working · ${dur(cur!.created_at)}` : state === 'typing' ? 'typing' : state === 'dark' ? 'dark: typing hidden' : 'here, not typing'}</span>
        <div className="lane-line">
          {state === 'working' ? <span className="activity">{activity || (cur!.held ? 'Private prompt' : cur!.text)}</span>
            : state === 'typing' ? <>{draft?.pasting ? 'Pasting…' : <Inline text={(draft?.text ?? '').slice(-260)} />}<span className="caret" aria-hidden="true" /></>
            : <span className="mute">—</span>}
        </div>
      </div>
    </div>
  );
}

function GoLiveHere({ build, chapter, done }: { build: Build; chapter: number; done: () => void }) {
  const { toast, modal } = useUI();
  const [title, setTitle] = useState(`${build.title}: voyage ${chapter}`);
  const go = async () => {
    const { error } = await sb().rpc('go_live', { p_title: title.trim() || build.title, p_build: build.id });
    if (error) return toast('Could not go on deck');
    modal(null);
    sound.send();
    toast('You’re on deck. Prompt Claude as usual; everyone aboard sees it here.');
    done();
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); go(); }}>
      <h3 style={{ margin: 0 }}>Go on deck: {build.title}</h3>
      <p className="note" style={{ margin: 0 }}>Your prompts and Claude’s replies join this Vessel’s feed, next to everyone else on deck. Stop streaming here (E) or from the tug menu (⌃⌥L).</p>
      <label>What are you working on?<input className="field" autoFocus maxLength={120} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
      <div><button className="btn pri">Go on deck <kbd>Enter</kbd></button></div>
    </form>
  );
}

export default function BuildRoom({ id }: { id: string }) {
  useTick(15000);
  const me = useMe();
  const router = useRouter();
  const { modal, toast } = useUI();
  const { build, crew, sessions, prompts, artifacts, chat, todos, flags, mate, loaded, isFresh } = useBuild(id);
  const lastAboard = useLastAboard(id);
  const [tab, setTab] = useState<'feed' | 'arts' | 'note'>('feed');
  const live = sessions.filter((s) => s.live);
  const myLive = live.find((s) => s.builder_id === me?.id);
  const isCrew = !!me && crew.some((c) => c.user_id === me.id);
  const captain = crew.find((c) => c.role === 'owner')?.user_id ?? build?.created_by;
  const mySeat = crew.find((c) => c.user_id === me?.id);
  const isSpotter = !!mySeat?.spotter;
  const canSpot = !!me && (captain === me.id || isSpotter); // the Captain and spotters steer from the side
  const openFlags = flags.filter((f) => !f.resolved);
  const here = useRoom(id, me ? { id: me.id, name: me.name, avatar: me.avatar } : null, { live: !!myLive, tab });
  const people = usePeople([...crew.map((c) => c.user_id), ...sessions.map((s) => s.builder_id), ...here.map((h) => h.user_id)]);
  const tones = useMemo(() => {
    const order = [...new Set([...crew.map((c) => c.user_id), ...sessions.map((s) => s.builder_id)])];
    return (uid: string) => Math.max(0, order.indexOf(uid));
  }, [crew, sessions]);
  const bySession = useMemo(() => new Map(sessions.map((s) => [s.id, s])), [sessions]);
  const log = useRef<HTMLDivElement>(null);

  // Watching counts as watching every live chapter (for stars and listen along).
  useEffect(() => {
    if (!me) return;
    const others = live.filter((s) => s.builder_id !== me.id);
    if (!others.length) return;
    // The one with music goes last, so listen along follows it.
    const ordered = [...others].sort((a, b) => Number(!!a.now_playing) - Number(!!b.now_playing));
    const beat = async () => {
      for (const s of ordered) await sb().from('session_views').upsert({ session_id: s.id, user_id: me.id, last_seen: new Date().toISOString() }, { onConflict: 'session_id,user_id' });
    };
    beat();
    const t = setInterval(beat, 20_000);
    return () => clearInterval(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [me?.id, live.map((s) => s.id + !!s.now_playing).join()]);

  // Sounds: a thunk when anyone's prompt fires, a chime when Claude finishes.
  const heard = useRef<{ n: number; working: number } | null>(null);
  useEffect(() => {
    if (!loaded) return;
    const now = { n: prompts.length, working: prompts.filter((p) => p.status === 'working').length };
    if (heard.current) {
      if (now.n > heard.current.n) sound.send();
      else if (now.working < heard.current.working) sound.done();
    }
    heard.current = now;
  }, [prompts, loaded]);
  useEffect(() => { if (loaded) sound.horn(); }, [loaded]);
  useFeedScroll(log, [prompts.length, prompts.at(-1)?.response, tab], [tab, id]);

  const join = async () => {
    if (!me || isCrew) return;
    const { error } = await sb().from('build_members').insert({ build_id: id, user_id: me.id });
    if (error) return toast('Could not join');
    sound.star();
    toast('You’ve joined the crew. Go on deck when you’re ready (G).');
  };
  const stopStreaming = useStopStreaming();
  const goLive = () => {
    if (!build) return;
    if (myLive) return toast('You’re already on deck');
    modal(<GoLiveHere build={build} chapter={sessions.length + 1} done={() => router.refresh()} />);
  };
  const toggleSpotter = async () => {
    if (!me) return;
    const { error } = await sb().rpc('set_spotter', { p_build: id, p_on: !isSpotter });
    if (error) return toast('Could not change seats');
    toast(isSpotter ? 'You left the spotter seat' : 'You’re spotting. Pin ideas, flag replies, keep the log, and nudge whoever’s on deck (Y).');
  };
  const nudge = () => {
    if (!canSpot) return toast('Take the spotter seat (O) to send nudges');
    const onDeck = live.filter((s) => s.builder_id !== me?.id).map((s) => s.builder_id);
    if (!onDeck.length) return toast('Nobody else is on deck to nudge');
    modal(<NudgeForm buildId={id} onDeck={onDeck} />);
  };
  const flagPrompt = (p: Prompt) => {
    const f = openFlags.find((x) => x.prompt_id === p.id);
    if (f) { sb().from('flags').update({ resolved: true }).eq('id', f.id).then(() => {}); return; }
    modal(<FlagForm buildId={id} target={{ prompt_id: p.id }} what="this reply" />);
  };
  const flagFile = (a: Artifact) => {
    const f = openFlags.find((x) => x.artifact_id === a.id);
    if (f) { sb().from('flags').update({ resolved: true }).eq('id', f.id).then(() => {}); return; }
    modal(<FlagForm buildId={id} target={{ artifact_id: a.id }} what={a.path} />);
  };
  const pick = () => build && modal(<PickItUp build={build} crew={crew} prompts={prompts} artifacts={artifacts} sessions={sessions} />);
  const copyLink = async () => { try { await navigator.clipboard.writeText(window.location.href); toast('Link copied'); } catch { toast('Copy the address bar'); } };
  useKeys(
    { f: () => setTab('feed'), a: () => setTab('arts'), w: () => setTab('note'), g: goLive, e: () => myLive && stopStreaming(myLive.id), j: join, p: pick, r: () => router.push(`/v/${id}/replay`), o: toggleSpotter, y: nudge },
    [build, myLive, isCrew, crew, prompts, artifacts, sessions, isSpotter, canSpot, live],
  );

  // Latest version of each file across every chapter.
  const [artFocus, setArtFocus] = useState<{ id: string; at: number } | null>(null);
  const openArt = (a: Artifact) => { setArtFocus({ id: a.id, at: Date.now() }); setTab('arts'); };
  const files = useMemo(() => {
    const seen = new Map<string, Artifact>();
    for (const a of artifacts) if (!seen.has(a.path)) seen.set(a.path, a);
    return withoutDupes([...seen.values()]);
  }, [artifacts]);
  // Each artifact shows up in the feed under the prompt that last made or changed it.
  const artsByPrompt = useMemo(() => {
    const m = new Map<string, Artifact[]>();
    for (const a of files) if (a.last_prompt_n) {
      const k = `${a.session_id}:${a.last_prompt_n}`;
      m.set(k, [...(m.get(k) ?? []), a]);
    }
    return m;
  }, [files]);

  if (!configured) return <NotConfigured />;
  if (!loaded) return <div className="wrap"><section className="stage"><div className="empty"><p>Opening the room…</p></div></section></div>;
  if (!build) return <div className="wrap"><section className="stage"><div className="empty"><h2>This Vessel isn&apos;t in view</h2><p>It may be private to a crew you&apos;re not part of.</p></div></section></div>;

  const hereIds = new Set(here.map((h) => h.user_id));
  const liveIds = new Set(live.map((s) => s.builder_id));
  const roster = [...new Set([...crew.map((c) => c.user_id), ...here.map((h) => h.user_id)])];
  const watching = here.filter((h) => !crew.some((c) => c.user_id === h.user_id)).length;
  const myTone = me ? tones(me.id) : 0;

  return (
    <div className="wrap room">
      <section className="stage">
        <div className="room-head">
          <div style={{ flex: 1, minWidth: 240 }}>
            <span className="kicker">
              {live.length ? <><span className="live" /> {live.length > 1 ? `${live.length} on deck` : 'On deck'}</> : `Vessel · last out ${ago(build.updated_at)}`}
              <span className="pill">{build.visibility === 'private' ? 'Private' : 'Public'}</span>
              {build.status === 'done' && <span className="pill">Done</span>}
            </span>
            <h1>{build.title}</h1>
            {build.description && <p className="mute" style={{ margin: 0 }}>{build.description}</p>}
          </div>
          <div className="room-actions">
            {myLive
              ? <button className="btn pri" onClick={() => stopStreaming(myLive.id)} title="Stop sharing what you do in Claude">
                  <span className="live" /> Stop streaming <kbd>E</kbd></button>
              : <button className="btn pri" onClick={goLive}>Go on deck <kbd>G</kbd></button>}
            {!isCrew && <button className="btn" onClick={join}>Join the crew <kbd>J</kbd></button>}
            <button className={`btn ${isSpotter ? 'on' : ''}`} onClick={toggleSpotter} aria-pressed={isSpotter}>{isSpotter ? '🔭 Spotting' : '🔭 Spotter seat'} <kbd>O</kbd></button>
            {canSpot && <button className="btn" onClick={nudge}>⚑ Nudge <kbd>Y</kbd></button>}
            <button className="btn" onClick={pick}>Pick it up <kbd>P</kbd></button>
            <Link className="btn" href={`/v/${id}/replay`}>Replay <kbd>R</kbd></Link>
            <button className="btn" onClick={copyLink}>Copy link</button>
          </div>
        </div>

        <div className="roster" aria-label="The crew, and who’s aboard">
          {roster.map((uid) => {
            const p = people(uid);
            const isHere = hereIds.has(uid), isLive = liveIds.has(uid);
            return (
              <Link key={uid} href={p.handle ? `/u/${p.handle}` : '#'} className={`rmate t${tones(uid) % 4} ${isHere ? 'here' : ''} ${isLive ? 'live' : ''}`}
                title={`${p.name}${captain === uid ? ' · Captain' : ''}${isLive ? ' · on deck' : isHere ? ' · aboard' : ' · ashore'}`}>
                <Avatar p={p} size={40} />
                {isLive && <span className="rmate-tag">ON DECK</span>}
                {captain === uid && <span className="rmate-cap" title="Captain" aria-label="Captain">⚓</span>}
                {captain !== uid && crew.find((c) => c.user_id === uid)?.spotter && <span className="rmate-cap" title="Spotter" aria-label="Spotter">🔭</span>}
                <span className="rmate-name">{uid === me?.id ? 'You' : p.name.split(' ')[0]}</span>
              </Link>
            );
          })}
          {watching > 0 && <span className="lbl">+ {watching} watching</span>}
        </div>

        <div className="screen">
          <div className="sbar">
            <div className="stabs" role="tablist">
              <button role="tab" aria-selected={tab === 'feed'} onClick={() => setTab('feed')}>Feed {prompts.length} <kbd>F</kbd></button>
              <button role="tab" aria-selected={tab === 'arts'} onClick={() => setTab('arts')}>Artifacts {files.length} <kbd>A</kbd></button>
              <button role="tab" aria-selected={tab === 'note'} onClick={() => setTab('note')}>Log {todos.filter((t) => !t.done).length ? `· ${todos.filter((t) => !t.done).length} to do` : ''} <kbd>W</kbd></button>
            </div>
            <span className="lbl">{sessions.length} {sessions.length === 1 ? 'voyage' : 'voyages'} · {crew.length} crew</span>
          </div>
          {live.some((s) => prompts.some((p) => p.session_id === s.id && p.status === 'working')) && <div className="run" />}

          {tab === 'feed' && (
            <div className="log" ref={log}>
              <WhileAway entries={mate} lastAboard={lastAboard} onOpen={() => setTab('note')} />
              {prompts.length === 0 && (
                <div className="empty" style={{ minHeight: 200 }}>
                  <h2>Nothing yet</h2>
                  <p>{isCrew ? 'Go on deck (G) and prompt Claude as usual. Everyone on deck lands in this same feed.' : 'When the crew starts prompting, it shows up here.'}</p>
                </div>
              )}
              {prompts.map((p, k) => {
                const s = bySession.get(p.session_id);
                const prev = prompts[k - 1];
                const who = people(s?.builder_id);
                const newChapter = !prev || prev.session_id !== p.session_id;
                const fresh = !prev || bySession.get(prev.session_id)?.builder_id !== s?.builder_id || newChapter;
                return (
                  <Fragment key={p.id}>
                    {newChapter && k === prompts.findIndex((x) => x.session_id === p.session_id) && s && (
                      <div className="chapter"><span className="lbl">{who.name} set out · {s.title} · {ago(s.started_at)}</span></div>
                    )}
                    <Entry p={p} tone={tones(s?.builder_id ?? '')}
                      arts={artsByPrompt.get(`${p.session_id}:${p.n}`)} onOpenArt={openArt}
                      flag={(() => { const f = openFlags.find((x) => x.prompt_id === p.id); return f ? { note: f.note, by: people(f.created_by).name } : null; })()}
                      onFlag={canSpot ? () => flagPrompt(p) : undefined}
                      by={fresh ? <><Avatar p={who} size={20} /> <b>{s?.builder_id === me?.id ? 'You' : who.name}</b></> : undefined} />
                  </Fragment>
                );
              })}
            </div>
          )}
          {tab === 'arts' && (
            <Artifacts
              items={files}
              isFresh={isFresh}
              focus={artFocus}
              sub={(a) => people(bySession.get(a.session_id)?.builder_id).name}
              onPublish={isCrew ? (a) => modal(<PublishForm file={a} sessionId={a.session_id} defaultPrivate={build.visibility === 'private'} />) : undefined}
              onPublishLink={isCrew ? () => modal(<PublishForm sessionId={myLive?.id ?? null} defaultPrivate={build.visibility === 'private'} />) : undefined}
              empty="Files Claude writes on any voyage of this Vessel show up here."
              onFlag={canSpot ? flagFile : undefined}
              flagged={(a) => { const f = openFlags.find((x) => x.artifact_id === a.id); return f ? (f.note || 'look here') : null; }}
            />
          )}
          {tab === 'note' && (
            <div className="note-pane">
              <MatePanel build={build} entries={mate} lastAboard={lastAboard} />
              <h3 className="log-h">To do</h3>
              <Todos buildId={id} todos={todos} crew={crew} canEdit={isCrew} />
              <h3 className="log-h">The crew’s own note</h3>
              <Note build={build} canEdit={isCrew} />
            </div>
          )}

          {tab === 'feed' && live.length > 0 && (
            <div className="lanes">
              {live.map((s) => <Lane key={s.id} s={s} who={people(s.builder_id)} tone={tones(s.builder_id)} mine={s.builder_id === me?.id} prompts={prompts} />)}
            </div>
          )}
        </div>
        {myLive && <p className="note" style={{ margin: 0 }}>You&apos;re on deck in <span className={`toneword t${myTone % 4}`}>this color</span>. Stop streaming here (<kbd>E</kbd>) or from the tug menu.</p>}
      </section>
      <ChatRail target={{ build_id: id }} chat={chat} canUse={!!myLive} canSuggest canPin={canSpot} title="Crew chat" />
    </div>
  );
}

function Note({ build, canEdit }: { build: Build; canEdit: boolean }) {
  const { toast } = useUI();
  const [text, setText] = useState(build.note ?? '');
  const [dirty, setDirty] = useState(false);
  useEffect(() => { if (!dirty) setText(build.note ?? ''); }, [build.note, dirty]);
  const save = async () => {
    const { error } = await sb().from('builds').update({ note: text.trim() || null, updated_at: new Date().toISOString() }).eq('id', build.id);
    if (error) return toast('Could not save');
    setDirty(false);
    toast('Saved. Whoever picks this up gets it.');
  };
  return (
    <div className="note-inner">
      <p className="lbl" style={{ margin: 0 }}>What works, what’s next, what to watch out for. Handed to whoever picks it up.</p>
      {canEdit ? (
        <>
          <textarea className="field" rows={12} maxLength={4000} value={text} placeholder={'Works: the timer and the Slack post.\nNext: let people snooze it.\nCareful: the cron runs in UTC.'}
            onChange={(e) => { setText(e.target.value); setDirty(true); }}
            onKeyDown={(e) => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) save(); }} />
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            <button className="btn pri" disabled={!dirty} onClick={save}>Save <kbd>⌘ Enter</kbd></button>
            {build.updated_at && <span className="lbl">updated {ago(build.updated_at)}</span>}
          </div>
        </>
      ) : <div className="rich">{build.note ? <Inline text={build.note} /> : <span className="mute">The crew hasn’t written anything yet.</span>}</div>}
    </div>
  );
}


const QUICK = ['Check the tests', 'Commit this now', 'Look at the chat', 'That reply looks off', 'Nice! Keep going'];

/** A spotter's nudge: pops up on the builder's screen and in their Mac menu bar. */
function NudgeForm({ buildId, onDeck }: { buildId: string; onDeck: string[] }) {
  const me = useMe();
  const { modal, toast } = useUI();
  const people = usePeople(onDeck);
  const [to, setTo] = useState<string>('');
  const [text, setText] = useState('');
  const send = async (t = text) => {
    if (!me || !t.trim()) return;
    const { error } = await sb().from('nudges').insert({ build_id: buildId, from_user: me.id, to_user: to || null, text: t.trim().slice(0, 140) });
    if (error) return toast('Could not send the nudge');
    sound.tick();
    modal(null);
    toast(`Nudged ${to ? people(to).name : 'everyone on deck'}`);
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); send(); }}>
      <h3 style={{ margin: 0 }}>⚑ Nudge</h3>
      <p className="note" style={{ margin: 0 }}>A short flag that pops up on their screen, and in their Mac menu bar if they have the helper.</p>
      <div className="chips">
        <button type="button" className="chip" aria-pressed={!to} onClick={() => setTo('')}>Everyone on deck</button>
        {onDeck.map((u) => <button type="button" key={u} className="chip" aria-pressed={to === u} onClick={() => setTo(u)}>{people(u).name}</button>)}
      </div>
      <div className="chips">{QUICK.map((q) => <button type="button" key={q} className="chip" onClick={() => send(q)}>{q}</button>)}</div>
      <label>Or say it your way<input className="field" autoFocus maxLength={140} value={text} onChange={(e) => setText(e.target.value)} placeholder="The cron runs in UTC, not Central" /></label>
      <div><button className="btn pri" disabled={!text.trim()}>Send nudge <kbd>Enter</kbd></button></div>
    </form>
  );
}

/** Flag a reply or a file so the crew looks at it. */
function FlagForm({ buildId, target, what }: { buildId: string; target: { prompt_id: string } | { artifact_id: string }; what: string }) {
  const me = useMe();
  const { modal, toast } = useUI();
  const [note, setNote] = useState('');
  const save = async () => {
    if (!me) return;
    const { error } = await sb().from('flags').insert({ build_id: buildId, ...target, note: note.trim() || null, created_by: me.id });
    if (error) return toast('Only the Captain or a spotter can flag');
    modal(null);
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>⚑ Flag {what}</h3>
      <label>What should the crew look at? <span className="note">optional</span>
        <input className="field" autoFocus maxLength={300} value={note} onChange={(e) => setNote(e.target.value)} placeholder="This deletes the old rows without a backup" />
      </label>
      <div><button className="btn pri">Flag it <kbd>Enter</kbd></button></div>
    </form>
  );
}

export type { Crew };
