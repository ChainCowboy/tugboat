import { NextResponse, type NextRequest } from 'next/server';
import { createServerClient } from '@supabase/ssr';

// Keeps the Supabase session fresh. Signed-out visitors are let in: the browser hands them a guest pass.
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
  // No gate here: visitors who aren't signed in get a guest pass in the browser and can look around and play.
  void data;
  return res;
}

export const config = {
  // Everything except static files and the hook script builders download.
  matcher: ['/((?!_next/static|_next/image|favicon|tugboat\\.mjs|.*\\.(?:svg|png|jpg|ico)$).*)'],
};
