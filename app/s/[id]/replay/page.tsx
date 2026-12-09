import Replay from '@/components/Replay';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <Replay sessionId={id} />;
}
