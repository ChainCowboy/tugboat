-- A builder's profile shows every Vessel they launched, newest first, until they choose to arrange it: pin some
-- to the front in their own order, or tuck some away. Tucked-away Vessels still exist and still count; they just
-- don't show on the profile.
alter table public.published add column if not exists profile_rank int;            -- null = not pinned
alter table public.published add column if not exists profile_hidden boolean not null default false;
