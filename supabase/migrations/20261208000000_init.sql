-- Tugboat schema.
-- Builders stream Claude Code prompts, Claude's answers and the files Claude writes ("artifacts").
-- Viewers watch, chat and suggest prompts. Rankings come from verified ships and used suggestions.
--
-- Writes of prompts and artifacts only happen through the ingest edge function (service role).
-- Everything people read goes through row-level security, so private projects are actually private.

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------------
-- Config: which email domain may sign up (null = anyone with a Google account)
-- ---------------------------------------------------------------------------
create table public.app_config (
  id int primary key default 1 check (id = 1),
  allowed_email_domain text
);
insert into public.app_config (id, allowed_email_domain) values (1, null);
alter table public.app_config enable row level security;
-- no policies: only the service role and SQL editor can read or change it

-- ---------------------------------------------------------------------------
-- People
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  avatar_url text,
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  dom text;
begin
  select allowed_email_domain into dom from public.app_config where id = 1;
  if dom is not null and dom <> '' and lower(split_part(new.email, '@', 2)) <> lower(dom) then
    raise exception 'Tugboat is limited to @% accounts', dom;
  end if;
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data ->> 'avatar_url'
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Keys the Claude Code hook uses. Only a SHA-256 hash is stored; the key is shown once.
create table public.builder_keys (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  key_hash text not null unique,
  label text not null default 'Claude Code',
  created_at timestamptz not null default now(),
  last_used_at timestamptz,
  revoked_at timestamptz
);

-- ---------------------------------------------------------------------------
-- Sessions (a builder going live) and who may see private ones
-- ---------------------------------------------------------------------------
create table public.sessions (
  id uuid primary key default gen_random_uuid(),
  builder_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  visibility text not null default 'public' check (visibility in ('public', 'private')),
  live boolean not null default true,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  updated_at timestamptz not null default now(),
  model text,
  wpm int,
  prompt_count int not null default 0,
  held_count int not null default 0,
  playlist_name text check (playlist_name is null or char_length(playlist_name) <= 80),
  playlist_url text check (playlist_url is null or playlist_url ~ '^https://'),
  claude_session_id text
);
create index sessions_live_idx on public.sessions (live, visibility, updated_at desc);
create index sessions_builder_idx on public.sessions (builder_id, live);

create table public.session_members (
  session_id uuid not null references public.sessions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  added_at timestamptz not null default now(),
  primary key (session_id, user_id)
);

-- Can the signed-in person see this session? Public, theirs, or invited.
create or replace function public.can_view_session(sid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.sessions s
    where s.id = sid
      and (
        s.visibility = 'public'
        or s.builder_id = auth.uid()
        or exists (select 1 from public.session_members m where m.session_id = s.id and m.user_id = auth.uid())
      )
  );
$$;

create or replace function public.is_session_builder(sid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.sessions s where s.id = sid and s.builder_id = auth.uid());
$$;

-- ---------------------------------------------------------------------------
-- What viewers watch: prompts (with Claude's answer) and artifacts (files Claude wrote)
-- ---------------------------------------------------------------------------
create table public.prompts (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.sessions (id) on delete cascade,
  n int not null,
  text text not null default '',
  held boolean not null default false,
  redactions jsonb not null default '[]',
  response text,
  model text,
  status text not null default 'working' check (status in ('working', 'done')),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  unique (session_id, n)
);

create table public.artifacts (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.sessions (id) on delete cascade,
  path text not null,
  language text,
  content text not null default '',
  bytes int not null default 0,
  edits int not null default 1,
  last_prompt_n int,
  redactions jsonb not null default '[]',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (session_id, path)
);

-- ---------------------------------------------------------------------------
-- Chat, suggestions and credit
-- ---------------------------------------------------------------------------
create table public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.sessions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 500),
  is_suggestion boolean not null default false,
  used boolean not null default false,
  created_at timestamptz not null default now()
);
create index chat_session_idx on public.chat_messages (session_id, created_at desc);

