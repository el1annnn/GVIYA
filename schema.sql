-- גבייה לחשמלאי – מבנה בסיס הנתונים
-- מריצים פעם אחת ב-Supabase: SQL Editor → New query → הדבקה → Run

create table if not exists public.settings (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.customers (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.debts (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create index if not exists customers_user_idx on public.customers(user_id);
create index if not exists debts_user_idx     on public.debts(user_id);

-- אבטחה: כל משתמש רואה ומשנה רק את השורות שלו
alter table public.settings  enable row level security;
alter table public.customers enable row level security;
alter table public.debts     enable row level security;

drop policy if exists "own settings"  on public.settings;
drop policy if exists "own customers" on public.customers;
drop policy if exists "own debts"     on public.debts;

create policy "own settings"  on public.settings  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own customers" on public.customers for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own debts"     on public.debts     for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.settings, public.customers, public.debts to authenticated;
