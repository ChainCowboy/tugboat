import { redirect } from 'next/navigation';

// The leaderboard lives on Explore (and on each Crew's page).
export default function Leaderboard() {
  redirect('/');
}
