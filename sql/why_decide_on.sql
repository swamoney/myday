-- MyDay - DESIGN BKT-8 (10 Dec 2026): a second date for My Why's decisions and Bucket List.
--   target_on = WHEN IT HAPPENS        decide_on = DECIDE BY
-- Run this ONCE in Supabase (SQL Editor) BEFORE uploading the BKT-8 files. Safe to run again: it does nothing the second time.
-- What it does: 1. adds the empty column decide_on;
--               2. for items whose choice is still open (a decision being thought through, or a Bucket List item in
--                  "making up my mind"), moves their date - which meant "decide by" - into the new column.
--               Nothing is deleted; no other item is touched.
do $$
begin
  if not exists (select 1 from information_schema.columns
                 where table_schema = 'public' and table_name = 'why_decisions' and column_name = 'decide_on') then
    alter table public.why_decisions add column decide_on date;
    update public.why_decisions
       set decide_on = target_on, target_on = null
     where target_on is not null
       and coalesce(status, 'open') not in ('wip', 'trail')
       and (kind is distinct from 'dream' or pending = true);
  end if;
end $$;

-- To see the result:
--   select title, kind, status, pending, target_on, decide_on from public.why_decisions order by kind, status;

-- ONLY IF you ever restore a backup made before 10 Dec 2026 (its open items still carry "decide by" in target_on),
-- run this one statement once after the restore:
--   update public.why_decisions set decide_on = target_on, target_on = null
--    where decide_on is null and target_on is not null and coalesce(status,'open') not in ('wip','trail')
--      and (kind is distinct from 'dream' or pending = true);
