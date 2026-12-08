import Feed from '@/components/Feed';

export default async function SessionPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <Feed startId={id} />;
}
