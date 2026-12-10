-- Your tug: how you've decked out your own little boat (model, paint, flag, figurehead, horn, wake).
-- Shown on your profile, in the room when your tug is attached, in your Harbor and on Voyage Maps; your flag and
-- stripe fly on every Vessel you launch.
alter table public.profiles add column if not exists tug jsonb;
alter table public.profiles drop constraint if exists profiles_tug_size;
alter table public.profiles add constraint profiles_tug_size check (tug is null or pg_column_size(tug) < 4000);
