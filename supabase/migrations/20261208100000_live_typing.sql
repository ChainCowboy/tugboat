-- Live typing from the Tugboat Mac helper.
--
-- Typing travels over a private Realtime broadcast channel named "typing:<session id>".
-- Broadcasts are never stored, and only people who may watch the session can listen.

-- The builder pressed "go dark": viewers see that typing is hidden.
alter table public.sessions add column if not exists dark boolean not null default false;
-- 'keystrokes' when typing speed was measured by the Mac helper, 'estimate' when worked out by the Claude Code hook.
alter table public.sessions add column if not exists wpm_source text not null default 'estimate';
alter table public.sessions drop constraint if exists sessions_wpm_source_check;
alter table public.sessions add constraint sessions_wpm_source_check check (wpm_source in ('estimate', 'keystrokes'));

-- May the signed-in person listen to this typing channel?
create or replace function public.can_view_typing(topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if topic is null or topic not like 'typing:%' then
    return false;
  end if;
  return public.can_view_session(substr(topic, 8)::uuid);
exception when others then
  return false; -- not a session id
end;
$$;

drop policy if exists "watch live typing" on realtime.messages;
create policy "watch live typing" on realtime.messages
  for select to authenticated
  using (realtime.messages.extension = 'broadcast' and public.can_view_typing(realtime.topic()));
