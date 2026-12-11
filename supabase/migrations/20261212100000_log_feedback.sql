-- Feedback on What's New: reactions and comments on each entry of the ship's log (entries are keyed by their id in
-- lib/changelog.ts). Anyone can read them; signed-in people can add their own and take them back.
--
-- To read all the feedback, newest first:
--   select c.entry_id, p.display_name, c.body, c.created_at
--   from public.log_comments c join public.profiles p on p.id = c.user_id order by c.created_at desc;
--   select entry_id, emoji, count(*) from public.log_reactions group by 1, 2 order by 1, 3 desc;

create table if not exists public.log_reactions (
  entry_id text not null check (char_length(entry_id) between 1 and 80),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  emoji text not null check (emoji in ('fire', 'heart', 'party', 'think')),
  created_at timestamptz not null default now(),
  primary key (entry_id, user_id, emoji)
);
alter table public.log_reactions enable row level security;
drop policy if exists "see reactions" on public.log_reactions;
create policy "see reactions" on public.log_reactions for select to anon, authenticated using (true);
drop policy if exists "react" on public.log_reactions;
create policy "react" on public.log_reactions for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "unreact" on public.log_reactions;
create policy "unreact" on public.log_reactions for delete to authenticated using (user_id = auth.uid());
grant select on public.log_reactions to anon;
grant select, insert, delete on public.log_reactions to authenticated;

create table if not exists public.log_comments (
  id uuid primary key default gen_random_uuid(),
  entry_id text not null check (char_length(entry_id) between 1 and 80),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index if not exists log_comments_entry_idx on public.log_comments (entry_id, created_at);
alter table public.log_comments enable row level security;
drop policy if exists "see comments" on public.log_comments;
create policy "see comments" on public.log_comments for select to anon, authenticated using (true);
drop policy if exists "comment" on public.log_comments;
create policy "comment" on public.log_comments for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "delete your comment" on public.log_comments;
create policy "delete your comment" on public.log_comments for delete to authenticated using (user_id = auth.uid());
grant select on public.log_comments to anon;
grant select, insert, delete on public.log_comments to authenticated;

do $$ begin
  begin alter publication supabase_realtime add table public.log_reactions; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.log_comments; exception when duplicate_object then null; end;
end $$;
