-- The helm and forks.
--
-- One helm per Vessel: only one person streams into a Vessel's feed at a time. Everyone else on the crew
-- watches, suggests prompts, spots and nudges. The one at the helm can pass it to a crewmate, who takes it
-- (their own Claude becomes the stream). If nobody is at the helm, any crewmate can take it by going on deck.
--
-- Forks: your own sister ship. A new Vessel in your Fleet that starts from the original's note, description
-- and latest files, and says where it came from.

alter table public.builds add column if not exists forked_from uuid references public.builds (id) on delete set null;
create index if not exists builds_forked_from_idx on public.builds (forked_from);
-- A helm hand-off that's been accepted: held for the new helmsman for a few minutes while they go on deck.
alter table public.builds add column if not exists helm_held_for uuid references public.profiles (id) on delete set null;
alter table public.builds add column if not exists helm_held_until timestamptz;

create table if not exists public.helm_offers (
  build_id uuid primary key references public.builds (id) on delete cascade,
  from_user uuid not null references public.profiles (id) on delete cascade,
  to_user uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '15 minutes'
);
alter table public.helm_offers enable row level security;
drop policy if exists "see helm offers on Vessels you can see" on public.helm_offers;
create policy "see helm offers on Vessels you can see" on public.helm_offers
  for select using (public.can_view_build(build_id));
grant select on public.helm_offers to authenticated;
alter table public.helm_offers replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.helm_offers;
exception when duplicate_object then null; end $$;

-- Who may not go on deck here right now, and why (null = the helm is yours to take).
create or replace function public.helm_blocked(p_build uuid, p_user uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (select coalesce(p.display_name, 'Someone') || ' is at the helm. Ask them to pass it to you, or fork the Vessel to build your own version.'
       from public.sessions s left join public.profiles p on p.id = s.builder_id
      where s.build_id = p_build and s.live and s.builder_id <> p_user
      order by s.started_at desc limit 1),
    (select coalesce(p.display_name, 'Someone') || ' is taking the helm. Try again in a few minutes.'
       from public.builds b left join public.profiles p on p.id = b.helm_held_for
      where b.id = p_build and b.helm_held_for is not null and b.helm_held_for <> p_user and b.helm_held_until > now())
  );
$$;

