import { redirect } from 'next/navigation';

// Private projects now live on each Crew's page.
export default function Team() {
  redirect('/harbors');
}