create table public.assists (
  id uuid primary key default gen_random_uuid(),
  suggestion_id uuid not null unique references public.chat_messages (id) on delete cascade,
  viewer_id uuid not null references public.profiles (id) on delete cascade,
  builder_id uuid not null references public.profiles (id) on delete cascade,
  session_id uuid not null references public.sessions (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.ships (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.sessions (id) on delete cascade,
  builder_id uuid not null references public.profiles (id) on delete cascade,
  what text not null check (char_length(what) between 1 and 200),
  link text check (link is null or link ~ '^https://'),
  created_at timestamptz not null default now()
);

create table public.vouches (
  ship_id uuid not null references public.ships (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (ship_id, user_id)
);

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.builder_keys enable row level security;
alter table public.sessions enable row level security;
alter table public.session_members enable row level security;
alter table public.prompts enable row level security;
alter table public.artifacts enable row level security;
alter table public.chat_messages enable row level security;
alter table public.assists enable row level security;
alter table public.ships enable row level security;
alter table public.vouches enable row level security;

create policy "profiles readable by signed-in people" on public.profiles
  for select to authenticated using (true);
create policy "edit own profile" on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "see own keys" on public.builder_keys
  for select to authenticated using (user_id = auth.uid());
create policy "revoke own keys" on public.builder_keys
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "see sessions you may watch" on public.sessions
  for select to authenticated using (public.can_view_session(id));
create policy "start own session" on public.sessions
  for insert to authenticated with check (builder_id = auth.uid());
create policy "update own session" on public.sessions
  for update to authenticated using (builder_id = auth.uid()) with check (builder_id = auth.uid());

create policy "see members of sessions you may watch" on public.session_members
  for select to authenticated using (public.can_view_session(session_id));
create policy "builder invites" on public.session_members
  for insert to authenticated with check (public.is_session_builder(session_id));
create policy "builder removes" on public.session_members
  for delete to authenticated using (public.is_session_builder(session_id));

create policy "watch prompts" on public.prompts
  for select to authenticated using (public.can_view_session(session_id));
create policy "watch artifacts" on public.artifacts
  for select to authenticated using (public.can_view_session(session_id));

create policy "read chat" on public.chat_messages
  for select to authenticated using (public.can_view_session(session_id));
create policy "post chat" on public.chat_messages
  for insert to authenticated
  with check (user_id = auth.uid() and used = false and public.can_view_session(session_id));
create policy "delete own chat" on public.chat_messages
  for delete to authenticated using (user_id = auth.uid() or public.is_session_builder(session_id));

create policy "see assists" on public.assists
  for select to authenticated using (public.can_view_session(session_id));

create policy "see ships" on public.ships
  for select to authenticated using (public.can_view_session(session_id));
create policy "ship from own session" on public.ships
  for insert to authenticated
  with check (builder_id = auth.uid() and public.is_session_builder(session_id));

create policy "see vouches" on public.vouches
  for select to authenticated
  using (exists (select 1 from public.ships s where s.id = ship_id and public.can_view_session(s.session_id)));
create policy "vouch for others" on public.vouches
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.ships s
      where s.id = ship_id and s.builder_id <> auth.uid() and public.can_view_session(s.session_id)
    )
  );
create policy "take back own vouch" on public.vouches
  for delete to authenticated using (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Functions the app calls
-- ---------------------------------------------------------------------------

-- Make a hook key. Returns the key once; only its hash is kept.
create or replace function public.create_builder_key(key_label text default 'Claude Code')
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  k text;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  k := 'tug_' || encode(extensions.gen_random_bytes(24), 'hex');
  insert into public.builder_keys (user_id, key_hash, label)
  values (auth.uid(), encode(extensions.digest(k, 'sha256'), 'hex'), coalesce(nullif(trim(key_label), ''), 'Claude Code'));
  return k;
end;
$$;

-- Start a session. Ends any other live session of the caller, so the hook always knows where to post.
create or replace function public.go_live(
  p_title text,
  p_visibility text default 'public',
  p_members uuid[] default '{}',
  p_playlist_name text default null,
  p_playlist_url text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  sid uuid;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  update public.sessions set live = false, ended_at = now(), updated_at = now()
    where builder_id = auth.uid() and live;
  insert into public.sessions (builder_id, title, visibility, playlist_name, playlist_url)
  values (auth.uid(), p_title, p_visibility, nullif(trim(p_playlist_name), ''), nullif(trim(p_playlist_url), ''))
  returning id into sid;
  if p_visibility = 'private' then
    insert into public.session_members (session_id, user_id)
    select sid, m from unnest(p_members) as m where m <> auth.uid()
    on conflict do nothing;
  end if;
  return sid;
end;
$$;

-- Builder uses a viewer's suggestion: mark it used and credit the viewer.
create or replace function public.use_suggestion(p_message_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  msg public.chat_messages;
  b uuid;
begin
  select * into msg from public.chat_messages where id = p_message_id;
  if msg.id is null or not msg.is_suggestion then raise exception 'not a suggestion'; end if;
  select builder_id into b from public.sessions where id = msg.session_id;
  if b is distinct from auth.uid() then raise exception 'only the builder can use suggestions'; end if;
  update public.chat_messages set used = true where id = msg.id;
  if msg.user_id <> b then
    insert into public.assists (suggestion_id, viewer_id, builder_id, session_id)
    values (msg.id, msg.user_id, b, msg.session_id)
    on conflict (suggestion_id) do nothing;
  end if;
end;
$$;

-- A ship counts once two people other than the builder vouch for it.
create or replace function public.ship_is_verified(p_ship uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select (
    select count(*) from public.vouches v
    join public.ships s on s.id = v.ship_id
    where v.ship_id = p_ship and v.user_id <> s.builder_id
  ) >= 2;
$$;

-- Leaderboards: totals only, so private sessions add to counts without revealing their content.
create or replace function public.leaderboard_builders()
returns table (user_id uuid, display_name text, avatar_url text, verified bigint, awaiting bigint)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.display_name, p.avatar_url,
    count(*) filter (where public.ship_is_verified(s.id)) as verified,
    count(*) filter (where not public.ship_is_verified(s.id)) as awaiting
  from public.ships s
  join public.profiles p on p.id = s.builder_id
  group by p.id
  order by verified desc, awaiting desc, p.display_name;
$$;

-- Assist = 1 point, or 3 when that session went on to a verified ship.
create or replace function public.leaderboard_assists()
returns table (user_id uuid, display_name text, avatar_url text, assists bigint, points bigint)
language sql
stable
security definer
set search_path = public
as $$
  with shipped as (
    select distinct session_id from public.ships s where public.ship_is_verified(s.id)
  )
  select p.id, p.display_name, p.avatar_url,
    count(*) as assists,
    sum(case when a.session_id in (select session_id from shipped) then 3 else 1 end) as points
  from public.assists a
  join public.profiles p on p.id = a.viewer_id
  group by p.id
  order by points desc, assists desc, p.display_name;
$$;

revoke all on function public.leaderboard_builders() from anon;
revoke all on function public.leaderboard_assists() from anon;
revoke all on function public.create_builder_key(text) from anon;
revoke all on function public.go_live(text, text, uuid[], text, text) from anon;
revoke all on function public.use_suggestion(uuid) from anon;

-- ---------------------------------------------------------------------------
-- Realtime: viewers get new prompts, answers, artifacts and chat as they happen
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table
  public.sessions, public.prompts, public.artifacts, public.chat_messages, public.ships, public.vouches;
alter table public.prompts replica identity full;
alter table public.artifacts replica identity full;
alter table public.chat_messages replica identity full;
