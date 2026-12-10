'use client';
import { useEffect, useRef } from 'react';

/**
 * A headline in our serif, set on a coarse pixel grid like an old bitmap font. Each line is drawn small on a
 * canvas with hard edges, then blown up with pixelated scaling. The real words stay in the heading for screen
 * readers, search and copying; the canvases are only the picture of them.
 */
export type Run = { text: string; accent?: boolean };
export default function PixelHeadline({ lines, size = 23, as: Tag = 'h1', className = '' }: { lines: Run[][]; size?: number; as?: 'h1' | 'p'; className?: string }) {
  const box = useRef<HTMLElement>(null);
  useEffect(() => {
    const el = box.current;
    if (!el) return;
    let gone = false;
    const draw = async () => {
      try { await document.fonts.load(`600 ${size}px "Fraunces Variable"`); } catch { /* the fallback serif still pixelates */ }
      if (gone) return;
      const cs = getComputedStyle(el);
      const ink = cs.getPropertyValue('--ink-strong').trim() || '#0d2740', acc = cs.getPropertyValue('--sea').trim() || '#1b679a';
      // pixels per dot: chunky on big screens, finer on phones so the line still fits
      const width = el.parentElement?.clientWidth ?? 600;
      el.querySelectorAll('canvas').forEach((c, i) => {
        const runs = lines[i];
        const m = document.createElement('canvas').getContext('2d')!;
        m.font = `600 ${size}px "Fraunces Variable", Georgia, serif`;
        const w = Math.ceil(runs.reduce((a, r) => a + m.measureText(r.text).width, 0)) + 2, h = Math.ceil(size * 1.18);
        // a slightly finer grid: 2.5 CSS px a dot (5 real pixels on a Retina screen), 2 or 1 when space is short
        const scale = width / w >= 2.5 ? 2.5 : Math.max(1, Math.floor(width / w));
        c.width = w; c.height = h;
        c.style.width = `${w * scale}px`; c.style.height = `${h * scale}px`;
        const x = c.getContext('2d')!;
        x.font = m.font; x.textBaseline = 'alphabetic';
        let at = 1;
        for (const r of runs) { x.fillStyle = r.accent ? acc : ink; x.fillText(r.text, at, Math.round(size * 1.02)); at += x.measureText(r.text).width; }
        // hard edges: every dot is either on or off
        const d = x.getImageData(0, 0, w, h);
        for (let k = 3; k < d.data.length; k += 4) d.data[k] = d.data[k] > 110 ? 255 : 0;
        x.putImageData(d, 0, 0);
      });
    };
    draw();
    const ro = new ResizeObserver(() => draw());
    if (el.parentElement) ro.observe(el.parentElement);
    return () => { gone = true; ro.disconnect(); };
  }, [lines, size]);
  const words = lines.map((l) => l.map((r) => r.text).join('')).join(' ');
  return (
    <Tag ref={box as never} className={`pixel-h ${className}`} aria-label={words}>
      {lines.map((_, i) => <canvas key={i} aria-hidden />)}
      <span className="sr-only">{words}</span>
    </Tag>
  );
}
