-- Fork a game: start your own Voyage from a copy of someone's game (a release, or the file still being built),
-- and keep building your version with Claude. The new Voyage remembers where it came from, so the Boardwalk can count forks.
-- Safe to run more than once.
alter table public.builds add column if not exists forked_from_file uuid references public.artifacts (id) on delete set null;
alter table public.builds add column if not exists forked_from_release uuid references public.published (id) on delete set null;
create index if not exists builds_forked_file_idx on public.builds (forked_from_file) where forked_from_file is not null;
create index if not exists builds_forked_release_idx on public.builds (forked_from_release) where forked_from_release is not null;

create or replace function public.fork_game(p_kind text, p_id uuid, p_title text default null)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  g record;
  bid uuid;
  sid uuid;
  vis text;
  file text;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if not public.can_play(case when p_kind = 'a' then p_id end, case when p_kind = 'p' then p_id end) then
    raise exception 'you can''t see that game';
  end if;
  if p_kind = 'a' then
    select a.path, a.language, a.content, s.visibility, s.build_id, coalesce(b.title, s.title) as source_title, s.builder_id as maker
      into g from public.artifacts a join public.sessions s on s.id = a.session_id left join public.builds b on b.id = s.build_id where a.id = p_id;
  else
    select coalesce(p.path, lower(regexp_replace(p.title, '[^A-Za-z0-9]+', '-', 'g')) || '.html') as path, p.language, p.content, p.visibility,
           s.build_id, p.title as source_title, p.builder_id as maker
      into g from public.published p left join public.sessions s on s.id = p.session_id where p.id = p_id;
  end if;
  if g.content is null then raise exception 'that game has nothing to copy'; end if;
  file := split_part(g.path, '/', -1);
  vis := case when g.visibility = 'private' then 'private' else 'public' end;
  insert into public.builds (title, description, created_by, visibility, forked_from, forked_from_file, forked_from_release)
  values (left(coalesce(nullif(trim(p_title), ''), initcap(replace(regexp_replace(file, '\.html?$', '', 'i'), '-', ' ')) || ' (my version)'), 120),
          left('Forked from ' || g.source_title || ' by ' || coalesce((select display_name from public.profiles where id = g.maker), 'a crewmate'), 500),
          auth.uid(), vis, g.build_id, case when p_kind = 'a' then p_id end, case when p_kind = 'p' then p_id end)
  returning id into bid;
  insert into public.build_members (build_id, user_id, role) values (bid, auth.uid(), 'owner');
  -- the game rides in on a first, finished leg, ready to play and to hand to Claude
  insert into public.sessions (builder_id, title, visibility, build_id, live, ended_at)
  values (auth.uid(), left('Forked from ' || g.source_title, 120), vis, bid, false, now())
  returning id into sid;
  insert into public.artifacts (session_id, path, language, content, bytes, edits, updated_at)
  values (sid, file, coalesce(g.language, 'html'), g.content, octet_length(g.content), 1, now());
  return bid;
end;
$$;
revoke all on function public.fork_game(text, uuid, text) from public, anon;
grant execute on function public.fork_game(text, uuid, text) to authenticated;

-- How many times a game was forked (the file, or any release of it).
create or replace function public.game_forks(p_kind text, p_id uuid)
returns bigint
language sql
stable
security definer
set search_path = public
as $$
  select count(*) from public.builds where (p_kind = 'a' and forked_from_file = p_id) or (p_kind = 'p' and forked_from_release = p_id);
$$;
grant execute on function public.game_forks(text, uuid) to authenticated;
