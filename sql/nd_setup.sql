-- =====================================================================
-- MyDay - the new My Day's tables (ND), version 2 of 17 Dec 2026
-- =====================================================================
-- WHAT THIS IS: the eleven tables of the new My Day, their locks and their row rules.
-- It adds tables only. It does not read, change or delete any existing table.
--
-- STATUS (stage 2A, ND-197): cleared for the LIVE project. The tables are the same as
--   in version 1, which was proven on the stand-in project; only this heading changed.
--   The same text is also inside sql/myday_setup.sql, so a rebuild from nothing gets it.
--
-- HOW TO USE on a project that already has the 23 older tables (live, on GO):
--   1. Take a complete backup from the Hub and run audit.html: it must say PASS.
--   2. Supabase > SQL Editor > New query > paste this whole file > Run.
--   3. Run audit.html again: all 34 tables must say MATCH.
-- Running it twice is safe: nothing is dropped, existing tables are left as they are.
-- (The undo file, sql/nd_undo_if_empty.sql, was deleted on 31 Dec 2026: the tables hold records.)
--
-- EVERY table here has: id (never repeats, so reading in pages of 1,000 is safe),
-- user_id (the owner), created_at, updated_at, and a row rule so that only the
-- signed-in owner can read or change a row.
-- No account number, card number or statement file is stored anywhere in these tables.
-- =====================================================================


