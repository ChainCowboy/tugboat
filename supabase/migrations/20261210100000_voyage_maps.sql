-- Voyage Maps: a shareable chart of how a Vessel was built. Every waypoint is a real prompt, coloured by who was at
-- the helm, with the crew, the log, the forks and the launched artifacts. Drafted automatically; nothing is public
-- until the Captain presses Publish, and the Captain can leave any prompt off first. Safe to run more than once.

create table if not exists public.voyage_maps (
  build_id uuid primary key references public.builds (id) on delete cascade,
  status text not null default 'draft' check (status in ('draft', 'published')),
  -- prompts the Captain left off the map: they show as a waypoint with no words
  hidden uuid[] not null default '{}',
  summary text check (summary is null or char_length(summary) <= 500),
  -- a published map shows the voyage up to the moment it was published
  through timestamptz,
  published_by uuid references public.profiles (id) on delete set null,
  published_at timestamptz,
  updated_at timestamptz not null default now()
);

create or replace function public.is_build_captain(bid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.builds b where b.id = bid and b.created_by = auth.uid());
$$;

alter table public.voyage_maps enable row level security;
drop policy if exists "see maps" on public.voyage_maps;
create policy "see maps" on public.voyage_maps for select to authenticated using (public.can_view_build(build_id));
-- Writes go through publish_voyage_map / unpublish_voyage_map only.

