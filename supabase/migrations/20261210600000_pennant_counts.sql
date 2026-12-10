-- How rare each pennant is: how many builders fly it, out of everyone on Tugboat. Mirrors the rules the app uses
-- (components/Profile.tsx BADGES). One row of counts, keyed by pennant id, plus "_builders" for the total.
create or replace function public.pennant_counts()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  with s as (
    select p.id as uid, st.*
    from public.profiles p cross join lateral public.profile_stats(p.id) st
  ), i as (
    select user_id, count(*) as n, max(captain_stars) as mx from public.inspections group by user_id
  ), x as (
    select s.*, coalesce(i.n, 0) as inspections, coalesce(i.mx, 0) as top_captain_stars
    from s left join i on i.user_id = s.uid
  )
  select jsonb_build_object(
    '_builders', count(*),
    'first-light', count(*) filter (where published >= 1),
    'marquee', count(*) filter (where top_artifact_stars >= 3),
    'headliner', count(*) filter (where stars_received >= 25),
    'wingman', count(*) filter (where assists_given >= 1),
    'playmaker', count(*) filter (where assists_given >= 10),
    'good-ears', count(*) filter (where suggestions_used >= 5),
    'hot-streak', count(*) filter (where longest_streak >= 5),
    'fast-hands', count(*) filter (where wpm_measured and coalesce(wpm, 0) >= 90),
    'regular', count(*) filter (where sessions >= 10),
    'inspector', count(*) filter (where inspections >= 1),
    'harbor-pilot', count(*) filter (where inspections >= 10),
    'admirals-eye', count(*) filter (where top_captain_stars >= 25),
    'founder', count(*) filter (where swarms_founded >= 1)
  ) from x;
$$;
revoke all on function public.pennant_counts() from anon, public;
grant execute on function public.pennant_counts() to authenticated;
