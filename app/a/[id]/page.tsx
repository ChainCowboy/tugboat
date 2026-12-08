import PublishedView from '@/components/PublishedView';

export default async function PublishedPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <PublishedView id={id} />;
}
