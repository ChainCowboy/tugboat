-- Inspections: signing off on a launch is a badge of honour. When a Vessel launches, the people who signed off
-- are recorded for good as its inspectors (the sign-off requests themselves are cleared away). Inspecting for a
-- well-known Captain counts for more: each inspection remembers how many stars that Captain had at the time.

create table if not exists public.inspections (
  published_id uuid not null references public.published (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  captain_id uuid not null references public.profiles (id) on delete cascade,
  captain_stars int not null default 0,   -- the Captain's stars received when it launched
  note text,
  created_at timestamptz not null default now(),
  primary key (published_id, user_id)
);
create index if not exists inspections_user_idx on public.inspections (user_id, created_at desc);
alter table public.inspections enable row level security;
drop policy if exists "see inspections" on public.inspections;
create policy "see inspections" on public.inspections for select to authenticated using (public.can_view_published(published_id));
grant select on public.inspections to authenticated;

create or replace function public.captain_stars(p_user uuid)
returns int
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::int from public.stars st join public.published pb on pb.id = st.published_id where pb.builder_id = p_user;
$$;

-- The second sign-off launches it, and its signers become its inspectors (and its first stars).
create or replace function public.sign_off_launch(p_request uuid, p_note text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.launch_requests;
  n int;
  cs int;
begin
  if auth.uid() is null then raise exception 'Sign in to sign off'; end if;
  select * into r from public.launch_requests where id = p_request for update;
  if not found then
    if exists (select 1 from public.published where id = p_request) then return jsonb_build_object('launched', true, 'signoffs', 2); end if;
    raise exception 'No launch request by that id';
  end if;
  if r.builder_id = auth.uid() then raise exception 'You can’t sign off your own launch'; end if;
  if not public.can_view_launch_request(p_request) then raise exception 'Not allowed'; end if;
  insert into public.launch_signoffs (request_id, user_id, note) values (p_request, auth.uid(), nullif(trim(p_note), ''))
    on conflict (request_id, user_id) do nothing;
  select count(*) into n from public.launch_signoffs where request_id = p_request;
  if n >= 2 then
    cs := public.captain_stars(r.builder_id);
    insert into public.published (id, builder_id, session_id, title, description, kind, path, language, content, link, visibility, created_at)
    values (r.id, r.builder_id, r.session_id, r.title, r.description, r.kind, r.path, r.language, r.content, r.link, r.visibility, now());
    insert into public.inspections (published_id, user_id, captain_id, captain_stars, note, created_at)
      select r.id, s.user_id, r.builder_id, cs, s.note, s.created_at from public.launch_signoffs s where s.request_id = r.id
      on conflict do nothing;
    insert into public.stars (published_id, user_id) select r.id, s.user_id from public.launch_signoffs s where s.request_id = r.id
      on conflict do nothing;
    delete from public.launch_requests where id = r.id;
    return jsonb_build_object('launched', true, 'signoffs', n);
  end if;
  return jsonb_build_object('launched', false, 'signoffs', n);
end;
$$;
revoke all on function public.sign_off_launch(uuid, text) from anon, public;
grant execute on function public.sign_off_launch(uuid, text) to authenticated;

-- Someone's inspector's log: what they signed off, for whom, and how big a name that Captain was.
create or replace function public.inspector_log(p_user uuid)
returns table (published_id uuid, title text, kind text, lines int, captain_id uuid, captain_name text, captain_handle text,
  captain_avatar text, captain_stars int, at timestamptz)
language sql
stable
security definer
set search_path = public
as $$
  select i.published_id, pb.title, pb.kind, pb.lines, i.captain_id, p.display_name, p.handle, p.avatar_url, i.captain_stars, i.created_at
  from public.inspections i
  join public.published pb on pb.id = i.published_id
  join public.profiles p on p.id = i.captain_id
  where i.user_id = p_user
    and (pb.visibility = 'public' or pb.builder_id = auth.uid() or (pb.session_id is not null and public.can_view_session(pb.session_id)))
  order by i.captain_stars desc, i.created_at desc
  limit 60;
$$;
revoke all on function public.inspector_log(uuid) from anon, public;
grant execute on function public.inspector_log(uuid) to authenticated;

-- Vessels launched before sign-offs existed: their first two stars from other people stand in as inspectors.
insert into public.inspections (published_id, user_id, captain_id, captain_stars, created_at)
select x.published_id, x.user_id, x.builder_id, public.captain_stars(x.builder_id), x.created_at
from (
  select st.published_id, st.user_id, pb.builder_id, st.created_at,
    row_number() over (partition by st.published_id order by st.created_at) as k
  from public.stars st join public.published pb on pb.id = st.published_id
  where st.user_id <> pb.builder_id
) x
where x.k <= 2
on conflict do nothing;
