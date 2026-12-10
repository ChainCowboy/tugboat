import { ImageResponse } from 'next/og';
import { mapFor } from './data';

export const alt = 'A Voyage Map on Tugboat';
export const size = { width: 1200, height: 630 };
export const contentType = 'image/png';

// The card that shows when a map link is pasted into Slack or X: the chart's route, the title and three numbers.
export default async function Image({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const m = await mapFor(id);
  const title = m?.build.title ?? 'A Voyage on Tugboat';
  const n = m?.prompts.length ?? 0;
  const lines = m?.artifacts.reduce((a, x) => a + (x.lines || 0), 0) ?? 0;
  const crew = new Set([...(m?.voyages.map((v) => v.by.id) ?? []), ...(m?.passengers.map((p) => p.name) ?? [])]).size || 1;
  const colors = ['#1b679a', '#a83a52', '#24744a', '#8a5b06'];
  const helm: string[] = [];
  // the route: a gentle wave across the card, a dot per prompt (up to 24), coloured by who was at the helm
  const k = Math.min(24, Math.max(2, n));
  const pts = Array.from({ length: k }, (_, i) => {
    const p = m?.prompts[Math.floor((i / k) * Math.max(1, n))];
    if (p && !helm.includes(p.by)) helm.push(p.by);
    return { x: 80 + (i / (k - 1)) * 1040, y: 470 + Math.sin(i * 0.9) * 38 + Math.sin(i * 2.3) * 12, c: colors[Math.max(0, helm.indexOf(p?.by ?? '')) % 4] };
  });
  return new ImageResponse(
    (
      <div style={{ width: '100%', height: '100%', display: 'flex', flexDirection: 'column', background: 'linear-gradient(#cfeaf8, #f3f9fc 70%)', padding: '56px 72px', color: '#14304a', fontFamily: 'Georgia, serif', position: 'relative' }}>
        <div style={{ display: 'flex', fontSize: 26, letterSpacing: 4, textTransform: 'uppercase', color: '#bd3f28', fontFamily: 'monospace' }}>Voyage Map</div>
        <div style={{ display: 'flex', fontSize: title.length > 40 ? 58 : 74, fontWeight: 700, lineHeight: 1.05, marginTop: 14, maxWidth: 1000 }}>{title}</div>
        <div style={{ display: 'flex', fontSize: 30, marginTop: 18, color: '#41596e', fontFamily: 'sans-serif' }}>
          {`${n} prompts · ${lines.toLocaleString()} lines · ${crew} aboard`}{m?.build.captain ? ` · Captain ${m.build.captain.name}` : ''}
        </div>
        <svg width="1200" height="630" viewBox="0 0 1200 630" style={{ position: 'absolute', left: 0, top: 0 }}>
          {pts.slice(1).map((p, i) => <line key={i} x1={pts[i].x} y1={pts[i].y} x2={p.x} y2={p.y} stroke={p.c} strokeWidth="8" strokeLinecap="round" />)}
          {pts.map((p, i) => <circle key={i} cx={p.x} cy={p.y} r="11" fill="#ffffff" stroke={p.c} strokeWidth="5" />)}
          <path d="M1104 486 L1136 518 M1136 486 L1104 518" stroke="#e0533f" strokeWidth="9" strokeLinecap="round" />
        </svg>
        <div style={{ position: 'absolute', right: 72, top: 60, display: 'flex', fontSize: 30, fontWeight: 700, fontFamily: 'sans-serif', color: '#12476b' }}>Tugboat</div>
        <div style={{ position: 'absolute', left: 72, bottom: 34, display: 'flex', fontSize: 24, fontFamily: 'sans-serif', color: '#506a80' }}>Small crews, ambitious journeys.</div>
      </div>
    ),
    size,
  );
}
