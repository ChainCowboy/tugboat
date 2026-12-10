-- Anyone on a Voyage's crew can nudge a crewmate (or everyone on deck): the Captain, spotters, and whoever is at
-- the helm. Before, only the Captain and spotters could. Safe to run more than once.
drop policy if exists "spotters nudge" on public.nudges;
drop policy if exists "crew nudges" on public.nudges;
create policy "crew nudges" on public.nudges for insert to authenticated
  with check (
    from_user = auth.uid()
    and (public.can_spot(build_id) or public.is_build_crew(build_id))
    and (to_user is null or to_user <> auth.uid())
  );
