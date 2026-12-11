'use client';
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Artifact } from './data';
import { sound } from './sound';
import { SignoffStatus } from './LaunchReview';
import { useMe, useUI } from './ui';
import { isGame, isTugboatReady } from './SeaTrial';
import { usePaywall } from './Paywall';
import { FIREWORKS } from './catalog';

/**
 * Publish an artifact: a frozen copy of a file Claude wrote, or a link to a shared Claude artifact.
 * Releases are what Captains are ranked by, and they show on your profile.
 */
export function PublishForm({ file, sessionId, defaultPrivate, onLaunched, crewSize, onInvite }: { file?: Artifact; sessionId?: string | null; defaultPrivate?: boolean; onLaunched?: (id: string) => void; crewSize?: number; onInvite?: () => void }) {
  const me = useMe();
  const { modal, toast } = useUI();
  const [title, setTitle] = useState(file ? file.path.split('/').pop()!.replace(/\.[a-z0-9]+$/i, '').replace(/[-_]+/g, ' ') : '');
  const [link, setLink] = useState('');
  const [desc, setDesc] = useState('');
  const [priv, setPriv] = useState(!!defaultPrivate);
  const [busy, setBusy] = useState(false);
  const pay = usePaywall();

  const save = async () => {
    if (!me || !title.trim()) return;
    if (!file && !/^https:\/\//.test(link.trim())) return toast('Paste the artifact’s share link (it starts with https://)');
    setBusy(true);
    const row = file
      ? { kind: 'file', path: file.path, language: file.language, content: file.content }
      : { kind: 'link', link: link.trim() };
    const { data, error } = await sb()
      .from('launch_requests')
      .insert({ ...row, builder_id: me.id, session_id: sessionId ?? null, title: title.trim(), description: desc.trim() || null, visibility: priv ? 'private' : 'public' })
      .select('id')
      .single();
    setBusy(false);
    if (error || !data) return toast('Could not ask for sign-off');
    sound.horn();
    // Launching takes two sign-offs from other people: show how to get them.
    modal(<SignoffStatus id={data.id} title={title.trim()} signed={[]} close={() => modal(null)} />);
    onLaunched?.(data.id);
  };

  const game = !!file && isGame(file.path) && isTugboatReady(file.content);
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>Launch {file ? <span className="rt-path">{file.path}</span> : 'a Claude artifact'}</h3>
      <p className="note" style={{ margin: 0 }}>
        {game ? 'This version of the game, exactly as it is now, gets launched. Keep building; launch again and it’s the next version.'
          : file ? 'A copy of the file as it is right now gets launched. Later edits won’t change it; launch again for a new version.'
          : 'In Claude, open the artifact, choose Share or Publish, copy its link, and paste it here.'}
        {' '}<b>{game ? 'Two crewmates who played it sign off, then it launches onto the Boardwalk.' : 'Two other people sign off, then it launches.'}</b> You’ll get a link to send them.
      </p>
      {!file && <label>Share link<input className="field" autoFocus value={link} onChange={(e) => setLink(e.target.value)} placeholder="https://claude.ai/public/artifacts/…" /></label>}
      <label>Title<input className="field" autoFocus={!!file} maxLength={120} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
      <label>What is it? <span className="note">optional</span><input className="field" maxLength={500} value={desc} onChange={(e) => setDesc(e.target.value)} placeholder="A countdown timer for our standups" /></label>
      <label className="opt"><input type="checkbox" checked={priv} onChange={(e) => setPriv(e.target.checked)} /><span>Only people invited to this session can see it</span></label>
      {onInvite && (crewSize ?? 0) < 3 && (
        <div className="launch-crew">
          <span aria-hidden>🪢</span>
          <span><b>{game ? 'Launching a game takes two players’ sign-offs.' : 'Launching takes two sign-offs.'}</b> Only {crewSize ?? 1} aboard so far: invite the two who should {game ? 'play it' : 'look it over'}.</span>
          <button type="button" className="btn sm" onClick={onInvite} data-key="i">Invite <kbd>I</kbd></button>
        </div>
      )}
      {game && (
        <div className="launch-fx">
          <span aria-hidden>🎆</span>
          <span><b>Launch-night fireworks</b><span className="note"> Light up the harbor for everyone watching when it hits the water.</span></span>
          <button type="button" className="btn sm" onClick={() => { const fx = FIREWORKS[0]; pay({ ...fx, context: 'launch', preview: <span className="ch-icon">{fx.icon}</span> }); }}>Add · ${FIREWORKS[0].price}</button>
        </div>
      )}
      <div className="role-actions" style={{ justifyContent: 'flex-start' }}>
        <button className="btn pri" disabled={busy}>{busy ? 'Asking…' : game ? 'Ask players to sign off' : 'Ask for sign-off'} <kbd>⏎</kbd></button>
        <button type="button" className="btn" onClick={() => modal(null)}>Cancel <kbd>Esc</kbd></button>
      </div>
    </form>
  );
}