-- Going on deck (from the website): now also respects the helm.
create or replace function public.go_live(
  p_title text,
  p_visibility text default 'public',
  p_members uuid[] default '{}',
  p_playlist_name text default null,
  p_playlist_url text default null,
  p_build uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  sid uuid;
  vis text := case when p_visibility = 'private' then 'private' else 'public' end;
  blocked text;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if p_build is not null then
    if not public.can_view_build(p_build) then raise exception 'you can''t see that Vessel'; end if;
    blocked := public.helm_blocked(p_build, auth.uid());
    if blocked is not null then raise exception '%', blocked; end if;
    select visibility into vis from public.builds where id = p_build;
    insert into public.build_members (build_id, user_id) values (p_build, auth.uid()) on conflict do nothing;
    update public.builds set updated_at = now(), status = 'open', helm_held_for = null, helm_held_until = null where id = p_build;
  end if;
  update public.sessions set live = false, ended_at = now(), updated_at = now()
    where builder_id = auth.uid() and live;
  insert into public.sessions (builder_id, title, visibility, playlist_name, playlist_url, build_id)
  values (auth.uid(), p_title, vis, nullif(trim(p_playlist_name), ''), nullif(trim(p_playlist_url), ''), p_build)
  returning id into sid;
  if vis = 'private' and p_build is null then
    insert into public.session_members (session_id, user_id)
    select sid, m from unnest(p_members) as m where m <> auth.uid()
    on conflict do nothing;
  end if;
  return sid;
end;
$$;

-- The one at the helm offers it to a crewmate.
create or replace function public.pass_helm(p_build uuid, p_to uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if not exists (select 1 from public.sessions where build_id = p_build and builder_id = auth.uid() and live) then
    raise exception 'only the one at the helm can pass it';
  end if;
  if p_to = auth.uid() then raise exception 'you already have the helm'; end if;
  if not exists (select 1 from public.build_members where build_id = p_build and user_id = p_to) then
    raise exception 'they need to be on the crew first';
  end if;
  insert into public.helm_offers (build_id, from_user, to_user) values (p_build, auth.uid(), p_to)
  on conflict (build_id) do update set from_user = excluded.from_user, to_user = excluded.to_user,
    created_at = now(), expires_at = now() + interval '15 minutes';
end;
$$;

-- Take the helm: accept an offer, or take it when nobody's there. The old helmsman stops streaming,
-- and the helm is held for you for 5 minutes while you go on deck from your own Claude.
create or replace function public.take_helm(p_build uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  offered boolean;
  holder uuid;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if not exists (select 1 from public.build_members where build_id = p_build and user_id = auth.uid()) then
    raise exception 'join the crew first';
  end if;
  select exists (select 1 from public.helm_offers where build_id = p_build and to_user = auth.uid() and expires_at > now()) into offered;
  select builder_id into holder from public.sessions where build_id = p_build and live and builder_id <> auth.uid() limit 1;
  if holder is not null and not offered then raise exception 'someone is at the helm: ask them to pass it to you'; end if;
  if exists (select 1 from public.builds where id = p_build and helm_held_for is not null and helm_held_for <> auth.uid() and helm_held_until > now()) and not offered then
    raise exception 'someone else is taking the helm';
  end if;
  update public.sessions set live = false, ended_at = now(), updated_at = now()
    where build_id = p_build and live and builder_id <> auth.uid();
  delete from public.helm_offers where build_id = p_build;
  update public.builds set helm_held_for = auth.uid(), helm_held_until = now() + interval '5 minutes', updated_at = now()
    where id = p_build;
end;
$$;

-- Turn down an offer, or (for the one who made it) take it back.
create or replace function public.drop_helm_offer(p_build uuid)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.helm_offers where build_id = p_build and (to_user = auth.uid() or from_user = auth.uid());
$$;

-- Fork: a sister ship in your Fleet, starting from the original's note, description and latest files.
create or replace function public.fork_build(p_build uuid, p_title text default null, p_visibility text default null)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  src public.builds%rowtype;
  bid uuid;
  sid uuid;
  vis text;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if not public.can_view_build(p_build) then raise exception 'you can''t see that Vessel'; end if;
  select * into src from public.builds where id = p_build;
  -- A private Vessel's fork stays private; a public one's can be either.
  vis := case when src.visibility = 'private' or p_visibility = 'private' then 'private' else 'public' end;
  insert into public.builds (title, description, note, created_by, visibility, swarm_id, forked_from)
  values (left(coalesce(nullif(trim(p_title), ''), src.title), 120), src.description, src.note, auth.uid(), vis,
          case when vis = 'private' then src.swarm_id end, src.id)
  returning id into bid;
  insert into public.build_members (build_id, user_id, role) values (bid, auth.uid(), 'owner');
  -- The starting files ride in on a first, finished voyage.
  insert into public.sessions (builder_id, title, visibility, build_id, live, ended_at)
  values (auth.uid(), left('Forked from ' || src.title, 120), vis, bid, false, now())
  returning id into sid;
  insert into public.artifacts (session_id, path, language, content, bytes, edits, link, redactions, updated_at)
  select sid, a.path, a.language, a.content, a.bytes, 1, a.link, a.redactions, now()
  from (
    select distinct on (a.path) a.*
    from public.artifacts a join public.sessions s on s.id = a.session_id
    where s.build_id = p_build
    order by a.path, a.updated_at desc
  ) a
  limit 300;
  return bid;
end;
$$;

revoke all on function public.helm_blocked(uuid, uuid) from public, anon, authenticated;
grant execute on function public.helm_blocked(uuid, uuid) to service_role;
revoke all on function public.pass_helm(uuid, uuid) from public, anon;
revoke all on function public.take_helm(uuid) from public, anon;
revoke all on function public.drop_helm_offer(uuid) from public, anon;
revoke all on function public.fork_build(uuid, text, text) from public, anon;
revoke all on function public.go_live(text, text, uuid[], text, text, uuid) from public, anon;
grant execute on function public.pass_helm(uuid, uuid), public.take_helm(uuid), public.drop_helm_offer(uuid),
  public.fork_build(uuid, text, text), public.go_live(text, text, uuid[], text, text, uuid) to authenticated;
