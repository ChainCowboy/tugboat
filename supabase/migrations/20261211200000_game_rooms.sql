-- Game rooms: everyone who presses Play on the same game can be in one live match.
-- A game asks for a room with Tugboat.room(); Tugboat joins its players on a private Realtime channel,
-- topic "game:a:<file id>:<room>" (a game being built) or "game:p:<vessel id>:<room>" (a launched one).
-- Moves travel as broadcasts, who's in the room as presence. Nothing is stored.
-- Anyone who can play the game can join its rooms. Safe to run more than once.

create or replace function public.can_join_game(topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare parts text[]; id uuid;
begin
  if topic is null or topic not like 'game:%' then return false; end if;
  parts := string_to_array(topic, ':');
  if array_length(parts, 1) < 3 then return false; end if;
  id := parts[3]::uuid;
  if parts[2] = 'a' then return public.can_play(id, null); end if;
  if parts[2] = 'p' then return public.can_play(null, id); end if;
  return false;
exception when others then
  return false;
end;
$$;
grant execute on function public.can_join_game(text) to authenticated;

drop policy if exists "hear game rooms" on realtime.messages;
create policy "hear game rooms" on realtime.messages for select to authenticated
  using (realtime.messages.extension in ('broadcast', 'presence') and public.can_join_game(realtime.topic()));
drop policy if exists "play in game rooms" on realtime.messages;
create policy "play in game rooms" on realtime.messages for insert to authenticated
  with check (realtime.messages.extension in ('broadcast', 'presence') and public.can_join_game(realtime.topic()));
