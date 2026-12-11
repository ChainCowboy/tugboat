-- Releases: in a game-first Tugboat, launching a game is releasing a version of it.
--   * A game's launch is signed off by crew who actually played it (a sea trial of that game, or of an earlier release).
--     Pages that aren't games keep the old rule: anyone who can see the request.
--   * Launching the same game again is its next version (v2, v3...): version numbers per game, per Voyage.
--   * The Boardwalk keeps one booth per game, at its newest release.
-- Safe to run more than once.

-- Is this page a game? (It talks to Tugboat: scores, deaths, game over, or a room.)
create or replace function public.is_game(p_path text, p_content text)
returns boolean
language sql
immutable
as $$
  select coalesce(p_path ~* '\.html?$' and p_content ~ 'Tugboat\s*\??\.\s*(score|died|over|event|room)\s*\(', false);
$$;

-- Did this person play this game? Any run of the same file on the same Voyage (or leg), or of an earlier release of it.
create or replace function public.played_game(p_user uuid, p_session uuid, p_path text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  with home as (select id, build_id from public.sessions where id = p_session),
  legs as (select s.id from public.sessions s, home h where s.id = h.id or (h.build_id is not null and s.build_id = h.build_id)),
  f as (select lower(split_part(coalesce(p_path, ''), '/', -1)) as file)
  select exists (
    select 1 from public.plays pl join public.artifacts a on a.id = pl.artifact_id, f
    where pl.user_id = p_user and a.session_id in (select id from legs) and lower(split_part(a.path, '/', -1)) = f.file
  ) or exists (
    select 1 from public.plays pl join public.published p on p.id = pl.published_id, f
    where pl.user_id = p_user and p.session_id in (select id from legs) and lower(split_part(coalesce(p.path, ''), '/', -1)) = f.file
  );
$$;
revoke all on function public.played_game(uuid, uuid, text) from anon, public;
grant execute on function public.played_game(uuid, uuid, text) to authenticated;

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
  -- a game is signed off by people who played it
  if r.kind = 'file' and public.is_game(r.path, r.content) and not public.played_game(auth.uid(), r.session_id, r.path) then
    raise exception 'Play it first: a game’s release is signed off by crew who sea-trialed it';
  end if;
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

-- Which release of its game this Vessel is (1, 2, 3...), and how many there are: same file, same Voyage (or leg).
create or replace function public.release_info(p_published uuid)
returns table (version int, releases int, latest uuid, game boolean)
language sql
stable
security invoker
set search_path = public
as $$
  with me as (
    select p.id, p.created_at, p.session_id, p.path, p.content, s.build_id, lower(split_part(coalesce(p.path, ''), '/', -1)) as file
    from public.published p left join public.sessions s on s.id = p.session_id where p.id = p_published
  ), family as (
    select p.id, p.created_at from public.published p left join public.sessions s on s.id = p.session_id, me
    where p.kind = 'file' and lower(split_part(coalesce(p.path, ''), '/', -1)) = me.file and me.file <> ''
      and ((me.build_id is not null and s.build_id = me.build_id) or p.session_id = me.session_id)
  )
  select (select count(*)::int from family f, me where f.created_at <= me.created_at),
         (select count(*)::int from family),
         (select f.id from family f order by f.created_at desc limit 1),
         (select public.is_game(path, content) from me);
$$;
grant execute on function public.release_info(uuid) to authenticated;

-- The Boardwalk: as before, but one booth per launched game (its newest release).
create or replace function public.arcade_games(p_limit int default 24)
returns table (
  kind text, id uuid, title text, builder_id uuid, build_id uuid, session_id uuid, updated_at timestamptz,
  edits int, runs bigint, players bigint, playing_now bigint, best numeric, best_user uuid, lower_is_better boolean, multiplayer boolean
)
language sql
stable
security invoker
set search_path = public
as $$
  with launched as (
    select distinct on (coalesce(s.build_id, p.session_id, p.id), lower(split_part(coalesce(p.path, ''), '/', -1)))
           'p'::text as kind, p.id, p.title, p.builder_id, s.build_id, p.session_id, p.created_at as updated_at,
           (count(*) over (partition by coalesce(s.build_id, p.session_id, p.id), lower(split_part(coalesce(p.path, ''), '/', -1))))::int as edits,
           p.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer,
           lower(split_part(coalesce(p.path, ''), '/', -1)) as file
    from public.published p left join public.sessions s on s.id = p.session_id
    where p.kind = 'file' and public.is_game(p.path, p.content)
    order by coalesce(s.build_id, p.session_id, p.id), lower(split_part(coalesce(p.path, ''), '/', -1)), p.created_at desc
  ), building as (
    select distinct on (coalesce(s.build_id, s.id), lower(split_part(a.path, '/', -1)))
           'a'::text as kind, a.id, split_part(a.path, '/', -1) as title, s.builder_id, s.build_id, a.session_id, a.updated_at, a.edits,
           a.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer,
           lower(split_part(a.path, '/', -1)) as file
    from public.artifacts a join public.sessions s on s.id = a.session_id
    where public.is_game(a.path, a.content)
    order by coalesce(s.build_id, s.id), lower(split_part(a.path, '/', -1)), a.updated_at desc
  ), games as (
    select kind, id, title, builder_id, build_id, session_id, updated_at, edits, multiplayer from launched
    union all
    select b.kind, b.id, b.title, b.builder_id, b.build_id, b.session_id, b.updated_at, b.edits, b.multiplayer from building b
    where not exists (select 1 from launched l where l.file = b.file and (l.build_id = b.build_id or l.session_id = b.session_id))
  ), recent as (
    select * from games order by updated_at desc limit greatest(1, least(p_limit, 60))
  ), stats as (
    select coalesce(pl.artifact_id, pl.published_id) as gid,
           count(*) as runs, count(distinct pl.user_id) as players,
           count(distinct pl.user_id) filter (where pl.playing and pl.updated_at > now() - interval '30 seconds') as playing_now,
           bool_or(pl.lower_is_better) filter (where pl.score is not null) as low
    from public.plays pl
    where pl.artifact_id in (select id from recent where kind = 'a') or pl.published_id in (select id from recent where kind = 'p')
    group by 1
  )
  select r.kind, r.id, r.title, r.builder_id, r.build_id, r.session_id, r.updated_at, r.edits,
         coalesce(st.runs, 0), coalesce(st.players, 0), coalesce(st.playing_now, 0),
         top.score, top.user_id, coalesce(st.low, false), r.multiplayer
  from recent r
  left join stats st on st.gid = r.id
  left join lateral (
    select pl.score, pl.user_id from public.plays pl
    where (pl.artifact_id = r.id or pl.published_id = r.id) and pl.score is not null
    order by case when coalesce(st.low, false) then pl.score end asc nulls last,
             case when not coalesce(st.low, false) then pl.score end desc nulls last
    limit 1
  ) top on true
  order by coalesce(st.playing_now, 0) desc, r.updated_at desc;
$$;
grant execute on function public.arcade_games(int) to authenticated;

-- Launches for the sea: newest releases, games first-class (with how many people played each), and everything else.
create or replace function public.recent_launches(p_limit int default 30)
returns table (id uuid, builder_id uuid, title text, kind text, path text, lines int, created_at timestamptz, game boolean, players bigint, stars bigint)
language sql
stable
security invoker
set search_path = public
as $$
  select p.id, p.builder_id, p.title, p.kind, p.path, p.lines, p.created_at, public.is_game(p.path, p.content),
         (select count(distinct pl.user_id) from public.plays pl where pl.published_id = p.id),
         (select count(*) from public.stars st where st.published_id = p.id)
  from public.published p
  order by p.created_at desc
  limit greatest(1, least(p_limit, 80));
$$;
grant execute on function public.recent_launches(int) to authenticated;

-- Which of someone's launches are games (for their profile: games released first, other launches after).
create or replace function public.games_by(p_user uuid)
returns table (id uuid)
language sql
stable
security invoker
set search_path = public
as $$
  select p.id from public.published p where p.builder_id = p_user and p.kind = 'file' and public.is_game(p.path, p.content);
$$;
grant execute on function public.games_by(uuid) to authenticated;
