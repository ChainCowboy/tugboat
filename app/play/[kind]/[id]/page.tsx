import PlayPage from '@/components/PlayPage';

/** A game to play: /play/a/<file id> while it's being built, /play/p/<vessel id> once launched. Share it to play together. */
export default async function Play({ params }: { params: Promise<{ kind: string; id: string }> }) {
  const { kind, id } = await params;
  return <PlayPage kind={kind === 'p' ? 'p' : 'a'} id={id} />;
}
