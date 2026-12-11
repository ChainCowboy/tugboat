-- Sea trials: play a game while it's being built, send the captain what you found, and get credited for it.
--
--   plays            one run of a game (a file Claude wrote, or a launched Vessel): who, score, how long, what happened
--   chat_messages    + source 'playtest' and the file it's about: a note from a run, sent as a ready-to-use prompt
--   vessel_credits() everyone who shaped a launched Vessel: captain, crew whose prompts were used, sea trialers, inspectors
--
-- Safe to run more than once.

-- ---------------------------------------------------------------------------
-- Plays
-- ---------------------------------------------------------------------------
create table if not exists public.plays (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  -- what was played: a file on a Voyage while it's being built, or a launched Vessel
  artifact_id uuid references public.artifacts (id) on delete cascade,
  published_id uuid references public.published (id) on delete cascade,
  session_id uuid references public.sessions (id) on delete cascade,  -- where the file was being built (for credits)
  edits int,                         -- which version of the file was played (its edit count then)
  score numeric,                     -- best score this run, if the game reports one
  lower_is_better boolean not null default false,
  seconds int not null default 0,    -- time spent playing
  deaths int not null default 0,
  errors int not null default 0,     -- times the game crashed or threw an error
  events jsonb not null default '[]', -- the run's last moments: [{ kind, note, at }]
  playing boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((artifact_id is not null) <> (published_id is not null))
);
create index if not exists plays_artifact_idx on public.plays (artifact_id, score desc);
create index if not exists plays_published_idx on public.plays (published_id, score desc);
create index if not exists plays_session_idx on public.plays (session_id, created_at desc);
create index if not exists plays_user_idx on public.plays (user_id, created_at desc);

-- You can play what you can see.
create or replace function public.can_play(p_artifact uuid, p_published uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when p_artifact is not null then exists (select 1 from public.artifacts a where a.id = p_artifact and public.can_view_session(a.session_id))
    else public.can_view_published(p_published)
  end;
$$;
revoke all on function public.can_play(uuid, uuid) from anon;

alter table public.plays enable row level security;
drop policy if exists "see plays" on public.plays;
create policy "see plays" on public.plays for select to authenticated using (public.can_play(artifact_id, published_id));
drop policy if exists "play" on public.plays;
create policy "play" on public.plays for insert to authenticated
  with check (user_id = auth.uid() and public.can_play(artifact_id, published_id));
drop policy if exists "update your run" on public.plays;
create policy "update your run" on public.plays for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "delete your run" on public.plays;
create policy "delete your run" on public.plays for delete to authenticated using (user_id = auth.uid());

-- The file's session is filled in from the file, so credits can't be pointed somewhere else.
create or replace function public.plays_fill()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'UPDATE' then
    new.user_id := old.user_id; new.artifact_id := old.artifact_id; new.published_id := old.published_id; new.created_at := old.created_at;
  end if;
  if new.artifact_id is not null then
    select a.session_id, coalesce(new.edits, a.edits) into new.session_id, new.edits from public.artifacts a where a.id = new.artifact_id;
  else
    select p.session_id into new.session_id from public.published p where p.id = new.published_id;
  end if;
  new.updated_at := now();
  -- keep runs tidy: the last 60 moments, and nothing silly
  if jsonb_typeof(new.events) <> 'array' then new.events := '[]'; end if;
  if jsonb_array_length(new.events) > 60 then
    new.events := (select coalesce(jsonb_agg(e order by i), '[]') from jsonb_array_elements(new.events) with ordinality as t(e, i)
                   where i > jsonb_array_length(new.events) - 60);
  end if;
  new.seconds := least(greatest(new.seconds, 0), 86400);
  return new;
end;
$$;
drop trigger if exists plays_fill on public.plays;
create trigger plays_fill before insert or update on public.plays for each row execute function public.plays_fill();

do $$
begin
  begin alter publication supabase_realtime add table public.plays; exception when duplicate_object then null; end;
end $$;
alter table public.plays replica identity full;

-- ---------------------------------------------------------------------------
-- Playtest notes: suggestions that came from a run
-- ---------------------------------------------------------------------------
alter table public.chat_messages add column if not exists source text check (source is null or source in ('playtest'));
alter table public.chat_messages add column if not exists artifact_id uuid references public.artifacts (id) on delete set null;
alter table public.chat_messages add column if not exists play_id uuid references public.plays (id) on delete set null;

-- ---------------------------------------------------------------------------
-- Leaderboard: each player's best run
-- ---------------------------------------------------------------------------
create or replace function public.game_leaderboard(p_artifact uuid default null, p_published uuid default null, p_limit int default 10)
returns table (user_id uuid, best numeric, seconds int, runs bigint, lower_is_better boolean, last_played timestamptz)
language sql
stable
security invoker
set search_path = public
as $$
  with mine as (
    select * from public.plays
    where (p_artifact is not null and artifact_id = p_artifact) or (p_published is not null and published_id = p_published)
  ), lib as (
    -- the game says which way is better; most runs win the vote
    select coalesce(bool_or(lower_is_better) filter (where score is not null), false) as low from mine
  )
  select m.user_id,
         case when (select low from lib) then min(m.score) else max(m.score) end as best,
         max(m.seconds) as seconds,
         count(*) as runs,
         (select low from lib) as lower_is_better,
         max(m.updated_at) as last_played
  from mine m
  group by m.user_id
  order by (case when (select low from lib) then -min(m.score) else max(m.score) end) desc nulls last, max(m.seconds) desc
  limit greatest(1, least(p_limit, 50));
$$;

-- ---------------------------------------------------------------------------
-- Credits: everyone who shaped a launched Vessel
-- ---------------------------------------------------------------------------
create or replace function public.vessel_credits(p_published uuid)
returns table (user_id uuid, role text, n bigint)
language sql
stable
security definer
set search_path = public
as $$
  with v as (
    select p.id, p.builder_id, p.session_id, p.path, s.build_id
    from public.published p left join public.sessions s on s.id = p.session_id
    where p.id = p_published and public.can_view_published(p.id)
  ), legs as (
    -- every session that built it: the Voyage's, or just its own
    select s.id from public.sessions s, v where s.id = v.session_id or (v.build_id is not null and s.build_id = v.build_id)
  ), files as (
    select a.id from public.artifacts a, v
    where a.session_id in (select id from legs)
      and (v.path is null or split_part(a.path, '/', -1) = split_part(v.path, '/', -1))
  )
  select builder_id, 'captain', 1::bigint from v
  union all
  -- prompts of theirs the captain used (a playtest note counts as both)
  select x.viewer_id, 'crew', count(*) from public.assists x
  where x.session_id in (select id from legs) and x.viewer_id <> (select builder_id from v)
  group by x.viewer_id
  union all
  select pl.user_id, 'tester', count(*) from public.plays pl
  where (pl.artifact_id in (select id from files) or pl.published_id = p_published) and pl.user_id <> (select builder_id from v)
  group by pl.user_id
  union all
  select i.user_id, 'inspector', 1 from public.inspections i where i.published_id = p_published;
$$;
revoke all on function public.vessel_credits(uuid) from anon;
grant execute on function public.vessel_credits(uuid) to authenticated;
