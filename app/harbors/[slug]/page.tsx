import SwarmPage from '@/components/SwarmPage';

export default async function Page({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  return <SwarmPage slug={decodeURIComponent(slug).toLowerCase()} />;
}
