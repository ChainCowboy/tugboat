import { esc, publicRpc, svgHeaders, TUG } from '@/lib/publicRpc';

type Card = { name: string; handle: string; games: number; players: number; runs: number; top_title: string | null; top_players: number | null; shipyard: number };

/** A card for a GitHub profile README: someone's launched games and how many people play them. */
export async function GET(_req: Request, { params }: { params: Promise<{ handle: string }> }) {
  const { handle } = await params;
  const h = handle.replace(/\.svg$/i, '').toLowerCase().replace(/[^a-z0-9]/g, '');
  const c = (await publicRpc<Card>('public_card', { p_handle: h }))?.[0];
  const W = 495, H = 165;
  const n = (x: number) => Number(x).toLocaleString('en-US');
  const name = esc(c?.name ?? 'A Tugboat builder');
  const lines = c ? [
    `${n(c.games)} game${c.games === 1 ? '' : 's'} launched`,
    `${n(c.players)} players · ${n(c.runs)} runs`,
    c.top_title ? `Top: ${c.top_title.slice(0, 26)} (${n(c.top_players ?? 0)} players)` : (c.shipyard ? `${c.shipyard} in the shipyard` : 'Building something new'),
  ] : ['Builds games with Claude', 'on Tugboat'];
  const waves = Array.from({ length: 14 }, (_, i) => `<rect x="${i * 38 + (i % 2) * 10}" y="${H - 18 + (i % 3)}" width="18" height="2" fill="#86c9ea" opacity=".6"/>`).join('');
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" role="img" aria-label="${name} on Tugboat">
<title>${name} on Tugboat</title>
<defs><linearGradient id="sea" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1d4a6e"/><stop offset="1" stop-color="#10283d"/></linearGradient></defs>
<rect width="${W}" height="${H}" rx="12" fill="url(#sea)"/><rect x="1" y="1" width="${W - 2}" height="${H - 2}" rx="11" fill="none" stroke="#c8921f" stroke-width="2"/>
${waves}${TUG(W - 92, 42, 4)}
<text x="22" y="38" font-family="ui-monospace,Menlo,Consolas,monospace" font-size="17" font-weight="700" fill="#ffe36b">${name.slice(0, 30)}</text>
<text x="22" y="56" font-family="ui-monospace,Menlo,Consolas,monospace" font-size="11" fill="#9fc7e3">builds games with Claude on Tugboat</text>
${lines.map((l, i) => `<text x="22" y="${86 + i * 22}" font-family="ui-monospace,Menlo,Consolas,monospace" font-size="${i === 0 ? 15 : 13}" font-weight="${i === 0 ? 700 : 400}" fill="#ffffff">${esc(l)}</text>`).join('\n')}
<text x="${W - 22}" y="${H - 28}" text-anchor="end" font-family="ui-monospace,Menlo,Consolas,monospace" font-size="11" fill="#f6c945">▶ play on tugboat</text>
</svg>`;
  return new Response(svg, { headers: svgHeaders });
}
