'use client';
/**
 * The catch-up pack: everything someone needs to work on a Voyage in their own Claude. Handed over when you
 * join the crew, attach your tug, or fork it.
 * Claude app / claude.ai: a starter pack to paste. Claude Code: one command that writes the files here.
 */
import { useMemo, useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Artifact, Build, Crew, Prompt, Session } from './data';
import { usePeople, useMe, useUI, guestBlocked } from './ui';

const MAX_INLINE = 60_000; // characters of file content to put in the pasted pack

export function starterPack(opts: {
  build: Build; crewNames: string[]; files: Artifact[]; prompts: Prompt[]; sessions: Session[]; nameOf: (uid: string) => string; inline: boolean;
}) {
  const { build, crewNames, files, prompts, sessions, nameOf, inline } = opts;
  const owner = new Map(sessions.map((s) => [s.id, nameOf(s.builder_id)]));
  const lines: string[] = [];
  lines.push(`# Catching up on: ${build.title}`, '');
  lines.push(`I'm continuing a build my teammates started with Claude. Here's where it stands. Read it all, tell me in a few lines what you understand the project to be and what you'd do next, then wait for me.`, '');
  if (build.description) lines.push(`**What it is:** ${build.description}`, '');
  lines.push(`**Crew so far:** ${crewNames.join(', ') || 'just the starter'} · ${sessions.length} leg${sessions.length === 1 ? '' : 's'}`, '');
  lines.push('## Where it stands', '', build.note?.trim() || '_The crew didn’t leave a note. The prompts below show the latest direction._', '');
  const worked = prompts.filter((p) => !p.held && p.text.trim()).slice(-12);
  if (worked.length) {
    lines.push('## The latest prompts (oldest first)', '');
    for (const p of worked) lines.push(`- ${owner.get(p.session_id) ?? 'Someone'}: ${p.text.replace(/\s+/g, ' ').slice(0, 400)}`);
    lines.push('');
    const last = [...prompts].reverse().find((p) => p.response);
    if (last?.response) lines.push('## Claude’s last answer', '', last.response.slice(0, 3000), '');
  }
  if (files.length) {
    lines.push('## Files', '');
    let budget = MAX_INLINE;
    for (const f of files) {
      const fits = inline && f.content.length <= budget;
      if (fits) {
        budget -= f.content.length;
        lines.push(`### ${f.path}`, '', '```' + (f.language && f.language !== 'plaintext' ? f.language : ''), f.content, '```', '');
      } else lines.push(`- ${f.path} (${Math.round(f.bytes / 1024)} KB${inline ? ', too big to paste here' : ''})`);
    }
  }
  return lines.join('\n');
}

export function PickItUp({ build, crew, prompts, artifacts, sessions, why = 'pack' }: {
  build: Build; crew: Crew[]; prompts: Prompt[]; artifacts: Artifact[]; sessions: Session[];
  /** How you got here: just joined, just took the helm, just forked, or asked for the pack. */
  why?: 'join' | 'helm' | 'fork-live' | 'fork-setup' | 'pack';
}) {
  const me = useMe();
  const { toast, modal } = useUI();
  const people = usePeople(crew.map((c) => c.user_id));
  const [tab, setTab] = useState<'app' | 'code'>('app');
  const files = useMemo(() => {
    const seen = new Map<string, Artifact>();
    for (const a of artifacts) if (!seen.has(a.path)) seen.set(a.path, a);
    return [...seen.values()];
  }, [artifacts]);
  const pack = starterPack({ build, crewNames: crew.map((c) => people(c.user_id).name), files, prompts, sessions, nameOf: (u) => people(u).name, inline: true });
  const cmd = `node ~/.tugboat/tugboat.mjs pull ${build.id}`;

  const joinCrew = async () => {
    if (guestBlocked('join the crew')) return;
    if (me && !crew.some((c) => c.user_id === me.id)) await sb().from('build_members').insert({ build_id: build.id, user_id: me.id });
  };
  const copy = async (t: string, msg: string) => {
    try { await navigator.clipboard.writeText(t); toast(msg); } catch { toast('Select it and copy'); }
    joinCrew();
  };

  return (
    <div className="form pick">
      <h3 style={{ margin: 0 }}>{why === 'helm' ? 'The towline is yours' : why === 'fork-live' ? 'Your tug is attached to your sister ship' : why === 'fork-setup' ? 'Your sister ship is ready' : why === 'join' ? `Welcome aboard ${build.title}` : `Catch up on ${build.title}`}</h3>
      <p className="note" style={{ margin: 0 }}>
        {why === 'helm' ? 'Bring the work into your own Claude below, then attach your tug: press G here, or use the tug menu (⌃⌥L) and pick this Voyage. It’s held for you for 5 minutes.'
          : why === 'fork-live' ? 'You’re streaming here now. Bring the original’s note and files into your own Claude below, then prompt Claude as usual: everything lands in this feed.'
          : why === 'fork-setup' ? <>It starts with the original’s note and files. To stream your building here, connect your Mac once (about two minutes): open <a href="/build">Build</a>, follow <b>Connect your Mac</b>, then come back and press <b>Attach your tug (G)</b>. Meanwhile, bring the files into your own Claude below.</>
          : why === 'join' ? 'You’re on the crew. Watch the feed, suggest prompts in the crew chat, and attach your tug when the towline is passed to you. To work on it in your own Claude too, take the catch-up pack below.'
          : 'Everything needed to work on it in your own Claude: the note on where it stands, the latest prompts, and the current files.'}
      </p>
      <div className="stabs" role="tablist">
        <button role="tab" aria-selected={tab === 'app'} onClick={() => setTab('app')} data-key="a">Claude app or claude.ai <kbd>A</kbd></button>
        <button role="tab" aria-selected={tab === 'code'} onClick={() => setTab('code')} data-key="c">Claude Code <kbd>C</kbd></button>
      </div>
      {tab === 'app' ? (
        <>
          <p style={{ margin: 0 }}>Copy the starter pack, open a new chat in Claude, and paste it. Claude reads it and tells you where things stand.</p>
          <pre className="cmd pack">{pack.slice(0, 1800)}{pack.length > 1800 ? '\n…' : ''}</pre>
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            <button className="btn pri" onClick={() => copy(pack, 'Copied. Paste it into a new Claude chat.')} data-key="Enter" autoFocus>Copy starter pack <kbd>⏎</kbd></button>
            <span className="lbl">{Math.round(pack.length / 1000)}k characters · {files.length} files</span>
          </div>
        </>
      ) : (
        <>
          <p style={{ margin: 0 }}>In your terminal, go to an empty folder and run this. It writes the current files there plus a <code className="mono">TUGBOAT_BRIEF.md</code>, then start Claude Code and say “read TUGBOAT_BRIEF.md”.</p>
          <pre className="cmd">{cmd}</pre>
          <div><button className="btn pri" onClick={() => copy(cmd, 'Copied. Run it in an empty folder.')} data-key="Enter" autoFocus>Copy command <kbd>⏎</kbd></button></div>
          <p className="note" style={{ margin: 0 }}>Haven’t connected Claude Code yet? Get the setup command on the Build page (3).</p>
        </>
      )}
      <div><button className="btn" onClick={() => modal(null)}>Got it! <kbd>Esc</kbd></button></div>
    </div>
  );
}
