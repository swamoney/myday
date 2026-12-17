-- =====================================================================
-- MyDay - take the new My Day's eleven tables away again, ONLY IF THEY ARE EMPTY
-- (ND-197, 17 Dec 2026)
-- =====================================================================
-- WHEN TO USE: only if stage 2A has to be undone, and only on Claude's word.
-- WHAT IT DOES: counts the rows in the eleven nd_ tables.
--   - If even ONE row exists anywhere, it STOPS with a message and removes nothing.
--   - If all eleven are empty, it removes those eleven tables.
-- It never touches any other table. The old My Day (entries, day_budgets) is not named here.
-- AFTER RUNNING IT: put the word optional back on the eleven nd_ lines of tables.js,
--   otherwise the backup will report the tables as missing.
-- =====================================================================
do $$
declare
  t text;
  c bigint;
  n bigint := 0;
begin
  foreach t in array array['nd_checks','nd_lines','nd_days','nd_settings','nd_budgets','nd_repeat_log','nd_repeats','nd_paid_by','nd_places','nd_people','nd_types'] loop
    if to_regclass('public.' || t) is not null then
      execute 'select count(*) from public.' || quote_ident(t) into c;
      n := n + c;
    end if;
  end loop;
  if n > 0 then
    raise exception 'STOPPED. The new My Day tables hold % rows. Nothing was removed.', n;
  end if;
  drop table if exists public.nd_checks;
  drop table if exists public.nd_lines;
  drop table if exists public.nd_days;
  drop table if exists public.nd_settings;
  drop table if exists public.nd_budgets;
  drop table if exists public.nd_repeat_log;
  drop table if exists public.nd_repeats;
  drop table if exists public.nd_paid_by;
  drop table if exists public.nd_places;
  drop table if exists public.nd_people;
  drop table if exists public.nd_types;
  raise notice 'Done. The eleven empty nd_ tables were removed.';
end $$;
