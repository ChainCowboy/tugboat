'use client';
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import { poke } from './data';
import { useUI } from './ui';

/** "Delete this Voyage?" Everything in it goes; launched Vessels stay. Type the name to be sure. */
function Confirm({ id, title, done }: { id: string; title: string; done: () => void }) {
  const { toast, modal } = useUI();
  const [typed, setTyped] = useState('');
  const [busy, setBusy] = useState(false);
  const ok = typed.trim().toLowerCase() === title.trim().toLowerCase();
  const go = async () => {
    setBusy(true);
    const { error } = await sb().rpc('delete_voyage', { p_build: id });
    setBusy(false);
    if (error) return toast(/on deck/i.test(error.message) ? 'Someone is on deck in it. Cast off first.' : /captain/i.test(error.message) ? 'Only the captain who started it can delete it' : `Couldn’t delete it: ${error.message}`);
    modal(null); poke(); toast(`Deleted “${title}”`); done();
  };
  return (
    <div className="del-voyage">
      <h3>Delete this Voyage?</h3>
      <p>Every leg, prompt, file, chat message, sea trial and card on its board goes with it, for the whole crew. <b>This can’t be undone.</b> Vessels you already launched from it stay launched.</p>
      <label className="lbl" htmlFor="delname">Type <b>{title}</b> to confirm</label>
      <input id="delname" className="field" value={typed} onChange={(e) => setTyped(e.target.value)} autoFocus autoComplete="off"
        onKeyDown={(e) => { if (e.key === 'Enter' && ok && !busy) go(); }} />
      <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
        <button className="btn" onClick={() => modal(null)}>Keep it</button>
        <button className="btn danger" disabled={!ok || busy} onClick={go}>{busy ? 'Deleting…' : 'Delete forever'}</button>
      </div>
    </div>
  );
}

export function useDeleteVoyage() {
  const { modal } = useUI();
  return (b: { id: string; title: string }, done: () => void) => modal(<Confirm id={b.id} title={b.title} done={done} />);
}
