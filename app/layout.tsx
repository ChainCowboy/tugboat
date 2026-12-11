import type { Metadata, Viewport } from 'next';
import '@fontsource-variable/inter';
import '@fontsource-variable/jetbrains-mono';
import '@fontsource-variable/fraunces/soft.css';
import '@fontsource-variable/fraunces/soft-italic.css';
import '@fontsource/silkscreen';
import { Providers } from '@/components/ui';
import Shell from '@/components/Shell';
import './globals.css';

export const metadata: Metadata = {
  title: 'Tugboat',
  description: 'Build games with your crew in Claude. Play them while they’re built, then launch them onto the Boardwalk.',
  icons: { icon: '/art/tug-16.svg' },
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
