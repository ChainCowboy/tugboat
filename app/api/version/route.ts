// The build that's live right now. Open pages compare it with their own to offer a refresh.
export const dynamic = 'force-dynamic';

export function GET() {
  return Response.json({ build: process.env.NEXT_PUBLIC_BUILD ?? null }, { headers: { 'Cache-Control': 'no-store' } });
}
