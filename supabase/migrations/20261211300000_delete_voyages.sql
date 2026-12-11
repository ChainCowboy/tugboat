-- Delete a Voyage: its captain (whoever started it) can scrap it, with every leg, prompt, file, chat and run in it.
-- Launched Vessels stay launched (they keep their own frozen copy). Not while someone is on deck in it.
-- Safe to run more than once.
create or replace function public.delete_voyage(p_build uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare b record;
begin
  select id, created_by into b from public.builds where id = p_build;
  if b.id is null then raise exception 'voyage not found'; end if;
  if b.created_by is distinct from auth.uid() then raise exception 'only the captain who started this Voyage can delete it'; end if;
  if exists (select 1 from public.sessions where build_id = p_build and live) then
    raise exception 'someone is on deck in this Voyage: cast off first';
  end if;
  delete from public.sessions where build_id = p_build;  -- prompts, files, chat, runs go with them
  delete from public.builds where id = p_build;           -- crew, board, notes, map go with it
end;
$$;
revoke all on function public.delete_voyage(uuid) from anon;
grant execute on function public.delete_voyage(uuid) to authenticated;