-- Publish (or re-publish, which moves the map up to now). Captain only.
create or replace function public.publish_voyage_map(p_build uuid, p_hidden uuid[] default '{}', p_summary text default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_build_captain(p_build) then raise exception 'Only the Captain can publish the Voyage Map'; end if;
  insert into public.voyage_maps (build_id, status, hidden, summary, through, published_by, published_at, updated_at)
  values (p_build, 'published', coalesce(p_hidden, '{}'), nullif(trim(p_summary), ''), now(), auth.uid(), now(), now())
  on conflict (build_id) do update set status = 'published', hidden = excluded.hidden, summary = excluded.summary,
    through = now(), published_by = auth.uid(), published_at = now(), updated_at = now();
end;
$$;

create or replace function public.unpublish_voyage_map(p_build uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_build_captain(p_build) then raise exception 'Only the Captain can take the Voyage Map down'; end if;
  update public.voyage_maps set status = 'draft', updated_at = now() where build_id = p_build;
end;
$$;

-- Everything the map draws, as one document. Anyone (signed in or not) may read a published map of a public Vessel;
-- a private Vessel's map is for those who can see the Vessel; a draft is for those who can see the Vessel too,
-- so the crew can look before the Captain publishes.
create or replace function public.voyage_map(p_build uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  b public.builds;
  vm public.voyage_maps;
  -- the team: the Captain, the Vessel's crew, and its Harbor
  team boolean := auth.uid() is not null and exists (
    select 1 from public.builds x where x.id = p_build and (x.created_by = auth.uid()
      or exists (select 1 from public.build_members m where m.build_id = x.id and m.user_id = auth.uid())
      or (x.swarm_id is not null and exists (select 1 from public.swarm_members sm where sm.swarm_id = x.swarm_id and sm.user_id = auth.uid()))));
  cut timestamptz;
  hid uuid[];
begin
  select * into b from public.builds where id = p_build;
  if not found then return null; end if;
  select * into vm from public.voyage_maps where build_id = p_build;
  if not (team or (coalesce(vm.status, 'draft') = 'published' and (b.visibility = 'public' or public.can_view_build(p_build)))) then return null; end if;
  cut := case when vm.status = 'published' and not team then vm.through else now() end;
  hid := coalesce(vm.hidden, '{}');
  return jsonb_build_object(
    'build', jsonb_build_object(
      'id', b.id, 'title', b.title, 'description', b.description, 'visibility', b.visibility, 'status', b.status, 'created_at', b.created_at,
      'captain', (select jsonb_build_object('id', p.id, 'name', p.display_name, 'handle', p.handle, 'avatar', p.avatar_url) from public.profiles p where p.id = b.created_by),
      'harbor', (select jsonb_build_object('name', s.name, 'slug', s.slug) from public.swarms s where s.id = b.swarm_id),
      'forked_from', (select jsonb_build_object('id', f.id, 'title', f.title) from public.builds f where f.id = b.forked_from and f.visibility = 'public')
    ),
    'map', jsonb_build_object('status', coalesce(vm.status, 'draft'), 'published_at', vm.published_at, 'through', vm.through, 'summary', vm.summary, 'hidden', to_jsonb(hid)),
    'can_edit', public.is_build_captain(p_build),
    'team', team,
    'voyages', coalesce((select jsonb_agg(jsonb_build_object(
        'id', s.id, 'started_at', s.started_at, 'ended_at', s.ended_at,
        'by', jsonb_build_object('id', p.id, 'name', p.display_name, 'handle', p.handle, 'avatar', p.avatar_url)) order by s.started_at)
      from public.sessions s join public.profiles p on p.id = s.builder_id
      where s.build_id = p_build and s.started_at <= cut), '[]'),
    'prompts', coalesce((select jsonb_agg(jsonb_build_object(
        'id', q.id, 'n', q.n, 'voyage', q.session_id, 'by', s.builder_id, 'at', q.created_at, 'done_at', q.responded_at,
        'hidden', (q.id = any(hid) or q.held),
        'text', case when q.id = any(hid) or q.held then null else left(q.text, 1200) end,
        'reply', case when q.id = any(hid) or q.held then null else left(q.response, 600) end) order by q.created_at)
      from public.prompts q join public.sessions s on s.id = q.session_id
      where s.build_id = p_build and q.created_at <= cut), '[]'),
    'artifacts', coalesce((select jsonb_agg(jsonb_build_object(
        'id', a.id, 'path', a.path, 'language', a.language, 'bytes', a.bytes, 'link', a.link,
        'lines', case when a.content = '' then 0 else array_length(string_to_array(a.content, E'\n'), 1) end,
        'voyage', a.session_id, 'prompt_n', a.last_prompt_n, 'at', a.created_at) order by a.created_at)
      from public.artifacts a join public.sessions s on s.id = a.session_id
      where s.build_id = p_build and a.created_at <= cut), '[]'),
    'launched', coalesce((select jsonb_agg(jsonb_build_object(
        'id', pu.id, 'title', pu.title, 'kind', pu.kind, 'link', pu.link, 'path', pu.path, 'at', pu.created_at,
        'stars', (select count(*) from public.stars st where st.published_id = pu.id)) order by pu.created_at)
      from public.published pu join public.sessions s on s.id = pu.session_id
      where s.build_id = p_build and pu.visibility = 'public' and pu.created_at <= cut), '[]'),
    'assists', coalesce((select jsonb_agg(jsonb_build_object(
        'body', m.body, 'at', m.created_at, 'by', jsonb_build_object('name', p.display_name, 'handle', p.handle, 'avatar', p.avatar_url)) order by m.created_at)
      from public.chat_messages m join public.profiles p on p.id = m.user_id
      where (m.build_id = p_build or m.session_id in (select id from public.sessions where build_id = p_build))
        and m.is_suggestion and m.used and m.created_at <= cut), '[]'),
    'suggestions', (select count(*) from public.chat_messages m
      where (m.build_id = p_build or m.session_id in (select id from public.sessions where build_id = p_build)) and m.is_suggestion and m.created_at <= cut),
    'flags', coalesce((select jsonb_agg(jsonb_build_object('prompt', f.prompt_id, 'at', f.created_at) order by f.created_at)
      from public.flags f where f.build_id = p_build and f.created_at <= cut), '[]'),
    'passengers', coalesce((select jsonb_agg(jsonb_build_object('name', p.display_name, 'handle', p.handle, 'avatar', p.avatar_url))
      from public.profiles p where p.id in (
        select m.user_id from public.chat_messages m
        where (m.build_id = p_build or m.session_id in (select id from public.sessions where build_id = p_build)) and m.created_at <= cut)
        and p.id <> b.created_by
        and p.id not in (select builder_id from public.sessions where build_id = p_build)), '[]'),
    'forks', coalesce((select jsonb_agg(jsonb_build_object('id', f.id, 'title', f.title, 'at', f.created_at,
        'by', (select jsonb_build_object('name', p.display_name, 'handle', p.handle) from public.profiles p where p.id = f.created_by)) order by f.created_at)
      from public.builds f where f.forked_from = p_build and f.visibility = 'public'), '[]')
  );
end;
$$;

-- The list of published public maps, newest first, for Explore.
create or replace function public.recent_voyage_maps(p_limit int default 12)
returns table (build_id uuid, title text, captain text, published_at timestamptz, prompts bigint)
language sql
stable
security definer
set search_path = public
as $$
  select b.id, b.title, p.display_name, vm.published_at,
    (select count(*) from public.prompts q join public.sessions s on s.id = q.session_id where s.build_id = b.id and q.created_at <= vm.through)
  from public.voyage_maps vm join public.builds b on b.id = vm.build_id join public.profiles p on p.id = b.created_by
  where vm.status = 'published' and b.visibility = 'public'
  order by vm.published_at desc
  limit least(greatest(p_limit, 1), 50);
$$;

grant execute on function public.voyage_map(uuid) to anon, authenticated;
grant execute on function public.recent_voyage_maps(int) to anon, authenticated;
revoke all on function public.publish_voyage_map(uuid, uuid[], text) from anon;
revoke all on function public.unpublish_voyage_map(uuid) from anon;
grant execute on function public.publish_voyage_map(uuid, uuid[], text), public.unpublish_voyage_map(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Rate of travel: prompts per hour at the helm. For one Voyage, a whole Harbor, or one builder, over recent days.
-- Runs as the person asking, so it only counts legs they're allowed to see.
-- ---------------------------------------------------------------------------
create or replace function public.rate_of_travel(p_build uuid default null, p_swarm uuid default null, p_user uuid default null, p_days int default 30)
returns table (prompts bigint, helm_seconds double precision, last_hour bigint)
language sql
stable
set search_path = public
as $$
  with legs as (
    select s.id, s.started_at,
      coalesce(s.ended_at, case when s.live then now() else greatest(s.updated_at, s.started_at) end) as ended
    from public.sessions s left join public.builds b on b.id = s.build_id
    where s.started_at > now() - make_interval(days => greatest(1, least(p_days, 3650)))
      and (p_build is null or s.build_id = p_build)
      and (p_swarm is null or b.swarm_id = p_swarm)
      and (p_user is null or s.builder_id = p_user)
  )
  select
    (select count(*) from public.prompts q where q.session_id in (select id from legs)),
    (select coalesce(sum(extract(epoch from (ended - started_at))), 0)::double precision from legs),
    (select count(*) from public.prompts q where q.session_id in (select id from legs) and q.created_at > now() - interval '1 hour');
$$;
grant execute on function public.rate_of_travel(uuid, uuid, uuid, int) to authenticated;
