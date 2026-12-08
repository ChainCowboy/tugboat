import { redirect } from 'next/navigation';

// Private projects now live on each Swarm's page.
export default function Team() {
  redirect('/swarm');
}
