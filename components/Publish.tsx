'use client';
import { useRouter } from 'next/navigation';
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Artifact } from './data';
import { sound } from './sound';
import { useMe, useUI } from './ui';

/**
 * Publish an artifact: a frozen copy of a file Claude wrote, or a link to a shared Claude artifact.
 * Launched Vessels are what Captains are ranked by, and they show on your profile.
 */
export function PublishForm({ file, sessionId, defaultPrivate, onLaunched, crewSize, onInvite }: { file?: Artifact; sessionId?: string | null; defaultPrivate?: boolean; onLaunched?: (id: string) => void; crewSize?: number; onInvite?: () => void }) {
  const me = useMe();
  const router = useRouter();
  const { modal, toast } = useUI();
  const [title, setTitle] = useState(file ? file.path.split('/').pop()!.replace(/\.[a-z0-9]+$/i, '').replace(/[-_]+/g, ' ') : '');
  const [link, setLink] = useState('');
  const [desc, setDesc] = useState('');
  const [priv, setPriv] = useState(!!defaultPrivate);
  const [busy, setBusy] = useState(false);

  const save = async () => {
    if (!me || !title.trim()) return;
    if (!file && !/^https:\/\//.test(link.trim())) return toast('Paste the artifact’s share link (it starts with https://)');
    setBusy(true);
    const row = file
      ? { kind: 'file', path: file.path, language: file.language, content: file.content }
      : { kind: 'link', link: link.trim() };
    const { data, error } = await sb()
      .from('published')
      .insert({ ...row, builder_id: me.id, session_id: sessionId ?? null, title: title.trim(), description: desc.trim() || null, visibility: priv ? 'private' : 'public' })
      .select('id')
      .single();
    setBusy(false);
    if (error || !data) return toast('Could not launch it');
    modal(null);
    // In a Voyage you stay on the feed: the launch notice (and its fanfare) goes to everyone aboard, you included.
    if (onLaunched) return onLaunched(data.id);
    sound.launch();
    toast('Launched! It’s on your profile now.');
    router.push(`/a/${data.id}`);
  };

  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <h3 style={{ margin: 0 }}>Launch {file ? <span className="rt-path">{file.path}</span> : 'a Claude artifact'}</h3>
      <p className="note" style={{ margin: 0 }}>
        {file ? 'A copy of the file as it is right now goes on your profile. Later edits won’t change it; launch again for a new version.'
          : 'In Claude, open the artifact, choose Share or Publish, copy its link, and paste it here.'}
        {' '}Teammates who watched it being built can star it.
      </p>
      {!file && <label>Share link<input className="field" autoFocus value={link} onChange={(e) => setLink(e.target.value)} placeholder="https://claude.ai/public/artifacts/…" /></label>}
      <label>Title<input className="field" autoFocus={!!file} maxLength={120} value={title} onChange={(e) => setTitle(e.target.value)} /></label>
      <label>What is it? <span className="note">optional</span><input className="field" maxLength={500} value={desc} onChange={(e) => setDesc(e.target.value)} placeholder="A countdown timer for our standups" /></label>
      <label className="opt"><input type="checkbox" checked={priv} onChange={(e) => setPriv(e.target.checked)} /><span>Only people invited to this session can see it</span></label>
      {onInvite && (crewSize ?? 0) < 3 && (
        <div className="launch-crew">
          <span aria-hidden>🪢</span>
          <span><b>Launches land better with a crew.</b> Only {crewSize ?? 1} aboard so far: teammates who watched it get built are the ones who star it.</span>
          <button type="button" className="btn sm" onClick={onInvite} data-key="i">Invite <kbd>I</kbd></button>
        </div>
      )}
      <div className="role-actions" style={{ justifyContent: 'flex-start' }}>
        <button className="btn pri" disabled={busy}>{busy ? 'Launching…' : 'Launch'} <kbd>⏎</kbd></button>
        <button type="button" className="btn" onClick={() => modal(null)}>Cancel <kbd>Esc</kbd></button>
      </div>
    </form>
  );
}
