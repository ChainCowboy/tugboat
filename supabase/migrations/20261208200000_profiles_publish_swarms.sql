-- Profiles, Published Artifacts, stars, Human Swarms, and the integrity fixes for rankings.
-- Safe to run more than once.

-- ---------------------------------------------------------------------------
-- Profiles: a handle for the URL, a bio, a link
-- ---------------------------------------------------------------------------
alter table public.profiles add column if not exists handle text;
alter table public.profiles add column if not exists bio text check (bio is null or char_length(bio) <= 200);
alter table public.profiles add column if not exists website text check (website is null or website ~ '^https://');

create or replace function public.make_handle(base text)
returns text
language plpgsql
set search_path = public
as $$
declare
  root text := coalesce(nullif(regexp_replace(lower(coalesce(base, '')), '[^a-z0-9]+', '', 'g'), ''), 'builder');
  h text := left(root, 24);
  n int := 1;
begin
  while exists (select 1 from public.profiles where handle = h) loop
    n := n + 1;
    h := left(root, 22) || n::text;
  end loop;
  return h;
end;
$$;

update public.profiles set handle = public.make_handle(display_name) where handle is null;
create unique index if not exists profiles_handle_key on public.profiles (handle);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  dom text;
  name text;
begin
  select allowed_email_domain into dom from public.app_config where id = 1;
  if dom is not null and dom <> '' and lower(split_part(new.email, '@', 2)) <> lower(dom) then
    raise exception 'Tugboat is limited to @% accounts', dom;
  end if;
  name := coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1));
  insert into public.profiles (id, display_name, avatar_url, handle)
  values (new.id, name, new.raw_user_meta_data ->> 'avatar_url', public.make_handle(name));
  return new;
end;
$$;

-- Handles: lowercase letters and digits, 2 to 24 characters.
alter table public.profiles drop constraint if exists profiles_handle_format;
alter table public.profiles add constraint profiles_handle_format check (handle ~ '^[a-z0-9]{2,24}$');

