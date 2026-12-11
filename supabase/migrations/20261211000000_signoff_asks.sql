-- Asking people to inspect a launch: a builder can ping any of their followers, or anyone on Tugboat, to look
-- their Vessel over and sign off. Being asked lets that person see the launch request (even on a private
-- Voyage: the builder chose to show it to them) and sign it. Asks show up in the person's Crow's Nest.
create table if not exists public.signoff_asks (
  request_id uuid not null references public.launch_requests (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  asked_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (request_id, user_id)
);
create index if not exists signoff_asks_user_idx on public.signoff_asks (user_id, created_at desc);
alter table public.signoff_asks enable row level security;
drop policy if exists "see your asks" on public.signoff_asks;
create policy "see your asks" on public.signoff_asks for select to authenticated using (user_id = auth.uid() or asked_by = auth.uid());
drop policy if exists "builders ask" on public.signoff_asks;
create policy "builders ask" on public.signoff_asks for insert to authenticated
  with check (asked_by = auth.uid() and user_id <> auth.uid()
    and exists (select 1 from public.launch_requests r where r.id = request_id and r.builder_id = auth.uid()));
drop policy if exists "decline or take back" on public.signoff_asks;
create policy "decline or take back" on public.signoff_asks for delete to authenticated using (user_id = auth.uid() or asked_by = auth.uid());
grant select, insert, delete on public.signoff_asks to authenticated;
do $$ begin alter publication supabase_realtime add table public.signoff_asks; exception when duplicate_object then null; end $$;

-- Who may see (and sign) a launch request: its builder, anyone who may watch the leg it was built in, and anyone
-- the builder asked.
create or replace function public.can_view_launch_request(rid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.launch_requests r
    where r.id = rid
      and (r.builder_id = auth.uid() or r.session_id is null or public.can_view_session(r.session_id)
        or exists (select 1 from public.signoff_asks a where a.request_id = r.id and a.user_id = auth.uid()))
  );
$$;
drop policy if exists "see launch requests" on public.launch_requests;
create policy "see launch requests" on public.launch_requests for select to authenticated
  using (builder_id = auth.uid() or session_id is null or public.can_view_session(session_id)
    or exists (select 1 from public.signoff_asks a where a.request_id = id and a.user_id = auth.uid()));
