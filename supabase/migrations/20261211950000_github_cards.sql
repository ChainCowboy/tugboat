-- GitHub and socials on profiles, and the public numbers behind the README card and the game badge.
-- The card and badge are images GitHub fetches without signing in, so these two functions are open to anonymous
-- callers and return only public launches and their counts. Safe to run more than once.
alter table public.profiles add column if not exists github text check (github is null or github ~ '^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$');
alter table public.profiles add column if not exists x_handle text check (x_handle is null or x_handle ~ '^[A-Za-z0-9_]{1,15}$');

-- A builder's public games, for their GitHub profile README card.
create or replace function public.public_card(p_handle text)
returns table (name text, handle text, games int, players bigint, runs bigint, top_title text, top_players bigint, shipyard int)
language sql
stable
security definer
set search_path = public
as $$
  with pr as (select id, display_name, handle from public.profiles where handle = lower(p_handle)),
  g as (
    select distinct on (coalesce(s.build_id, p.session_id, p.id), lower(split_part(coalesce(p.path, p.title), '/', -1))) p.id, p.title,
           coalesce(s.build_id, p.session_id, p.id) as fam, lower(split_part(coalesce(p.path, p.title), '/', -1)) as file
    from public.published p left join public.sessions s on s.id = p.session_id, pr
    where p.builder_id = pr.id and p.visibility = 'public' and p.kind = 'file' and public.is_game(p.path, p.content)
    order by coalesce(s.build_id, p.session_id, p.id), lower(split_part(coalesce(p.path, p.title), '/', -1)), p.created_at desc
  ), fam_ids as (
    select g.id as latest, p.id from g join public.published p on p.visibility = 'public' and lower(split_part(coalesce(p.path, p.title), '/', -1)) = g.file
      left join public.sessions s on s.id = p.session_id where coalesce(s.build_id, p.session_id, p.id) = g.fam
  ), per as (
    select f.latest, count(distinct pl.user_id) as players, count(pl.id) as runs
    from fam_ids f left join public.plays pl on pl.published_id = f.id group by f.latest
  )
  select pr.display_name, pr.handle, (select count(*)::int from g),
         coalesce((select sum(players) from per), 0)::bigint, coalesce((select sum(runs) from per), 0)::bigint,
         (select g.title from g join per on per.latest = g.id order by per.players desc limit 1),
         (select max(players) from per),
         (select count(*)::int from public.artifacts a join public.sessions s on s.id = a.session_id
           where s.builder_id = pr.id and s.visibility = 'public' and public.is_game(a.path, a.content)
             and not exists (select 1 from g where g.file = lower(split_part(a.path, '/', -1))))
  from pr;
$$;
revoke all on function public.public_card(text) from public;
grant execute on function public.public_card(text) to anon, authenticated;

-- One public launched game, for its "Play on Tugboat" badge.
create or replace function public.public_badge(p_published uuid)
returns table (title text, players bigint, runs bigint, multiplayer boolean)
language sql
stable
security definer
set search_path = public
as $$
  select p.title, count(distinct pl.user_id), count(pl.id), p.content ~ 'Tugboat\s*\??\.\s*room\s*\('
  from public.published p left join public.plays pl on pl.published_id = p.id
  where p.id = p_published and p.visibility = 'public'
  group by p.id;
$$;
revoke all on function public.public_badge(uuid) from public;
grant execute on function public.public_badge(uuid) to anon, authenticated;
