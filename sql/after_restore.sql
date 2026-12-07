-- =====================================================================
-- MyDay - run ONCE after restore.html has finished (AUD-3, 7 Dec 2026)
-- =====================================================================
-- Five tables number their own rows (1, 2, 3 ...). A restore brings the old rows back WITH their
-- old numbers, but the counter that hands out the next number still starts at 1 - so the first
-- new mantra, person, place, priority or budget would collide with an old one and refuse to save.
-- This moves each counter past the highest number in use. Safe to run again at any time.
-- =====================================================================
select setval(pg_get_serial_sequence('public.day_budgets', 'id'), greatest((select coalesce(max(id), 0) from public.day_budgets), 1));
select setval(pg_get_serial_sequence('public.why_mantras', 'id'), greatest((select coalesce(max(id), 0) from public.why_mantras), 1));
select setval(pg_get_serial_sequence('public.why_circle', 'id'), greatest((select coalesce(max(id), 0) from public.why_circle), 1));
select setval(pg_get_serial_sequence('public.why_priority', 'id'), greatest((select coalesce(max(id), 0) from public.why_priority), 1));
select setval(pg_get_serial_sequence('public.why_places', 'id'), greatest((select coalesce(max(id), 0) from public.why_places), 1));