-- ---------------------------------------------------------------------------
-- Follows
-- ---------------------------------------------------------------------------
create table if not exists public.follows (
  follower_id uuid not null references public.profiles (id) on delete cascade,
  followee_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, followee_id),
  check (follower_id <> followee_id)
);
alter table public.follows enable row level security;
drop policy if exists "see follows" on public.follows;
create policy "see follows" on public.follows for select to authenticated using (true);
drop policy if exists "follow" on public.follows;
create policy "follow" on public.follows for insert to authenticated with check (follower_id = auth.uid());
drop policy if exists "unfollow" on public.follows;
create policy "unfollow" on public.follows for delete to authenticated using (follower_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Who watched what (for "only people who watched can star")
-- ---------------------------------------------------------------------------
create table if not exists public.session_views (
  session_id uuid not null references public.sessions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now(),
  primary key (session_id, user_id)
);
alter table public.session_views enable row level security;
drop policy if exists "record own watching" on public.session_views;
create policy "record own watching" on public.session_views for insert to authenticated
  with check (user_id = auth.uid() and public.can_view_session(session_id));
drop policy if exists "update own watching" on public.session_views;
create policy "update own watching" on public.session_views for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "see watchers" on public.session_views;
create policy "see watchers" on public.session_views for select to authenticated using (public.can_view_session(session_id));

-- ---------------------------------------------------------------------------
-- Published Artifacts: the unit of credit
-- ---------------------------------------------------------------------------
create table if not exists public.published (
  id uuid primary key default gen_random_uuid(),
  builder_id uuid not null references public.profiles (id) on delete cascade,
  session_id uuid references public.sessions (id) on delete set null,
  title text not null check (char_length(title) between 1 and 120),
  description text check (description is null or char_length(description) <= 500),
  kind text not null check (kind in ('file', 'link')),
  -- file: a frozen copy of what Claude wrote
  path text,
  language text,
  content text,
  -- link: a shared Claude artifact (or any https page)
  link text check (link is null or link ~ '^https://'),
  visibility text not null default 'public' check (visibility in ('public', 'private')),
  created_at timestamptz not null default now(),
  check ((kind = 'file' and content is not null) or (kind = 'link' and link is not null))
);
create index if not exists published_builder_idx on public.published (builder_id, created_at desc);

create or replace function public.can_view_published(pid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.published p
    where p.id = pid
      and (p.visibility = 'public' or p.builder_id = auth.uid()
           or (p.session_id is not null and public.can_view_session(p.session_id)))
  );
$$;

alter table public.published enable row level security;
drop policy if exists "see published" on public.published;
-- Checked on the row itself (not by looking it up), so a just-published artifact can be read back at once.
create policy "see published" on public.published for select to authenticated
  using (visibility = 'public' or builder_id = auth.uid() or (session_id is not null and public.can_view_session(session_id)));
drop policy if exists "publish your own" on public.published;
create policy "publish your own" on public.published for insert to authenticated
  with check (builder_id = auth.uid() and (session_id is null or public.is_session_builder(session_id)));
drop policy if exists "edit your own" on public.published;
create policy "edit your own" on public.published for update to authenticated
  using (builder_id = auth.uid()) with check (builder_id = auth.uid());
drop policy if exists "unpublish your own" on public.published;
create policy "unpublish your own" on public.published for delete to authenticated using (builder_id = auth.uid());

-- Stars: one per person, never your own, and only if you watched the session it came from.
create table if not exists public.stars (
  published_id uuid not null references public.published (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (published_id, user_id)
);

create or replace function public.can_star(pid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.published p
    where p.id = pid
      and p.builder_id <> auth.uid()
      and public.can_view_published(pid)
      and (p.session_id is null
           or exists (select 1 from public.session_views v where v.session_id = p.session_id and v.user_id = auth.uid())
           or exists (select 1 from public.session_members m where m.session_id = p.session_id and m.user_id = auth.uid()))
  );
$$;

alter table public.stars enable row level security;
drop policy if exists "see stars" on public.stars;
create policy "see stars" on public.stars for select to authenticated using (public.can_view_published(published_id));
drop policy if exists "star" on public.stars;
create policy "star" on public.stars for insert to authenticated with check (user_id = auth.uid() and public.can_star(published_id));
drop policy if exists "unstar" on public.stars;
create policy "unstar" on public.stars for delete to authenticated using (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Assists count only once the suggestion shows up in a prompt the builder actually sent
-- ---------------------------------------------------------------------------
alter table public.assists add column if not exists confirmed boolean not null default false;
alter table public.assists add column if not exists prompt_id uuid references public.prompts (id) on delete set null;
alter table public.assists add column if not exists confirmed_at timestamptz;

-- ---------------------------------------------------------------------------
-- Human Swarms: anyone can start one and invite people
-- ---------------------------------------------------------------------------
create table if not exists public.swarms (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]{2,40}$'),
  name text not null check (char_length(name) between 2 and 60),
  description text check (description is null or char_length(description) <= 280),
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.swarm_members (
  swarm_id uuid not null references public.swarms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'member' check (role in ('owner', 'member')),
  joined_at timestamptz not null default now(),
  primary key (swarm_id, user_id)
);
create table if not exists public.swarm_invites (
  swarm_id uuid not null references public.swarms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  invited_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (swarm_id, user_id)
);

create or replace function public.is_swarm_member(sid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.swarm_members where swarm_id = sid and user_id = auth.uid());
$$;

alter table public.swarms enable row level security;
alter table public.swarm_members enable row level security;
alter table public.swarm_invites enable row level security;
drop policy if exists "see swarms" on public.swarms;
create policy "see swarms" on public.swarms for select to authenticated using (true);
drop policy if exists "edit swarm" on public.swarms;
create policy "edit swarm" on public.swarms for update to authenticated
  using (exists (select 1 from public.swarm_members m where m.swarm_id = id and m.user_id = auth.uid() and m.role = 'owner'));
drop policy if exists "see members" on public.swarm_members;
create policy "see members" on public.swarm_members for select to authenticated using (true);
drop policy if exists "leave swarm" on public.swarm_members;
create policy "leave swarm" on public.swarm_members for delete to authenticated using (user_id = auth.uid());
drop policy if exists "see invites" on public.swarm_invites;
create policy "see invites" on public.swarm_invites for select to authenticated
  using (user_id = auth.uid() or public.is_swarm_member(swarm_id));
drop policy if exists "invite" on public.swarm_invites;
create policy "invite" on public.swarm_invites for insert to authenticated
  with check (invited_by = auth.uid() and public.is_swarm_member(swarm_id)
              and not exists (select 1 from public.swarm_members m where m.swarm_id = swarm_invites.swarm_id and m.user_id = swarm_invites.user_id));
drop policy if exists "decline or cancel" on public.swarm_invites;
create policy "decline or cancel" on public.swarm_invites for delete to authenticated
  using (user_id = auth.uid() or invited_by = auth.uid());

create or replace function public.create_swarm(p_name text, p_description text default null)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  root text := trim(both '-' from regexp_replace(lower(p_name), '[^a-z0-9]+', '-', 'g'));
  s text;
  n int := 1;
  sid uuid;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if root is null or char_length(root) < 2 then root := 'swarm'; end if;
  s := left(root, 36);
  while exists (select 1 from public.swarms where slug = s) loop
    n := n + 1;
    s := left(root, 34) || '-' || n::text;
  end loop;
  insert into public.swarms (slug, name, description, created_by)
  values (s, trim(p_name), nullif(trim(p_description), ''), auth.uid())
  returning id into sid;
  insert into public.swarm_members (swarm_id, user_id, role) values (sid, auth.uid(), 'owner');
  return s;
end;
$$;

create or replace function public.accept_swarm_invite(p_swarm uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from public.swarm_invites where swarm_id = p_swarm and user_id = auth.uid()) then
    raise exception 'no invite';
  end if;
  insert into public.swarm_members (swarm_id, user_id) values (p_swarm, auth.uid()) on conflict do nothing;
  delete from public.swarm_invites where swarm_id = p_swarm and user_id = auth.uid();
end;
$$;

-- ---------------------------------------------------------------------------
-- Profile numbers. Counts only: private work adds to totals without revealing what it was.
-- ---------------------------------------------------------------------------
create or replace function public.profile_calendar(p_user uuid)
returns table (day date, prompts bigint, published bigint)
language sql
stable
security definer
set search_path = public
as $$
  with days as (
    select generate_series((now() - interval '364 days')::date, now()::date, interval '1 day')::date as day
  )
  select d.day,
    (select count(*) from public.prompts pr join public.sessions s on s.id = pr.session_id
      where s.builder_id = p_user and pr.created_at::date = d.day),
    (select count(*) from public.published pb where pb.builder_id = p_user and pb.created_at::date = d.day)
  from days d
  order by d.day;
$$;

create or replace function public.profile_stats(p_user uuid)
returns table (
  sessions bigint, prompts bigint, published bigint, stars_received bigint, assists_given bigint,
  suggestions_used bigint, wpm int, wpm_measured boolean, followers bigint, following bigint,
  longest_streak int, current_streak int, swarms_founded bigint, top_artifact_stars bigint
)
language sql
stable
security definer
set search_path = public
as $$
  with pub_days as (
    select distinct created_at::date as d from public.published where builder_id = p_user
  ), runs as (
    select d, d - (row_number() over (order by d))::int as grp from pub_days
  ), streaks as (
    select count(*)::int as len, max(d) as last_day from runs group by grp
  ), latest_wpm as (
    select wpm, wpm_source from public.sessions
    where builder_id = p_user and wpm is not null
    order by (wpm_source = 'keystrokes') desc, updated_at desc limit 1
  )
  select
    (select count(*) from public.sessions where builder_id = p_user),
    (select count(*) from public.prompts pr join public.sessions s on s.id = pr.session_id where s.builder_id = p_user),
    (select count(*) from public.published where builder_id = p_user),
    (select count(*) from public.stars st join public.published pb on pb.id = st.published_id where pb.builder_id = p_user),
    (select count(*) from public.assists where viewer_id = p_user and confirmed),
    (select count(*) from public.assists where builder_id = p_user and confirmed),
    (select wpm from latest_wpm),
    coalesce((select wpm_source = 'keystrokes' from latest_wpm), false),
    (select count(*) from public.follows where followee_id = p_user),
    (select count(*) from public.follows where follower_id = p_user),
    coalesce((select max(len) from streaks), 0),
    coalesce((select len from streaks where last_day >= now()::date - 1 order by last_day desc limit 1), 0),
    (select count(*) from public.swarms where created_by = p_user),
    coalesce((select max(c) from (select count(*) c from public.stars st join public.published pb on pb.id = st.published_id
                                  where pb.builder_id = p_user group by st.published_id) x), 0);
$$;

-- ---------------------------------------------------------------------------
-- Leaderboards, optionally for one Swarm
-- ---------------------------------------------------------------------------
drop function if exists public.leaderboard_builders();
drop function if exists public.leaderboard_assists();

create or replace function public.leaderboard_builders(p_swarm uuid default null)
returns table (user_id uuid, display_name text, handle text, published bigint, stars bigint)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.display_name, p.handle,
    (select count(*) from public.published pb where pb.builder_id = p.id) as published,
    (select count(*) from public.stars st join public.published pb on pb.id = st.published_id where pb.builder_id = p.id) as stars
  from public.profiles p
  where (p_swarm is null or exists (select 1 from public.swarm_members m where m.swarm_id = p_swarm and m.user_id = p.id))
    and exists (select 1 from public.published pb where pb.builder_id = p.id)
  order by stars desc, published desc, p.display_name;
$$;

-- Assist = 1 point, or 3 when that session went on to publish something after the assist.
create or replace function public.leaderboard_assists(p_swarm uuid default null)
returns table (user_id uuid, display_name text, handle text, assists bigint, points bigint)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.display_name, p.handle,
    count(*) as assists,
    sum(case when exists (select 1 from public.published pb
                          where pb.session_id = a.session_id and pb.created_at > a.created_at) then 3 else 1 end) as points
  from public.assists a
  join public.profiles p on p.id = a.viewer_id
  where a.confirmed
    and (p_swarm is null or exists (select 1 from public.swarm_members m where m.swarm_id = p_swarm and m.user_id = p.id))
  group by p.id
  order by points desc, assists desc, p.display_name;
$$;

revoke all on function public.create_swarm(text, text) from anon;
revoke all on function public.accept_swarm_invite(uuid) from anon;
revoke all on function public.profile_calendar(uuid) from anon;
revoke all on function public.profile_stats(uuid) from anon;
revoke all on function public.leaderboard_builders(uuid) from anon;
revoke all on function public.leaderboard_assists(uuid) from anon;

do $$ begin
  begin alter publication supabase_realtime add table public.published; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.stars; exception when duplicate_object then null; end;
end $$;
