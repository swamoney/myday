-- =====================================================================
-- MyDay - the whole database, rebuilt from nothing
-- =====================================================================
-- Written 7 Dec 2026 (AUD-3, A2) from the LIVE database's own description of itself
-- (22 tables, their columns, keys, checks and row rules, and the photo cellar's rules).
-- 7 Dec 2026: why_bin added (BN-1) - 23 tables now.
-- 17 Dec 2026: the grants at the end added (ND-185), so the file no longer depends on a tick-box at project creation.
-- 17 Dec 2026: the new My Day's eleven tables added at the very end (ND-197) - 34 tables now.
-- 27 Dec 2026: the annual review's two tables added at the very end (AR-1) - 36 tables now.
-- It replaces the older file of the same name, which had drifted to 10 tables.
--
-- WHEN TO USE: only on a NEW, EMPTY Supabase project (disaster recovery).
--   1. Supabase > SQL Editor > New query > paste this whole file > Run.
--   2. Upload the app's files, open restore.html, sign in, restore the backup.
--   3. Run sql/after_restore.sql once (it lets new rows get fresh numbers).
-- Running it twice is safe: nothing is dropped, existing tables are left as they are.
--
-- KEEP THIS FILE TRUE: whenever a table or column is added in Supabase, add it here
-- in the same sitting. A rebuild file that has drifted is worse than none.
-- =====================================================================


-- ---------------------------------------------------------------------
-- entries  (My Day - daily logs)
-- ---------------------------------------------------------------------
create table if not exists public.entries (
  user_id                uuid not null,
  breakfast              text default ''::text,
  credit_card_bill       text,
  credit_card_bill_note  text default ''::text,
  daily_transport        text default ''::text,
  dinner                 text default ''::text,
  direct_equity          text,
  dmart                  text default ''::text,
  emotions               text,
  entertainment          text,
  entertainment_note     text,
  entry_date             date not null,
  food                   text default ''::text,
  food_note              text default ''::text,
  global_invest          text,
  groceries_note         text default ''::text,
  gst_payment            text,
  gst_payment_note       text,
  heart                  text default ''::text,
  hotel_stay             text,
  hotel_stay_note        text,
  introspection          text default ''::text,
  investment_redemption  text,
  lunch                  text default ''::text,
  night_city             text,
  night_stay             text default ''::text,
  other_log              text default '[]'::text not null,
  overall_satisfaction   text default ''::text,
  reading                text default ''::text,
  reading_takeaway       text,
  recurring_log          text,
  regular_investment     text,
  shopping               text,
  shopping_note          text default ''::text,
  slot1                  text default ''::text,
  slot2                  text default ''::text,
  slot3                  text default ''::text,
  slot4                  text default ''::text,
  slot5                  text default ''::text,
  slot6                  text default ''::text,
  stayed_with            text,
  taxes                  text,
  taxes_note             text default ''::text,
  top_up                 text default ''::text,
  transport_note         text default ''::text,
  travel                 text default ''::text,
  travel_note            text default ''::text,
  walk                   text default ''::text,
  updated_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'entries_pkey' and conrelid = 'public.entries'::regclass) then
    alter table public.entries add constraint entries_pkey PRIMARY KEY (user_id, entry_date);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'entries_user_id_fkey' and conrelid = 'public.entries'::regclass) then
    alter table public.entries add constraint entries_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.entries enable row level security;
drop policy if exists "entries own rows" on public.entries;
create policy "entries own rows" on public.entries for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- user_prefs  (Settings)
-- ---------------------------------------------------------------------
create table if not exists public.user_prefs (
  user_id                uuid not null,
  prefs                  jsonb default '{}'::jsonb not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'user_prefs_pkey' and conrelid = 'public.user_prefs'::regclass) then
    alter table public.user_prefs add constraint user_prefs_pkey PRIMARY KEY (user_id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'user_prefs_user_id_fkey' and conrelid = 'public.user_prefs'::regclass) then
    alter table public.user_prefs add constraint user_prefs_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.user_prefs enable row level security;
