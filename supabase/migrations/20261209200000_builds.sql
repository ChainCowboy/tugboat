-- Builds: the thing being made. Sessions are chapters of it, by anyone on its crew, and several crew can be
-- live on one Build at once (co-op). Everyone who can see a Build can see every session in it.

create table if not exists public.builds (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 120),
  description text check (description is null or char_length(description) <= 500),
  -- "Where it stands": a running note the crew keeps up to date, handed to whoever picks it up.
  note text check (note is null or char_length(note) <= 4000),
  created_by uuid not null references public.profiles (id) on delete cascade,
  visibility text not null default 'public' check (visibility in ('public', 'private')),
  swarm_id uuid references public.swarms (id) on delete set null,
  status text not null default 'open' check (status in ('open', 'done')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists builds_updated_idx on public.builds (updated_at desc);

create table if not exists public.build_members (
  build_id uuid not null references public.builds (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null default 'crew' check (role in ('owner', 'crew')),
  joined_at timestamptz not null default now(),
  primary key (build_id, user_id)
);

alter table public.sessions add column if not exists build_id uuid references public.builds (id) on delete set null;
create index if not exists sessions_build_idx on public.sessions (build_id, started_at);

-- Room chat belongs to the Build, not to one person's session.
alter table public.chat_messages alter column session_id drop not null;
alter table public.chat_messages add column if not exists build_id uuid references public.builds (id) on delete cascade;
do $$ begin
  alter table public.chat_messages add constraint chat_has_home check (session_id is not null or build_id is not null);
exception when duplicate_object then null; end $$;
create index if not exists chat_build_idx on public.chat_messages (build_id, created_at desc);

-- ---------------------------------------------------------------------------
-- Who can see what
-- ---------------------------------------------------------------------------
create or replace function public.can_view_build(bid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.builds b
    where b.id = bid
      and (
        b.visibility = 'public'
        or b.created_by = auth.uid()
        or exists (select 1 from public.build_members m where m.build_id = b.id and m.user_id = auth.uid())
        or (b.swarm_id is not null and exists (select 1 from public.swarm_members s where s.swarm_id = b.swarm_id and s.user_id = auth.uid()))
      )
  );
$$;

create or replace function public.is_build_crew(bid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.build_members m where m.build_id = bid and m.user_id = auth.uid());
$$;

-- A session in a Build is visible to everyone who can see the Build.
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
        or (s.build_id is not null and public.can_view_build(s.build_id))
      )
  );
$$;

-- Same rules, for the ingest function acting for a builder (it has no signed-in user).
create or replace function public.user_can_view_build(p_build uuid, p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.builds b
    where b.id = p_build
      and (
        b.visibility = 'public' or b.created_by = p_user
        or exists (select 1 from public.build_members m where m.build_id = b.id and m.user_id = p_user)
        or (b.swarm_id is not null and exists (select 1 from public.swarm_members s where s.swarm_id = b.swarm_id and s.user_id = p_user))
      )
  );
$$;

alter table public.builds enable row level security;
alter table public.build_members enable row level security;

drop policy if exists "see builds" on public.builds;
create policy "see builds" on public.builds for select to authenticated using (public.can_view_build(id));
drop policy if exists "crew edits build" on public.builds;
create policy "crew edits build" on public.builds for update to authenticated
  using (public.is_build_crew(id)) with check (public.is_build_crew(id));
drop policy if exists "owner deletes build" on public.builds;
create policy "owner deletes build" on public.builds for delete to authenticated using (created_by = auth.uid());

drop policy if exists "see crew" on public.build_members;
create policy "see crew" on public.build_members for select to authenticated using (public.can_view_build(build_id));
drop policy if exists "join crew" on public.build_members;
create policy "join crew" on public.build_members for insert to authenticated
  with check (user_id = auth.uid() and role = 'crew' and public.can_view_build(build_id));
drop policy if exists "leave crew" on public.build_members;
create policy "leave crew" on public.build_members for delete to authenticated using (user_id = auth.uid());

-- Chat: a session's chat, or a Build room's chat.
drop policy if exists "read chat" on public.chat_messages;
create policy "read chat" on public.chat_messages for select to authenticated using (
  (session_id is not null and public.can_view_session(session_id)) or (build_id is not null and public.can_view_build(build_id))
);
drop policy if exists "post chat" on public.chat_messages;
create policy "post chat" on public.chat_messages for insert to authenticated with check (
  user_id = auth.uid() and used = false and (
    (session_id is not null and public.can_view_session(session_id))
    or (session_id is null and build_id is not null and public.can_view_build(build_id))
  )
);
drop policy if exists "delete own chat" on public.chat_messages;
create policy "delete own chat" on public.chat_messages for delete to authenticated using (
  user_id = auth.uid() or (session_id is not null and public.is_session_builder(session_id))
);

