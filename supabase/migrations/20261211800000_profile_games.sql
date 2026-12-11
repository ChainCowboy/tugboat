-- A builder's games, for their profile: released games (with how they're doing) and games still in the shipyard.
--   released:  one row per game (same file on the same Voyage or leg), at its newest release; numbers cover every release of it
--   shipyard:  game files on Voyages they crew (or legs they built) that haven't been released yet; numbers are sea trials
-- Runs as the viewer, so only what they may see. Safe to run more than once.
create or replace function public.profile_games(p_user uuid)
returns table (
  shelf text, kind text, id uuid, title text, file text, build_id uuid, session_id uuid, updated_at timestamptz,
  versions int, edits int, players bigint, runs bigint, playing_now bigint, play_seconds bigint,
  best numeric, best_user uuid, lower_is_better boolean, forks bigint, stars bigint, multiplayer boolean
)
language sql
stable
security invoker
set search_path = public
as $$
  with rel as (
    select p.id, p.title, p.created_at, p.content, s.build_id, p.session_id,
           coalesce(s.build_id, p.session_id, p.id) as fam, lower(split_part(coalesce(p.path, p.title), '/', -1)) as file
    from public.published p left join public.sessions s on s.id = p.session_id
    where p.builder_id = p_user and p.kind = 'file' and public.is_game(p.path, p.content)
  ), fams as (
    select distinct on (fam, file) fam, file, id as latest, title, created_at, content, build_id, session_id,
           count(*) over (partition by fam, file) as versions
    from rel order by fam, file, created_at desc
  ), rel_plays as (
    select f.fam, f.file, pl.* from fams f join rel r on r.fam = f.fam and r.file = f.file join public.plays pl on pl.published_id = r.id
  ), released as (
    select 'released'::text as shelf, 'p'::text as kind, f.latest as id, f.title, f.file, f.build_id, f.session_id, f.created_at as updated_at,
           f.versions::int, f.versions::int as edits,
           (select count(distinct user_id) from rel_plays x where x.fam = f.fam and x.file = f.file) as players,
           (select count(*) from rel_plays x where x.fam = f.fam and x.file = f.file) as runs,
           (select count(distinct user_id) from rel_plays x where x.fam = f.fam and x.file = f.file and x.playing and x.updated_at > now() - interval '30 seconds') as playing_now,
           (select coalesce(sum(seconds), 0) from rel_plays x where x.fam = f.fam and x.file = f.file)::bigint as play_seconds,
           f.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer,
           (select coalesce(bool_or(lower_is_better) filter (where score is not null), false) from rel_plays x where x.fam = f.fam and x.file = f.file) as low,
           (select count(*) from public.builds b where b.forked_from_release in (select r.id from rel r where r.fam = f.fam and r.file = f.file)) as forks,
           (select count(*) from public.stars st where st.published_id in (select r.id from rel r where r.fam = f.fam and r.file = f.file)) as stars,
           f.fam
    from fams f
  ), legs as (
    -- where they build: their own legs, and every leg of a Voyage they crew
    select s.id, s.build_id from public.sessions s
    where s.builder_id = p_user or s.build_id in (select build_id from public.build_members where user_id = p_user)
  ), building as (
    select distinct on (coalesce(l.build_id, a.session_id), lower(split_part(a.path, '/', -1)))
           a.id, split_part(a.path, '/', -1) as title, lower(split_part(a.path, '/', -1)) as file, l.build_id, a.session_id, a.updated_at, a.edits, a.content
    from public.artifacts a join legs l on l.id = a.session_id
    where public.is_game(a.path, a.content)
    order by coalesce(l.build_id, a.session_id), lower(split_part(a.path, '/', -1)), a.updated_at desc
  ), yard as (
    select b.* from building b
    where not exists (select 1 from rel r where r.file = b.file and (r.build_id = b.build_id or r.session_id = b.session_id))
  ), yard_plays as (
    select y.id as gid, pl.* from yard y join public.artifacts a on lower(split_part(a.path, '/', -1)) = y.file
      join public.sessions s on s.id = a.session_id and (s.id = y.session_id or (y.build_id is not null and s.build_id = y.build_id))
      join public.plays pl on pl.artifact_id = a.id
  )
  select r.shelf, r.kind, r.id, r.title, r.file, r.build_id, r.session_id, r.updated_at, r.versions, r.edits,
         r.players, r.runs, r.playing_now, r.play_seconds, top.score, top.user_id, r.low, r.forks, r.stars, r.multiplayer
  from released r
  left join lateral (
    select x.score, x.user_id from rel_plays x where x.fam = r.fam and x.file = r.file and x.score is not null
    order by case when r.low then x.score end asc nulls last, case when not r.low then x.score end desc nulls last limit 1
  ) top on true
  union all
  select 'shipyard', 'a', y.id, y.title, y.file, y.build_id, y.session_id, y.updated_at, 0, y.edits,
         (select count(distinct user_id) from yard_plays p where p.gid = y.id),
         (select count(*) from yard_plays p where p.gid = y.id),
         (select count(distinct user_id) from yard_plays p where p.gid = y.id and p.playing and p.updated_at > now() - interval '30 seconds'),
         (select coalesce(sum(seconds), 0) from yard_plays p where p.gid = y.id)::bigint,
         top.score, top.user_id, (select coalesce(bool_or(lower_is_better) filter (where score is not null), false) from yard_plays p where p.gid = y.id),
         (select count(*) from public.builds b where b.forked_from_file = y.id), 0::bigint,
         y.content ~ 'Tugboat\s*\??\.\s*room\s*\('
  from yard y
  left join lateral (
    select p.score, p.user_id from yard_plays p where p.gid = y.id and p.score is not null order by p.score desc limit 1
  ) top on true;
$$;
grant execute on function public.profile_games(uuid) to authenticated;
