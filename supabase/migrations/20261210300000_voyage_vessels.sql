-- One Vessel from a Voyage Map, with its contents, so the map can open it in place. Same rule as the map:
-- the team always; anyone else only on a published map (public Voyage, or a private one they can see),
-- and only what existed when it was published. Safe to run more than once.
create or replace function public.voyage_vessel(p_build uuid, p_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  b public.builds;
  vm public.voyage_maps;
  team boolean;
  cut timestamptz;
  r jsonb;
begin
  select * into b from public.builds where id = p_build;
  if not found then return null; end if;
  select * into vm from public.voyage_maps where build_id = p_build;
  team := auth.uid() is not null and (b.created_by = auth.uid()
    or exists (select 1 from public.build_members m where m.build_id = b.id and m.user_id = auth.uid())
    or (b.swarm_id is not null and exists (select 1 from public.swarm_members sm where sm.swarm_id = b.swarm_id and sm.user_id = auth.uid())));
  if not (team or (coalesce(vm.status, 'draft') = 'published' and (b.visibility = 'public' or public.can_view_build(p_build)))) then return null; end if;
  cut := case when vm.status = 'published' and not team then vm.through else now() end;
  select jsonb_build_object('title', a.path, 'path', a.path, 'language', a.language, 'content', left(a.content, 400000), 'link', a.link, 'at', a.created_at)
    into r
    from public.artifacts a join public.sessions s on s.id = a.session_id
    where a.id = p_id and s.build_id = p_build and a.created_at <= cut;
  if r is null then
    select jsonb_build_object('title', pu.title, 'path', pu.path, 'language', pu.language, 'content', left(pu.content, 400000), 'link', pu.link, 'at', pu.created_at)
      into r
      from public.published pu join public.sessions s on s.id = pu.session_id
      where pu.id = p_id and s.build_id = p_build and pu.visibility = 'public' and pu.created_at <= cut;
  end if;
  return r;
end;
$$;
grant execute on function public.voyage_vessel(uuid, uuid) to anon, authenticated;
