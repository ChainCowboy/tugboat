import { NextResponse, type NextRequest } from 'next/server';
import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';

export async function GET(req: NextRequest) {
  const code = req.nextUrl.searchParams.get('code');
  const raw = req.cookies.get('tug_next')?.value;
  let n = '';
  try { n = raw ? decodeURIComponent(raw) : ''; } catch { /* ignore a mangled cookie */ }
  const back = new URL(n.startsWith('/') && !n.startsWith('//') && !n.startsWith('/\\') ? n : '/', req.url);
  if (!code) {
    // Supabase sends its reason back instead of a code when it refuses (for example, a sign-up rule).
    const why = req.nextUrl.searchParams.get('error_description') || req.nextUrl.searchParams.get('error') || 'no sign-in code came back';
    return NextResponse.redirect(new URL('/login?error=' + encodeURIComponent(why.slice(0, 200)), req.url));
  }
  const store = await cookies();
  const supabase = createServerClient(process.env.NEXT_PUBLIC_SUPABASE_URL!, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!, {
    cookies: {
      getAll: () => store.getAll(),
      setAll: (list) => list.forEach(({ name, value, options }) => store.set(name, value, options)),
    },
  });
  const { error } = await supabase.auth.exchangeCodeForSession(code);
  if (error) return NextResponse.redirect(new URL('/login?error=' + encodeURIComponent(error.message), req.url));
  const res = NextResponse.redirect(back);
  res.cookies.delete('tug_next');
  return res;
}
