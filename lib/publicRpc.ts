// Calls one of the public, read-only database functions from the server (the README card and the badge), without a sign-in.
export async function publicRpc<T>(fn: string, args: Record<string, unknown>): Promise<T[] | null> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL, key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) return null;
  try {
    const r = await fetch(`${url.replace(/\/$/, '')}/rest/v1/rpc/${fn}`, {
      method: 'POST', headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(args), next: { revalidate: 600 },
    });
    if (!r.ok) return null;
    return (await r.json()) as T[];
  } catch { return null; }
}
export const esc = (s: string) => s.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]!);
export const svgHeaders = { 'Content-Type': 'image/svg+xml; charset=utf-8', 'Cache-Control': 'public, max-age=600, s-maxage=600, stale-while-revalidate=3600' };
// a little pixel tug, drawn in rects so it shows anywhere (no fonts or outside images)
export const TUG = (x: number, y: number, s = 3) => [
  [2, 5, 12, 3, '#e0533f'], [1, 6, 14, 2, '#e0533f'], [3, 8, 10, 1, '#10283d'], [4, 2, 5, 3, '#ffffff'], [5, 3, 1, 1, '#1b679a'], [7, 3, 1, 1, '#1b679a'],
  [10, 1, 2, 4, '#14304a'], [10, 0, 2, 1, '#f6c945'],
].map(([a, b, w, h, c]) => `<rect x="${x + (a as number) * s}" y="${y + (b as number) * s}" width="${(w as number) * s}" height="${(h as number) * s}" fill="${c}"/>`).join('');
