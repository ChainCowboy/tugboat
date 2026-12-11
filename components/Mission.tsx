'use client';
/**
 * The Voyage's heading, at the top of the room: the mission (what this Voyage sets out to accomplish), its course
 * (on course, rough water, becalmed, landfall), the ETA, and how much of the work board is done. Anyone on the crew
 * can set it; everyone aboard can see it.
 */
import { useState } from 'react';
import { sb } from '@/lib/supabase';
import type { Build, Todo } from './data';
import { Avatar, useUI, type Person } from './ui';

export const COURSES: { id: NonNullable<Build['course']>; label: string; icon: string; blurb: string }[] = [
  { id: 'on_course', label: 'On course', icon: '🧭', blurb: 'Going to plan.' },
  { id: 'rough_water', label: 'Rough water', icon: '🌊', blurb: 'Blocked or behind: the crew could use a hand.' },
  { id: 'becalmed', label: 'Becalmed', icon: '🪶', blurb: 'Paused. Nobody is pushing it right now.' },
  { id: 'landfall', label: 'Landfall', icon: '🏝', blurb: 'Mission accomplished.' },
];

export function daysTo(eta: string) {
  const d = Math.round((new Date(eta + 'T12:00:00').getTime() - Date.now()) / 864e5);
  return d;
}
export function etaLabel(eta: string | null | undefined) {
  if (!eta) return null;
  const d = daysTo(eta), date = new Date(eta + 'T12:00:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' });
  return { text: d < 0 ? `${-d}d overdue · ${date}` : d === 0 ? `due today · ${date}` : `${d}d to go · ${date}`, late: d < 0, soon: d >= 0 && d <= 3 };
}

export default function Mission({ build, todos, captain, canEdit }: { build: Build; todos: Todo[]; captain: Person; canEdit: boolean }) {
  const { modal } = useUI();
  const total = todos.length, done = todos.filter((t) => t.done).length, doing = todos.filter((t) => t.status === 'doing').length;
  const course = COURSES.find((c) => c.id === (build.course ?? 'on_course'))!;
  const eta = etaLabel(build.eta);
  const edit = () => modal(<HeadingForm build={build} close={() => modal(null)} />);
  return (
    <section className={`mission c-${course.id}`} aria-label="The Voyage’s mission">
      <div className="mission-main">
        <span className="kicker">⚑ Mission</span>
        {build.mission ? <p className="mission-text">{build.mission}</p>
          : <p className="mission-text unset">{canEdit ? 'No mission yet. What is this Voyage setting out to accomplish?' : 'The crew hasn’t set a mission yet.'}</p>}
        <div className="mission-meta">
          <span className="mission-course" title={course.blurb}>{course.icon} {course.label}</span>
          {eta && <span className={`mission-eta ${eta.late ? 'late' : eta.soon ? 'soon' : ''}`}>⏱ {eta.text}</span>}
          <span className="lbl"><Avatar p={captain} size={18} /> Captain {captain.name.split(' ')[0]}</span>
          {canEdit && <button className="btn sm" onClick={edit} data-key=".">{build.mission ? 'Set the heading' : 'Set the mission'} <kbd>.</kbd></button>}
        </div>
      </div>
      <div className="mission-progress" title={`${done} of ${total} done`}>
        <span className="lbl">Work board</span>
        <b>{total ? Math.round((done / total) * 100) : 0}%</b>
        <span className="mp-bar"><span className="mp-done" style={{ width: `${total ? (done / total) * 100 : 0}%` }} /><span className="mp-doing" style={{ width: `${total ? (doing / total) * 100 : 0}%` }} /></span>
        <span className="lbl">{done} done · {doing} doing · {total - done - doing} to do</span>
      </div>
    </section>
  );
}

function HeadingForm({ build, close }: { build: Build; close: () => void }) {
  const { toast } = useUI();
  const [title, setTitle] = useState(build.title ?? '');
  const [mission, setMission] = useState(build.mission ?? '');
  const [course, setCourse] = useState(build.course ?? 'on_course');
  const [eta, setEta] = useState(build.eta ?? '');
  const save = async () => {
    const name = title.trim();
    if (!name) return toast('Give the Voyage a name');
    if (name !== build.title) {
      const { error: e } = await sb().from('builds').update({ title: name }).eq('id', build.id);
      if (e) return toast(`Couldn’t rename it: ${e.message}`);
    }
    const { error } = await sb().rpc('set_voyage_heading', { p_build: build.id, p_mission: mission, p_course: course, p_eta: eta || null });
    if (error) return toast(error.message.includes('function') ? 'Run project_management.sql in Supabase first' : 'Could not set the heading');
    toast('Heading set ⚓'); close();
  };
  return (
    <form className="heading-form" onSubmit={(e) => { e.preventDefault(); save(); }}>
      <span className="lbl">Set the heading</span>
      <label className="lbl" htmlFor="voyage-name">Voyage name</label>
      <input id="voyage-name" className="field heading-name" maxLength={80} value={title} onChange={(e) => setTitle(e.target.value)} autoFocus placeholder="Name this Voyage" />
      <label className="lbl" htmlFor="mission">Mission: what is this Voyage setting out to accomplish?</label>
      <textarea id="mission" className="field" rows={3} maxLength={600} value={mission} onChange={(e) => setMission(e.target.value)}
        placeholder="e.g. Ship a sign-up flow new teammates can finish in under a minute, live by Friday." />
      <span className="lbl">Course</span>
      <div className="course-pick">
        {COURSES.map((c, i) => (
          <button type="button" key={c.id} className={`chip ${course === c.id ? 'on' : ''}`} onClick={() => setCourse(c.id)} title={c.blurb} data-key={String(i + 1)}>{c.icon} {c.label} <kbd>{i + 1}</kbd></button>
        ))}
      </div>
      <label className="lbl" htmlFor="eta">ETA: when should it make landfall? (optional)</label>
      <input id="eta" type="date" className="field" value={eta} onChange={(e) => setEta(e.target.value)} />
      <div className="role-actions"><button type="button" className="btn" onClick={close}>Cancel <kbd>Esc</kbd></button><button className="btn pri">Save heading <kbd>⏎</kbd></button></div>
    </form>
  );
}
