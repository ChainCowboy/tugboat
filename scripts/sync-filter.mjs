// Copies the one privacy filter into the edge function's shared folder.
// Run `npm run sync:filter` after changing anything in packages/filter.
import { copyFileSync } from 'node:fs';
for (const f of ['filter.ts', 'live.ts', 'match.ts']) copyFileSync(`packages/filter/${f}`, `supabase/functions/_shared/${f}`);
console.log('filter synced to supabase/functions/_shared/');
