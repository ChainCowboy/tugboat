import { NextResponse, type NextRequest } from 'next/server';
import { createServerClient } from '@supabase/ssr';

// Keeps the Supabase session fresh and sends signed-out people to /login.
export async function middleware(req: NextRequest) {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !anon) return NextResponse.next();
  let res = NextResponse.next({ request: req });
  const supabase = createServerClient(url, anon, {
    cookies: {
      getAll: () => req.cookies.getAll(),
      setAll: (cookies) => {
        cookies.forEach(({ name, value }) => req.cookies.set(name, value));
        res = NextResponse.next({ request: req });
        cookies.forEach(({ name, value, options }) => res.cookies.set(name, value, options));
      },
    },
  });
  const { data } = await supabase.auth.getUser();
  const open = req.nextUrl.pathname.startsWith('/login') || req.nextUrl.pathname.startsWith('/auth');
  if (!data.user && !open) {
    const to = req.nextUrl.clone();
    to.pathname = '/login';
    // Come back here after signing in (an invite link, a stream someone shared).
    const back = req.nextUrl.pathname + req.nextUrl.search;
    to.search = back !== '/' ? `?next=${encodeURIComponent(back)}` : '';
    return NextResponse.redirect(to);
  }
  return res;
}

export const config = {
  // Everything except static files and the hook script builders download.
  matcher: ['/((?!_next/static|_next/image|favicon|tugboat\\.mjs|.*\\.(?:svg|png|jpg|ico)$).*)'],
};
