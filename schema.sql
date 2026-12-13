-- Run once in Supabase SQL Editor. Safe to rerun.
begin;
create table if not exists public.caffeine_entries (
  user_id uuid not null references auth.users(id) on delete cascade,
  id text not null check (length(id) between 1 and 200),
  drink text not null check (drink in ('espresso','filter','black','green','cola','energy','other')),
  ml double precision not null check (ml > 0 and ml <= 100000),
  c double precision not null check (c >= 0 and c <= 100000),
  date date not null check (date between '0001-01-01' and '9999-12-31'),
  time time(0) without time zone not null check (time < '24:00:00'),
  primary key (user_id,id)
);
create table if not exists public.caffeine_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  daily_limit integer not null default 400 check (daily_limit between 1 and 10000)
);
alter table public.caffeine_entries enable row level security;
alter table public.caffeine_settings enable row level security;
revoke all on public.caffeine_entries, public.caffeine_settings from anon, authenticated;
grant select, insert, update, delete on public.caffeine_entries, public.caffeine_settings to authenticated;
drop policy if exists own_entries on public.caffeine_entries;
create policy own_entries on public.caffeine_entries for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists own_settings on public.caffeine_settings;
create policy own_settings on public.caffeine_settings for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
commit;
