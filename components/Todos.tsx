'use client';
/** A Voyage's to-dos. Any crew member can add, take and check off items. */
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Crew, Todo } from './data';
import { ago, Avatar, useMe, usePeople, useUI } from './ui';

export default function Todos({ buildId, todos, crew, canEdit, compact }: { buildId: string; todos: Todo[]; crew: Crew[]; canEdit: boolean; compact?: boolean }) {
  const me = useMe();
  const { toast } = useUI();
  const people = usePeople([...crew.map((c) => c.user_id), ...todos.map((t) => t.assignee)]);
  const [text, setText] = useState('');
  const [showDone, setShowDone] = useState(false);
  const open = todos.filter((t) => !t.done);
  const done = todos.filter((t) => t.done);

  const add = async () => {
    const t = text.trim();
    if (!t || !me) return;
    // "@ben fix the cron" assigns it to Ben.
    const m = t.match(/^@([a-z0-9]{2,24})\s+(.+)$/i);
    let assignee: string | null = null;
    let body = t;
    if (m) {
      const who = crew.find((c) => people(c.user_id).handle?.toLowerCase() === m[1].toLowerCase());
      if (who) { assignee = who.user_id; body = m[2]; }
    }
    const { error } = await sb().from('todos').insert({ build_id: buildId, text: body.slice(0, 300), assignee, created_by: me.id });
    if (error) return toast('Could not add it');
    setText('');
  };
  const toggle = (t: Todo) => sb().from('todos').update({ done: !t.done, done_at: t.done ? null : new Date().toISOString(), done_by: t.done ? null : me?.id }).eq('id', t.id);
  const assign = (t: Todo, uid: string) => sb().from('todos').update({ assignee: uid || null }).eq('id', t.id);
  const remove = (t: Todo) => sb().from('todos').delete().eq('id', t.id);

  return (
    <div className="todos">
      {open.length === 0 && <p className="note" style={{ margin: 0 }}>{canEdit ? 'Nothing on the list. Add what’s next; “@handle” in front assigns it.' : 'Nothing on the list.'}</p>}
      <ul className="todo-list">
        {open.map((t) => (
          <li key={t.id} className="todo">
            <input type="checkbox" checked={false} disabled={!canEdit} onChange={() => toggle(t)} aria-label={`Done: ${t.text}`} />
            <span className="todo-text">{t.text}</span>
            {canEdit && !compact ? (
              <select className="todo-who" value={t.assignee ?? ''} onChange={(e) => assign(t, e.target.value)} aria-label="Who has it">
                <option value="">Anyone</option>
                {crew.map((c) => <option key={c.user_id} value={c.user_id}>{people(c.user_id).name}</option>)}
              </select>
            ) : t.assignee ? <span className="todo-who-ro"><Avatar p={people(t.assignee)} size={18} /> {people(t.assignee).name.split(' ')[0]}</span> : <span className="lbl">anyone</span>}
            {canEdit && !compact && <button className="btn sm ghost" onClick={() => remove(t)} aria-label="Remove">✕</button>}
          </li>
        ))}
      </ul>
      {canEdit && (
        <form className="todo-add" onSubmit={(e) => { e.preventDefault(); add(); }}>
          <input className="field" value={text} onChange={(e) => setText(e.target.value)} maxLength={300} placeholder="Add a to-do (“@ben wire up the cron”)" />
          <button className="btn">Add <kbd>⏎</kbd></button>
        </form>
      )}
      {done.length > 0 && (
        <button className="btn sm ghost" onClick={() => setShowDone(!showDone)} data-key="'">{showDone ? 'Hide' : 'Show'} {done.length} done <kbd>&apos;</kbd></button>
      )}
      {showDone && (
        <ul className="todo-list done">
          {done.map((t) => (
            <li key={t.id} className="todo">
              <input type="checkbox" checked disabled={!canEdit} onChange={() => toggle(t)} aria-label={`Not done: ${t.text}`} />
              <span className="todo-text">{t.text}</span>
              <span className="lbl">{t.done_by ? `${people(t.done_by).name.split(' ')[0]} · ` : ''}{t.done_at ? ago(t.done_at) : ''}</span>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
