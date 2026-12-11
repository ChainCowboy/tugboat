-- Cheers: anyone watching a Voyage (or a leg) can send a reaction that floats up the feed for everyone aboard.
-- They travel over a private Realtime broadcast (topic "cheer:<voyage or leg id>") and are never stored.
create or replace function public.can_cheer(topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare id uuid;
begin
  if topic is null or topic not like 'cheer:%' then return false; end if;
  id := substr(topic, 7)::uuid;
  return public.can_view_build(id) or public.can_view_session(id);
exception when others then
  return false;
end;
$$;
grant execute on function public.can_cheer(text) to authenticated;

drop policy if exists "hear cheers" on realtime.messages;
create policy "hear cheers" on realtime.messages for select to authenticated
  using (realtime.messages.extension = 'broadcast' and public.can_cheer(realtime.topic()));
drop policy if exists "send cheers" on realtime.messages;
create policy "send cheers" on realtime.messages for insert to authenticated
  with check (realtime.messages.extension = 'broadcast' and public.can_cheer(realtime.topic()));
