import { redirect } from 'next/navigation';

// The Build page is your Fleet now.
export default function Page() {
  redirect('/fleet');
}
