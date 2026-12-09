import { redirect } from 'next/navigation';

// Your Fleet lives on the Build page.
export default function Page() {
  redirect('/build');
}
