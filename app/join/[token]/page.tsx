import JoinSwarm from '@/components/JoinSwarm';

export default async function Page({ params }: { params: Promise<{ token: string }> }) {
  const { token } = await params;
  return <JoinSwarm token={token} />;
}
