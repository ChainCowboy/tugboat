-- The Arcade shows games only: pages that talk to Tugboat (scores, deaths, game over, or a multiplayer room).
-- One booth per game: a launched copy wins over the file still being built, and of several copies of the same file
-- on a Voyage, the newest. Replaces arcade_games(). Safe to run more than once.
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
    select 'p'::text as kind, p.id, p.title, p.builder_id, s.build_id, p.session_id, p.created_at as updated_at, 1 as edits,
           p.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer,
           lower(split_part(coalesce(p.path, ''), '/', -1)) as file
    from public.published p left join public.sessions s on s.id = p.session_id
    where p.kind = 'file' and p.path ~* '\.html?$' and p.content ~ 'Tugboat\s*\??\.\s*(score|died|over|event|room)\s*\('
  ), building as (
    select distinct on (coalesce(s.build_id, s.id), lower(split_part(a.path, '/', -1)))
           'a'::text as kind, a.id, split_part(a.path, '/', -1) as title, s.builder_id, s.build_id, a.session_id, a.updated_at, a.edits,
           a.content ~ 'Tugboat\s*\??\.\s*room\s*\(' as multiplayer,
           lower(split_part(a.path, '/', -1)) as file
    from public.artifacts a join public.sessions s on s.id = a.session_id
    where a.path ~* '\.html?$' and a.content ~ 'Tugboat\s*\??\.\s*(score|died|over|event|room)\s*\('
    order by coalesce(s.build_id, s.id), lower(split_part(a.path, '/', -1)), a.updated_at desc
  ), games as (
    select kind, id, title, builder_id, build_id, session_id, updated_at, edits, multiplayer from launched
    union all
    select b.kind, b.id, b.title, b.builder_id, b.build_id, b.session_id, b.updated_at, b.edits, b.multiplayer from building b
    where not exists (  -- already launched from the same Voyage (or leg)
      select 1 from launched l
      where l.file = b.file and (l.build_id = b.build_id or l.session_id = b.session_id)
    )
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
