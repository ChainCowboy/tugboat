'use client';
import { useRouter } from 'next/navigation';
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import { sound } from './sound';
import { useMe, useUI, guestBlocked } from './ui';

/** "Fork this game?": your own Voyage with a copy of it, ready to keep building with Claude. */
function Confirm({ kind, id, title }: { kind: 'a' | 'p'; id: string; title: string }) {
  const { toast, modal } = useUI();
  const router = useRouter();
  const [name, setName] = useState(`${title} (my version)`);
  const [busy, setBusy] = useState(false);
  const go = async () => {
    if (guestBlocked('fork games')) return;
    setBusy(true);
    const { data, error } = await sb().rpc('fork_game', { p_kind: kind, p_id: id, p_title: name.trim() || null });
    setBusy(false);
    if (error || !data) return toast(error ? `Couldn’t fork it: ${error.message}` : 'Couldn’t fork it');
    sound.horn(); modal(null);
    toast('Forked! Your copy is aboard. Press D for the catch-up pack to load it into Claude.');
    router.push(`/v/${data}`);
  };
  return (
    <form className="form" onSubmit={(e) => { e.preventDefault(); go(); }}>
      <h3 style={{ margin: 0 }}>Fork {title}</h3>
      <p className="note" style={{ margin: 0 }}>You get your own Voyage with a copy of this game. Attach your tug, load it into Claude with the catch-up pack, and make it yours. The original stays as it is, and its maker sees your fork on the Boardwalk.</p>
      <label>Your version’s name<input className="field" autoFocus maxLength={120} value={name} onChange={(e) => setName(e.target.value)} /></label>
      <div className="role-actions" style={{ justifyContent: 'flex-start' }}>
        <button className="btn pri" disabled={busy}>{busy ? 'Forking…' : 'Fork it'} <kbd>⏎</kbd></button>
        <button type="button" className="btn" onClick={() => modal(null)}>Cancel <kbd>Esc</kbd></button>
      </div>
    </form>
  );
}

export function useForkGame() {
  const { modal } = useUI();
  const me = useMe();
  const router = useRouter();
  return (kind: 'a' | 'p', id: string, title: string) => (me ? modal(<Confirm kind={kind} id={id} title={title} />) : router.push('/login'));
}
