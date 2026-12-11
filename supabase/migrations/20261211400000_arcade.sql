-- The Arcade: every game you can play, newest first, with who's playing right now and the best score.
-- Games are web pages: launched Vessels (kind 'p') and pages still being built on a Voyage (kind 'a').
-- Runs as the viewer, so you only see games you're allowed to see. Safe to run more than once.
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
  with games as (
    select 'p'::text as kind, p.id, p.title, p.builder_id, s.build_id, p.session_id, p.created_at as updated_at, 1 as edits,
           p.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer
    from public.published p left join public.sessions s on s.id = p.session_id
    where p.kind = 'file' and p.path ~* '\.html?$'
    union all
    select 'a', a.id, split_part(a.path, '/', -1), s.builder_id, s.build_id, a.session_id, a.updated_at, a.edits,
           a.content ~ 'Tugboat\s*\??\.\s*room\s*\('
    from public.artifacts a join public.sessions s on s.id = a.session_id
    where a.path ~* '\.html?$' and a.content <> ''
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
