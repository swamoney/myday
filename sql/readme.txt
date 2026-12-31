Database setup files for MyDay

FOR DISASTER RECOVERY (a new, empty Supabase project):
  1. myday_setup.sql    - run this first. It rebuilds the ENTIRE database: 36 tables (23 older + the new My Day's 11 + the annual review's 2), their locks, the photo cellar.
                          Rewritten 7 Dec 2026 from the live database itself, and checked line by line against it.
  2. restore.html       - (in the app) sign in, give it the backup .json, then the album .zip for the photos.
  3. after_restore.sql  - run once after the restore, so new rows get fresh numbers.

nd_setup.sql (17 Dec 2026, version 2, ND-197) added the eleven tables of the new My Day to the live database (stage 2A).
  The same text is inside myday_setup.sql, so on a NEW project you do not run nd_setup.sql separately.
nd_undo_if_empty.sql (it removed those tables only while all were empty) was deleted on 31 Dec 2026: the tables hold records, so it could do nothing.

yr_setup.sql (27 Dec 2026, AR-1) adds the annual review's two tables, yr_reviews and yr_answers, to the live database.
  The same text is inside myday_setup.sql, so on a NEW project you do not run yr_setup.sql separately.
yr_undo_if_empty.sql (it removed those two tables only while both were empty) was deleted on 31 Dec 2026. There is no undo file now: the way back is a backup.

17 Dec 2026: myday_setup.sql and nd_setup.sql now end with their own grants (who may reach the tables),
  so a rebuild no longer depends on the "Grant API access to new tables automatically" box when a project is created.

add_why_bin.sql (7 Dec 2026) added the Bin's table to the live database; it is already inside myday_setup.sql.
wealth_target_amount.sql (8 Dec 2026) added one column, target_amount, to wealth_holdings on the live database; it is already inside myday_setup.sql.
wealth_sip.sql (8 Dec 2026) added three columns, sip_on / sip_amount / sip_freq, to wealth_holdings on the live database (and target_amount if it was missing); they are already inside myday_setup.sql.

All other .sql files here are old historical steps. They are already included in myday_setup.sql.
Keep them; never run them.

Whenever a table or a column is added in Supabase, add it to myday_setup.sql the same day.
