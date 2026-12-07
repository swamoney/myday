-- =====================================================================
-- MyDay - the Bin (BN-1, 7 Dec 2026)
-- =====================================================================
-- Run ONCE on the live project: Supabase > SQL Editor > New query > paste > Run.
-- It adds one new table and its lock. It changes nothing else and is safe to run twice.
-- (myday_setup.sql already contains this table, for a rebuild from nothing.)
-- =====================================================================
create table if not exists public.why_bin (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  src         text not null,                 -- where the item lived (a table name, or 'pp_item' for a pillar item)
  src_id      text not null,                 -- its id there
  kind        text not null default ''::text,   -- what to call it: Decision, Person, Diary page ...
  title       text not null default ''::text,
  payload     jsonb not null default '{}'::jsonb,   -- the item itself, whole, and anything that travels with it
  deleted_at  timestamp with time zone not null default now(),
  created_at  timestamp with time zone not null default now()
);
alter table public.why_bin enable row level security;
drop policy if exists "why_bin own rows" on public.why_bin;
create policy "why_bin own rows" on public.why_bin for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
