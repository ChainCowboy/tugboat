'use client';
/**
 * Cheers: reactions anyone watching can send, floating up the feed for everyone aboard, with a little sound.
 * Five of them within a few seconds and the whole deck does a "heave ho!" wave.
 * Over a private broadcast (topic cheer:<voyage or leg>); nothing is stored.
 */
import { useEffect, useRef, useState } from 'react';
import { sb, configured } from '@/lib/supabase';
import { sound } from './sound';
import { useKeys, useMe } from './ui';

export const CHEERS = [
  { e: '⚓', key: '!', name: 'Anchors aweigh', snd: 'bell' },
  { e: '🔥', key: '@', name: 'On fire', snd: 'whoosh' },
  { e: '👏', key: '#', name: 'Applause', snd: 'clap' },
  { e: '🌊', key: '$', name: 'Big wave', snd: 'splash' },
  { e: '🎉', key: '%', name: 'Party', snd: 'bell' },
  { e: '🐙', key: '^', name: 'Kraken!', snd: 'splash' },
];
type Fly = { id: number; e: string; who: string; x: number; mine: boolean };

export default function Cheers({ topic }: { topic: string | null }) {
  const me = useMe();
  const [flies, setFlies] = useState<Fly[]>([]);
  const [wave, setWave] = useState(false);
  const ch = useRef<ReturnType<ReturnType<typeof sb>['channel']> | null>(null);
  const recent = useRef<number[]>([]);
  const lastSound = useRef(0);
  const seq = useRef(0);

  const show = (e: string, who: string, mine: boolean) => {
    const id = ++seq.current;
    setFlies((l) => [...l.slice(-30), { id, e, who, x: 8 + Math.random() * 78, mine }]);
    setTimeout(() => setFlies((l) => l.filter((f) => f.id !== id)), 2600);
    const now = Date.now();
    recent.current = [...recent.current.filter((t) => now - t < 4000), now];
    if (recent.current.length >= 5 && !wave) { setWave(true); sound.aboard(); setTimeout(() => setWave(false), 2200); recent.current = []; }
    if (now - lastSound.current > 250) { lastSound.current = now; sound.cheer(CHEERS.find((c) => c.e === e)?.snd ?? 'bell'); }
  };

  useEffect(() => {
    if (!configured || !topic) return;
    const db = sb();
    let alive = true;
    (async () => {
      await db.realtime.setAuth();
      if (!alive) return;
      ch.current = db.channel(`cheer:${topic}`, { config: { private: true, broadcast: { self: false } } })
        .on('broadcast', { event: 'cheer' }, ({ payload }) => { const p = payload as { e: string; who: string }; if (CHEERS.some((c) => c.e === p.e)) show(p.e, String(p.who ?? '').slice(0, 30), false); })
        .subscribe();
    })();
    return () => { alive = false; if (ch.current) db.removeChannel(ch.current); ch.current = null; };
  }, [topic]); // eslint-disable-line react-hooks/exhaustive-deps

  const send = (e: string) => {
    const who = me?.name?.split(' ')[0] ?? 'Someone';
    show(e, 'You', true);
    ch.current?.send({ type: 'broadcast', event: 'cheer', payload: { e, who } });
  };
  useKeys(Object.fromEntries(CHEERS.map((c) => [c.key, () => send(c.e)])), [me?.name]);

  if (!topic) return null;
  return (
    <>
      <div className="cheer-sky" aria-hidden>
        {flies.map((f) => <span key={f.id} className={`cheer-fly ${f.mine ? 'mine' : ''}`} style={{ left: `${f.x}%` }}><b>{f.e}</b><i>{f.who}</i></span>)}
      </div>
      {wave && <div className="heave" aria-live="polite"><span>Heave ho! 🌊</span></div>}
      <div className="cheer-bar" role="toolbar" aria-label="Cheer the crew">
        {CHEERS.map((c, i) => (
          <button key={c.e} onClick={() => send(c.e)} title={`${c.name} (Shift+${i + 1})`} aria-label={c.name}>{c.e}<kbd>⇧{i + 1}</kbd></button>
        ))}
      </div>
    </>
  );
}
