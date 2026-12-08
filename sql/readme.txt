Database setup files for MyDay

FOR DISASTER RECOVERY (a new, empty Supabase project):
  1. myday_setup.sql    - run this first. It rebuilds the ENTIRE database: 23 tables, their locks, the photo cellar.
                          Rewritten 7 Dec 2026 from the live database itself, and checked line by line against it.
  2. restore.html       - (in the app) sign in, give it the backup .json, then the album .zip for the photos.
  3. after_restore.sql  - run once after the restore, so new rows get fresh numbers.

add_why_bin.sql (7 Dec 2026) added the Bin's table to the live database; it is already inside myday_setup.sql.
wealth_target_amount.sql (8 Dec 2026) added one column, target_amount, to wealth_holdings on the live database; it is already inside myday_setup.sql.
wealth_sip.sql (8 Dec 2026) added three columns, sip_on / sip_amount / sip_freq, to wealth_holdings on the live database (and target_amount if it was missing); they are already inside myday_setup.sql.

All other .sql files here are old historical steps. They are already included in myday_setup.sql.
Keep them; never run them.

Whenever a table or a column is added in Supabase, add it to myday_setup.sql the same day.
