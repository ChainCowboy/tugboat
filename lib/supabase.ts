'use client';
import { createBrowserClient } from '@supabase/ssr';
import type { SupabaseClient } from '@supabase/supabase-js';

export const SUPABASE_URL = process.env.NEXT_PUBLIC_SUPABASE_URL ?? '';
const ANON = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? '';
export const configured = !!(SUPABASE_URL && ANON);

let client: SupabaseClient | null = null;
export function sb(): SupabaseClient {
  if (!configured) throw new Error('Supabase is not configured');
  return (client ??= createBrowserClient(SUPABASE_URL, ANON));
}

export const INGEST_URL = SUPABASE_URL ? `${SUPABASE_URL.replace(/\/$/, '')}/functions/v1/ingest` : '';

/** The Claude connector. A builder's connector link is this plus '/' and their Tugboat key. */
export const MCP_URL = SUPABASE_URL ? `${SUPABASE_URL.replace(/\/$/, '')}/functions/v1/mcp` : '';
