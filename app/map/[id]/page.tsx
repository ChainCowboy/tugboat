import type { Metadata } from 'next';
import VoyageMap from '@/components/VoyageMap';
import { mapFor } from './data';

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  const m = await mapFor(id);
  if (!m) return { title: 'Voyage Map · Tugboat' };
  const desc = m.map.summary || `${m.prompts.length} prompts, ${m.voyages.length} legs, captained by ${m.build.captain.name}. See how it was built on Tugboat.`;
  return { title: `${m.build.title} · Voyage Map · Tugboat`, description: desc, openGraph: { title: `${m.build.title}: the Voyage Map`, description: desc, type: 'article' }, twitter: { card: 'summary_large_image' } };
}

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <VoyageMap id={id} />;
}
