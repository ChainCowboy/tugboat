import LaunchReview from '@/components/LaunchReview';

export default async function LaunchPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <LaunchReview id={id} />;
}
