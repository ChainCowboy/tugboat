import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  reactStrictMode: true,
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
