-- Music on/off from the website: when off, Tugboat ignores the helper's music and clears what's shown.
alter table public.profiles add column if not exists share_music boolean not null default true;

-- Spotters flag a passage, not just a whole reply: the words they highlighted.
alter table public.flags add column if not exists quote text check (quote is null or char_length(quote) <= 500);

-- Asking to join a Crew from its page. Members see requests and approve or decline them.
create table if not exists public.swarm_join_requests (
  swarm_id uuid not null references public.swarms (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  message text check (message is null or char_length(message) <= 280),
  created_at timestamptz not null default now(),
  primary key (swarm_id, user_id)
);
alter table public.swarm_join_requests enable row level security;
drop policy if exists "see join requests" on public.swarm_join_requests;
create policy "see join requests" on public.swarm_join_requests for select to authenticated
  using (user_id = auth.uid() or public.is_swarm_member(swarm_id));
drop policy if exists "ask to join" on public.swarm_join_requests;
create policy "ask to join" on public.swarm_join_requests for insert to authenticated
  with check (user_id = auth.uid() and not public.is_swarm_member(swarm_id));
drop policy if exists "withdraw or decline" on public.swarm_join_requests;
create policy "withdraw or decline" on public.swarm_join_requests for delete to authenticated
  using (user_id = auth.uid() or public.is_swarm_member(swarm_id));
grant select, insert, delete on public.swarm_join_requests to authenticated;

create or replace function public.approve_join_request(p_swarm uuid, p_user uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_swarm_member(p_swarm) then raise exception 'only members can let people in'; end if;
  if not exists (select 1 from public.swarm_join_requests where swarm_id = p_swarm and user_id = p_user) then
    raise exception 'they haven''t asked to join';
  end if;
  insert into public.swarm_members (swarm_id, user_id) values (p_swarm, p_user) on conflict do nothing;
  delete from public.swarm_join_requests where swarm_id = p_swarm and user_id = p_user;
end;
$$;
revoke all on function public.approve_join_request(uuid, uuid) from public, anon;
grant execute on function public.approve_join_request(uuid, uuid) to authenticated;
