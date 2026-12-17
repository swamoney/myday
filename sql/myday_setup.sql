-- =====================================================================
-- MyDay - the whole database, rebuilt from nothing
-- =====================================================================
-- Written 7 Dec 2026 (AUD-3, A2) from the LIVE database's own description of itself
-- (22 tables, their columns, keys, checks and row rules, and the photo cellar's rules).
-- 7 Dec 2026: why_bin added (BN-1) - 23 tables now.
-- 17 Dec 2026: the grants at the end added (ND-185), so the file no longer depends on a tick-box at project creation.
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

-- Done. 23 tables, each locked to its owner; the photo cellar and its three rules.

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