-- ---------------------------------------------------------------------
-- nd_types  (the buttons under each group)
-- ---------------------------------------------------------------------
create table if not exists public.nd_types (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  grp         text not null check (grp in ('invest','spend','home','office','people','track')),
  name        text not null,
  counts_as   text not null check (counts_as in ('expense','investment','taken_out','tracked','given','lent','got_back')),
  budget      text check (budget is null or budget in ('P0','P1','P2','P3','P4','P5','P6','INS','MISC','TAX')),
  sort_order  integer default 0 not null,
  hidden      boolean default false not null,
  is_old      boolean default false not null,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null
);
create index if not exists nd_types_user_idx on public.nd_types (user_id, grp, sort_order);
alter table public.nd_types enable row level security;
drop policy if exists "nd_types own rows" on public.nd_types;
create policy "nd_types own rows" on public.nd_types for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_people  (who money was given to, lent to, or got back from)
-- ---------------------------------------------------------------------
create table if not exists public.nd_people (
  id           uuid default gen_random_uuid() not null primary key,
  user_id      uuid default auth.uid() not null,
  name         text not null,
  merged_into  uuid references public.nd_people (id),
  created_at   timestamp with time zone default now() not null,
  updated_at   timestamp with time zone default now() not null
);
create index if not exists nd_people_user_idx on public.nd_people (user_id);
alter table public.nd_people enable row level security;
drop policy if exists "nd_people own rows" on public.nd_people;
create policy "nd_people own rows" on public.nd_people for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_places  (home addresses and saved places, each with its dates)
-- ---------------------------------------------------------------------
create table if not exists public.nd_places (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  kind        text not null check (kind in ('home','saved')),
  label       text default ''::text not null,
  city        text default ''::text not null,
  address     text default ''::text not null,
  from_date   date,
  to_date     date,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null
);
create index if not exists nd_places_user_idx on public.nd_places (user_id);
alter table public.nd_places enable row level security;
drop policy if exists "nd_places own rows" on public.nd_places;
create policy "nd_places own rows" on public.nd_places for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_paid_by  (the chips for bank accounts, cards and cash: a NAME only, never a number)
-- ---------------------------------------------------------------------
create table if not exists public.nd_paid_by (
  id           uuid default gen_random_uuid() not null primary key,
  user_id      uuid default auth.uid() not null,
  name         text not null,
  kind         text not null check (kind in ('bank','card','cash')),
  closed_from  text,
  sort_order   integer default 0 not null,
  created_at   timestamp with time zone default now() not null,
  updated_at   timestamp with time zone default now() not null
);
create index if not exists nd_paid_by_user_idx on public.nd_paid_by (user_id);
alter table public.nd_paid_by enable row level security;
drop policy if exists "nd_paid_by own rows" on public.nd_paid_by;
create policy "nd_paid_by own rows" on public.nd_paid_by for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_repeats  (repeating items: weekday, week, month, quarter, year)
-- ---------------------------------------------------------------------
create table if not exists public.nd_repeats (
  id             uuid default gen_random_uuid() not null primary key,
  user_id        uuid default auth.uid() not null,
  type_id        uuid not null references public.nd_types (id),
  name           text not null,
  rhythm         text not null check (rhythm in ('weekday','week','month','quarter','year')),
  due_day        integer,
  due_weekday    integer,
  due_month      integer,
  usual_amount   numeric,
  amount_varies  boolean default false not null,
  person_id      uuid references public.nd_people (id),
  starts_on      date not null,
  stopped_on     date,
  created_at     timestamp with time zone default now() not null,
  updated_at     timestamp with time zone default now() not null
);
create index if not exists nd_repeats_user_idx on public.nd_repeats (user_id);
alter table public.nd_repeats enable row level security;
drop policy if exists "nd_repeats own rows" on public.nd_repeats;
create policy "nd_repeats own rows" on public.nd_repeats for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_repeat_log  (one row per repeating item per period: paid with what amount, or skipped)
-- ---------------------------------------------------------------------
create table if not exists public.nd_repeat_log (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  repeat_id   uuid not null references public.nd_repeats (id),
  period      text not null,
  status      text not null check (status in ('paid','skipped')),
  amount      numeric,
  line_id     uuid,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null,
  constraint nd_repeat_log_one_per_period unique (user_id, repeat_id, period)
);
alter table public.nd_repeat_log enable row level security;
drop policy if exists "nd_repeat_log own rows" on public.nd_repeat_log;
create policy "nd_repeat_log own rows" on public.nd_repeat_log for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_budgets  (one row per month per budget line)
-- ---------------------------------------------------------------------
create table if not exists public.nd_budgets (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  ym          text not null,
  bucket      text not null check (bucket in ('P0','P1','P2','P3','P4','P5','P6','INS','MISC','TAX')),
  amount      numeric default 0 not null,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null,
  constraint nd_budgets_one_per_month unique (user_id, ym, bucket)
);
alter table public.nd_budgets enable row level security;
drop policy if exists "nd_budgets own rows" on public.nd_budgets;
create policy "nd_budgets own rows" on public.nd_budgets for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_settings  (remembered choices and settings, one row per key)
-- ---------------------------------------------------------------------
create table if not exists public.nd_settings (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  key         text not null,
  value       jsonb,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null,
  constraint nd_settings_one_per_key unique (user_id, key)
);
alter table public.nd_settings enable row level security;
drop policy if exists "nd_settings own rows" on public.nd_settings;
create policy "nd_settings own rows" on public.nd_settings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_days  (one row per day: the six slots, the night stay, satisfaction)
-- ---------------------------------------------------------------------
create table if not exists public.nd_days (
  id              uuid default gen_random_uuid() not null primary key,
  user_id         uuid default auth.uid() not null,
  day             date not null,
  slot1           text default ''::text not null,
  slot2           text default ''::text not null,
  slot3           text default ''::text not null,
  slot4           text default ''::text not null,
  slot5           text default ''::text not null,
  slot6           text default ''::text not null,
  night_city      text default ''::text not null,
  night_address   text default ''::text not null,
  stayed_with     text default ''::text not null,
  away            boolean,
  satisfaction    smallint check (satisfaction is null or (satisfaction >= 0 and satisfaction <= 100)),
  no_money        boolean default false not null,
  closed_as       text check (closed_as is null or closed_as in ('cant_remember','from_statement','gap')),
  source          text default 'hand'::text not null check (source in ('hand','old')),
  old_updated_at  timestamp with time zone,
  created_at      timestamp with time zone default now() not null,
  updated_at      timestamp with time zone default now() not null,
  constraint nd_days_one_per_day unique (user_id, day)
);
alter table public.nd_days enable row level security;
drop policy if exists "nd_days own rows" on public.nd_days;
create policy "nd_days own rows" on public.nd_days for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_lines  (one row per amount)
-- ---------------------------------------------------------------------
create table if not exists public.nd_lines (
  id             uuid default gen_random_uuid() not null primary key,
  user_id        uuid default auth.uid() not null,
  day            date not null,
  type_id        uuid not null references public.nd_types (id),
  amount         numeric not null,
  note           text default ''::text not null,
  person_id      uuid references public.nd_people (id),
  paid_by_id     uuid references public.nd_paid_by (id),
  counts_as      text not null check (counts_as in ('expense','investment','taken_out','tracked','given','lent','got_back')),
  budget         text check (budget is null or budget in ('P0','P1','P2','P3','P4','P5','P6','INS','MISC','TAX')),
  repeat_id      uuid references public.nd_repeats (id),
  repeat_period  text,
  source         text default 'hand'::text not null check (source in ('hand','statement','old')),
  provisional    boolean default false not null,
  match_mark     text,
  together_id    uuid,
  deleted_at     timestamp with time zone,
  created_at     timestamp with time zone default now() not null,
  updated_at     timestamp with time zone default now() not null
);
create index if not exists nd_lines_user_day_idx on public.nd_lines (user_id, day);
alter table public.nd_lines enable row level security;
drop policy if exists "nd_lines own rows" on public.nd_lines;
create policy "nd_lines own rows" on public.nd_lines for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- nd_checks  (that a month was checked against the bank or card: never the file, never a number)
-- ---------------------------------------------------------------------
create table if not exists public.nd_checks (
  id          uuid default gen_random_uuid() not null primary key,
  user_id     uuid default auth.uid() not null,
  paid_by_id  uuid not null references public.nd_paid_by (id),
  ym          text not null,
  kind        text not null check (kind in ('bank','card','unbilled')),
  status      text not null check (status in ('tallied','part')),
  totals      jsonb,
  checked_at  timestamp with time zone default now() not null,
  created_at  timestamp with time zone default now() not null,
  updated_at  timestamp with time zone default now() not null
);
create index if not exists nd_checks_user_idx on public.nd_checks (user_id, ym);
alter table public.nd_checks enable row level security;
drop policy if exists "nd_checks own rows" on public.nd_checks;
create policy "nd_checks own rows" on public.nd_checks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- =====================================================================
-- WHO MAY REACH THE TABLES  (added 17 Dec 2026, ND-185)
-- =====================================================================
-- A new Supabase project asks, when it is created, whether new tables are opened to the app
-- automatically ("Grant API access to new tables automatically"). This file used to rely on
-- that box being ticked. With the box unticked the app would be refused on every table.
-- These lines grant the access themselves, so a rebuild works whatever that box says.
-- They copy what Supabase's automatic grant does on the live project: the two app roles may
-- read and write, and the row rules above still decide WHICH rows - only the signed-in
-- owner's own. A visitor who is not signed in passes this door and is then shown nothing.
-- Safe to run again at any time.
-- =====================================================================
grant usage on schema public to anon, authenticated, service_role;
grant select, insert, update, delete on table public.nd_types to anon, authenticated;
grant all on table public.nd_types to service_role;
grant select, insert, update, delete on table public.nd_people to anon, authenticated;
grant all on table public.nd_people to service_role;
grant select, insert, update, delete on table public.nd_places to anon, authenticated;
grant all on table public.nd_places to service_role;
grant select, insert, update, delete on table public.nd_paid_by to anon, authenticated;
grant all on table public.nd_paid_by to service_role;
grant select, insert, update, delete on table public.nd_repeats to anon, authenticated;
grant all on table public.nd_repeats to service_role;
grant select, insert, update, delete on table public.nd_repeat_log to anon, authenticated;
grant all on table public.nd_repeat_log to service_role;
grant select, insert, update, delete on table public.nd_budgets to anon, authenticated;
grant all on table public.nd_budgets to service_role;
grant select, insert, update, delete on table public.nd_settings to anon, authenticated;
grant all on table public.nd_settings to service_role;
grant select, insert, update, delete on table public.nd_days to anon, authenticated;
grant all on table public.nd_days to service_role;
grant select, insert, update, delete on table public.nd_lines to anon, authenticated;
grant all on table public.nd_lines to service_role;
grant select, insert, update, delete on table public.nd_checks to anon, authenticated;
grant all on table public.nd_checks to service_role;

-- =====================================================================
-- End. Eleven tables: nd_types, nd_people, nd_places, nd_paid_by, nd_repeats,
-- nd_repeat_log, nd_budgets, nd_settings, nd_days, nd_lines, nd_checks.
-- =====================================================================
