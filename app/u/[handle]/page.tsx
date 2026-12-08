import Profile from '@/components/Profile';

export default async function ProfilePage({ params }: { params: Promise<{ handle: string }> }) {
  const { handle } = await params;
  return <Profile handle={decodeURIComponent(handle).toLowerCase()} />;
}
