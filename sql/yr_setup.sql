-- =====================================================================
-- MyDay - the annual review's tables (yr), version 1 of 27 Dec 2026 (AR-1)
-- =====================================================================
-- WHAT THIS IS: the two tables of the annual review, their locks and their row rules.
-- It adds tables only. It does not read, change or delete any existing table.
--
-- STATUS: cleared for the LIVE project, on Claude's word. Proven first on a stand-in
--   database built from sql/myday_setup.sql. The same text is also inside
--   sql/myday_setup.sql, so a rebuild from nothing gets it.
--
-- HOW TO USE on the live project (which already has the 34 tables):
--   1. Take a complete backup from the Hub and run audit.html: it must say PASS.
--   2. Supabase > SQL Editor > New query > paste this whole file > Run.
--   3. Run audit.html again: all 36 tables must say MATCH.
-- Running it twice is safe: nothing is dropped, existing tables are left as they are.
-- (The undo file, sql/yr_undo_if_empty.sql, was deleted on 31 Dec 2026. The way back is a backup.)
--
-- BOTH tables have: id (never repeats, so reading in pages of 1,000 is safe),
-- user_id (the owner), created_at, updated_at, and a row rule so that only the
-- signed-in owner can read or change a row.
--
-- WHY TWO TABLES: one row per year (is it open or sealed) and one row per answer.
-- An answer is saved on its own, so writing on the phone and on the computer in the
-- same week never overwrites the other device's answers.
-- An answer row carries the question's wording as it was when answered (qtext), and a
-- sealed year carries the whole question list as it was shown (question_set). So a year
-- can always be read exactly as it was written, however the questions change later.
-- "Sealed" is kept by the app, not by a database rule, so that a backup of sealed years
-- can always be put back by restore.html.
-- =====================================================================


-- ---------------------------------------------------------------------
-- yr_reviews  (one row per year: open or sealed)
-- ---------------------------------------------------------------------
create table if not exists public.yr_reviews (
  id            uuid default gen_random_uuid() not null primary key,
  user_id       uuid default auth.uid() not null,
  year          integer not null check (year between 1900 and 2200),
  status        text default 'open'::text not null check (status in ('open','sealed')),
  sealed_at     timestamp with time zone,
  reopened      integer default 0 not null,
  set_version   text,
  question_set  jsonb,
  created_at    timestamp with time zone default now() not null,
  updated_at    timestamp with time zone default now() not null,
  constraint yr_reviews_one_per_year unique (user_id, year)
);
alter table public.yr_reviews enable row level security;
drop policy if exists "yr_reviews own rows" on public.yr_reviews;
create policy "yr_reviews own rows" on public.yr_reviews for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- yr_answers  (one row per answered question of a year)
-- ---------------------------------------------------------------------
create table if not exists public.yr_answers (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  year        integer not null check (year between 1900 and 2200),
  qkey        text not null,
  qtext       text default ''::text not null,
  value       jsonb,
  no_print    boolean default false not null,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null,
  constraint yr_answers_one_per_question unique (user_id, year, qkey)
);
alter table public.yr_answers enable row level security;
drop policy if exists "yr_answers own rows" on public.yr_answers;
create policy "yr_answers own rows" on public.yr_answers for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- =====================================================================
-- WHO MAY REACH THESE TABLES (grants)
-- The same as every other table of the app: the two app roles may read and write, and the
-- row rules above still decide WHICH rows - only the signed-in owner's own.
-- Safe to run again at any time.
-- =====================================================================
grant usage on schema public to anon, authenticated, service_role;
grant select, insert, update, delete on table public.yr_reviews to anon, authenticated;
grant all on table public.yr_reviews to service_role;
grant select, insert, update, delete on table public.yr_answers to anon, authenticated;
grant all on table public.yr_answers to service_role;

-- =====================================================================
-- End. Two tables: yr_reviews, yr_answers.
-- =====================================================================