drop policy if exists "user_prefs own rows" on public.user_prefs;
create policy "user_prefs own rows" on public.user_prefs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- day_budgets  (My Day - month budgets)
-- ---------------------------------------------------------------------
create table if not exists public.day_budgets (
  id                     bigint generated by default as identity not null,
  user_id                uuid default auth.uid() not null,
  amount                 numeric default 0 not null,
  section                text not null,
  ym                     text not null,
  created_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'day_budgets_pkey' and conrelid = 'public.day_budgets'::regclass) then
    alter table public.day_budgets add constraint day_budgets_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'day_budgets_user_id_ym_section_key' and conrelid = 'public.day_budgets'::regclass) then
    alter table public.day_budgets add constraint day_budgets_user_id_ym_section_key UNIQUE (user_id, ym, section);
  end if;
end $$;
alter table public.day_budgets enable row level security;
drop policy if exists "day_budgets own rows" on public.day_budgets;
create policy "day_budgets own rows" on public.day_budgets for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- bookmarks  (My Favourites)
-- ---------------------------------------------------------------------
create table if not exists public.bookmarks (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  category               text,
  essence                text,
  favourite              boolean default false not null,
  learned_on             date,
  lens                   jsonb,
  note                   text,
  recall_count           integer default 0 not null,
  recall_off             boolean default false not null,
  recalled_on            date,
  section                text default 'all-time'::text not null,
  sort_order             integer,
  source_url             text default ''::text,
  tags                   jsonb default '[]'::jsonb,
  title                  text not null,
  type                   text,
  url                    text not null,
  created_at             timestamp with time zone default now(),
  updated_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'bookmarks_pkey' and conrelid = 'public.bookmarks'::regclass) then
    alter table public.bookmarks add constraint bookmarks_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'bookmarks_user_id_fkey' and conrelid = 'public.bookmarks'::regclass) then
    alter table public.bookmarks add constraint bookmarks_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.bookmarks enable row level security;
drop policy if exists "bookmarks own rows" on public.bookmarks;
create policy "bookmarks own rows" on public.bookmarks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- iw_entries  (My Why - Inner Life (diary, trips, timeline, writings))
-- ---------------------------------------------------------------------
create table if not exists public.iw_entries (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  body                   text default ''::text,
  company                text,
  days                   jsonb,
  essence                text default ''::text,
  favourite              boolean default false not null,
  kind                   text default 'essay'::text not null,
  place                  text,
  sort_order             integer,
  status                 text default ''::text,
  tags                   jsonb default '[]'::jsonb,
  telling                text,
  title                  text not null,
  trip_from              date,
  trip_to                date,
  years_from             integer,
  years_to               integer,
  created_at             timestamp with time zone default now(),
  updated_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'iw_entries_pkey' and conrelid = 'public.iw_entries'::regclass) then
    alter table public.iw_entries add constraint iw_entries_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'iw_entries_user_id_fkey' and conrelid = 'public.iw_entries'::regclass) then
    alter table public.iw_entries add constraint iw_entries_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.iw_entries enable row level security;
