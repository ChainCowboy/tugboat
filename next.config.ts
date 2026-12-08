import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  reactStrictMode: true,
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
