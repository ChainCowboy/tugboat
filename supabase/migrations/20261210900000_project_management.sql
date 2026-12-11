-- Running a Voyage like a project.
--   Voyages get a mission (what it sets out to do), a course (on course / rough water / becalmed / landfall)
--   and an ETA. To-dos become a work board: to do / doing / done, with due dates and an order.
--   The Crow's Nest becomes a list you can clear: what you've dealt with stays cleared, on every device.

alter table public.builds add column if not exists mission text check (mission is null or char_length(mission) <= 600);
alter table public.builds add column if not exists course text not null default 'on_course'
  check (course in ('on_course', 'rough_water', 'becalmed', 'landfall'));
alter table public.builds add column if not exists eta date;

alter table public.todos add column if not exists status text not null default 'todo' check (status in ('todo', 'doing', 'done'));
alter table public.todos add column if not exists due date;
alter table public.todos add column if not exists sort double precision;
update public.todos set status = 'done' where done and status <> 'done';
-- keep "done" and the board's status in step, whichever one the app changes
create or replace function public.todos_sync_status()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'UPDATE' and new.status is distinct from old.status then
    new.done := new.status = 'done';
    if new.done and new.done_at is null then new.done_at := now(); new.done_by := auth.uid(); end if;
    if not new.done then new.done_at := null; new.done_by := null; end if;
  elsif new.done is distinct from coalesce(old.done, false) or tg_op = 'INSERT' then
    new.status := case when new.done then 'done' when new.status = 'done' then 'todo' else new.status end;
  end if;
  return new;
end;
$$;
drop trigger if exists todos_sync_status on public.todos;
create trigger todos_sync_status before insert or update on public.todos for each row execute function public.todos_sync_status();

-- The crew may edit their Voyage's mission, course and ETA (the Captain already can edit everything).
create or replace function public.set_voyage_heading(p_build uuid, p_mission text, p_course text, p_eta date)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_build_crew(p_build) then raise exception 'Only the crew can set the heading'; end if;
  update public.builds set mission = nullif(trim(p_mission), ''), course = coalesce(p_course, course), eta = p_eta, updated_at = now() where id = p_build;
end;
$$;
revoke all on function public.set_voyage_heading(uuid, text, text, date) from anon, public;
grant execute on function public.set_voyage_heading(uuid, text, text, date) to authenticated;

-- Things cleared from your Crow's Nest (nudges, flags, ideas, launches). Only you see your own.
create table if not exists public.nest_cleared (
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null check (kind in ('nudge', 'flag', 'idea', 'launch')),
  ref_id uuid not null,
  cleared_at timestamptz not null default now(),
  primary key (user_id, kind, ref_id)
);
alter table public.nest_cleared enable row level security;
drop policy if exists "your own lookout" on public.nest_cleared;
create policy "your own lookout" on public.nest_cleared for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, delete on public.nest_cleared to authenticated;
