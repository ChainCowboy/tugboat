// Copies the one privacy filter into the edge function's shared folder.
// Run `npm run sync:filter` after changing packages/filter/filter.ts.
import { copyFileSync } from 'node:fs';
copyFileSync('packages/filter/filter.ts', 'supabase/functions/_shared/filter.ts');
console.log('filter synced to supabase/functions/_shared/filter.ts');
