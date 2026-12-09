-- The Crow's Nest: a Captain's chart (to-dos), a Spotter seat (pins, flags, nudges, keeping the log).

-- Spotter seat: anyone on a Vessel's crew can take it (or leave it).
alter table public.build_members add column if not exists spotter boolean not null default false;

create or replace function public.set_spotter(p_build uuid, p_on boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if not public.can_view_build(p_build) then raise exception 'you can''t see that Vessel'; end if;
  insert into public.build_members (build_id, user_id, spotter) values (p_build, auth.uid(), p_on)
  on conflict (build_id, user_id) do update set spotter = excluded.spotter;
end;
$$;

-- Who steers from the side: the Captain and anyone in the spotter seat.
create or replace function public.can_spot(bid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.build_members m
    where m.build_id = bid and m.user_id = auth.uid() and (m.role = 'owner' or m.spotter)
  );
$$;

-- ---------------------------------------------------------------------------
-- To-dos: the Captain's chart. Any crew member can add, take and check off.
-- ---------------------------------------------------------------------------
create table if not exists public.todos (
  id uuid primary key default gen_random_uuid(),
  build_id uuid not null references public.builds (id) on delete cascade,
  text text not null check (char_length(text) between 1 and 300),
  assignee uuid references public.profiles (id) on delete set null,
  done boolean not null default false,
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  done_at timestamptz,
  done_by uuid references public.profiles (id) on delete set null
);
create index if not exists todos_build_idx on public.todos (build_id, done, created_at);
create index if not exists todos_assignee_idx on public.todos (assignee) where not done;
alter table public.todos enable row level security;
drop policy if exists "see to-dos" on public.todos;
create policy "see to-dos" on public.todos for select to authenticated using (public.can_view_build(build_id));
drop policy if exists "crew adds to-dos" on public.todos;
create policy "crew adds to-dos" on public.todos for insert to authenticated
  with check (created_by = auth.uid() and done = false and public.is_build_crew(build_id));
drop policy if exists "crew updates to-dos" on public.todos;
create policy "crew updates to-dos" on public.todos for update to authenticated
  using (public.is_build_crew(build_id)) with check (public.is_build_crew(build_id));
drop policy if exists "crew removes to-dos" on public.todos;
create policy "crew removes to-dos" on public.todos for delete to authenticated using (public.is_build_crew(build_id));

-- ---------------------------------------------------------------------------
-- Flags: "look here" on a reply or a file, by the Captain or a spotter.
-- ---------------------------------------------------------------------------
create table if not exists public.flags (
  id uuid primary key default gen_random_uuid(),
  build_id uuid not null references public.builds (id) on delete cascade,
  prompt_id uuid references public.prompts (id) on delete cascade,
  artifact_id uuid references public.artifacts (id) on delete cascade,
  note text check (note is null or char_length(note) <= 300),
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  resolved boolean not null default false,
  check (prompt_id is not null or artifact_id is not null)
);
create index if not exists flags_build_idx on public.flags (build_id, resolved, created_at desc);
alter table public.flags enable row level security;
drop policy if exists "see flags" on public.flags;
create policy "see flags" on public.flags for select to authenticated using (public.can_view_build(build_id));
drop policy if exists "spotters flag" on public.flags;
create policy "spotters flag" on public.flags for insert to authenticated
  with check (created_by = auth.uid() and resolved = false and public.can_spot(build_id));
drop policy if exists "crew resolves flags" on public.flags;
create policy "crew resolves flags" on public.flags for update to authenticated
  using (public.is_build_crew(build_id)) with check (public.is_build_crew(build_id));
drop policy if exists "spotters remove flags" on public.flags;
create policy "spotters remove flags" on public.flags for delete to authenticated using (created_by = auth.uid() or public.can_spot(build_id));

-- ---------------------------------------------------------------------------
-- Pins: the best suggestions stay at the top of a Vessel's chat.
-- ---------------------------------------------------------------------------
alter table public.chat_messages add column if not exists pinned boolean not null default false;

create or replace function public.pin_message(p_message uuid, p_on boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  bid uuid;
begin
  select coalesce(m.build_id, s.build_id) into bid
  from public.chat_messages m left join public.sessions s on s.id = m.session_id
  where m.id = p_message;
  if bid is null or not public.can_spot(bid) then raise exception 'only the Captain or a spotter can pin'; end if;
  update public.chat_messages set pinned = p_on where id = p_message;
end;
$$;

-- ---------------------------------------------------------------------------
-- Nudges: a short flag that pops up on someone's screen (site and Mac menu bar).
-- To one person, or to everyone on deck on that Vessel (to_user null).
-- ---------------------------------------------------------------------------
create table if not exists public.nudges (
  id uuid primary key default gen_random_uuid(),
  build_id uuid not null references public.builds (id) on delete cascade,
  from_user uuid not null references public.profiles (id) on delete cascade,
  to_user uuid references public.profiles (id) on delete cascade,
  text text not null check (char_length(text) between 1 and 140),
  created_at timestamptz not null default now()
);
create index if not exists nudges_to_idx on public.nudges (to_user, created_at desc);
create index if not exists nudges_build_idx on public.nudges (build_id, created_at desc);
create table if not exists public.nudge_seen (
  nudge_id uuid not null references public.nudges (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  seen_at timestamptz not null default now(),
  primary key (nudge_id, user_id)
);
alter table public.nudges enable row level security;
alter table public.nudge_seen enable row level security;
drop policy if exists "see nudges" on public.nudges;
create policy "see nudges" on public.nudges for select to authenticated using (
  from_user = auth.uid() or to_user = auth.uid() or (to_user is null and public.can_view_build(build_id))
);
drop policy if exists "spotters nudge" on public.nudges;
create policy "spotters nudge" on public.nudges for insert to authenticated
  with check (from_user = auth.uid() and public.can_spot(build_id) and (to_user is null or to_user <> auth.uid()));
drop policy if exists "mark own seen" on public.nudge_seen;
create policy "mark own seen" on public.nudge_seen for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Unseen nudges for a builder, for the Mac helper (ingest calls this; no signed-in user there).
create or replace function public.nudges_for(p_user uuid)
returns table (id uuid, text text, from_name text, vessel text, created_at timestamptz)
language sql
stable
security definer
set search_path = public
as $$
  select n.id, n.text, p.display_name, b.title, n.created_at
  from public.nudges n
  join public.profiles p on p.id = n.from_user
  join public.builds b on b.id = n.build_id
  where n.created_at > now() - interval '30 minutes'
    and n.from_user <> p_user
    and (
      n.to_user = p_user
      or (n.to_user is null and exists (select 1 from public.sessions s where s.build_id = n.build_id and s.builder_id = p_user and s.live))
    )
    and not exists (select 1 from public.nudge_seen x where x.nudge_id = n.id and x.user_id = p_user)
  order by n.created_at
  limit 5;
$$;

create or replace function public.mark_nudges_seen(p_user uuid, p_ids uuid[])
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.nudge_seen (nudge_id, user_id) select unnest(p_ids), p_user on conflict do nothing;
$$;

revoke all on function public.set_spotter(uuid, boolean) from anon;
revoke all on function public.pin_message(uuid, boolean) from anon;
revoke all on function public.nudges_for(uuid) from public, anon, authenticated;
revoke all on function public.mark_nudges_seen(uuid, uuid[]) from public, anon, authenticated;
grant execute on function public.nudges_for(uuid) to service_role;
grant execute on function public.mark_nudges_seen(uuid, uuid[]) to service_role;

do $$ begin
  alter publication supabase_realtime add table public.todos, public.flags, public.nudges;
exception when duplicate_object then null; end $$;
