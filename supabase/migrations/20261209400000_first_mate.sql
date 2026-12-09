-- The First Mate: Claude keeps each Vessel's log. And Mac alerts when your crew goes on deck.

alter table public.builds add column if not exists mate_standing text check (mate_standing is null or char_length(mate_standing) <= 4000);
alter table public.builds add column if not exists mate_at timestamptz;      -- when the First Mate last wrote
alter table public.builds add column if not exists mate_claim timestamptz;   -- a run in progress (so two never overlap)

create table if not exists public.mate_entries (
  id uuid primary key default gen_random_uuid(),
  build_id uuid not null references public.builds (id) on delete cascade,
  text text not null check (char_length(text) between 1 and 1200),
  prompts_covered int not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists mate_entries_build_idx on public.mate_entries (build_id, created_at desc);
alter table public.mate_entries enable row level security;
drop policy if exists "see the ship's log" on public.mate_entries;
create policy "see the ship's log" on public.mate_entries for select to authenticated using (public.can_view_build(build_id));
-- Only the First Mate (the ingest function, as service role) writes entries.

-- Claim a Vessel for one First Mate run. Returns true if this caller got it.
-- p_min_gap: don't run again sooner than this after the last write (unless forced with 0).
create or replace function public.mate_claim(p_build uuid, p_min_gap interval)
returns boolean
language sql
security definer
set search_path = public
as $$
  with c as (
    update public.builds set mate_claim = now()
    where id = p_build
      and (mate_claim is null or mate_claim < now() - interval '2 minutes')
      and (mate_at is null or mate_at < now() - p_min_gap)
    returning 1
  )
  select exists (select 1 from c);
$$;

-- For the Mac helper: who went on deck since p_since: on a Vessel you crew, in one of your Crews, or a Captain you follow.
create or replace function public.deck_alerts(p_user uuid, p_since timestamptz)
returns table (session_id uuid, build_id uuid, builder text, vessel text, started_at timestamptz)
language sql
stable
security definer
set search_path = public
as $$
  select s.id, s.build_id, p.display_name, coalesce(b.title, s.title), s.started_at
  from public.sessions s
  join public.profiles p on p.id = s.builder_id
  left join public.builds b on b.id = s.build_id
  where s.live
    and s.started_at > greatest(p_since, now() - interval '10 minutes')
    and s.builder_id <> p_user
    and (
      (s.build_id is not null and exists (select 1 from public.build_members m where m.build_id = s.build_id and m.user_id = p_user))
      or (
        -- Captains in one of your Crews, or Captains you follow, on a Vessel you're allowed to see.
        (exists (
          select 1 from public.swarm_members a join public.swarm_members o on o.swarm_id = a.swarm_id
          where a.user_id = p_user and o.user_id = s.builder_id
        ) or exists (select 1 from public.follows f where f.follower_id = p_user and f.followee_id = s.builder_id))
        and (s.visibility = 'public' or (s.build_id is not null and public.user_can_view_build(s.build_id, p_user)))
      )
    )
  order by s.started_at
  limit 5;
$$;

revoke all on function public.mate_claim(uuid, interval) from public, anon, authenticated;
revoke all on function public.deck_alerts(uuid, timestamptz) from public, anon, authenticated;
grant execute on function public.mate_claim(uuid, interval) to service_role;
grant execute on function public.deck_alerts(uuid, timestamptz) to service_role;

do $$ begin
  alter publication supabase_realtime add table public.mate_entries;
exception when duplicate_object then null; end $$;

-- Launched artifacts: how big they are (lines), so each card can show a bigger or smaller ship.
alter table public.published add column if not exists lines int
  generated always as (case when content is null then null else array_length(string_to_array(content, E'\n'), 1) end) stored;
