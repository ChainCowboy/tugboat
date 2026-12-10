-- Launching takes a crew: a Vessel goes out only after two other people with accounts have inspected it and
-- signed off. Until then it waits as a launch request. You always keep your Vessels (everything Claude made is
-- saved); launching is the public moment, and it needs witnesses.

create table if not exists public.launch_requests (
  id uuid primary key default gen_random_uuid(),
  builder_id uuid not null references public.profiles (id) on delete cascade,
  session_id uuid references public.sessions (id) on delete set null,
  title text not null check (char_length(title) between 1 and 120),
  description text check (description is null or char_length(description) <= 500),
  kind text not null check (kind in ('file', 'link')),
  path text,
  language text,
  content text,
  link text check (link is null or link ~ '^https://'),
  visibility text not null default 'public' check (visibility in ('public', 'private')),
  created_at timestamptz not null default now(),
  check ((kind = 'file' and content is not null) or (kind = 'link' and link is not null))
);
create index if not exists launch_requests_session_idx on public.launch_requests (session_id, created_at desc);
create index if not exists launch_requests_builder_idx on public.launch_requests (builder_id, created_at desc);

create table if not exists public.launch_signoffs (
  request_id uuid not null references public.launch_requests (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  note text check (note is null or char_length(note) <= 280),
  created_at timestamptz not null default now(),
  primary key (request_id, user_id)
);

-- Who may see a request (and so inspect and sign it): its builder, and anyone who may watch the leg it was built
-- in. A request with no leg (a Claude link launched from a profile) is open to anyone signed in who has the link.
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
      and (r.builder_id = auth.uid() or r.session_id is null or public.can_view_session(r.session_id))
  );
$$;

alter table public.launch_requests enable row level security;
alter table public.launch_signoffs enable row level security;

drop policy if exists "see launch requests" on public.launch_requests;
create policy "see launch requests" on public.launch_requests for select to authenticated
  using (builder_id = auth.uid() or session_id is null or public.can_view_session(session_id));
drop policy if exists "request your own launch" on public.launch_requests;
create policy "request your own launch" on public.launch_requests for insert to authenticated
  with check (builder_id = auth.uid() and (session_id is null or public.is_session_builder(session_id)));
drop policy if exists "withdraw your own launch" on public.launch_requests;
create policy "withdraw your own launch" on public.launch_requests for delete to authenticated using (builder_id = auth.uid());

drop policy if exists "see sign-offs" on public.launch_signoffs;
create policy "see sign-offs" on public.launch_signoffs for select to authenticated using (public.can_view_launch_request(request_id));
-- Sign-offs are written only by sign_off_launch below.

-- Sign off on a launch. The second sign-off launches it: the request becomes a published Vessel (same id, so
-- links to the request keep working) and disappears from the waiting list.
create or replace function public.sign_off_launch(p_request uuid, p_note text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.launch_requests;
  n int;
begin
  if auth.uid() is null then raise exception 'Sign in to sign off'; end if;
  select * into r from public.launch_requests where id = p_request for update;
  if not found then
    -- already launched (or withdrawn)
    if exists (select 1 from public.published where id = p_request) then return jsonb_build_object('launched', true, 'signoffs', 2); end if;
    raise exception 'No launch request by that id';
  end if;
  if r.builder_id = auth.uid() then raise exception 'You can’t sign off your own launch'; end if;
  if not public.can_view_launch_request(p_request) then raise exception 'Not allowed'; end if;
  insert into public.launch_signoffs (request_id, user_id, note) values (p_request, auth.uid(), nullif(trim(p_note), ''))
    on conflict (request_id, user_id) do nothing;
  select count(*) into n from public.launch_signoffs where request_id = p_request;
  if n >= 2 then
    insert into public.published (id, builder_id, session_id, title, description, kind, path, language, content, link, visibility, created_at)
    values (r.id, r.builder_id, r.session_id, r.title, r.description, r.kind, r.path, r.language, r.content, r.link, r.visibility, now());
    -- the people who signed off become its first stars
    insert into public.stars (published_id, user_id) select r.id, s.user_id from public.launch_signoffs s where s.request_id = r.id
      on conflict do nothing;
    delete from public.launch_requests where id = r.id;
    return jsonb_build_object('launched', true, 'signoffs', n);
  end if;
  return jsonb_build_object('launched', false, 'signoffs', n);
end;
$$;

-- Take back a sign-off (before it launches).
create or replace function public.withdraw_signoff(p_request uuid)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.launch_signoffs where request_id = p_request and user_id = auth.uid();
$$;

grant select, insert, delete on public.launch_requests to authenticated;
grant select on public.launch_signoffs to authenticated;
revoke all on function public.sign_off_launch(uuid, text) from anon, public;
revoke all on function public.withdraw_signoff(uuid) from anon, public;
grant execute on function public.sign_off_launch(uuid, text) to authenticated;
grant execute on function public.withdraw_signoff(uuid) to authenticated;
grant execute on function public.can_view_launch_request(uuid) to authenticated;

-- Launching is now done by sign-off: nobody inserts into published directly any more.
drop policy if exists "publish your own" on public.published;

do $$ begin
  begin alter publication supabase_realtime add table public.launch_requests; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.launch_signoffs; exception when duplicate_object then null; end;
end $$;
