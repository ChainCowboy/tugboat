import type { MapDoc } from '@/components/VoyageMap';

// A published, public map as anyone would see it: for link previews and the share card. Read with the public key.
export async function mapFor(id: string): Promise<MapDoc | null> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL, key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key || !/^[0-9a-f-]{36}$/i.test(id)) return null;
  try {
    const r = await fetch(`${url.replace(/\/$/, '')}/rest/v1/rpc/voyage_map`, {
      method: 'POST', headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ p_build: id }), next: { revalidate: 60 },
    });
    if (!r.ok) return null;
    return (await r.json()) as MapDoc | null;
  } catch { return null; }
}
