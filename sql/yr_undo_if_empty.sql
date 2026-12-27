-- =====================================================================
-- MyDay - take the annual review's two tables away again, ONLY IF THEY ARE EMPTY
-- (AR-1, 27 Dec 2026)
-- =====================================================================
-- WHEN TO USE: only if the annual review's tables have to be undone, and only on Claude's word.
-- WHAT IT DOES: counts the rows in yr_reviews and yr_answers.
--   - If even ONE row exists in either, it STOPS with a message and removes nothing.
--   - If both are empty, it removes those two tables.
-- It never touches any other table.
-- AFTER RUNNING IT: put the word optional back on the two yr_ lines of tables.js,
--   otherwise the backup will report the tables as missing.
-- =====================================================================
do $$
declare
  t text;
  c bigint;
  n bigint := 0;
begin
  foreach t in array array['yr_answers','yr_reviews'] loop
    if to_regclass('public.' || t) is not null then
      execute 'select count(*) from public.' || quote_ident(t) into c;
      n := n + c;
    end if;
  end loop;
  if n > 0 then
    raise exception 'STOPPED. The annual review tables hold % rows. Nothing was removed.', n;
  end if;
  drop table if exists public.yr_answers;
  drop table if exists public.yr_reviews;
  raise notice 'Done. The two empty yr_ tables were removed.';
end $$;
