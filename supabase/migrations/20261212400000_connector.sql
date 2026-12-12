-- The Claude connector: builders add Tugboat to Claude with a connector link that carries a Tugboat key
-- (made on the Build page). The connector (supabase/functions/mcp) writes with the service role, so the
-- guest rule has to live in the key itself: guests can look around and play, not build, so no keys for guests.
-- Safe to run more than once.
create or replace function public.create_builder_key(key_label text default 'Claude Code')
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  k text;
begin
  if public.is_guest() then raise exception 'Sign in first: guests can look around and play, not build'; end if;
  if auth.uid() is null then raise exception 'sign in first'; end if;
  k := 'tug_' || encode(extensions.gen_random_bytes(24), 'hex');
  insert into public.builder_keys (user_id, key_hash, label)
  values (auth.uid(), encode(extensions.digest(k, 'sha256'), 'hex'), left(coalesce(nullif(trim(key_label), ''), 'Claude Code'), 60));
  return k;
end;
$$;
revoke all on function public.create_builder_key(text) from public, anon;
grant execute on function public.create_builder_key(text) to authenticated;
