import type { Metadata, Viewport } from 'next';
import '@fontsource-variable/inter';
import '@fontsource-variable/jetbrains-mono';
import '@fontsource/monoton';
import '@fontsource/yellowtail';
import { Providers } from '@/components/ui';
import Shell from '@/components/Shell';
import './globals.css';

export const metadata: Metadata = {
  title: 'Tugboat',
  description: 'Watch teammates build with Claude Code, live.',
};
export const viewport: Viewport = { width: 'device-width', initialScale: 1 };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <Providers>
          <Shell>{children}</Shell>
        </Providers>
      </body>
    </html>
  );
}
