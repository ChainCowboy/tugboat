-- Credits that follow you, and Tonight on the Boardwalk.

-- 1. "You're in the credits": the launches of the last two weeks that credit you (as a tester, crew or inspector),
--    newest first. The captain's own launches don't count; you know about those.
create or replace function public.my_credits(p_days int default 14)
returns table (published_id uuid, title text, builder_id uuid, created_at timestamptz, role text, n bigint)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.title, p.builder_id, p.created_at, c.role, c.n
  from (
    select id, title, builder_id, created_at from public.published
    where created_at > now() - make_interval(days => least(greatest(p_days, 1), 60))
      and builder_id <> auth.uid() and public.can_view_published(id)
    order by created_at desc limit 60
  ) p
  cross join lateral public.vessel_credits(p.id) c
  where c.user_id = auth.uid() and c.role <> 'captain'
  order by p.created_at desc
$$;
revoke all on function public.my_credits(int) from public, anon;
grant execute on function public.my_credits(int) to authenticated;

-- The Crow's Nest can clear a credit like anything else.
alter table public.nest_cleared drop constraint if exists nest_cleared_kind_check;
alter table public.nest_cleared add constraint nest_cleared_kind_check check (kind in ('nudge', 'flag', 'idea', 'launch', 'credit'));

-- 2. Tonight on the Boardwalk: a game everyone plays at the same time. Anyone signed in can put one on the calendar;
--    the front page shows the next one (or the one happening now), with who's coming.
create table if not exists public.boardwalk_nights (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('a', 'p')),        -- a file still being built, or a launch
  game_id uuid not null,
  title text not null check (char_length(title) between 1 and 120),
  note text check (note is null or char_length(note) <= 280),
  starts_at timestamptz not null,
  minutes int not null default 60 check (minutes between 15 and 240),
  created_by uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists boardwalk_nights_starts_idx on public.boardwalk_nights (starts_at);
alter table public.boardwalk_nights enable row level security;
drop policy if exists "see nights" on public.boardwalk_nights;
create policy "see nights" on public.boardwalk_nights for select to authenticated using (true);
drop policy if exists "plan a night" on public.boardwalk_nights;
create policy "plan a night" on public.boardwalk_nights for insert to authenticated
  with check (created_by = auth.uid() and starts_at > now() - interval '5 minutes' and starts_at < now() + interval '30 days');
drop policy if exists "cancel your night" on public.boardwalk_nights;
create policy "cancel your night" on public.boardwalk_nights for delete to authenticated using (created_by = auth.uid());
grant select, insert, delete on public.boardwalk_nights to authenticated;

create table if not exists public.boardwalk_rsvps (
  night_id uuid not null references public.boardwalk_nights (id) on delete cascade,
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (night_id, user_id)
);
alter table public.boardwalk_rsvps enable row level security;
drop policy if exists "see who's coming" on public.boardwalk_rsvps;
create policy "see who's coming" on public.boardwalk_rsvps for select to authenticated using (true);
drop policy if exists "say you're coming" on public.boardwalk_rsvps;
create policy "say you're coming" on public.boardwalk_rsvps for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "change your mind" on public.boardwalk_rsvps;
create policy "change your mind" on public.boardwalk_rsvps for delete to authenticated using (user_id = auth.uid());
grant select, insert, delete on public.boardwalk_rsvps to authenticated;

do $$ begin
  begin alter publication supabase_realtime add table public.boardwalk_nights; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.boardwalk_rsvps; exception when duplicate_object then null; end;
end $$;
