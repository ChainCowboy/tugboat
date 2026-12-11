import type { NextConfig } from 'next';

// Which build this is (the commit on Vercel), baked into the page so it can tell when a newer one goes live.
const BUILD = process.env.VERCEL_GIT_COMMIT_SHA || process.env.VERCEL_DEPLOYMENT_ID || `local-${Date.now()}`;

const nextConfig: NextConfig = {
  reactStrictMode: true,
  env: { NEXT_PUBLIC_BUILD: BUILD },
  async redirects() {
    return [
      // Teams were called Crews; they're Harbors now. Old links keep working.
      { source: '/crews', destination: '/harbors', permanent: true },
      { source: '/crews/:slug', destination: '/harbors/:slug', permanent: true },
    ];
  },
  async headers() {
    return [
      {
        // The hook script builders download. Plain text so it is easy to read before running.
        source: '/tugboat.mjs',
        headers: [{ key: 'Content-Type', value: 'text/javascript; charset=utf-8' }],
      },
    ];
  },
};

export default nextConfig;
