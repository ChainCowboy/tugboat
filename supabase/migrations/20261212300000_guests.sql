-- Guests: anyone can look around, watch and play without signing up. A visitor who isn't signed in gets an anonymous
-- Supabase account (a "guest pass") the first time they open Tugboat, so playing, scores and multiplayer rooms work.
-- Building, crews, chat, stars, follows, launches, comments and the rest need a real account: the restrictive rules
-- below refuse writes from guests on every table except their own plays, views and dismissed notices.
--
-- Needs: Supabase dashboard → Authentication → Sign In / Providers → "Allow anonymous sign-ins" turned on.

create or replace function public.is_guest()
returns boolean
language sql
stable
as $$ select coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) $$;
grant execute on function public.is_guest() to anon, authenticated;

-- New guests get a friendly name instead of a blank one.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  dom text;
  name text;
  guest boolean := coalesce((to_jsonb(new) ->> 'is_anonymous')::boolean, false) or new.email is null;
begin
  select allowed_email_domain into dom from public.app_config where id = 1;
  if not guest and dom is not null and dom <> '' and lower(split_part(new.email, '@', 2)) <> lower(dom) then
    raise exception 'Tugboat is limited to @% accounts', dom;
  end if;
  name := case when guest then 'Guest ' || (1000 + floor(random() * 9000))::int
    else coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1)) end;
  insert into public.profiles (id, display_name, avatar_url, handle)
  values (new.id, name, new.raw_user_meta_data ->> 'avatar_url', public.make_handle(name));
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array '{build_members,builder_keys,builds,chat_messages,flags,follows,helm_offers,launch_requests,launch_signoffs,log_comments,log_reactions,boardwalk_nights,boardwalk_rsvps,nudges,published,purchase_intents,signoff_asks,stars,swarm_invite_links,swarm_invites,swarm_join_requests,swarm_members,swarms,todos,vouches,ships,profiles,inspections,artifacts,prompts,sessions,assists,mate_entries,voyage_maps,pairing_codes}'::text[] loop
    if to_regclass('public.' || t) is null then continue; end if;
    execute format('drop policy if exists "guests cannot add" on public.%I', t);
    execute format('create policy "guests cannot add" on public.%I as restrictive for insert to authenticated with check (not public.is_guest())', t);
    execute format('drop policy if exists "guests cannot change" on public.%I', t);
    execute format('create policy "guests cannot change" on public.%I as restrictive for update to authenticated using (not public.is_guest())', t);
    execute format('drop policy if exists "guests cannot remove" on public.%I', t);
    execute format('create policy "guests cannot remove" on public.%I as restrictive for delete to authenticated using (not public.is_guest())', t);
  end loop;
end $$;

-- The two building actions a guest can reach from a button run with elevated rights, so they check for themselves.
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
  if public.is_guest() then raise exception 'Sign in first: guests can look around and play, not build'; end if;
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

create or replace function public.create_pairing_code()
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  b bytea := extensions.gen_random_bytes(8);
  c text := '';
  i int;
begin
  if public.is_guest() then raise exception 'Sign in first: guests can look around and play, not build'; end if;
  if auth.uid() is null then raise exception 'sign in first'; end if;
  for i in 0..7 loop
    c := c || substr(alphabet, (get_byte(b, i) % length(alphabet)) + 1, 1);
  end loop;
  delete from public.pairing_codes where expires_at < now();
  if (select count(*) from public.pairing_codes where user_id = auth.uid()) >= 5 then
    raise exception 'too many codes; wait a few minutes';
  end if;
  insert into public.pairing_codes (code_hash, user_id) values (encode(extensions.digest(c, 'sha256'), 'hex'), auth.uid());
  return left(c, 4) || '-' || right(c, 4);
end;
$$;
