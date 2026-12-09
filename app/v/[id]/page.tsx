import BuildRoom from '@/components/BuildRoom';

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <BuildRoom id={id} />;
}
