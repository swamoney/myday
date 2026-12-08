-- WL-5 (8 Dec 2026): a running SIP on a mutual fund in My Wealth - on/off, amount, how often.
-- Run ONCE on the live project: Supabase > SQL Editor > New query > paste > Run.
-- It adds empty columns. It changes no existing row. Running it twice does nothing.
-- The first line repeats WL-2's target column, so this one paste is enough even if that step was skipped.
alter table public.wealth_holdings add column if not exists target_amount numeric;
alter table public.wealth_holdings add column if not exists sip_on boolean;
alter table public.wealth_holdings add column if not exists sip_amount numeric;
alter table public.wealth_holdings add column if not exists sip_freq text;
notify pgrst, 'reload schema';
