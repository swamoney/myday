-- WL-2 (8 Dec 2026): a rupee target for a mutual fund or a share in My Wealth.
-- Run ONCE on the live project: Supabase > SQL Editor > New query > paste > Run.
-- It adds one empty column. It changes no existing row. Running it twice does nothing.
alter table public.wealth_holdings add column if not exists target_amount numeric;
notify pgrst, 'reload schema';
