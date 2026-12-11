'use client';
/**
 * A Voyage's work board. Three columns (To do, Doing, Done), cards you drag between them or move with ← →,
 * an owner and a due date on each. "@handle" in front of a new card assigns it; a date picker sets when it's due.
 * The compact view (in the Crow's Nest) is a plain checklist.
 */
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Crew, Todo } from './data';
import { etaLabel } from './Mission';
import { ago, Avatar, useMe, usePeople, useUI, guestBlocked } from './ui';

type Status = 'todo' | 'doing' | 'done';
const COLS: { id: Status; label: string; empty: string }[] = [
  { id: 'todo', label: 'To do', empty: 'Nothing waiting.' },
  { id: 'doing', label: 'Doing', empty: 'Nobody’s on anything. Drag a card here when you start it.' },
  { id: 'done', label: 'Done', empty: 'Nothing finished yet.' },
];
const statusOf = (t: Todo): Status => (t.status ?? (t.done ? 'done' : 'todo')) as Status;

export default function Todos({ buildId, todos, crew, canEdit, compact }: { buildId: string; todos: Todo[]; crew: Crew[]; canEdit: boolean; compact?: boolean }) {
  const me = useMe();
  const { toast } = useUI();
  const people = usePeople([...crew.map((c) => c.user_id), ...todos.map((t) => t.assignee)]);
  const [text, setText] = useState('');
  const [due, setDue] = useState('');
  const [drag, setDrag] = useState<string | null>(null);
  const [over, setOver] = useState<Status | null>(null);
  const [showDone, setShowDone] = useState(false);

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
    if (guestBlocked('add cards to the board')) return;
    const row: Record<string, unknown> = { build_id: buildId, text: body.slice(0, 300), assignee, created_by: me.id };
    if (due) row.due = due;
    let { error } = await sb().from('todos').insert(row);
    if (error && due) ({ error } = await sb().from('todos').insert({ ...row, due: undefined })); // before the board columns exist
    if (error) return toast('Could not add it');
    setText(''); setDue('');
  };
  const move = async (t: Todo, status: Status) => {
    if (statusOf(t) === status) return;
    const { error } = await sb().from('todos').update({ status }).eq('id', t.id);
    if (error) await sb().from('todos').update({ done: status === 'done', done_at: status === 'done' ? new Date().toISOString() : null, done_by: status === 'done' ? me?.id : null }).eq('id', t.id);
  };
  const toggle = (t: Todo) => move(t, t.done ? 'todo' : 'done');
  const assign = (t: Todo, uid: string) => sb().from('todos').update({ assignee: uid || null }).eq('id', t.id);
  const setWhen = (t: Todo, d: string) => sb().from('todos').update({ due: d || null }).eq('id', t.id);
  const remove = (t: Todo) => sb().from('todos').delete().eq('id', t.id);

  const addForm = canEdit && (
    <form className="todo-add" onSubmit={(e) => { e.preventDefault(); add(); }}>
      <input className="field" value={text} onChange={(e) => setText(e.target.value)} maxLength={300} placeholder="Add a card (“@ben wire up the cron”)" />
      {!compact && <input type="date" className="field todo-due-in" value={due} onChange={(e) => setDue(e.target.value)} aria-label="Due date (optional)" title="Due date (optional)" />}
      <button className="btn">Add <kbd>⏎</kbd></button>
    </form>
  );

  if (compact) {
    const open = todos.filter((t) => !t.done), done = todos.filter((t) => t.done);
    return (
      <div className="todos">
        {open.length === 0 && <p className="note" style={{ margin: 0 }}>Nothing on the board.</p>}
        <ul className="todo-list">
          {open.map((t) => (
            <li key={t.id} className="todo">
              <input type="checkbox" checked={false} disabled={!canEdit} onChange={() => toggle(t)} aria-label={`Done: ${t.text}`} />
              <span className="todo-text">{t.text}</span>
              <DueChip due={t.due} />
              {t.assignee ? <span className="todo-who-ro"><Avatar p={people(t.assignee)} size={18} /> {people(t.assignee).name.split(' ')[0]}</span> : <span className="lbl">anyone</span>}
            </li>
          ))}
        </ul>
        {addForm}
        {done.length > 0 && <button className="btn sm ghost" onClick={() => setShowDone(!showDone)}>{showDone ? 'Hide' : 'Show'} {done.length} done</button>}
        {showDone && <ul className="todo-list done">{done.map((t) => <li key={t.id} className="todo"><input type="checkbox" checked disabled={!canEdit} onChange={() => toggle(t)} aria-label={`Not done: ${t.text}`} /><span className="todo-text">{t.text}</span><span className="lbl">{t.done_at ? ago(t.done_at) : ''}</span></li>)}</ul>}
      </div>
    );
  }

  return (
    <div className="board">
      {addForm}
      <div className="board-cols">
        {COLS.map((c, ci) => {
          const cards = todos.filter((t) => statusOf(t) === c.id)
            .sort((a, b) => (c.id === 'done' ? (b.done_at ?? '').localeCompare(a.done_at ?? '') : (a.due ?? '9999').localeCompare(b.due ?? '9999') || a.created_at.localeCompare(b.created_at)));
          return (
            <section key={c.id} className={`board-col ${over === c.id ? 'over' : ''}`} aria-label={c.label}
              onDragOver={(e) => { if (canEdit) { e.preventDefault(); setOver(c.id); } }} onDragLeave={() => setOver(null)}
              onDrop={() => { const t = todos.find((x) => x.id === drag); if (t) move(t, c.id); setDrag(null); setOver(null); }}>
              <h4>{c.label} <span className="pill">{cards.length}</span></h4>
              {cards.length === 0 && <p className="note board-empty">{c.empty}</p>}
              {(c.id === 'done' && !showDone ? cards.slice(0, 5) : cards).map((t) => (
                <article key={t.id} className={`card-todo ${drag === t.id ? 'dragging' : ''}`} draggable={canEdit} onDragStart={() => setDrag(t.id)} onDragEnd={() => setDrag(null)}>
                  <span className="ct-text">{t.text}</span>
                  <div className="ct-meta">
                    {canEdit ? (
                      <select className="ct-who" value={t.assignee ?? ''} onChange={(e) => assign(t, e.target.value)} aria-label="Who has it">
                        <option value="">Anyone</option>
                        {crew.map((m) => <option key={m.user_id} value={m.user_id}>{people(m.user_id).name}</option>)}
                      </select>
                    ) : t.assignee ? <span className="todo-who-ro"><Avatar p={people(t.assignee)} size={18} /> {people(t.assignee).name.split(' ')[0]}</span> : <span className="lbl">anyone</span>}
                    {t.assignee && canEdit && <Avatar p={people(t.assignee)} size={20} />}
                    {c.id === 'done' ? <span className="lbl">{t.done_by ? `${people(t.done_by).name.split(' ')[0]} · ` : ''}{t.done_at ? ago(t.done_at) : ''}</span>
                      : canEdit ? <label className="ct-due"><DueChip due={t.due} empty="＋ due" /><input type="date" value={t.due ?? ''} onChange={(e) => setWhen(t, e.target.value)} aria-label="Due date" /></label>
                      : <DueChip due={t.due} />}
                  </div>
                  {canEdit && (
                    <div className="ct-acts">
                      <button className="btn sm ghost" onClick={() => move(t, COLS[ci - 1].id)} disabled={ci === 0} aria-label="Move left">←</button>
                      <button className="btn sm ghost" onClick={() => move(t, COLS[ci + 1].id)} disabled={ci === COLS.length - 1} aria-label="Move right">→</button>
                      <button className="btn sm ghost" onClick={() => remove(t)} aria-label="Remove">✕</button>
                    </div>
                  )}
                </article>
              ))}
              {c.id === 'done' && cards.length > 5 && <button className="btn sm ghost" onClick={() => setShowDone(!showDone)}>{showDone ? 'Show fewer' : `Show all ${cards.length}`}</button>}
            </section>
          );
        })}
      </div>
    </div>
  );
}

export function DueChip({ due, empty }: { due?: string | null; empty?: string }) {
  const e = etaLabel(due);
  if (!e) return empty ? <span className="due-chip none">{empty}</span> : null;
  return <span className={`due-chip ${e.late ? 'late' : e.soon ? 'soon' : ''}`}>⏱ {e.text.split(' · ')[0]}</span>;
}
