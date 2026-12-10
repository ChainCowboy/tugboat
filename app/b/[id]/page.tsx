import { redirect } from 'next/navigation';

// Builds are Voyages now (older helpers and links still point here).
export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  redirect(`/v/${encodeURIComponent(id)}`);
}