drop policy if exists "iw_entries own rows" on public.iw_entries;
create policy "iw_entries own rows" on public.iw_entries for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- wip_notes  (My Why - whiteboard, thinking boards, Think it through)
-- ---------------------------------------------------------------------
create table if not exists public.wip_notes (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  body                   text default ''::text,
  color_index            integer default 0,
  heading                text default ''::text,
  scope                  text,
  sort_order             integer default 0,
  created_at             timestamp with time zone default now(),
  updated_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wip_notes_pkey' and conrelid = 'public.wip_notes'::regclass) then
    alter table public.wip_notes add constraint wip_notes_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wip_notes_user_id_fkey' and conrelid = 'public.wip_notes'::regclass) then
    alter table public.wip_notes add constraint wip_notes_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.wip_notes enable row level security;
drop policy if exists "wip_notes own rows" on public.wip_notes;
create policy "wip_notes own rows" on public.wip_notes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_pillars  (My Why - pillars and roadmaps)
-- ---------------------------------------------------------------------
create table if not exists public.why_pillars (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  brk                    text default ''::text not null,
  code                   text default ''::text not null,
  current_status         text default ''::text not null,
  label                  text default ''::text not null,
  notes                  text default ''::text not null,
  num                    text default ''::text not null,
  roadmap                text default ''::text,
  sort_order             integer default 0 not null,
  state                  text default ''::text,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_pillars_pkey' and conrelid = 'public.why_pillars'::regclass) then
    alter table public.why_pillars add constraint why_pillars_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_pillars_user_id_fkey' and conrelid = 'public.why_pillars'::regclass) then
    alter table public.why_pillars add constraint why_pillars_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_pillars enable row level security;
drop policy if exists "why_pillars own rows" on public.why_pillars;
create policy "why_pillars own rows" on public.why_pillars for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_journeys  (My Why - journey stories)
-- ---------------------------------------------------------------------
create table if not exists public.why_journeys (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  body                   text default ''::text not null,
  entry_id               text not null,
  pillar_id              text not null,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_journeys_pkey' and conrelid = 'public.why_journeys'::regclass) then
    alter table public.why_journeys add constraint why_journeys_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_journeys_user_id_entry_id_key' and conrelid = 'public.why_journeys'::regclass) then
    alter table public.why_journeys add constraint why_journeys_user_id_entry_id_key UNIQUE (user_id, entry_id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_journeys_user_id_fkey' and conrelid = 'public.why_journeys'::regclass) then
    alter table public.why_journeys add constraint why_journeys_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_journeys enable row level security;
drop policy if exists "why_journeys own rows" on public.why_journeys;
create policy "why_journeys own rows" on public.why_journeys for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_mantras  (My Why - mantras and musings)
-- ---------------------------------------------------------------------
create table if not exists public.why_mantras (
  id                     bigint generated by default as identity not null,
  user_id                uuid not null,
  favourite              boolean default false not null,
  kind                   text default 'mantra'::text not null,
  meaning                text default ''::text,
  meaning_html           text,
  moved_from             text,
  moved_kind             text,
  sort_order             integer,
  source                 text default ''::text,
  text                   text not null,
  text_html              text,
  created_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_mantras_pkey' and conrelid = 'public.why_mantras'::regclass) then
    alter table public.why_mantras add constraint why_mantras_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_mantras_user_id_fkey' and conrelid = 'public.why_mantras'::regclass) then
    alter table public.why_mantras add constraint why_mantras_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_mantras enable row level security;
drop policy if exists "why_mantras own rows" on public.why_mantras;
create policy "why_mantras own rows" on public.why_mantras for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_circle  (My Circle and Minds I follow)
-- ---------------------------------------------------------------------
create table if not exists public.why_circle (
  id                     bigint generated by default as identity not null,
  user_id                uuid not null,
  band                   text default 'close'::text not null,
  name                   text not null,
  note                   text default ''::text,
  page                   text default ''::text,
  rhythm                 text default ''::text,
  rising_since           date,
  sort_order             integer,
  tag                    text default ''::text,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_circle_pkey' and conrelid = 'public.why_circle'::regclass) then
    alter table public.why_circle add constraint why_circle_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_circle_band_check' and conrelid = 'public.why_circle'::regclass) then
    alter table public.why_circle add constraint why_circle_band_check CHECK ((band = ANY (ARRAY['close'::text, 'sympathy'::text, 'affinity'::text, 'near'::text, 'outer'::text, 'wider'::text])));
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_circle_user_id_fkey' and conrelid = 'public.why_circle'::regclass) then
    alter table public.why_circle add constraint why_circle_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_circle enable row level security;
drop policy if exists "why_circle own rows" on public.why_circle;
create policy "why_circle own rows" on public.why_circle for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_priority  (My Priority)
-- ---------------------------------------------------------------------
create table if not exists public.why_priority (
  id                     bigint generated by default as identity not null,
  user_id                uuid not null,
  closed_on              date,
  delegated_to           text default ''::text,
  mornings               integer default 0 not null,
  moves                  text default ''::text,
  note                   text default ''::text,
  outcome_note           text default ''::text,
  quadrant               text default 'q2'::text not null,
  sort_order             integer,
  status                 text default 'open'::text not null,
  tag                    text,
  title                  text not null,
  today_on               date,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_priority_pkey' and conrelid = 'public.why_priority'::regclass) then
    alter table public.why_priority add constraint why_priority_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_priority_user_id_fkey' and conrelid = 'public.why_priority'::regclass) then
    alter table public.why_priority add constraint why_priority_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_priority enable row level security;
drop policy if exists "why_priority own rows" on public.why_priority;
create policy "why_priority own rows" on public.why_priority for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_places  (My Explore List)
-- ---------------------------------------------------------------------
create table if not exists public.why_places (
  id                     bigint generated by default as identity not null,
  user_id                uuid not null,
  city                   text default ''::text,
  fave                   text,
  kind                   text default 'eat'::text not null,
  last_on                date,
  map_url                text,
  name                   text not null,
  note                   text default ''::text,
  sort_order             integer,
  status                 text default 'not_yet'::text not null,
  stay_type              text,
  visits_before          integer,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_places_pkey' and conrelid = 'public.why_places'::regclass) then
    alter table public.why_places add constraint why_places_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_places_user_id_fkey' and conrelid = 'public.why_places'::regclass) then
    alter table public.why_places add constraint why_places_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_places enable row level security;
drop policy if exists "why_places own rows" on public.why_places;
create policy "why_places own rows" on public.why_places for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_place_visits  (My Explore List - visits)
-- ---------------------------------------------------------------------
create table if not exists public.why_place_visits (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  good                   text,
  line                   text default ''::text not null,
  note                   text,
  on_date                date,
  per_night              numeric,
  place_id               text not null,
  until_date             date,
  who                    text,
  created_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_place_visits_pkey' and conrelid = 'public.why_place_visits'::regclass) then
    alter table public.why_place_visits add constraint why_place_visits_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_place_visits_user_id_fkey' and conrelid = 'public.why_place_visits'::regclass) then
    alter table public.why_place_visits add constraint why_place_visits_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_place_visits enable row level security;
drop policy if exists "why_place_visits own rows" on public.why_place_visits;
create policy "why_place_visits own rows" on public.why_place_visits for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_decisions  (My Why - decisions and the Bucket List; target_on = when it happens, decide_on = decide by)
-- ---------------------------------------------------------------------
create table if not exists public.why_decisions (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  answers                jsonb default '[]'::jsonb,
  decide_on              date,
  decided_on             date,
  happened_on            date,
  kind                   text default 'decision'::text not null,
  made                   text,
  note_html              text,
  pending                boolean default false not null,
  points                 jsonb default '[]'::jsonb not null,
  qset                   text,
  rating_note            text,
  satisfaction           integer,
  status                 text default 'open'::text,
  target_on              date,
  title                  text not null,
  created_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_decisions_pkey' and conrelid = 'public.why_decisions'::regclass) then
    alter table public.why_decisions add constraint why_decisions_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_decisions_satisfaction_range' and conrelid = 'public.why_decisions'::regclass) then
    alter table public.why_decisions add constraint why_decisions_satisfaction_range CHECK (((satisfaction IS NULL) OR ((satisfaction >= 1) AND (satisfaction <= 5))));
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_decisions_user_id_fkey' and conrelid = 'public.why_decisions'::regclass) then
    alter table public.why_decisions add constraint why_decisions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_decisions enable row level security;
drop policy if exists "why_decisions own rows" on public.why_decisions;
create policy "why_decisions own rows" on public.why_decisions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_decision_points  (My Why - the decision checklist)
-- ---------------------------------------------------------------------
create table if not exists public.why_decision_points (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  qset                   text,
  sort_order             integer default 0,
  text                   text not null,
  created_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_decision_points_pkey' and conrelid = 'public.why_decision_points'::regclass) then
    alter table public.why_decision_points add constraint why_decision_points_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_decision_points_user_id_fkey' and conrelid = 'public.why_decision_points'::regclass) then
    alter table public.why_decision_points add constraint why_decision_points_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_decision_points enable row level security;
drop policy if exists "why_decision_points own rows" on public.why_decision_points;
create policy "why_decision_points own rows" on public.why_decision_points for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_mind  (My Mind)
-- ---------------------------------------------------------------------
create table if not exists public.why_mind (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  desk                   jsonb default '{}'::jsonb not null,
  door                   text not null,
  door2                  text,
  helped                 jsonb default '[]'::jsonb not null,
  next_by                date,
  next_step              text,
  opened_on              date,
  outcome                text,
  pillar_id              text,
  reopened               integer default 0 not null,
  settled_line           text,
  settled_on             date,
  status                 text default 'open'::text not null,
  title                  text not null,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_mind_pkey' and conrelid = 'public.why_mind'::regclass) then
    alter table public.why_mind add constraint why_mind_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'why_mind_user_id_fkey' and conrelid = 'public.why_mind'::regclass) then
    alter table public.why_mind add constraint why_mind_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.why_mind enable row level security;
drop policy if exists "why_mind own rows" on public.why_mind;
create policy "why_mind own rows" on public.why_mind for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- attachments  (The album - one record per photo or link)
-- ---------------------------------------------------------------------
create table if not exists public.attachments (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  bytes                  integer default 0,
  caption                text,
  cover_cfg              jsonb,
  day_index              integer,
  entry_id               text not null,
  is_cover               boolean default false not null,
  kind                   text default 'photo'::text not null,
  path                   text,
  quiet                  boolean default false,
  room                   text not null,
  sort_order             integer default 0,
  thumb_path             text,
  url                    text,
  created_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'attachments_pkey' and conrelid = 'public.attachments'::regclass) then
    alter table public.attachments add constraint attachments_pkey PRIMARY KEY (id);
  end if;
end $$;
alter table public.attachments enable row level security;
drop policy if exists "attachments own rows" on public.attachments;
create policy "attachments own rows" on public.attachments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- note_versions  (Version history)
-- ---------------------------------------------------------------------
create table if not exists public.note_versions (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  content                text default ''::text not null,
  saved_at               timestamp with time zone default now() not null,
  source                 text not null,
  source_id              text not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'note_versions_pkey' and conrelid = 'public.note_versions'::regclass) then
    alter table public.note_versions add constraint note_versions_pkey PRIMARY KEY (id);
  end if;
end $$;
alter table public.note_versions enable row level security;
drop policy if exists "note_versions own rows" on public.note_versions;
create policy "note_versions own rows" on public.note_versions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- wealth_holdings  (My Wealth - holdings)
-- ---------------------------------------------------------------------
create table if not exists public.wealth_holdings (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  acc_units              numeric,
  invested               numeric default 0 not null,
  kind                   text default 'mf'::text not null,
  name                   text default ''::text not null,
  sip_amount             numeric,
  sip_freq               text,
  sip_on                 boolean,
  sort_order             integer,
  target_amount          numeric,
  target_units           numeric,
  created_at             timestamp with time zone default now() not null,
  updated_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_holdings_pkey' and conrelid = 'public.wealth_holdings'::regclass) then
    alter table public.wealth_holdings add constraint wealth_holdings_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_holdings_user_id_fkey' and conrelid = 'public.wealth_holdings'::regclass) then
    alter table public.wealth_holdings add constraint wealth_holdings_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.wealth_holdings enable row level security;
drop policy if exists "wealth_holdings own rows" on public.wealth_holdings;
create policy "wealth_holdings own rows" on public.wealth_holdings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- wealth_snapshots  (My Wealth - history)
-- ---------------------------------------------------------------------
create table if not exists public.wealth_snapshots (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  acc_units              numeric,
  holding_id             uuid,
  invested               numeric default 0 not null,
  kind                   text default 'mf'::text not null,
  name                   text default ''::text not null,
  on_date                date not null,
  created_at             timestamp with time zone default now() not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_snapshots_pkey' and conrelid = 'public.wealth_snapshots'::regclass) then
    alter table public.wealth_snapshots add constraint wealth_snapshots_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_snapshots_user_id_on_date_holding_id_key' and conrelid = 'public.wealth_snapshots'::regclass) then
    alter table public.wealth_snapshots add constraint wealth_snapshots_user_id_on_date_holding_id_key UNIQUE (user_id, on_date, holding_id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_snapshots_user_id_fkey' and conrelid = 'public.wealth_snapshots'::regclass) then
    alter table public.wealth_snapshots add constraint wealth_snapshots_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.wealth_snapshots enable row level security;
drop policy if exists "wealth_snapshots own rows" on public.wealth_snapshots;
create policy "wealth_snapshots own rows" on public.wealth_snapshots for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- wealth_meta  (My Wealth - settings)
-- ---------------------------------------------------------------------
create table if not exists public.wealth_meta (
  user_id                uuid not null,
  rate_on                date,
  usd_rate               numeric default 83 not null
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_meta_pkey' and conrelid = 'public.wealth_meta'::regclass) then
    alter table public.wealth_meta add constraint wealth_meta_pkey PRIMARY KEY (user_id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'wealth_meta_user_id_fkey' and conrelid = 'public.wealth_meta'::regclass) then
    alter table public.wealth_meta add constraint wealth_meta_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.wealth_meta enable row level security;
drop policy if exists "wealth_meta own rows" on public.wealth_meta;
create policy "wealth_meta own rows" on public.wealth_meta for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- money_decisions  (My Wealth - decisions)
-- ---------------------------------------------------------------------
create table if not exists public.money_decisions (
  id                     uuid default gen_random_uuid() not null,
  user_id                uuid not null,
  category               text,
  cost                   numeric default 0,
  decided_on             date,
  name                   text not null,
  notes                  text,
  paid                   numeric,
  review_on              date,
  status                 text default 'reviewing'::text,
  target_label           text,
  created_at             timestamp with time zone default now(),
  updated_at             timestamp with time zone default now()
);
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'money_decisions_pkey' and conrelid = 'public.money_decisions'::regclass) then
    alter table public.money_decisions add constraint money_decisions_pkey PRIMARY KEY (id);
  end if;
end $$;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'money_decisions_user_id_fkey' and conrelid = 'public.money_decisions'::regclass) then
    alter table public.money_decisions add constraint money_decisions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  end if;
end $$;
alter table public.money_decisions enable row level security;
drop policy if exists "money_decisions own rows" on public.money_decisions;
create policy "money_decisions own rows" on public.money_decisions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------
-- why_bin  (My Why - the Bin: deleted items wait here 30 days)   added 7 Dec 2026 (BN-1)
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- The photo cellar (Storage). Private: every file sits in a folder named after its owner's id,
-- and only that owner can read, add or delete there.
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public) values ('myday-album', 'myday-album', false) on conflict (id) do nothing;
drop policy if exists "album_delete_own" on storage.objects;
create policy "album_delete_own" on storage.objects for delete using (((bucket_id = 'myday-album'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
drop policy if exists "album_read_own" on storage.objects;
create policy "album_read_own" on storage.objects for select using (((bucket_id = 'myday-album'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
drop policy if exists "album_write_own" on storage.objects;
create policy "album_write_own" on storage.objects for insert with check (((bucket_id = 'myday-album'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));

-- Done with the 23 older tables, each locked to its owner; the photo cellar and its three rules.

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
grant select, insert, update, delete on table public.entries to anon, authenticated;
grant all on table public.entries to service_role;
grant select, insert, update, delete on table public.user_prefs to anon, authenticated;
grant all on table public.user_prefs to service_role;
grant select, insert, update, delete on table public.day_budgets to anon, authenticated;
grant all on table public.day_budgets to service_role;
grant select, insert, update, delete on table public.bookmarks to anon, authenticated;
grant all on table public.bookmarks to service_role;
grant select, insert, update, delete on table public.iw_entries to anon, authenticated;
grant all on table public.iw_entries to service_role;
grant select, insert, update, delete on table public.wip_notes to anon, authenticated;
grant all on table public.wip_notes to service_role;
grant select, insert, update, delete on table public.why_pillars to anon, authenticated;
grant all on table public.why_pillars to service_role;
grant select, insert, update, delete on table public.why_journeys to anon, authenticated;
grant all on table public.why_journeys to service_role;
grant select, insert, update, delete on table public.why_mantras to anon, authenticated;
grant all on table public.why_mantras to service_role;
grant select, insert, update, delete on table public.why_circle to anon, authenticated;
grant all on table public.why_circle to service_role;
grant select, insert, update, delete on table public.why_priority to anon, authenticated;
grant all on table public.why_priority to service_role;
grant select, insert, update, delete on table public.why_places to anon, authenticated;
grant all on table public.why_places to service_role;
grant select, insert, update, delete on table public.why_place_visits to anon, authenticated;
grant all on table public.why_place_visits to service_role;
grant select, insert, update, delete on table public.why_decisions to anon, authenticated;
grant all on table public.why_decisions to service_role;
grant select, insert, update, delete on table public.why_decision_points to anon, authenticated;
grant all on table public.why_decision_points to service_role;
grant select, insert, update, delete on table public.why_mind to anon, authenticated;
grant all on table public.why_mind to service_role;
grant select, insert, update, delete on table public.attachments to anon, authenticated;
grant all on table public.attachments to service_role;
grant select, insert, update, delete on table public.note_versions to anon, authenticated;
grant all on table public.note_versions to service_role;
grant select, insert, update, delete on table public.wealth_holdings to anon, authenticated;
grant all on table public.wealth_holdings to service_role;
grant select, insert, update, delete on table public.wealth_snapshots to anon, authenticated;
grant all on table public.wealth_snapshots to service_role;
grant select, insert, update, delete on table public.wealth_meta to anon, authenticated;
grant all on table public.wealth_meta to service_role;
grant select, insert, update, delete on table public.money_decisions to anon, authenticated;
grant all on table public.money_decisions to service_role;
grant select, insert, update, delete on table public.why_bin to anon, authenticated;
grant all on table public.why_bin to service_role;
-- the tables that number their own rows need their counters too
grant usage, select on all sequences in schema public to anon, authenticated, service_role;


-- =====================================================================
-- THE NEW MY DAY: eleven tables (ND-197, 17 Dec 2026)
-- The same text as sql/nd_setup.sql, version 2. If one changes, change the other
-- in the same sitting.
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

-- =====================================================================
-- THE ANNUAL REVIEW (yr): two tables, added 27 Dec 2026 (AR-1). The same text as sql/yr_setup.sql.
-- One row per year (open or sealed) and one row per answer. "Sealed" is kept by the app, not by
-- a database rule, so that a backup of sealed years can always be put back by restore.html.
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
