import { esc, publicRpc, svgHeaders } from '@/lib/publicRpc';

type Badge = { title: string; players: number; runs: number; multiplayer: boolean };

/** A "▶ Play on Tugboat · 41 players" badge for a game's repo README. */
export async function GET(_req: Request, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const pid = id.replace(/\.svg$/i, '');
  const b = /^[0-9a-f-]{36}$/i.test(pid) ? (await publicRpc<Badge>('public_badge', { p_published: pid }))?.[0] : undefined;
  const left = '▶ Play on Tugboat';
  const right = b ? `${Number(b.players).toLocaleString('en-US')} player${b.players === 1 ? '' : 's'}${b.multiplayer ? ' · 👥' : ''}` : 'not found';
  const w = (s: string) => Math.round(s.length * 6.6 + 16);
  const L = w(left), R = w(right), H = 20;
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${L + R}" height="${H}" role="img" aria-label="${esc(left)}: ${esc(right)}">
<title>${esc(b?.title ?? 'Tugboat')}: ${esc(right)}</title>
<clipPath id="r"><rect width="${L + R}" height="${H}" rx="4"/></clipPath>
<g clip-path="url(#r)"><rect width="${L}" height="${H}" fill="#10283d"/><rect x="${L}" width="${R}" height="${H}" fill="${b ? '#24744a' : '#8a9aa8'}"/></g>
<g font-family="Verdana,DejaVu Sans,sans-serif" font-size="11" fill="#fff">
<text x="${L / 2}" y="14" text-anchor="middle" fill="#ffe36b">${esc(left)}</text>
<text x="${L + R / 2}" y="14" text-anchor="middle">${esc(right)}</text></g></svg>`;
  return new Response(svg, { headers: svgHeaders });
}
