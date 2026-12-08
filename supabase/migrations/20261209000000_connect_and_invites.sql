-- One-click setup: the site shows a short pairing code; the Mac helper or the Claude Code setup command trades it
-- for a builder key. The code is good for one use, for 10 minutes. Only the ingest function can redeem it.

create table if not exists public.pairing_codes (
  code_hash text primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '10 minutes'
);
alter table public.pairing_codes enable row level security; -- no policies: nobody reads it from the browser

-- Letters and digits that can't be confused when read aloud or retyped (no 0/O, 1/I/L).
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

-- Who a code belongs to, so the helper can ask "Connect as Evan?" before it takes the key.
create or replace function public.pairing_code_owner(p_code text)
returns table (display_name text, handle text)
language sql
stable
security definer
set search_path = public, extensions
as $$
  select p.display_name, p.handle
  from public.pairing_codes c join public.profiles p on p.id = c.user_id
  where c.code_hash = encode(extensions.digest(upper(regexp_replace(p_code, '[^A-Za-z0-9]', '', 'g')), 'sha256'), 'hex')
    and c.expires_at > now();
$$;

create or replace function public.redeem_pairing_code(p_code text, p_label text default 'Mac')
returns table (key text, display_name text, handle text)
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  h text := encode(extensions.digest(upper(regexp_replace(p_code, '[^A-Za-z0-9]', '', 'g')), 'sha256'), 'hex');
  uid uuid;
  k text;
begin
  delete from public.pairing_codes where code_hash = h and expires_at > now() returning user_id into uid;
  if uid is null then return; end if;
  k := 'tug_' || encode(extensions.gen_random_bytes(24), 'hex');
  insert into public.builder_keys (user_id, key_hash, label)
  values (uid, encode(extensions.digest(k, 'sha256'), 'hex'), left(coalesce(nullif(trim(p_label), ''), 'Mac'), 60));
  return query select k, p.display_name, p.handle from public.profiles p where p.id = uid;
end;
$$;

revoke all on function public.create_pairing_code() from anon;
revoke all on function public.pairing_code_owner(text) from public, anon, authenticated;
revoke all on function public.redeem_pairing_code(text, text) from public, anon, authenticated;
grant execute on function public.pairing_code_owner(text) to service_role;
grant execute on function public.redeem_pairing_code(text, text) to service_role;

-- ---------------------------------------------------------------------------
-- Swarm invite links: send by email or text. Anyone who signs in to Tugboat with the link joins.
-- One link per Swarm member at a time, good for 14 days, for any number of people.
-- ---------------------------------------------------------------------------
create table if not exists public.swarm_invite_links (
  token_hash text primary key,
  swarm_id uuid not null references public.swarms (id) on delete cascade,
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '14 days',
  uses int not null default 0
);
alter table public.swarm_invite_links enable row level security; -- no policies: only the functions below touch it

create or replace function public.create_swarm_invite_link(p_swarm uuid)
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  t text := encode(extensions.gen_random_bytes(12), 'hex');
begin
  if not public.is_swarm_member(p_swarm) then raise exception 'only members can invite'; end if;
  delete from public.swarm_invite_links where expires_at < now() or (swarm_id = p_swarm and created_by = auth.uid());
  insert into public.swarm_invite_links (token_hash, swarm_id, created_by)
  values (encode(extensions.digest(t, 'sha256'), 'hex'), p_swarm, auth.uid());
  return t;
end;
$$;

-- What the invite page shows before you join.
create or replace function public.swarm_invite_link_info(p_token text)
returns table (slug text, name text, description text, invited_by text, members bigint, already boolean)
language sql
stable
security definer
set search_path = public, extensions
as $$
  select s.slug, s.name, s.description, p.display_name,
         (select count(*) from public.swarm_members m where m.swarm_id = s.id),
         exists (select 1 from public.swarm_members m where m.swarm_id = s.id and m.user_id = auth.uid())
  from public.swarm_invite_links l
  join public.swarms s on s.id = l.swarm_id
  join public.profiles p on p.id = l.created_by
  where l.token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex') and l.expires_at > now();
$$;

create or replace function public.join_swarm_with_link(p_token text)
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  sid uuid;
  s text;
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  update public.swarm_invite_links set uses = uses + 1
    where token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex') and expires_at > now()
    returning swarm_id into sid;
  if sid is null then raise exception 'this invite expired'; end if;
  insert into public.swarm_members (swarm_id, user_id) values (sid, auth.uid()) on conflict do nothing;
  delete from public.swarm_invites where swarm_id = sid and user_id = auth.uid();
  select slug into s from public.swarms where id = sid;
  return s;
end;
$$;

revoke all on function public.create_swarm_invite_link(uuid) from anon;
revoke all on function public.swarm_invite_link_info(text) from anon;
revoke all on function public.join_swarm_with_link(text) from anon;
