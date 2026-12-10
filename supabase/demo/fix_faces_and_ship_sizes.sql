-- 1. Ship sizes: launched Vessels record how many lines they are (the home page sea and profiles ask for it).
alter table public.published add column if not exists lines int
  generated always as (case when content is null then null else array_length(string_to_array(content, E'\n'), 1) end) stored;

-- 2. Faces for the demo crew (original pixel portraits served by the app).
update public.profiles p set avatar_url = '/art/faces/' || p.handle || '.svg'
from auth.users u
where u.id = p.id and u.email like '%@tugboat-demo.invalid';
