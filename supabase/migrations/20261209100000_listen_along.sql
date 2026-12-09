-- Listen along: the builder's Mac helper reports what Spotify is playing; a viewer's Mac helper plays the same
-- song at the same spot while they watch that stream on the site.

alter table public.sessions add column if not exists now_playing jsonb;
alter table public.sessions add column if not exists now_playing_at timestamptz;
alter table public.profiles add column if not exists listen_along boolean not null default true;

-- What a viewer's helper should play right now: the stream they're watching on the site (seen in the last
-- 45 seconds), if that builder is sharing music, they can see that stream, they want to listen along, and
-- they aren't live themselves. Only the ingest function calls this.
create or replace function public.listen_target(p_user uuid)
returns table (session_id uuid, builder_name text, now_playing jsonb, age_ms bigint)
language sql
stable
security definer
set search_path = public
as $$
  select s.id, p.display_name, s.now_playing,
         (extract(epoch from (now() - s.now_playing_at)) * 1000)::bigint
  from public.session_views v
  join public.sessions s on s.id = v.session_id
  join public.profiles p on p.id = s.builder_id
  join public.profiles me on me.id = p_user
  where v.user_id = p_user
    and v.last_seen > now() - interval '45 seconds'
    and s.live and s.builder_id <> p_user
    and s.now_playing is not null and s.now_playing_at > now() - interval '2 minutes'
    and me.listen_along
    and (s.visibility = 'public' or exists (select 1 from public.session_members m where m.session_id = s.id and m.user_id = p_user))
    and not exists (select 1 from public.sessions mine where mine.builder_id = p_user and mine.live)
  order by v.last_seen desc
  limit 1;
$$;

revoke all on function public.listen_target(uuid) from public, anon, authenticated;
grant execute on function public.listen_target(uuid) to service_role;