-- ---------------------------------------------------------------------------
-- Starting, joining, going live
-- ---------------------------------------------------------------------------
create or replace function public.create_build(p_title text, p_description text default null, p_visibility text default 'public', p_swarm uuid default null, p_members uuid[] default '{}')
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  bid uuid;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if p_swarm is not null and not exists (select 1 from public.swarm_members where swarm_id = p_swarm and user_id = auth.uid()) then
    raise exception 'you are not in that Swarm';
  end if;
  insert into public.builds (title, description, created_by, visibility, swarm_id)
  values (trim(p_title), nullif(trim(p_description), ''), auth.uid(), case when p_visibility = 'private' then 'private' else 'public' end, p_swarm)
  returning id into bid;
  insert into public.build_members (build_id, user_id, role) values (bid, auth.uid(), 'owner');
  -- Teammates the starter invited go straight onto the crew.
  insert into public.build_members (build_id, user_id)
  select bid, m from unnest(p_members) as m where m <> auth.uid() and exists (select 1 from public.profiles where id = m)
  on conflict do nothing;
  return bid;
end;
$$;

-- Going live, optionally into a Build (which joins you to its crew).
drop function if exists public.go_live(text, text, uuid[], text, text);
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
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if p_build is not null then
    if not public.can_view_build(p_build) then raise exception 'you can''t see that Build'; end if;
    select visibility into vis from public.builds where id = p_build;
    insert into public.build_members (build_id, user_id) values (p_build, auth.uid()) on conflict do nothing;
    update public.builds set updated_at = now(), status = 'open' where id = p_build;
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

-- The ingest function's version: may this builder go live into this Build? Joins them to the crew if so.
create or replace function public.join_build_as(p_build uuid, p_user uuid)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  vis text;
begin
  if not public.user_can_view_build(p_build, p_user) then return null; end if;
  select visibility into vis from public.builds where id = p_build;
  insert into public.build_members (build_id, user_id) values (p_build, p_user) on conflict do nothing;
  update public.builds set updated_at = now(), status = 'open' where id = p_build;
  return vis;
end;
$$;

-- Builds this builder can go live into, for the Mac helper's menu: their own crew Builds, newest first.
create or replace function public.my_builds(p_user uuid)
returns table (id uuid, title text, visibility text)
language sql
stable
security definer
set search_path = public
as $$
  select b.id, b.title, b.visibility
  from public.builds b join public.build_members m on m.build_id = b.id and m.user_id = p_user
  where b.status = 'open'
  order by b.updated_at desc
  limit 8;
$$;

-- Suggestions: a session's builder uses one, or, in a Build room, any crew member who is live in that Build.
create or replace function public.use_suggestion(p_message_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  msg public.chat_messages;
  b uuid;
  sid uuid;
begin
  select * into msg from public.chat_messages where id = p_message_id;
  if msg.id is null or not msg.is_suggestion then raise exception 'not a suggestion'; end if;
  if msg.session_id is not null then
    select builder_id into b from public.sessions where id = msg.session_id;
    if b is distinct from auth.uid() then raise exception 'only the builder can use suggestions'; end if;
    sid := msg.session_id;
  else
    select s.id, s.builder_id into sid, b from public.sessions s
      where s.build_id = msg.build_id and s.builder_id = auth.uid() and s.live
      order by s.started_at desc limit 1;
    if sid is null then raise exception 'go live in this Build to use suggestions'; end if;
  end if;
  update public.chat_messages set used = true where id = msg.id;
  if msg.user_id <> b then
    insert into public.assists (suggestion_id, viewer_id, builder_id, session_id)
    values (msg.id, msg.user_id, b, sid)
    on conflict (suggestion_id) do nothing;
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Build rooms on Realtime: who's in the room (presence). Private channel "room:<build id>".
-- ---------------------------------------------------------------------------
create or replace function public.can_join_room(topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if topic is null or topic not like 'room:%' then return false; end if;
  return public.can_view_build(substr(topic, 6)::uuid);
exception when others then
  return false;
end;
$$;

drop policy if exists "see who is in the room" on realtime.messages;
create policy "see who is in the room" on realtime.messages for select to authenticated
  using (realtime.messages.extension = 'presence' and public.can_join_room(realtime.topic()));
drop policy if exists "be in the room" on realtime.messages;
create policy "be in the room" on realtime.messages for insert to authenticated
  with check (realtime.messages.extension = 'presence' and public.can_join_room(realtime.topic()));

revoke all on function public.create_build(text, text, text, uuid, uuid[]) from anon;
revoke all on function public.go_live(text, text, uuid[], text, text, uuid) from anon;
revoke all on function public.use_suggestion(uuid) from anon;
revoke all on function public.user_can_view_build(uuid, uuid) from public, anon, authenticated;
revoke all on function public.join_build_as(uuid, uuid) from public, anon, authenticated;
revoke all on function public.my_builds(uuid) from public, anon, authenticated;
grant execute on function public.user_can_view_build(uuid, uuid) to service_role;
grant execute on function public.join_build_as(uuid, uuid) to service_role;
grant execute on function public.my_builds(uuid) to service_role;

do $$ begin
  alter publication supabase_realtime add table public.builds, public.build_members;
exception when duplicate_object then null; end $$;
alter table public.chat_messages replica identity full;
