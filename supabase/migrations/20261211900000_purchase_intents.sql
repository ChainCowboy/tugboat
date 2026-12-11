-- Purchase intents: every time someone presses Buy on a dummy paywall (before payments are connected), we note what,
-- how much and where they were. It tells you which cosmetics and room sizes people actually reach for.
-- Safe to run more than once.
create table if not exists public.purchase_intents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  item text not null check (char_length(item) between 1 and 80),
  kind text not null check (kind in ('livery', 'part', 'awning', 'fireworks', 'horn', 'room', 'bundle')),
  price_cents int not null check (price_cents >= 0),
  context text check (context is null or char_length(context) <= 80),   -- where they were: shop, dry-dock, launch, room-full...
  created_at timestamptz not null default now()
);
create index if not exists purchase_intents_item_idx on public.purchase_intents (item, created_at desc);
alter table public.purchase_intents enable row level security;
drop policy if exists "note my interest" on public.purchase_intents;
create policy "note my interest" on public.purchase_intents for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "see my interest" on public.purchase_intents;
create policy "see my interest" on public.purchase_intents for select to authenticated using (user_id = auth.uid());

-- For you, in the SQL editor: what people reach for most.
--   select item, kind, count(*) as presses, count(distinct user_id) as people, max(price_cents) / 100.0 as price
--   from public.purchase_intents group by 1, 2 order by presses desc;
