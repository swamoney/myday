# MyDay — the constitution

This app is meant to last thirty years. That single fact decides almost everything
below. Where a rule seems fussy, it is usually because something went wrong once
and this is the note that stops it going wrong again.

Written August 2026.

---


























## ND-199 · Stage 3, step a: the count-only report, count.html (18 Dec 2026, count.html NEW)

- **What it is:** a page the owner opens by its address (it is not linked from the Hub). It reads the old My Day and counts what is there, so the size and the awkward cases of the history copy are known before any copy is written. **It only reads.** The page contains no insert, update, upsert, delete or rpc call; checked by test (a stand-in database that counts every write: zero).
- **What it reads:** `entries` (in pages of 1,000, ordered by day, with a second separate count from the database to compare), `day_budgets`, and the saved home addresses in `user_prefs`. Nothing else.
- **Two outputs, kept apart on purpose.** (1) **Numbers to send:** counts and rupee totals only, with a Copy button. No name, note or text from any day is in it; checked by test. (2) **For the owner's eyes, stays on the device:** the actual unreadable boxes, the names that would become "old" types, insurance-like names, orphan notes, unreadable lists, satisfaction values out of range, dates that appear twice. Never copied by the button.
- **It reads each box exactly as the old page does** (digits, dots, plus signs and spaces only; anything else counts as nothing), and reports what the old page silently lost: boxes it could not add up (decision F), and boxes read only in part, such as "500 1000", where the old page took the first number only. The second case was not in the mapping document; the report counts it.
- **The two lists follow the old page's own rules** for office or home and for the "other" buckets, including the whole-word rule for short names ("spa" does not swallow "spare parts"). It also counts marks on "other" items that the mapping document does not cover (the old page accepts any budget section as a mark).
- **Records are counted up to 31 Oct 2026;** rows after that day are counted apart and not included in the totals.
- **WL-1:** the page carries the app lock block, unchanged.
- Checks, stand-in data only (invented days in the old shape): 17 checks on the counting rules; 23 checks in a browser at 320, 390 and 1100 wide, including 2,301 rows read in three pages, the not-signed-in case and a table that cannot be read. **Not checked:** the owner's real records; the first real run is itself the test of whether the stand-in had the right shape.

## ND-198 · Stage 2B and 2C: the new My Day's Today page, myday.html (17 Dec 2026, myday.html NEW)

A new page, built fresh from the written spec (docs/new-my-day/MyDay2-3-spec.md). **It is not linked from the Hub.** It is reached only by typing its address, for the owner's quiet trial on a real phone (stage 2C). The Hub's day card still opens the old My Day (daily.html), which is untouched.

- **What it reads and writes:** only the eleven `nd_` tables. It never reads or writes `entries` or `day_budgets`. Checked: no request to any other table.
- **Built in four slices, each tried by the owner on the stand-in project before the next:** (1) the frame and Money; (2) Due today, repeating items, Edit types, "+ new" type; (3) Hours and Night stay; (4) a past day's Money as a ledger.
- **WL-1:** the page carries the app lock block, copied unchanged from the other rooms.
- **Not in this page yet:** the Today / Summaries / Export row and Search (stage 4), statement checks (stage 5), "Past nights · N not filled" and never-miss (stage 6). They were left out rather than shown dead.
- **Saving rules that must not be loosened:**
  - A money line appears on the screen only after the database has confirmed it. A failed save says NOT saved and keeps the entry in the box. A double tap on Add saves once.
  - The amount box is strict: digits, a decimal point and + only. Commas are refused with words, because "500,1000" typed as two amounts would otherwise be read as one. Nothing is ever silently counted as nothing (the old page did that).
  - Hours and Night stay save by themselves a moment after typing stops and again on leaving the box. Text typed and not yet saved is tied to its own day; a failed save keeps the text, retries by itself, and **the page refuses to leave that day until it is saved.**
  - Each line freezes its counting answer and its budget at the moment it is saved (ND-14).
- **Repeating items, how they are decided:** an item falls due once per period (a weekday, a week, a month, three months, a year). A period is settled when a money line or a "skipped" record exists for it; until then it waits, with no end date. A missed item is saved on its own due date. To keep the daily check small for decades, `nd_settings` holds `repeat_settled`: per item, the day through which nothing waits. **That note is only a short-cut; the records decide.** Removing a repeating payment lowers the note so the period asks again.
- **Choices made in the build that the mock did not settle, accepted by the owner on 17 Dec 2026:** a confirmed due item takes the account last picked; "amount changes" is learnt after two different confirmed amounts; changing an item's rhythm ends the old item and starts a new one from that day; a new item first falls due on its first due day on or after the day it is created; Property has chips that only fill the box, which can then be typed over; "Same as yesterday" is one button, first under Property, and fills City, Property and Stayed with; a past day's ledger shows a third block, "Not counted in either", only when a People, Track or Redemption line exists, so no line is ever invisible; a past day's status says "N were due".
- **Away night (ND-16):** worked out from the home addresses in `nd_places` on that date and frozen on the day. With no home address saved, nothing is claimed. Nights saved before a home address was added are not judged afterwards.
- **Every pop-up ends the same way:** a quiet Cancel link and one small pill at the right, in the tint of the group it belongs to.
- **Checked on a stand-in database only (131 checks, a pretend calendar), at 320, 360 and 390 widths:** see the hand-over notes of the day. The owner also ran each slice on his stand-in Supabase project. **Not checked before 2C:** a real phone, its keyboard (the number keypad on an iPhone has no "+", so "500+1000" cannot be typed there: to be settled in the trial), a weak connection.
- **Before the Hub is switched (2D):** the trial entries typed on live during 2C are cleared, so the real record starts clean.
- **Found in the phone trial on the first day (17 Dec 2026), fixed the same day: a save that got NO ANSWER froze the page.** On a weak signal a request can come back with neither success nor error. The page waited for it without limit, sat on "Saving…" and never tried again, so hours typed in that moment were not saved even after the signal returned. **Why testing missed it:** the stand-in database could imitate a refusal, but not silence. It now imitates both "never arrived" and "arrived, but the answer was lost". **The rules that came out of it, not to be loosened:**
  - **Every database request has a time limit** (15 seconds). After it, the request is given up and reported as "no answer".
  - **The day row (hours, night stay) keeps trying by itself** every few seconds, and at once when the phone reports the signal is back or the page comes to the front. Sending it again is harmless: there is one row per day.
  - **A money line is given its id on the phone, before it is sent,** and is written as "write or overwrite this id". Pressing Add again after "no answer" sends the same id, so a line can never be saved twice, even when the first attempt had in fact arrived. The page also looks quietly for a line that did arrive and shows it as saved. A ticked due item is protected the same way.
  - **Loading a day has the same limit:** it says the day could not be loaded and offers Try again, instead of sitting on "Loading…".
  - **Known limit, by the owner's choice to be decided:** text typed while there is no signal lives only in the open page. If the page is closed before the signal returns, that text is lost; the browser is asked to warn before closing, but a phone does not always show it.
- **Three more look-and-feel changes from the phone trial (18 Dec 2026), each chosen from a mock:** (1) **The three headings are slim and still centred** (about 61px instead of 79): smaller name, the status line tighter, and the tick and the arrow on the middle of the row instead of the top corners. This refines ND-33; the colour bands and the centring stay. The same heading is used on today and on a past day. (2) **The past-day ledger is slim, like the old My Day ledger:** one thin line per entry with its note on the same line (cut with "…" when long; the full note shows under "Add or fix a line"), a dashed rule, small type, and the two totals in one line at the foot under a solid rule. Every line stays visible; same-type lines are deliberately NOT folded together, because a ledger checked against a statement must show each entry. (3) **Ticks are drawn, not typed.** The letter tick showed as a broken mark on the owner's phone; every tick is now a small drawing, which cannot depend on the phone's letters.
- **When the phone reports the signal is back, waiting stops at once (18 Dec 2026).** A request sent into a dead signal used to be waited out to its 15-second limit, then 6 seconds more, before the next try, so "Saved as you type." could take about 25 seconds to return. Now the "online" event gives up every waiting request immediately and sends again. On the owner's phone the red line still did not turn back while he watched; he chose to leave it, because nothing is lost: the text is kept on the phone and saved on the next opening (which he confirmed works). **Open, low priority:** see the page do this on a real phone.
- **Unsent text is also kept on the device (the owner's choice, 17 Dec 2026).** Hours and night-stay text that has not reached the database is written to the phone's own storage under `nd_unsent_<user>` and removed the moment the database has it. Closing the page with no signal therefore loses nothing: on reopening, that text is shown and sent. With this in place the page no longer refuses to leave an unsaved day; it says the text is kept and will be saved by itself. If the phone's storage is unavailable, the old refusal comes back. **Trap, accepted:** text kept this way overwrites those fields when it is finally sent, even if the same day was changed on another device in between.
- **Three look-and-feel changes from the phone trial, each chosen from a mock:** (1) moving out of Hours closes the writing box, so the six slots read as one list; the last slot says "Done" instead of "Next slot". (2) **A past day opens with all three cards folded;** the folded Money line gives the totals ("4 lines · ₹650 spent · ₹25,000 invested"); the ledger shows only on tapping Money and sits flat in the card, with a quiet "Add or fix a line" link (this replaces the boxed ledger and its dashed button; ND-43 otherwise stands). (3) **The past-day date card is as quiet as today's:** white, the same height, with the relative day in amber and a small "Back to today" link. This replaces ND-32's amber card and pill. **Trap, named to the owner and accepted:** the strong amber existed so that money is never entered on the wrong day by mistake; the date in the navy band is now the main reminder.
- **The amount box's hint is now just "₹ amount".** The owner cannot type "+" on the phone's number keypad and does not need it there; "500+1000" still works where a "+" can be typed.
- **The three headings carry a symbol and one line, no name (18 Dec 2026, phone trial; picks S3, G1, C2, each from a mock). This replaces the slim centred headings above.** Each heading is one row, 44px high: the part's symbol in a circle at the left, one line of detail, the arrow at the right. The words Money, Hours and Night stay are no longer on the headings; the row in the navy band still names each symbol.
  - **The circle is the state:** a thin ring in the part's colour = not started; a gold ring = started; solid green with a white symbol = done. There is no separate tick. Money goes green as soon as one line (or the "No money moved" tick) is saved: green on Money means "something is entered", never "complete". The dots in the navy band are unchanged.
  - **One background for all three** (cool grey-blue #eef1f8, taken from the navy), by the owner's pick C2. The parts are told apart by the symbol and its ring colour only. Accepted trade: on a finished day all three circles are the same green.
  - **The line must explain itself, because the name is gone.** Money: the two totals and no count of lines ("₹1,541 spent · ₹5,000 invested"; only the totals that are not zero); "Entered · not counted" when the day has only lines that count in neither total (never "₹0 spent" on a day with entries); "No money moved" when the tick is set; "No money entered yet" today, "No money entered" on a past day. Due and missed counts still follow on today. Hours: "N of 6 slots". Night stay: "Night stay not filled"; "<city> · not finished"; when done and folded "<city> · <stayed with> · <word> NN%"; when done and open only "Night stay · done", because the card below already says it. A day that could not be loaded says "Not loaded" on all three, never an empty-day line.
  - A long line is cut with "…" on one row; it never wraps.
- **A past day opens the parts that have something (18 Dec 2026, owner's pick B from a mock):** on any day but today, Money opens if it has a line or the no-money tick, Hours if any slot is filled, Night stay if all four answers are filled; an empty part stays folded. Hours on a past day reads as a list with no slot open for writing; a tap on a slot opens it. Today is unchanged: Money open, the other two folded.
- Checks after these two changes, stand-in database only: 131 checks pass; widths 320, 360 and 390 clean. Not checked on a real phone before hand-over.
- **Two more picks the same day (18 Dec 2026), each from a mock.** (1) **The heading line is underlined in the part's own colour** (U3: rose for Money, sand for Hours, lilac for Night stay). Since all three headings share one background, this line is what gives each part its colour back; do not make it one colour. Accepted: a full underline can read as a link; the whole row is the tap target anyway. (2) **No dots in the navy row** (D2): the symbol itself turns green when the part is done and gold when it is started, the same rule as the heading circles. Known clash, accepted: the part you are on is written in gold, so a started part you are standing on shows a gold symbol either way.
- **"Back to today" has a symbol and no underline (18 Dec 2026, pick B2 from a mock):** a small double arrow pointing forward sits before the words, because today lies ahead of a past day. Without the underline the symbol is the sign that it can be tapped; do not remove both.
- **Print (18 Dec 2026, picks P1 + W2 from a mock).** A quiet "Print / PDF" link sits at the foot of the page, under a thin rule, as in the other rooms. Paper shows the page as it stands, with its colours and with each part open or folded as it was, as a reading copy:
  - While printing, Money is drawn as the ledger (also today), Hours as a list with empty slots left blank, Night stay as its card (an unfinished night shows only what is filled). No entry box, chip, button, arrow, Hub link, navy row or "Back to today" is printed. The date card shows the date only, with no "Today" or "Yesterday": those words go stale on paper.
  - Printing changes and saves nothing, except that Hours text typed a moment before is sent to the database first, as on leaving the box. The page comes back exactly as it was when the print box closes.
  - Printing from the browser's own menu gives the same copy. A browser that never reports that printing ended: the first touch brings the page back (that one touch does nothing else).
  - The PDF is named "My Day · <the date>". A day that is still loading or failed to load is not printed; the page says so.
  - Known limits: a folded part prints folded, by the owner's "as on screen" rule; some browsers drop background colours unless "Background graphics" is ticked; a long day can break across two sheets between lines.
- Checks after B2 and Print, stand-in database only: 149 checks pass (18 new for Print and the link); widths 320, 360 and 390 clean. Not checked: printing from a real phone or onto real paper.
- **Today's Money has more colour, and only where it means something (18 Dec 2026, picks B2 + E1 from mocks; today's entry screen only, past days are a ledger and are untouched).**
  - **An empty group:** its symbol sits on the group's own pale colour (E1). No tint on the row, no amount.
  - **A group with entries:** solid symbol, a light tint that fades out by mid-row, the name in the group's colour, and the group's amount small at the right edge (B2). The line under the name then gives only the count ("2 lines").
  - **A group standing open** keeps the amount under the name ("2 lines · ₹264"), because "Edit types" sits at the right there.
  - **The totals stay at the foot** (the owner refused totals on top), in one quiet line with Expenses in red and Investments in green, the same line as under a past day's ledger. Small lettering by the owner's wish; nothing under 12px.
  - Rule to keep: colour on a row means "entered today". Do not give empty groups a tint or a coloured name; that was offered (E2) and not picked.
- Checks after B2 + E1, stand-in database only: 154 checks pass; widths 320, 360 and 390 clean, also with amounts in lakhs. Not checked on a real phone before hand-over.
- **Less gold (18 Dec 2026, picks H1 + S2 from a mock).** (1) **The six-part gold line at the top of Hours is removed** (H1): the heading's count and its circle already say how many slots are filled. (2) **The "How was the day?" slider and the bar on the stay card take the colour of the answer** (S2): warm orange up to 40 (Tough, Hard), gold up to 60 (OK), green above (Good, Great); grey before it is set. The stored value is still the number 0 to 100. The small gold marks under slot times and sub-headings stay.
- Checks after H1 + S2, stand-in database only: 154 checks pass; widths 320, 360 and 390 clean.
- **Design audit of the built page (18 Dec 2026): twelve screens measured for lettering size, contrast and tap size; eight findings, seven acted on the same day.**
  - **Pale lettering is one step darker** (fixes 1, 2, 8): hints ("tap to add", "tap to write"), the group word beside a line, "Saved as you type", notes in the ledger, the ✕ that removes a line, and the Morning and Evening slot colours. Every piece of lettering on the twelve screens now has contrast of at least 4.5 against its background. Rule: no lettering below 4.5; do not make hints paler to look quiet.
  - **A past day's Hours reads as the filled slots only** (fix 3), with one quiet line "N empty · add" that brings all six back with the first empty one open. "Slept through the night" is not offered in the reading view. A past day with no slot filled, opened by hand, shows all six.
  - **"Done" after "Add or fix a line" is a small navy pill at the right** (G2), as on every pop-up; the dashed sand box is gone.
  - **Links carry a symbol and no underline** (L1): "Add or fix a line" (pencil), "Slept through the night" (moon), "N empty · add" (pencil), as "Back to today" already did. The underline now belongs to the three headings only.
  - **An open group, and the Hours slot being written, wear a soft ring in their own colour** (R2), not gold. Gold is left with two meanings only: "started" and "you are here".
  - Parked by the owner: Spend's 19 type chips push the amount box a long way down (finding 7); "most used first" is the idea for later.
  - Not re-inspected in this audit: the type editor pop-up, the Due today panel, the waiting list, the home addresses box.
- Checks after the audit changes, stand-in database only: 169 checks pass (15 new); widths 320, 360 and 390 clean; the contrast walk over twelve screens finds nothing below 4.5. Not checked on a real phone before hand-over.
- **The four screens the audit had not reached were inspected the same day (type editor, Due today panel, waiting list, home addresses box): no fault, five small mismatches with the day's decisions, all closed (picks A1, B1, D1 from a mock; C and E plain fixes).**
  - **A1 · No underlined links are left anywhere on the page.** "+ repeating item", "Up", "Down", "Remove" (bin symbol), "Skip" (skip symbol), "Manage home addresses" (its sun symbol), and the quiet "Cancel" / "Close" at the foot of every pop-up are plain, without underline. The underline belongs to the three headings only.
  - **B1 · Home addresses are lilac, the Night stay colour:** the card's edge and tint, "+ Add a home address", the home chip in Night stay and "Manage home addresses". The green "Current" tag stays. No sand-yellow block is left on the page.
  - **C · In the type editor, a "every 3 months" or "every year" item takes two tidy rows:** the rhythm and the stop button on the first, month and day together on the second. Monthly, weekly and weekday items stay on one row.
  - **D1 · The Money heading no longer writes "N due today" or "N missed":** the orange badge beside it carries the count and opens the waiting list; its spoken label keeps the split ("3 waiting: 1 due today, 2 missed"). The line was being cut off on a phone when both were shown. On a past day, "N were due" is still written, because that is about the day and the badge is not.
  - **E · A slider that has not been set shows an empty track** under "Slide to set"; it fills, in the colour of the answer, at the first touch.
- Checks after these five, stand-in database only: 186 checks pass (17 new, at 320 and 390 wide); widths 320, 360 and 390 clean; contrast walk clean on all screens (the only pale item is the greyed-out "Up" on the first type, which cannot be used). Not checked on a real phone before hand-over.
- **A night copied from the old My Day counts as done with whatever it has (18 Dec 2026, pick O1 from a mock; built before the copy so it is ready).** The count-only report showed 2,780 of 2,853 old nights without all four answers, mostly the address and the day's score alone. On a day whose row is marked `source = 'old'`, a night with any answer opens as a card showing only the rows that exist (no empty city title, no empty company row), with the green circle; the folded line gives what it has ("Flat 12, Baner · Good 78%"). It never says "not finished". The pencil still opens the form; an answer added later is saved and the day stays an old day. **A day entered in this page keeps the rule: all four answers, or "not finished".** An old day with no night answer at all says "Night stay not filled".
- Checks after O1, stand-in database only: 196 checks pass (10 new); widths 320, 360 and 390 clean. No old day exists on live yet, so nothing changes there until the history copy.

## ND-197 · Stage 2A: the new My Day's eleven tables created on the live database, empty (17 Dec 2026, sql/nd_setup.sql v2, sql/myday_setup.sql, sql/nd_undo_if_empty.sql NEW, tables.js, audit.html, index.html, sql/readme.txt)

No page reads or writes the new tables yet. The old My Day is untouched.

- **Stage 2 was split into four steps, each with its own gate and the owner's GO:** 2A tables on live (this entry); 2B the new Today page built and tried on the stand-in project only; 2C a quiet trial on live at its own address, not linked from the Hub; 2D the switch of the Hub's day card. **The owner chose that 2D comes only after the history copy (stage 3) and Summaries, Search and Export (stage 4)**, so he moves once, into a page complete enough to live in. Until 2D the old My Day stays his daily page. Trial entries typed on live during 2C are cleared before 2D.
- **`sql/nd_setup.sql` version 2:** the same eleven tables as version 1; only the heading changed. Folded into `sql/myday_setup.sql` the same day (34 tables there now). Keep the two texts the same.
- **`optional` removed** from the eleven `nd_` lines of `tables.js`. A new My Day table that goes missing is now reported loudly by the backup and the audit.
- **`sql/nd_undo_if_empty.sql`:** removes the eleven tables only if every one is empty; one row anywhere and it stops. If it is ever used, put `optional` back in `tables.js`.
- **If a column has to change while the page is built (2B):** the tables on live are empty until 2C, so the change is made by a small added SQL file, written into both setup files the same day. After 2C starts, columns are only ever added, never renamed or removed.
- **A lesson from closing stage 1 (the audit page said FAIL on live, wrongly):** a count-only request to the database carries no reply text. For a table that does not exist the database client hands back *no error and no count*, not an error. `audit.html` read that blank as a count and reported COUNT MISMATCH on the eleven tables not yet created; the data and the backup were right. The page now asks again with an ordinary read when a count comes back blank: a missing optional table says NOT CREATED YET, a missing required table says so loudly. **Why testing missed it:** the stand-in database answered that case with an error message, which the real one does not, and on the owner's stand-in project the tables existed. **The rule:** when the stand-in database imitates a failure, it must imitate what the real client returns, and every "table is missing" path is tried once against a real project before it is trusted.
- **Checked on a stand-in database only, before the owner's run:** see the hand-over note of the day. The live run is the owner's, with a backup and an audit PASS before and an audit after.

## ND-185 · One list of tables, in tables.js; the new My Day's tables made known to backup, restore and audit (17 Dec 2026, tables.js NEW, note-editor.js, restore.html, audit.html, index.html, sql/nd_setup.sql NEW, sql/readme.txt). PERMANENT RULE

Stage 1 of the new My Day (the safety net). No new data exists yet and the old My Day is untouched.

- **The rule:** every table the app writes to is named ONCE, in `tables.js`. The Hub's complete backup, `restore.html` and `audit.html` all read that file. Before this, each kept its own copy, and twice a table was added to the app but not to a copy (see AUD-1 and section 6 below).
- **To add a table:** add one line to `tables.js`, in the order it must be restored. Nothing else to edit.
- **The frozen safety net:** each of the three places still carries the 23 table names as they stood on 17 Dec 2026. It is used only if `tables.js` fails to load, and then the page says so loudly, because the new My Day's tables are not in that short list. Never add a table to those built-in lists.
- **`optional`:** the eleven new My Day tables (`nd_types`, `nd_people`, `nd_places`, `nd_paid_by`, `nd_repeats`, `nd_repeat_log`, `nd_budgets`, `nd_settings`, `nd_days`, `nd_lines`, `nd_checks`) are marked `optional: true`, because they do not exist on the live database until stage 2. A missing optional table is skipped quietly and listed in the backup file under `not_created`. **Remove the word `optional` from each line once the table exists on the live database**, so a table that later goes missing is reported, not skipped.
- **A table that is NOT optional and is missing** is now reported in plain words ("THIS TABLE IS MISSING FROM THE DATABASE"). Before, the message depended on the wording of the database's error.
- **Paging:** the new tables are read in pages sorted by `id`, which never repeats. Sorting by `created_at` would not be safe for them: the one-time copy of the old history creates thousands of rows in the same instant, and rows with equal sort values can be skipped or doubled between pages.
- **`sql/nd_setup.sql`** builds the eleven tables with their locks. Version 1 is for the stand-in (test) project only. It is run on the live project in stage 2, on GO, and folded into `myday_setup.sql` the same day.
- **Checked on a stand-in database (an in-memory copy, not Supabase):** a backup of 34 tables and 21,349 rows, 12,500 of them money lines created in the same instant, came out complete with no row doubled; restored into an empty database under another account it matched row for row; the audit page gave MATCH on all 34; with the eleven new tables absent the backup raised no warning and listed them under `not_created`, and the audit gave MATCH on 23 and NOT CREATED YET on 11; an older table made to vanish was reported loudly; with `tables.js` blocked all three pages kept working on the 23 and said so. The 23 older tables came out the same as before the change. **Not checked:** a real Supabase project; that is the owner's stand-in project.
- **Grants written into the setup files (same day):** a new Supabase project now asks whether new tables are opened to the app automatically. `myday_setup.sql` relied on that box being ticked and held no grant of its own, so a rebuild with the box unticked would have been refused on every table. Both `myday_setup.sql` and `nd_setup.sql` now end with their own grants, copying what the automatic grant does on the live project (the `anon` and `authenticated` roles may read and write; the row rules still show each row only to its owner). Nothing was run on the live project.
- **Known weak spot, not changed here:** when the database rejects a sort column, the backup retries that table unsorted in one read, which the database caps at 1,000 rows. It applies only to a table whose sort column is wrong, and none is today.

## ND-0 · The new My Day: the written design (17 Dec 2026, documents only; approved by the owner the same day)

Three documents, kept in `docs/new-my-day/`, are part of this constitution:

1. `MyDay2-1-old-to-new-mapping.md`: where each of the old `entries` table's 49 columns goes when the history is copied once, and how the copy is proved right month by month.
2. `MyDay2-2-new-tables.md`: the eleven new tables in plain words, and the six rules behind them (one amount one row; lines point to a type; the counting answer is frozen on the line; a bin; every row says where it came from; no bank identity is stored).
3. `MyDay2-3-spec.md`: the 144 rules `ND-1` to `ND-196` locked in the mock.

The roadmap has eight stages (0 write it down, 1 safety net, 2 Today goes live, 3 history copied, 4 Summaries Search Export, 5 statement checks, 6 never-miss, 7 old My Day retired). Each ends with a gate and the owner's GO. **The old `entries` and `day_budgets` tables are never changed or deleted.** Everything is tested on a stand-in database first.

## CG-21 · Audit of the Hub: one bug fixed, leftovers removed (10 Dec 2026, index.html only)
- BUG fixed: "is today's entry written?" asked by world time while My Day files an entry under the device's own day. So from midnight to 5:30 am the day card said WRITE TODAY / ENTRY NOT YET WRITTEN even right after writing. Proved with the clock set to 01:30 am India time: the old page missed the entry, the new one sees it.
- One "today" now: the day in India, worked out once and used by every lookup on the Hub (the entry, this morning's picks, the Bucket List line). The two separate copies of that sum (BKT-era `ist`, AUD-BD1 `tin`) are gone.
- Removed (CG-6): 19 comment lines that headed style rules deleted long ago (Daily banner, Wisdom, Inner Life, the old footer and others) and the blank runs around them; three ids nothing reads (`hubDay`, `dayMonths`, `yearRing`); a second, separate way of counting books (it now uses the same one-line counter as podcasts, movies and learnings). 32 lines, about 1.5 KB. The style rules themselves are identical once comments are ignored.
- Clean, nothing to do: no unused functions or variables, no duplicate names, no style class or id that is never used (the `n2` / `n4` / `n5` grid classes are built while the page runs), every figure the Hub loads is shown, every text put on the page is escaped, version labels match on every page.
- Noted, not changed: 15 places catch an error and say nothing (most are deliberate, e.g. private-browsing storage) - if the Hub ever shows blanks with no message, look there first; 12 palette names in `:root` are unused but kept, as in My Library (CG-18); "album copied this month" still compares months in world time (wrong only in the first 5.5 hours of a month); `data-t5k` / `data-t5r` on the Today's five cards are read by the tests only.
- Not exercised in this audit: the Keep strip's backup, album copy and sweep, and the app lock. They were read, not run.
- Checked: testH6 (5 checks, new) plus 151 earlier Hub checks; six before / after pictures (computer and two phone widths, folded and open) identical.

## WL-8 · My Wealth: one date, "Updated", on the Hub and on the dark card (10 Dec 2026, wealth.html, index.html)
- Before: the Hub said "LAST SNAPSHOT DEC" (month only); My Wealth's dark card showed today's date, which said nothing about the data.
- What a "snapshot" is, so nobody re-invents it: nobody takes one. Every add or edit of an investment quietly saves a dated copy of that holding (`wealth_snapshots`); "See history" is drawn from those copies. So the last snapshot date already WAS the last day something was added or edited. A second, separate "last updated" date would have been the same fact under another name.
- Now, one date and one word on both screens: Hub "UPDATED 8 DEC 2026" (always the full date); dark card "Updated 08 Dec 2026 · $1 = ..." in place of today's date. Nothing added yet: the Hub says NOTHING ADDED YET and the card shows only the rate.
- What moves it: adding, editing or removing an investment. A removal leaves no dated copy, so it is stamped in the settings (`user_prefs.prefs.wealth_touched`, written read-merge-write so no other setting is lost). The date shown is the later of the newest dated copy and that stamp.
- What does not: reordering the list; setting the dollar rate (it keeps its own "set" date beside it).
- India time: My Wealth's day is now the day in India (it was world time), so a late-night entry and its dated copy carry the right date.
- Unchanged: "See history" and its chart. No database step.
- Checked by testW8 (20 checks, computer and phone) and testH5 (53).

## CG-20 · My Why: style rules that name things found nowhere (10 Dec 2026, why.html only)
- 55 style rules deleted (3,755 bytes, 30 lines), each naming a class that appears nowhere in the page, its inner template or the shared files: `.bk2` (19 rules), `.addrow`, `.card-body`, `.ci-table`, `.cl-chip`, `.dc-card`, `.dpt-add`, `.dpt-ask`, `.fr-body`, `.ix-X2`, `.kf-e`, `.lib-hero`, `.mm-hand`, `.mm2-card`, `.mm2-pboxes`, `.mo-t`, `.ms-x`, `.p-ln`, `.p-sbody`, `.pcard`, `.pl-tb`, `.pp-addrow`, `.pp-fold`, `.pp-gh`, `.pp-to`, `.pw-in`, `.rm-ft`, `.rm-tools`, `.s-where`, `.spine-card`, `.tk-back`, `.tk-chips`, `.tk-del`, `.tk-gaps`, `.tk-plus`, `.tk-st`, `.tp-er`, `.tp-r`, `.tpsum`, `.tw-board`.
- Only the style blocks changed; everything outside them is byte-for-byte the same.
- Kept on purpose: classes that live inside saved notes (`at-`, `mdf-`, `md-`, `ne-`, `rc-`); 12 names whose first part is joined to something in the code (`dct-`, `pr-`, `w-`), since they may be built while the page runs; 16 names that appear in the code but are never visibly added (cannot be proved dead).
- Not attempted, as in CG-18: rules whose every class exists but may never meet in that combination.
- Checked: 72 pictures of nine rooms and their first pages, computer and phone, two sets of test data - no difference beyond the page's own moving parts (the same few pixels differ between two runs of the unchanged page); 156 Bucket List and Decision checks pass.

## T5-IST1 · Today's three and Today's five change at midnight in India (10 Dec 2026, recall.js; labels in index.html, favourites.html)
- Before: the shared recall file took the day from world time, so the day's cards changed at 5:30 am, not midnight. Found in the AUD-BD1 audit.
- Now: the day is the day in India (`today()` in recall.js). Everything that file dates follows: which cards are drawn, "recalled today", the shuffle count.
- No redraw on the day of the change: during the day both clocks give the same date.
- CG-14: `recall.js` is labelled 20261210e on the Hub and My Library.

## BKT-8 · Two dates, each with one meaning: WHEN IT HAPPENS and DECIDE BY (10 Dec 2026, why.html, note-editor.js, sql; pick M2). PERMANENT RULE
- The fault (audit finding A1): an item had one date and every stage read it differently. A Bucket List item's planned date became "DECIDE BY" with one tap on Save, because the step box opened pre-filled; a decision's "to happen by" became "decide by" on going back.
- The rule: a date never changes meaning. `target_on` = WHEN IT HAPPENS (Bucket List: planned for / to happen by; a decided decision: to happen by). `decide_on` (new column) = DECIDE BY (a decision being thought through; a Bucket List item in Making up my mind).
- Each stage shows its own date (`dcDue_`); the other is kept underneath, never dropped, never re-read. So: the Making-up-my-mind box opens empty or on the earlier deadline, never on the plan; the Yes box opens on the plan, never on the deadline; going back brings the old deadline back.
- Edit: a Bucket List item in Making up my mind shows both boxes (Decide by, Planned for). A decision's one date box edits "Decide by" while thinking and "To happen by" once decided. New decision: its date is a decide-by. New Bucket List item: its date is when it happens. Imported decisions: an open one gets a decide-by, a past one keeps its target.
- The Hub is unchanged: its line reads only On the way items, whose date was always "when it happens".
- Database: `sql/why_decide_on.sql`, run once BEFORE these files go up. It adds the column and moves the date of every still-open item (which meant "decide by") into it; safe to run twice. Tried on a real Postgres with every kind of row. `sql/myday_setup.sql` carries the column for a new project. After restoring a backup older than 10 Dec 2026, run the one statement at the foot of that file.
- If the files go up before the SQL: nothing breaks on reading; a save that needs the new column says "The database needs its one-line update first".
- Checked by testW65 (50 checks, computer and phone) and testW61 (64).

## AUD-BD1 · Audit of the Bucket List and Decisions: fixes and tidy-ups (10 Dec 2026, why.html, index.html, restore.html, note-editor.js)
- Method: every stage change of one item of each kind walked on a stand-in database (20 steps), plus a read of the code. Clean: the two rooms never mix; a row with no kind label is a decision; delete goes through the Bin; no duplicate function names.
- India time: the Hub's Bucket List line took "today" from world time, so between midnight and 5:30 am TODAY / WAS DUE ran a day behind. It now uses the day in India. Same for two month checks in My Why (month-only "late", the default month of "It happened").
- The Bin shows the label saved on the day of deletion; an item binned before BKT-2 carried the old word. It is now read in today's words. Lesson: the guard (BKT-4) reads code, not saved data - a label that is SAVED must be translated where it is shown.
- Stars belong to something lived / happened. Undo lived, Let it go, Bring it back (Bucket List) and Undo, Walk away, Bring it back (Decision) now clear the stars; before, only the line about why was cleared.
- Removed (CG-6): the old one-row journey strip (about 25 lines that could never run), its tap handler, its helper `dcDreamStateSet_`, and 16 style rules for `.dc-jseg`.
- Noted, not changed: "not decided yet" is saved as `open` (a new item) or `desk` (one sent back). Nothing reads the difference; both mean the same. Do not build anything that depends on which one it is.
- The restore page's label for the table now reads "My Why - decisions and Bucket List". The backup read-out prints a still-open item's decide-by date. CG-14: `note-editor.js` is 20261210b on My Why, My Library and the Hub.
- Not covered: a dead-style sweep of all of My Why (never done; a separate job); photos, the thinking board and the spreadsheet import were not exercised. Also seen, outside this area and left alone: Today's five takes its day from world time, so it changes at 5:30 am, not midnight.

## T5-EQ1 · Today's five: every podcast and every movie gets an equal chance (10 Dec 2026, recall.js; labels in index.html, favourites.html; pick P1)
- Before: for the podcast card and the movie card every saved LINE had an equal chance, so the podcast or movie with the most lines supplied the card nearly every day.
- Now, as books already do (T5-RH1): a podcast (or movie) is picked first, each with an equal chance; then one line from inside it. The "not shown recently" memory still applies first.
- Measured on a made-up set of three podcasts with 60, 5 and 3 lines over 3,000 days: before 89% / 7% / 4%; after 33% / 33% / 34%.
- Trap accepted: a podcast with very few lines shows those lines more often.
- The old pick-any-line helper (`anyOf`) had no other use and is deleted (CG-6). CG-14: `recall.js` is labelled 20261210d on the Hub and My Library.

## BKT-7 · The Hub's Bucket List line: a passed date stays, as WAS DUE (10 Dec 2026, index.html only; pick D1)
- Before: an On the way item dropped off the Hub the day after its date, so a slipped commitment vanished.
- Now: the line takes the On the way item with the EARLIEST date, passed or not. A passed one reads "BUCKET LIST · WAS DUE 22 MAR 2027 · name", the date part in rust (month-only: "WAS DUE MAR 2027"). So an overdue item shows ahead of an upcoming one until it is dealt with.
- Late means: an exact day before today; a month-only item once its month is over. Same test as My Why's own WAS DUE (BKT-3).
- It leaves the line when the item is ticked off as lived, given a new date, or let go.
- Still one row always; only the name is cut. Checked by testH5 (51 checks).

## BKP-1 · The Hub's backup words: a nudge only when overdue (10 Dec 2026, index.html only; pick B2)
- Before: "BACKED UP nD AGO" sat on the Bucket List row every day and cut the item's name short.
- Now: nothing on that row while the last backup is under 7 days old. From the 7th day it shows "BACK UP · 9D" in rust, linking to the Keep strip. The Keep strip at the bottom still always says "BACKED UP nD AGO".
- Never backed up at all: no nudge on the row (as before); the Keep strip is the place for the first backup.
- A date for a Decision on the Hub was mocked the same day (C1-C3) and not taken: the Hub shows no decision date, by choice.
- Checked by testH5 (49 checks): 0, 3 and 6 days show nothing; 7 and 9 days show the nudge on the same row, inside the screen.

## BKT-6 · The Hub's Bucket List line: only what is ON THE WAY, with its full date (10 Dec 2026, index.html only; picks R1 + W1)
- Why: the line took the nearest date of any stage, so a "Making up my mind" item with a decide-by date could take it, though nothing was happening.
- R1: the line shows only Bucket List items that are ON THE WAY (said yes to), the nearest one by its "to happen by" date. Someday and Making-up-my-mind items never take the line. Nothing on the way with a date: no line.
- W1: the date is always in full - "22 MAR 2027" (TODAY on the day); a month-only item reads "MAR 2027" (BKT-3). The earlier "year only when a year away" rule is gone.
- Unchanged: one row always, only the name is cut; a month-only item stays through its month; an exact day drops off once it has passed (an overdue line was offered and not chosen).
- Checked by testH5 (42 checks): a nearer Someday item and a nearer Making-up-my-mind item are both ignored.

## BKT-5 · Step boxes take an exact date too; the backup read-out reads a month as a month (10 Dec 2026, why.html, note-editor.js; labels in index.html, favourites.html)
- The three step boxes on a Bucket List item's page that set its date (Making up my mind, Yes I'm doing it, A new date) now carry the same EXACT DATE / MONTH ONLY buttons as Edit (BKT-3). Each opens on what the item already has; an item with no date opens on EXACT DATE. "A new month" is retitled "A new date". The "It happened" box stays a month.
- A tap on "I took my time / I went with my gut" in a step box no longer wipes the date already typed.
- The same-month keep from BKT-3 is removed: the box itself now says exact or month, so what is chosen is what is saved.
- Backup read-out (`note-editor.js`): a Bucket List date stored as the 1st prints as the month ("by Mar 2028"), not as "1 Mar 2028". Decisions are unchanged.
- CG-14: `note-editor.js` is labelled 20261210a on My Why, My Library and the Hub.
- Checked by testW61 (64 checks, computer and phone).

## BKT-4 · THE GUARD for BKT-1: run before every delivery, for good (10 Dec 2026). PERMANENT RULE
- What it protects: (A) the word "dream" never reaches the screen - only DECISION and BUCKET LIST do; (B) the Hub never counts decisions and Bucket List items together; (C) the Hub's Bucket List line asks only for Bucket List items.
- How: the small script below reads every page and script in the folder. It ignores comments, names inside the code (`dcIsDream_`, `dream` as a variable) and the storage label (`kind = 'dream'`, the room key `dreams`), and reports every other "dream" with its file and line. Each occurrence is judged on its own.
- The rule for whoever builds next (a person or Claude): run it on the complete set of files before handing anything over; a build that makes it report anything is not delivered. If ordinary English ever needs the word, reword the sentence - do not add an exception.
- Proven to bite on 10 Dec 2026: with the word planted in a button, an empty-list line, the Bin label, a Lenses text and the Hub line, and with one figure counting all rows, it reported all seven.
- It lives here because the test files are not part of the app: save the block as `bktguard.py` and run `python3 bktguard.py <folder>`.

```python
#!/usr/bin/env python3
"""BKT-4 guard (DESIGN.md). Usage: python3 bktguard.py <folder with the app's files>
Fails (exit 1) when
  A. the word "dream" could reach the screen: it appears in any page or script outside comments, code names and the storage label; or
  B. the Hub counts decisions without first leaving out Bucket List items; or
  C. the Hub's Bucket List line no longer asks only for kind 'dream'."""
import re, sys, glob, os
root = sys.argv[1] if len(sys.argv) > 1 else '.'
bad = []
# code names and the storage label - never shown: dcIsDream_, dcDreamPending_, dreamRoom, `dream` as a variable, kind 'dream', the room key 'dreams', CSS class names
OKS = re.compile(r"""dcIsDream_|dcDream\w+|dreamRoom|m3-dreams|[.#][\w-]*dream[\w-]*\s*[{,:.>\[ ]|['"]dreams?['"]|sec=dreams|data-(?:sec|kind|k)=\\?["']dreams?|\bdreams\s*:|(?<![\w'"-])dream(?![\w'"-])\s*(?:[?=&|),;:.]|$)|[!(]\s*dream\b|\b(?:const|let|var)\s+dream\b""")
for p in sorted(glob.glob(os.path.join(root, '*.html')) + glob.glob(os.path.join(root, '*.js'))):
    txt = open(p, encoding='utf-8').read()
    keep = lambda m: re.sub(r'[^\n]', '', m.group(0))   # comments go, line numbers stay
    txt = re.sub(r'/\*.*?\*/', keep, txt, flags=re.S); txt = re.sub(r'<!--.*?-->', keep, txt, flags=re.S)
    for n, line in enumerate(txt.split('\n'), 1):
        c = re.sub(r'(^|[\s;{})])//.*$', r'\1', line)
        spans = [x.span() for x in OKS.finditer(c)]   # each occurrence is judged on its own, never excused by a neighbour
        for m in re.finditer(r'(?i)dream', c):
            if not any(a <= m.start() and m.end() <= b for a, b in spans):
                bad.append('A  %s:%d  ...%s...' % (os.path.basename(p), n, c[max(0, m.start() - 30):m.end() + 30].strip()))
hub = open(os.path.join(root, 'index.html'), encoding='utf-8').read()
if not re.search(r"const dec = dc \? \(dc\.data \|\| \[\]\)\.filter\(r => r\.kind !== 'dream'\)", hub): bad.append('B  index.html: decisions are no longer filtered apart from the Bucket List before counting')
if re.search(r"v\.(pending|living)\s*=\s*dc\b", hub): bad.append('B  index.html: a figure counts straight from all rows')
if not re.search(r"const bk = [^\n]*\.eq\('kind', 'dream'\)", hub) or 'v.bucket = b ?' not in hub: bad.append("C  index.html: the Bucket List line does not ask for kind 'dream' only")
print('\n'.join(bad) if bad else 'BKT-4 guard: clean'); sys.exit(1 if bad else 0)
```

## BKT-3 · A Bucket List date is an exact day or a month (10 Dec 2026, why.html, index.html; pick D2)
- Why: an item kept only a month; the page said "PLANNED FOR JAN 2027" while the Hub invented a day and said "1 JAN".
- The rule: each Bucket List item's date (planned for / decide by / to happen by) is EXACT DATE or MONTH ONLY, chosen with two small buttons above the date box in the add form and in Edit. A new item starts on EXACT DATE; every item that existed before this build is MONTH ONLY.
- Storage, no new column: `target_on` holds the full date; the 1st of a month means "month only". So an exact date on the 1st cannot be kept - it reads as month only. Accepted.
- Shown the same everywhere (`dmWhen_`): exact = "14 JAN 2027" (seal: 14 JAN, the year under it on a someday item); month only = "JAN 2027" (seal: JAN '27). The Hub line follows: exact = "14 JAN" (year added when a year or more away, TODAY on the day); month only = "JAN 2027".
- The pill (`dmUntil_`): an exact day counts in days for ten weeks; a month-only item inside its own month says THIS MONTH (before, it said WAS DUE from the 2nd). An exact "to happen by" is late the day after; a month-only one after its month.
- The Hub keeps a month-only item on the line through its whole month, an exact day until it passes.
- The step boxes on an item's page (making up my mind / yes I'm doing it / new date) still ask a month; if the month matches an exact day already set, the exact day is kept.
- Unchanged: decided / lived / let-go dates stay month-only; decisions keep their plain full date. The backup's read-out (note-editor.js) prints the stored date, so a month-only item reads as the 1st there.
- Checked by testW60 (48 checks) and testH5 (42 checks).

## BKT-2 · My Why and My Library: the word "dream" is off the screen (10 Dec 2026, why.html, favourites.html; picks T1-B, T2-B, T3-C, T4-B, T5-B)
- The rule (from BKT-1): on screen only two words, DECISION and BUCKET LIST. This build removes "dream" from every label, button, message, stamp and backup description in My Why, and from two Lenses texts in My Library.
- Wordings: New item · search Bucket List · New on my Bucket List · Add to Bucket List · Edit this Bucket List item · What I want to live · Remove from Bucket List · Put it back on the list · Ticked off (message on living one) · "nothing on the list yet" · "nothing ticked off yet". The add form's choice reads DECISION / BUCKET LIST, both without "A" (T4-B).
- Counts: beside Lived "n TICKED OFF" (T5-B, never "n LIVED", which would repeat the heading); beside Let go "n ITEM(S)".
- The round seal (T2-B): BUCKET LIST on one line, set a little smaller than the seal's other top lines (`.sl-bkt`). The rectangular stamp (T3-C): three lines, BUCKET / LIST / SOMEDAY (`dcStampSvg_` takes an optional line above).
- Backup: the file inside the zip is now `bucket-list-and-decisions.json`. Older backups keep the old name; nothing reads the file by name.
- T1-B ("On my Bucket List" as an item page's heading) was NOT built: that heading belonged to an old plain print sheet that could no longer be reached. The sheet was deleted (CG-6) instead of reworded.
- Unchanged on purpose: the storage label `kind = 'dream'`, the room's address `?sec=dreams`, and names inside the code. None is ever shown.
- Checked by testW59 (42 checks, computer and phone): no visible text, placeholder or label in either room, on an item's page, in Edit or in the add form contains "dream".

## BKT-1 · Decision and Bucket List are two things, never mixed (10 Dec 2026, index.html; picks A + V2-D). PERMANENT RULE
- The two words: a DECISION is a choice to make (its date means "decide by", and once made, "to happen by"). A BUCKET LIST item is something to live (its date means "happens on"). On screen only these two words are used; "dream" is retired as a word (My Why still shows it in about 20 places - that sweep is the next build, each wording approved first).
- Storage, for whoever reads the code later: both are rows of `why_decisions`; the hidden label `kind = 'dream'` marks a Bucket List item. The label is never shown and is left as it is.
- Never counted together. On the Hub: the figures under My Why (FOR TODAY · IN PROGRESS · PENDING) count decisions only; the knock line under the day card shows the Bucket List only. Before this build IN PROGRESS and PENDING counted both, and the knock called a Bucket List item "DECIDE BY".
- The knock (V2-D): BUCKET LIST · date · name, for the nearest Bucket List item dated today or later (not ones already lived). "TODAY" on the day; the year is added only when it is a year or more away. It links to the Bucket List room. Always one row: the label and date show in full, only the name is cut with three dots.
- Removed with their code (CG-6): the "DECIDE BY" knock, the "DAYS TO DREAM" figure (HF-1). No decision date is shown on the Hub any more.
- Lesson, again: check a DESIGN code is free before building with it (BL-1 was taken; this is BKT-1).

## HF-1 · The Hub's doors show small figures (10 Dec 2026, index.html only; pick M2)
- My Why and My Library no longer carry a line of words. Each shows small figures: a number with its word under it, all on one line, phone included.
- My Why: FOR TODAY (today's picks still open; "0 ALL DONE TODAY" when none are left; not shown on a day with no picks; still its own link to My Priority) · IN PROGRESS (not shown at zero) · PENDING · DAYS TO DREAM (the nearest dated dream; "TODAY · DREAM DAY" on the day; no figure when no dream has a date - "NO DREAM PLANNED" is gone).
- My Library: BOOKS · PODCASTS · MOVIES · LEARNINGS. Each counts everything in that room, archived included (as BOOKS always did).
- Removed with their code (CG-6): "LAST WROTE" under My Why (and its read of the inner-life entries), "n WISDOM PAGES" and "LAST KEPT" on My Library, "<MONTH>'S DUE" on My Wealth, the gold "FOR TODAY" pill, `_dayWord`.
- My Wealth keeps its one line: LAST SNAPSHOT <MONTH>, or NO SNAPSHOT YET.

## T5-J1 · Landing on a Today's five line: a glow that fades, not a tab that stays (10 Dec 2026, favourites.html only; pick J1, replacing J2 the same day)
- The page still slides to the very line (T5-J2's matching is unchanged). The line now glows gold for about two and a half seconds and then looks like any other line.
- Deleted (CG-6): the "FROM TODAY'S FIVE" tab, the gold edge that stayed until the page was left, and their print rule.

## T5-RH1 · Today's five: lines marked while reading join the book card; every book gets an equal chance (10 Dec 2026, index.html, recall.js, favourites.html)
- Before: the book card drew only from the "Highlights" list in a book's note. Lines marked while reading in My Books (kept apart, in the book's `lens`) never came up.
- Now the book card's pool is both: the note's highlights and every line marked while reading. A marked line whose words are already a highlight in the note counts once (the note's one is kept).
- Picking: a book first - every book with a line to show has an equal chance - then one line within it. So one book with hundreds of marked lines cannot crowd out the others. (Podcast and movie cards still pick a line directly.)
- Stars are left alone: a line marked while reading has no star, so it can fill card 1 but never card 5.
- Landing (T5-J2) works for these too: the card lands on that line in the book's Highlights and marks it.
- recall.js changed, so the Hub and My Library load it as 20261210c (CG-14).

## T5-J2 · A Today's five card lands on its very line in My Library (10 Dec 2026, favourites.html, index.html; pick J2)
- Before: a card opened the book, episode or film at the top of its page and the line had to be hunted for.
- Now: the Hub's link carries the line's key (`favourites.html?open=ID&hl=KEY`). My Library opens the page, slides to that line and keeps it marked - a gold edge and a small "FROM TODAY'S FIVE" tab - until the page is left. Not printed. (The mark was replaced the same day by a glow that fades: T5-J1.)
- Books and podcasts: the line's own card in the Highlights list is marked (where a page shows its lines as a stack of prints instead, the stack turns to that print, so it is the one on top). Movies: the dialogue's subtitle line.
- A Replay pick has no row of its own on the episode's page; it lands on the snip it came from.
- Learning cards are unchanged: each learning has its own page.
- If nothing matches (the words were edited after the Hub drew the card, or the line was deleted), the page opens at its top, as before, with no error.
- How the match works: `hubLinesOf_` in favourites.html reads a note's lines exactly as `hubHlsOf_` in index.html does, and builds the same key. They are twins: change one, change the other.

## T5-TW2 · T5-N5 · Today's five: four from everything, a fifth from what is starred; a pale foot band on every card (10 Dec 2026, index.html, recall.js, favourites.html label only)
- This replaces T5-TW1's rule the same day (two starred learnings). The look of T5-TW1 (slim line, ruled cards, SHUFFLE, CLOSE) stays.
- The five cards, in order: (1) a book highlight; (2) a podcast snip or Replay pick; (3) a movie dialogue; (4) a learning; (5) STARRED: one starred highlight, snip, dialogue or learning, from any of the four rooms.
- Cards 1 to 4 draw from everything that is not archived, starred or not. Cards 1 to 3: a random line, avoiding the last ~120 shown. Card 4: the learning recalled longest ago (never-recalled first), then fewest recalls.
- Card 5: every starred line and starred learning takes turns - one never shown comes first, then whichever was shown longest ago (its own list of the last 120). It is never one of that day's other four. It reads "★ STARRED · FROM A BOOK" (or podcast, movie, my learning diary) and wears gold. So a star is what brings something round sooner.
- Left out everywhere: archived items; learnings retired from the daily picks (card 4 and card 5 both). Replay picks have no star, so they can fill card 2 but not card 5.
- Nothing starred anywhere: card 5 is left out and the heading reads "Today's four" (S-OUT). An item un-starred during the day leaves card 5.
- "I KNEW IT" is on card 4, and on card 5 when it is a learning.
- T5-N5, the foot band: every card ends in a pale strip across its bottom. Book / podcast / movie: the short name only (the book, the show - not the episode, the film), on one line, cut with three dots if long, with OPEN at the right. Learning: when it was learnt and recalled, with I KNEW IT. The old grey line that joined episode, show and guest (and wrapped to three lines) is gone; author, page, guest and episode are seen after OPEN. There is at least one ruled line of space between the words and the strip.
- A set saved earlier the same day under T5-TW1 keeps its first learning and gains the rest. recall.js changed again, so the Hub and My Library load it as 20261210b (CG-14).

## T5-TW1 · The Hub's Today's five: the twin of My Library's Today's three, and a new rule for its learnings (10 Dec 2026, index.html, recall.js, favourites.html label only; picks F1 · L2 · S-OUT · C-HIDE)
- Look: one slim dashed line on load ("Today's five", five coloured dots, OPEN). A tap unfolds ruled index cards with SHUFFLE and CLOSE: three and two on a computer, one under another on a phone. It is folded again on every fresh load. No "n OF n" count (C-HIDE).
- Deleted with their code (CG-6): the title-page heading (T5-H1), the row of five little decks (T5-R1), the pop-up stack you paged through (T5-P1, T5-S1), the old print-style cards (T4).
- The five cards, in order: (1) a starred highlight from My Books; (2) a starred podcast snip, or a Replay pick; (3) a starred movie dialogue; (4) and (5) two STARRED learnings from the Learning Diary, whatever their tag.
- Rule change for the learnings: before, one learning tagged "Mental model" and one tagged "Timeless truth" (with an odd-day / even-day turn for a learning carrying both). Now tags do not matter; the star does. Among starred learnings the one recalled longest ago comes first (never-recalled first), then fewest recalls; the second is never the first, nor the very same words.
- Too few starred (S-OUT): a learning card with nothing starred to show is left out, and the heading counts what is there ("Today's four", "Today's three"). The block hides when fewer than two cards can be filled. A learning un-starred during the day drops out; one starred during the day can fill an empty slot the same day.
- Unchanged: the same set all day on every device (saved to the account); book / podcast / movie lines avoid the last ~120 shown; archived items and learnings retired from the daily picks never come up; SHUFFLE draws five more, none shown today; "I KNEW IT" only on the learning cards (adds one recall, the card is stamped, all cards stay).
- A card's words and OPEN lead to that item in My Library. Learning cards read "FROM MY LEARNING DIARY" with the learning's first tag small beside it and a star before the date line.
- A set saved earlier the same day under the old rule is upgraded in place (its learning slots are drawn again).
- My Library's own Today's three is not touched. recall.js changed, so the Hub and My Library both load it as 20261210a (CG-14).
- Lesson: check a DESIGN code is unused before building with it (T5-S1 was taken; this is T5-TW1).

## LD-TG2 · Learning diary: a tag picker, opened from the page and from the index (10 Dec 2026, favourites.html only; picks T-A + T-C)
- Before: tags could only be changed three taps deep (Edit, the heading's pencil, the tag pill), and the box that opened showed white text on white, so it looked empty. That pill, its box and its list are deleted (CG-6); the link boxes beside it had the same white-on-white fault and are fixed.
- T-A, on a learning's page: the pale tag line is a button with a small pencil after it; no Edit needed. A learning with no tag reads "+ ADD TAG" (the line used to vanish). On paper the pencil and "+ ADD TAG" do not print.
- T-C, in the notebook's Edit: every row has a "Tags" button beside Archive. It opens the picker without opening the page, and the notebook stays in Edit.
- The picker (`ldTagsOpen_`): every tag of the diary as a chip, this learning's own switched on; tap to add or remove, several allowed; type a new tag and Add (a comma becomes a space, 40 letters at most). Nothing is saved until Done; Cancel changes nothing; a tag typed but not yet added is kept by Done.
- Manage tags (inside the picker): each tag with how many learnings carry it, the Archive included. Rename changes it on every one of them; renaming to a name that already exists joins the two, never doubling a tag on one learning; Remove takes it off every learning and deletes none. Each asks for confirmation first, naming the count.
- Tags are still stored as before (one comma-joined line in `category`), so nothing in the database changes shape.

## MR-Q1 · CG-19 · Quoted lines in "Check & save"; the Hub's editor label (10 Dec 2026, favourites.html, index.html)
- MR-Q1 (favourites.html): in the Marathi / English "Check & save" window, a quoted line of the fetched article looked like a small grey capital-letter button. Cause: the window marks it `mb-q`, the same class name as My Books' quote button, so it took that button's lettering, box and padding. It now reads as a line of the article (same font and size as its neighbours) with the green bar at its left; indigo in English. Hover is unchanged; a struck-out quoted line in English now turns grey like every other struck-out line (it stayed indigo). The learning diary's own window had already been fixed in LD-V3.
- CG-19 (index.html): the Hub loaded `note-editor.js` under the label 20261207c; My Why and My Library use 20261208a. It is 20261208a on all three now (CG-14: one label everywhere).

## CG-18 · My Library audit: one bug fixed, dead code removed (10 Dec 2026, favourites.html only)
- BUG fixed (mine, from LD-V3): two functions were both named `ldLinkSave_`. The later one (save a fetched link as a new learning) silently replaced the earlier one (save the + LINK / + ANOTHER LINK pills on a learning's own page), so changing a link there did nothing and threw an error. The fetch one is now `ldLinkKeep_`. Lesson: before naming a new function, search the page for the name; the audit lint now runs `no-redeclare`.
- Retired with their code (CG-6): the type-tabs strip (`#typeTabs`, `renderTabs`, `allTypes`, `activeType`: always empty since tags took over); the old one-card-at-a-time Today's three (swipe, next-card timer, `ldAt_`, `.t4c`, `.t4d`, `.ldc` cards); `mbActsRow_`, `readDoc`, the unused `force` argument of `saveFr_`; about 30 constants and variables that were set and never read (`MU_HUES`, `MU_P1`, `SECTION_CATS`, `LK_STAR`, `LD_LEAF`, `bkCovers_` and others); handlers for things no longer drawn (`[data-muo]`, `[data-mbj]`, `[data-t3]`, `.tapme`).
- Style rules: 159 rules or selectors deleted because they name a class or id found nowhere in the page or the shared files (`.lk-row`, `.mb-pin`, `.mb-cont`, `.mb-acts-r`, `.mb-e2ph`, `.field`, `.upload-*`, `.btn-save`, `.btn-delete`, `.ld-mc`, `#readerBody` and others).
- Size: 1,153,604 to 1,131,375 bytes (22 KB less), 212 lines fewer.
- Kept on purpose: the `.sky` / `.lilac` highlight colours (old saved highlights use them); classes that live inside saved notes (`at-`, `mdf-`, `md-`, `ne-`, `rc-`); the base palette names in `:root` even where unused; the plain `.tab` rule (the pinned-highlight tab leans on it).
- Not attempted: rules whose every class exists but which may never meet in that combination. That cannot be proved from the code, so they stay.
- Checked: 305 tests pass (the 299 before plus 6 new ones for the link pills); 110 pictures of every room, computer and phone, are identical before and after; 243 page states have no sideways scroll and no errors.
- Found, not changed (another page): the Hub loads `note-editor.js` under the label 20261207c while My Why and My Library use 20261208a (CG-14 says one label everywhere).

## LD-TG1 · Learning diary index: tags sit clear of the words, in pale grey, no dot (9 Dec 2026, favourites.html only; pick G2 without the dot)
- Before: the tag row sat 3 px under the words and looked stuck to them; each tag was in its category colour with a coloured dot in front.
- Now: 8 px between the words and the tag row. Tags are pale grey lettering (#a3abbb); the coloured dot is deleted (CG-6). Each row is 5 px taller.
- The index no longer shows a category's colour; the category chips above the notebook and the faint row tint under the pointer are unchanged.

## LD-SH3 · Learning diary index: tags on their own row, SHARE on the row after (9 Dec 2026, favourites.html only; pick R2)
- Bug in LD-SH2: tags and SHARE shared one line that could not wrap, so a learning with three or more tags pushed SHARE out of the notebook on a phone. (LD-SH2 was tested with one tag per row only.)
- Now, the same on a phone and a computer: the words; under them the tags on their own row, wrapping when long; under that SHARE, at the right end of its own row. A learning with no tags has just the words and the SHARE row. The computer's right-hand tag column is gone.
- Tap area of SHARE: 81 x 36 px on both views. On a row with no tags it reaches about 10 px up into the last line of the words.
- Cost: every row is one line taller (about 20 px on a phone, about 38 px on a computer for a one-line learning).
- Lesson: test a row with no tag, one tag and four tags before delivering anything that sits on the tag line.

## LD-SH2 · Learning diary index: Share is a word on the tag line (9 Dec 2026, favourites.html only; pick T3)
- Bug: the margin arrow of LD-SH1 answered only in a 36 x 36 px square at the top corner of a row; a thumb slightly off opened the page instead.
- Now: the arrow in the right margin is gone. Each row ends with a pale "SHARE" word (small arrow before it): on a phone at the right end of the tag line, on a computer after the tag. A row with no tag still has it. It darkens when pointed at, is hidden in Edit and on paper.
- Tap area: the word plus padding, 77 x 39 px on a phone and 71 x 35 px on a computer. On a phone it reaches about 10 px up into the last line of the words, so a tap on the very end of that line shares.
- The phone notebook's right margin goes back from 30 to 12 px (LD-SH1 had widened it for the arrow), so the words get their width back. The row's pencil still shows only under the pointer.
- Deleted (CG-6): `.ld-shb` and its styles. Share on a learning's own page (top bar and foot) is unchanged.

## LH-9 · The Library count is a faint italic line in the heading's lower right corner (9 Dec 2026, favourites.html only; pick C2)
- Before: a solid blue 36px circle at the top right of the blue heading. Four digits no longer fitted inside it.
- Now: "1,235 kept so far" in the description's italic, fainter (45% white, 14px), on the description line at the right edge. On a phone it drops to its own line under the description, right-aligned. The circle and its sizes are deleted (CG-6); the top right corner is empty.
- The number is unchanged: every item in every room, archived ones included; the bin and the screenshot review tray are not counted. It is blank until the Library has loaded (no dash).
- `.lib-foot` is the new line holding description + count; `.lib-count` keeps its name.

## PD-PR1 · The Podcasts index prints every episode (9 Dec 2026, favourites.html only; pick P1)
- Bug: on screen each show lists its newest five episodes and keeps the rest behind "+ N MORE EPISODES". Print copies the screen (PA-2), so the folded episodes never reached the paper, and the "more" button itself was printed.
- Fix (P1, the screen's look): for the sheet, every show is unfolded (`sxUnfold_` opens each "+ N more" and folds them back after printing; a show you had opened by hand stays open). The "more / show fewer" button does not print.
- Page breaks: a show's box becomes a plain block on paper (the microphone floated left), so a long show runs on to the next page without splitting a line. A show of up to eight episodes is never split (`.pdmc.sm`).
- Unchanged: print covers what the index shows, so search still applies and archived episodes are not printed. Long titles are cut to one line, as on screen.
- Checked with a 25-episode and a 95-episode shelf: every title is in the PDF; no "MORE EPISODES" text.

## LD-SH1 · LD-T1b · LD-R2 · My Learning Diary: Share within reach, a quiet tag, Today's three folded (9 Dec 2026, favourites.html only; picks H3, T1, R2)
- **Share (pick H3; coded LD-SH1, since LD-H3 was already used on 13 Nov).** The notebook's share button used to appear only under the pointer, so never on a phone. Now a faint arrow stands at the end of every row, in the notebook's right margin, on both views; it darkens when pointed at. A learning's own page has Share too: an icon in the top bar beside the star and a Share button at the foot beside Print. All three open the same "Share this learning" window. The row's pencil still shows only under the pointer. On a phone the notebook's right margin grew from 12 to 30 px to hold the arrow.
- **The tag on a learning's page (T1).** No pill. The categories are tiny pale spaced lettering, 30 px below the heading, with a dot between two. The "＋ chip" of LD-P1 is removed (and its prompt code deleted): the category is changed in the unlocked heading, as the date and links are. A learning with no category shows nothing there.
- **Today's three (R2).** One slim dashed line above the notebook: "Today's three · ✓ n OF 3 · OPEN ›". A tap unfolds the three cards in place (with Shuffle and CLOSE on the line); another tap folds them. Folded on every fresh load. On a phone the notebook now starts on the first screen. The Hub's daily learnings are untouched.
- Code: LD_SHR (the arrow), #ldPgShare, #ldPgShare2, `.ld-pgsh`; `ldT3Open_`, #ldT3Tog, `.ld-today.fold / .open`. No data change, no SQL.
- Traps: one more small mark on every notebook row. Adding a category now needs Edit and the heading's pencil. Folded by default, Today's three is easy to stop opening.

## LD-P1c · My Learning Diary always opens on its notebook (9 Dec 2026, favourites.html only; bug fix)
- Bug: since LD-P1 the Archive opens without Edit, but it was only ever closed by leaving Edit. Going from the Archive straight back to the Library and into the diary again showed the Archive.
- Fix: leaving the diary room in any way (to the Library, to another room, by the browser's Back) closes the Archive and clears its search words, category filter and picks. `libEditOff_` does this now before its Edit check.
- Unchanged: inside the Archive, opening an archived learning and pressing "← Archive" returns to the Archive's list; "← Diary" returns to the notebook.

## LD-V3 · A learning from a link: choose what to keep before it is saved (9 Dec 2026, favourites.html only; pick V3)
- After Fetch, the pop-up turns into **"Choose what to keep"**, the article rooms' check window in the diary's purple. Each line of the page can be tapped: a tap removes it (struck out), a tap on a struck line brings it back. The reader's guesses at clutter and the page's own title line start struck out.
- **One switch on top: Keep all / Remove all.** Start from whichever is closer, then tap lines. With nothing kept, Save is off. The heading line counts words and removed lines.
- **Back** returns to the link box with the link still in it. **Save · open the page** creates the learning from the kept lines only and opens its page, heading empty and unlocked (LD-K3). Nothing is added to the diary before Save.
- Code: ldLinkFetch_, ldLinkReview_, ldLinkSave_ (LD-K3's ldLinkAdd_ split in two); `.ld-lrev`, `.ld-lsw`.
- Side finding, fixed here only: a quote line in a check window picked up My Books' `.mb-q` button styling (small capitals in a box). "Choose what to keep" overrides it. The same glitch is still in the article rooms' "Check & save" window.
- Trap: a "line" is whatever the reader splits the page into, so one line may be a whole long paragraph; trimming inside it is done on the page in Edit.

## LD-K3 · My Learning Diary: the + asks how; a learning from a link; the page opens after adding (9 Dec 2026, favourites.html only; picks K3, N1)
- **One + (K3).** The diary's + (and "New learning" in Edit) opens "A new learning" with three choices: **Write it** (the "What did you learn?" pop-up, unchanged), **From a link**, **Screenshots** (the LD-S3 tray). The separate camera button of LD-S3 is removed and its styles deleted. Pasting a picture on the diary page still works.
- **From a link.** Paste a link, Fetch (Enter works; "https://" is added if missing). The page's text is fetched by the same outside reader the article rooms use (r.jina.ai) and saved as the learning's writing; the page's own title line is dropped; the link is kept as the learning's source. **The heading is left empty.** A site that refuses the reader gets a plain message and nothing is added. A learning accepts short pages too (40 characters or more; articles still need 200).
- **The page opens after adding.** After Write it, the new learning's page opens for reading. After From a link, it opens in Edit with the heading unlocked, the cursor in it, and the prompt "Add your heading…". Saving from the screenshot tray does not open the page; "Save & next" keeps moving through the tray.
- **A learning with no heading:** reads "No heading yet" on its page; the notebook row shows the first words of its writing; its RECALLED fact reads "not yet". It is kept out of the daily three (saved with `recall_off`) and joins by itself when its first heading is saved. A database without the recall columns still saves it.
- **N1: "more details".** The writing under a learning is no longer called "what you took from it". The faint prompt on an empty page in Edit reads "Add more details…"; the add pop-up's hint reads "Saved into the diary. Its page opens next, for more details." The page itself stays plain, with no label.
- Code: ldAddOpen_, ldLinkAdd_; `mrFetch_(url, min)` takes the least text that counts; `_ldHeadCommit` clears `recall_off` on a first heading; `.fr-h1.ld-noh` is the unlocked empty heading. No SQL.
- Traps: posts on X, Instagram and LinkedIn, and pages behind a login or paywall, usually cannot be fetched. The link is sent to the reader service. A long article becomes a long page. One extra tap for every plain learning (accepted with K3).

## LD-S3 · My Learning Diary: screenshots into a "to review" tray (9 Dec 2026, favourites.html only; picks S3, 1A, 2A, English + Devanagari)
- **Add screenshots:** a small round camera button beside the diary's +. It asks which script the words are in (English, or देवनागरी for Marathi and Hindi; the last choice is remembered), then takes one or many pictures. On the diary's own page a pasted picture is taken too.
- **Read on the device:** the same reader the Library uses for PDF pages (Tesseract.js, loaded once from the internet). Devanagari uses the Marathi and Hindi data together. Lines are joined into paragraphs by the gaps between them. Everything in the picture is read, names and "likes" lines included; that is what the review step is for.
- **Where a waiting screenshot lives (1A):** a `bookmarks` row in a hidden section, `ldrev`, with its picture kept like any photo (`attachments`, room `library`) and named in the row's note. It follows you from phone to laptop. `loadRows` keeps these rows apart (`revRows_`), so they are in no room, list, chip, search, count, Today's three or the Hub. Because the picture is named in a note, the Hub's sweep never counts it as an orphan. No SQL: `section` is free text, as it was for 'english' and 'bookch'.
- **The tray (2A):** a dashed strip above the notebook, "n TO REVIEW", shown whenever it holds something, with or without Edit; gone when empty. It is not shown inside the Archive or in other rooms.
- **The review window:** the picture beside its text (stacked on a phone; tap to enlarge), the date, the diary's small toolbar, category chips, and "Keep the screenshot as a photo on this learning's page" (off by default). **Save** moves the row into the diary (section 'learning') and opens the next; without "keep", the picture is deleted. **Later** saves your corrections and leaves it waiting. **Discard** removes the row and its picture for good (not to the Bin). **Read again · English / देवनागरी** re-reads a picture, for a wrong script or a tray filled on another device.
- A picture with no words, or a reader that failed, still opens with its picture and an empty box to type in.
- Export: waiting rows are written to `to-review.json`.
- Code: LD_REV, revRows_, ldShotMount_ (runs after every `render`), ldShotOpen_, ldShotAdd_, ldRevOpen_, ldRevPic_, ldOcrWorker_, ldOcrParas_. The "What did you learn?" pop-up's toolbar and category chips became shared helpers (ldNtbHtml_, ldBoxTb_, ldCatChips_); the pop-up saves exactly what it saved before (same keystrokes, same row, checked against the previous build).
- Traps: stylised fonts, words over photos and handwriting read badly. A screenshot mixing English and Devanagari reads less well than one script alone. The first screenshot is slow while the reader loads, and it needs the internet for that. Every screenshot is uploaded when added, also one you later discard. Reading a picture that was added on another device depends on the signed link being readable by the reader; tested here only with a stand-in.

## LD-P1b · A learning's page: no date circle, a quiet date line (9 Dec 2026, favourites.html only; pick D2)
- The round date seal of LD-P1 is removed. In its place, under the label, one small italic line with the full date ("12 October 2026") between two short hairlines.
- LEARNED leaves the facts row, so the date shows once. The row is now two facts: RECALLED · SOURCE.
- The learning's category colour keeps the thin line along the top of the heading and the small date dots on the earlier / later cards. An archived page is told apart by its grey heading and banner (the hollow seal went with the circle).
- The seal's styles are deleted. Print carries the date line in grey. No data change.

## LD-P1 · My Learning Diary: a learning's page in the My Diary theme; the Archive opens without Edit (9 Dec 2026, favourites.html only; picks P1, G2, R3-style page)
- **The page (P1).** A learning's page now wears the My Diary page of My Why (DY-5): a dark slate heading (#36425f to #44527a) with the label "MY LEARNING DIARY · NO. n OF N", a round date seal in the learning's notebook ink, the learning itself as the white title, its category chips, and three facts: LEARNED · RECALLED · SOURCE. Under it a plain cream ruled page carries whatever was already written under that learning (paragraphs, lists, photos), unchanged. The "WHAT I TOOK FROM IT" label and the cream quote card (LD-H2, LD-M1 page part) are retired and their styles deleted. Earlier / later cards sit at the foot, as under a diary page. Delete, History, Edit and the star ride in the top bar.
- **An unwritten page is simply open:** blank ruled lines, no label, no "nothing written" line. A faint "Write what you took from it…" shows only in Edit.
- **Two separate edits, as on a diary page.** Edit (top right) opens the page only; the heading is locked. A round pencil in the heading's **lower right corner** unlocks it: the learning with its small toolbar, the date, category, link and "retire from the daily three" pills. The pencil becomes a tick; the tick saves and locks. Done saves a heading left open. Turning the page with a heading open saves it first.
- **"＋ chip" works while reading** (asks for the categories, comma-separated), as chips do on a diary page.
- **Highlight on the slate** is drawn as a soft yellow wash with a yellow underline; solid yellow under white words cannot be read.
- **The Archive's door (G2):** faint lettering "ARCHIVE · n" at the right of the notebook's title line, there without Edit. This deliberately reverses LD-A1's rule that the reading view shows no trace of the Archive. With nothing archived the word shows only in Edit. The old Edit-only door row at the diary's end is deleted; an empty diary still shows the dashed door, now without Edit.
- **The Archive itself opens with or without Edit** and no longer closes when Edit is left. "Move all n diary learnings into the Archive" stays Edit-only.
- **An archived learning can be opened.** A tap on its card opens its page; the round tick (with a larger touch area) still picks several for "Add to Diary". The archived page has a greyed heading, a hollow seal, the label "ARCHIVE · n OF N", "← Archive" for Back, and a banner: **Bring back to Diary** (no pop-up; keeps its own category), **Keep & next**, **Bin** (asks first; 30 days in the Bin). After a decision the next archived learning opens by itself; after the last one the page closes onto the Archive's list.
- **Numbering:** the page's "NO. n OF N" and its arrows follow the whole diary (or the whole Archive), newest first, not a category filter that happens to be on.
- **Print** follows the new page but drops the dark ink: white heading, dark words, the frame in the learning's ink. The share picture is unchanged.
- Code: body classes fr-ldhd (heading unlocked), fr-ldarc (archived page); ldPagePaint_, ldHdSet_, ldNavList_, ldNbInk_ (the notebook's seven inks, now shared by index and page), ldArcStep_, frH1Wire_; #ldSeal, #ldChips, #ldFacts, #ldHdPen, #ldArcBan, #ldNav. No data change, no SQL.
- Traps: a learning that is a long list makes the dark heading tall (accepted with P1). Photos and headings inside the writing do not always land on the ruled lines. The unlocked heading shows the existing pills restyled for the slate, not the labelled boxes of the mock. A new class was first named after a short word already in use (`.ldc`, the recall cards) and broke the heading in testing; renamed `.ldpc` before delivery (the WL-2 lesson again).

## WL-7 · My Wealth: a small Add in each section (9 Dec 2026, wealth.html only; pick B1-S)
- **A 16 px pale ring with a + sits beside each section's name** (Mutual funds, Global Investment, Direct equity). It opens the pop-up already set to that section's type, so the "which type?" step is skipped; Back in the pop-up still leads to the type choice.
- **The gold "Add an investment" in the main card stays.** WL-2 deleted the three large per-section Add buttons; this is a deliberate, much smaller return of that idea, not a contradiction.
- The ring is small on purpose; an invisible area around it keeps it easy to tap on a phone. It is there whether the section is full or empty. It does not print.
- No database change.

## CG-17 · My Wealth: dead-code sweep after WL-2 to WL-6 (8 Dec 2026, wealth.html only)
- **Checked:** functions never called (0 of 45), style rules that match nothing (0), names declared and never read (0), unused colour variables and animations (0), page ids nothing refers to (0 real ones).
- **Deleted, the only leftovers found:** a second id tag on every holding row that nothing in the app read (`data-hid`, a twin of `data-edit`), and two unused colours on each of the seven why-dot shades (`ink`, `solid`). One section comment that sat on the wrong block was corrected.
- **Kept on purpose:** the safety net that lets a save go through when the target / SIP database columns are missing. It does nothing once the SQL paste has been run, but it protects a fresh database set up later.
- Nothing visible changes. About 0.3 KB.

## WL-6 · My Wealth: once open, nothing divides resting funds from SIP funds (8 Dec 2026, wealth.html only; pick D3)
- **Closed is unchanged:** the pill "3 resting · show" at the end of the SIP funds.
- **Open:** the pill, the dashed line and the extra line are gone. The list simply continues; resting funds are told apart only by their softer grey. A very pale "hide resting" sits after the last resting fund.
- **Known trade-off, accepted:** with many resting funds the way to hide them is at the bottom of the list, and nothing but the grey marks where resting begins.
- **On paper:** "hide resting" does not print. With resting open, the paper shows every fund with no marker between the groups; closed, it still prints "3 resting".
- No database change. Reorder, the pop-up and the SIP figures work as in WL-5.

## WL-5 · My Wealth: a fund's SIP, and funds without one rest behind a pill (8 Dec 2026, wealth.html + one SQL paste; picks S3, H3, N3, T yes)
- **A mutual fund may carry a running SIP:** on / off, an amount, and how often: **Daily (Mon–Fri)**, Weekly, Monthly, Quarterly. Mutual funds only; Global Investment and Direct equity have no SIP.
- **On the fund (S3):** one small grey line under the invested figure: "+₹10,000 every month", "+₹500 every weekday", "+₹2,500 every week", "+₹15,000 every quarter". A fund with a SIP and no target shows the line and no bar.
- **Where it is typed:** a block in the fund's pop-up with a switch. On: SIP amount, four "how often" choices, and a preview ("Shows on the fund as: …"). Off: "Resting — no SIP on this fund". A SIP switched on needs an amount. **Switched off, the amount and rhythm are kept**, so switching on again brings them back.
- **Resting (H3 + N3).** Funds with a SIP running are shown. The others sit behind one pill at the end of the list: "3 resting · show" / "3 resting · hide". Open or closed is remembered until the page is reloaded.
  - **While no fund has a SIP, every fund is shown** and there is no pill: there is nothing to tell apart, and the section must not open looking empty.
  - The section total, the holdings count, the main card and the stamp **always count every fund**, resting or not.
- **Monthly total in the header (T):** "SIPs ₹25,000 / month" when every running SIP is monthly; **"SIPs about ₹36,700 / month"** (rounded to the hundred) when a rhythm had to be converted: weekday × 260/12, weekly × 52/12, quarterly ÷ 3. Market holidays are not removed, so a daily SIP reads about 5% high. Only running SIPs count.
- **Reorder works inside each group:** a SIP fund moves among SIP funds, a resting fund among resting funds. A fund changes group only by switching its SIP on or off.
- **Database:** `wealth_holdings.sip_on boolean, sip_amount numeric, sip_freq text` ('daily' | 'weekly' | 'monthly' | 'quarterly'), added by `sql/wealth_sip.sql`, which also adds `target_amount` if WL-2's step was skipped. **Until it is run the page works as before:** the switch is greyed with a note, every fund is shown, and saving saves everything else. The missing-column fallback from WL-2 now covers both steps.
- **Output paths:** screen = Print (the pill prints as "3 resting", without "· show"; resting funds print only if opened), Export .json (`sip_on`, `sip_amount`, `sip_freq`), Export .md ("SIP ₹500 every weekday").
- Tested on a stand-in database: 43 new checks plus the 74 earlier ones; the screen with no SIP recorded is pixel-for-pixel what it was.

## WL-4 · My Wealth: Print is the page as it looks (8 Dec 2026, wealth.html)
- **Print now prints the screen**, as My Why and My Library do: the dark main card with the gold total and the three kinds, the history if it is open, the line, the stamps, the three coloured sections with their targets and bars. Colours are kept on paper.
- **Not printed** (things you press, not read): the Hub link, the rate / history / Add row, each section's Reorder and its arrows, the bottom bar, the lock button, any open pop-up (Print closes it first).
- **The old plain print sheet is deleted** (`buildPrint`, `prEsc`, the pop-up window). One rendering fewer to keep in step: there are now three output paths for a holding, not four (screen = print, Export .json, Export .md).
- **How the line prints.** On screen the line is a grid; on paper each row is a plain block (`.vrow`, invisible on screen) and its stamp sits on the line level with the section's heading, not half-way down the card.
  - Why: a grid row will not start on a page it cannot finish on, so a long section jumped to page two and left page one mostly empty. As blocks, a long section runs on across pages; a single holding is never split, and a section's heading is never left alone at the foot of a page.
- **Gold on paper** is a plain colour: the screen's gradient-filled text does not print on every browser.
- An open history prints; a closed one does not. That is "as per screen", on purpose.
- Tested: PDFs made from the page (7 holdings: 2 pages; with history: 2 pages; 29 holdings: 3 pages) and looked at; the screen is pixel-for-pixel unchanged, desktop and phone; 74 checks.

## WL-3 · My Wealth: each section has its own Reorder; the bottom Edit is gone (8 Dec 2026, wealth.html, picks E2 + B1)
- **Reorder at the foot of each section (E2).** A small "⇅ Reorder" under the last holding of Mutual funds, Global Investment and Direct equity. Tap it: that section's up / down arrows appear and it reads "Done". The other sections stay as they are; two can be on at once. A section with fewer than two holdings has no Reorder (nothing to move). `reordering[kind]`, `.sec.on .mv`, `data-reorder`.
- **The Edit button in the bottom bar is deleted (B1)** with its code (`#editToggle`, `body.editing`). Its only job was to switch on every section's arrows at once. The bar is Print · Export · Sign out.
- **My Wealth has no Edit mode.** Tapping a holding opens it to edit, Add adds, Reorder reorders, each asked for at the place it happens. EO-1 ("nothing changes until Edit is on") is about the reading rooms; here every change already passes through a pop-up with Save, or an arrow you had to switch on.
- Reorder stays on after a move and after the moved row's highlight fades; opening and closing a pop-up does not switch it off.
- Deleted with it: the unused round-button styles (`.fb…`, `.cap`), leftovers from an older bottom bar.
- Tested on a stand-in database: 72 checks.

## WL-2 · My Wealth rebuilt for ease: one main card, one Add, sections on a line, targets (8 Dec 2026, wealth.html + one SQL line)
Picks, in order: L1 → V1, A1, P3, M1, G1 (funds, then shares too), line A1. Ten mocks, all deleted.
- **One main card (M1).** The navy heading card and the brown total card are one card: Hub link, "What I put in, quietly", My Wealth, the line, then **Total invested · the sum of everything below** in gold. Under it the three kinds as tiles joined by plus signs, each with its rupee total and share. The thin proportion bar and the list under it are gone. `renderCrown` draws the whole card into `#crown`.
- **The line now reads:** "Not what it is worth today — what I have actually put in. Wealth is built over the long term." ("over thirty years" is retired.)
- **A tile leads to its section.** Tap Mutual funds, Global Investment or Direct equity on the main card: the page scrolls there and the card pulses twice (`data-jump`, `.sec.flash`). No arrow on the tile; it lifts on hover.
- **One Add button (A1),** gold, in the main card's footer beside the rate and history buttons. The three "+ Add" buttons under the sections are deleted.
- **Add is two steps (P3).** Step 1 asks one question, "What did you put money into?", with three coloured cards. Step 2 is that kind's form, its header in that kind's colour, with "‹ Change type" to go back. **Edit opens straight on step 2**, kind fixed, title = the holding's name, Delete on the left. The dollar-rate pop-up wears the same look. ✕ and Escape close; a tap outside does not (a half-typed figure should not vanish).
- **Sections on a line (V1),** as the Bucket List is: a dashed line down the middle, Mutual funds left, Global Investment right, Direct equity left, a round stamp on the line for each with its share of the total, and "N holdings · one total" at the foot. Each section is one card with a filled header in its colour. Phone: the line on the left, cards full width, small stamps.
- **Targets (G1).** A mutual fund or a share may carry a **target amount** in rupees (optional). With one it reads as a Global holding does: "₹4,20,000 / ₹10,00,000 · 42%" and a bar (capped at 100%). Without one it stays a plain line. The pop-up shows "42% of target · ₹5,80,000 to go" as you type. Global Investment is unchanged (target units).
- **Database:** `wealth_holdings.target_amount numeric`, added by `sql/wealth_target_amount.sql` (one line, run once on the live project; also inside `myday_setup.sql`). **Until it is run the page still works:** the Target amount field is greyed with a note, and saving a holding saves everything else. If there are no holdings yet to tell from, the first save tries, and on "no such column" saves without the target and says so.
- **All four output paths carry the target:** screen, Print, Export .json (`target_amount`), Export .md. Backup and Restore copy whole rows, so they needed nothing.
- **Unchanged:** every saved figure, the dated history and its chart, the dollar rate, reorder arrows in Edit, the PIN lock.
- **Two traps met in the build, keep them:**
  - A pop-up class named after the kind (`.pop.etf`) collided with the row class `.etf` and picked up its padding and hover colour. The pop-up's kind classes are `k-mf / k-etf / k-eq`. **Never name a new class after a short word already used on the page; search first.**
  - The form focused the name field 30 ms after opening, and stole the cursor back from a field already being typed in (the target landed in the name). The focus now happens only if nothing in the form has it.
- Tested on a stand-in database: 63 checks (render, add for each kind, edit, cancel, delete, rate, history, reorder, print, export, the missing-column cases, empty page, phone), run three times.

## KEY-1 · The old Supabase keys are switched off (8 Dec 2026, done by Rahul in Supabase; config.js comment only)
- **Done:** Settings → API Keys → Legacy API Keys → "Disable JWT-based API keys". The old `anon` and `service_role` keys no longer work. Tested by Rahul after the switch: sign out, sign in, all five pages, computer and phone, a line saved in My Day.
- **Checked before the switch:** the only key in the repository is the publishable one, in `config.js`; every page reads it from that file; a publishable key and a secret key both exist in Supabase (the dashboard needs both).
- **The app runs on the publishable key alone.** The secret key (`sb_secret_...`) exists in Supabase only. It is never put in any file of the app and never sent to Claude.
- **If a sign-in or loading error ever points at keys:** the same box in Supabase can re-enable the old pair. That is a stopgap to find what still uses them, not a fix.
- **Date corrected:** AUD-3 and `config.js` said Supabase retires the old keys in "early 2027". Supabase's documentation says they are deprecated by the end of 2026. Both lines now say so.
- **`config.js` changed in its comment only, so its version label was not moved.** CG-14's rule is about changes a browser would run differently; a comment is not one. Any change to a value in `config.js` moves the label on every page.

## WL-1 · My Wealth gets the PIN lock (8 Dec 2026, wealth.html)
- My Wealth was the only page without the app lock: signed in, it opened with no PIN. It now carries the same lock as every other page (the same script as My Day, unchanged), so one PIN and one unlock per session cover it too.
- `window.__supa` is set in wealth.html so the lock's "Sign out all devices" works from there.
- **Rule: every page of the app carries the app lock.** A new page is not finished until it has it.
- Tested: PIN set, page opened in a fresh tab → locked and content covered; wrong PIN stays locked; right PIN opens.

## CG-16 · Clean-up of the Hub and My Wealth; settings-file label (8 Dec 2026, index.html, wealth.html, why.html, favourites.html)
Both files were audited: no never-reached code, no wiring for missing things. Only old styling.
- **Hub:** 38 style rules of the old flip-card recall on the front door (`rhc…`), replaced by Today's five. 4 KB.
- **My Wealth:** 18 style rules of the money-decisions section, which moved to My Decisions. 2 KB.
- Before-and-after pictures of both pages (desktop and phone, the Hub with its recall cards showing) are identical.
- **Settings file label.** `config.js` took the new publishable key on 7 Dec, but every page still asked for it with an August label. Moved to `20261208a` on the Hub, My Wealth, My Why (outer and inner) and My Library. The host normally makes browsers re-check files, so this was probably harmless, but it must be right before the old keys are switched off in Supabase. My Day, Audit and Restore ask for it with no label and need nothing.
- The rule from CG-14 covers `config.js` too.

## CG-15 · My Library clean-up, stage L2: style rules that name things found nowhere (8 Dec 2026, favourites.html)
Nothing on screen changes. Only styling was removed; every other character of favourites.html is the same as before.
- **Removed:** 297 style rules, by the same five-part test as CG-12. Mostly earlier layouts of Music, Learning Diary, My Favourites and Lenses, and the styling of the retired add pop-up.
- **Two additions to the "never touched" list for this file:**
  - **The book-reader libraries count as code.** The tool now also reads `lib/epub.min.js`, `lib/pdf.min.js`, `lib/pdf.worker.min.js` and `lib/jszip.min.js` before judging a name unused. They build parts of the page themselves.
  - **`rc-…` (the margin-quiz chat bubbles) and `endOfContent`** are kept although the code no longer writes them: I cannot see whether a saved note still carries them.
- **Checked:** before-and-after pictures of the index, ten rooms (read and Edit) and seventeen open pages (read and Edit, at full length), on desktop and phone; the add windows; the page-entry test from LE-1. All the same. The only differences were a 3-pixel scrollbar flicker that also shows when the old file is compared with itself.
- **Not covered by pictures:** the book reader with a real book file, and Print.
- favourites.html: 1,124,932 → 1,096,498 characters (28 KB less; 35 KB less in all).

## CG-14 · My Library clean-up, stage L1, and stale version labels on shared files (8 Dec 2026, favourites.html, why.html)
Nothing on screen changes in My Library; 43 before-and-after pictures (index, ten rooms read and Edit, eleven open pages read and Edit) are identical on desktop and on phone.
- **Deleted from favourites.html:** 16 never-reached pieces of code (old cover saving, old music / learning-diary / bookshelf helpers); the old plain print sheet behind Print ("no longer reached" since P1 + PA-2); the wiring for the retired add pop-up's type chips and tag box (LR-5 retired the pop-up, its wiring stayed).
- **Left on purpose:** the hidden row of room tabs (`#favSeg`), the engine behind the room menu, as in My Why.
- **Stale version labels, a real fault, now fixed.** Each page asks for a shared file by a label (`note-editor.js?v=...`). A browser that already holds that label may keep its old copy. My Library still asked for the note editor of 10 Nov and attachments of 16 Nov; My Why asked for the note editor label set at 08:46 on 7 Dec, though the editor changed three more times that morning. Only the Hub had been moved on each time.
  - **Rule: when a shared file changes (`note-editor.js`, `attachments.js`, `recall.js`, `stickies.js`, `config.js`), every page that loads it gets the new label in the same build.** Check with a search for the file name across all pages before handing over.
  - Now: note editor `20261208a` in My Library and My Why (both the outer page and the inner one); attachments `20261207a` in both.
- favourites.html: 1,131,257 → 1,124,932 characters (6 KB less).

## CG-13 · Conversations leave Print, Export and the downloaded copy; old leftovers deleted (8 Dec 2026, why.html)
Conversations was retired from a person's page on 20 Nov (K1) but still came out on paper. Now it is shown nowhere.
- **Removed:** "Last spoke" and "Recent conversation" from a person's downloaded copy (.md) and from the My Circle chapter of the Export.
- **A person's Print** already prints the page as it looks (PR1), so it had no conversations. The old plain print sheet behind it, "kept but no longer used", is deleted with its two helpers (`prMatrix_`, `prLedger_`).
- **The data is not touched.** Saved conversations stay in each person's record (`page.contacts`) and still go into the raw `circle.json` inside the Export. Editing and saving a person keeps them. **Do not delete `contacts` from the saved record.**
- **The old `?sec=bucket` link** (the Bucket List's first address) no longer redirects to Dreams. Nothing in the app links to it.
- Tested: with two saved talks on every person, the downloaded copy and the Export's readable pages contain none; `circle.json` still holds them; save keeps them.
- why.html: 2,008,843 → 2,000,381 characters (8 KB less; 215 KB less since the clean-up began).

## CG-12 · Clean-up, stage 6: style rules that name things found nowhere (8 Dec 2026, why.html)
Nothing on screen changes. Only styling was removed; every other character of why.html is the same as before.
- **Removed:** 338 style rules in My Why and 311 in the inner page.
- **The test a rule had to pass to be deleted.** All of these, or it stays:
  1. Every selector in the rule names a class or id that appears nowhere outside styling: not in the page structure, not in the code, not in any shared script file.
  2. The name cannot be built by code at run time. Any name that starts or ends with a piece the code joins to something else (`'tk-' + kind`) is treated as in use.
  3. Names inside `:not(...)` do not count as "naming" (a rule that says "not X" is alive even if X is gone). Rules using `:is(...)` or `:where(...)` are never touched.
  4. A rule with a mixed selector list (one live name, one dead) is left whole. No selector is ever rewritten.
  5. **Never touched: anything starting `at-`, `mdf-` or `ne-`** (attachments, pictures inside notes, the note editor). Saved notes carry these names inside their text, so the code not mentioning one does not prove it is unused.
- **A mistake caught on the way, keep the lesson.** The first run did not read `stickies.js` and so judged the thinking-board styles (`tb-…`) dead. The before-and-after pictures showed the board on a decision page falling apart, and the run was thrown away. **Rule: before judging any name unused, read every script file the page loads, not the ones I remember.** The tool now reads all of them (`note-editor.js`, `attachments.js`, `config.js`, `stickies.js`, `recall.js`). A new shared file must be added to that list.
- **Checked:** before-and-after pictures of all eight rooms (read and Edit), dream, decision, knot, pillar and place pages, the five inner rooms and an open page of each kind, on desktop and phone; the click-through and all existing test suites give the same output before and after.
- **Not covered by pictures:** pop-ups, forms and print. They rest on test 1 above (a name the code never writes cannot appear in any pop-up either), not on a picture.
- why.html: 2,074,535 → 2,008,843 characters (66 KB less; 207 KB less since the clean-up began, about 9%).

## CG-11 · Clean-up, stage I2: the inner page's own header and menu styling (8 Dec 2026, why.html)
Nothing on screen changes; the same 30 before-and-after pictures and the click-through from CG-10 are identical. Only the inner page was touched.
- **Its page header** ("My Why", the Hub link, the entry count): deleted with its styling and the line that filled the count. It was always hidden inside My Why.
- **Two groups of its hidden room menu** ("Why I live", "How I think"): deleted. They hold no inner room, so the room bar never read them.
- **All layout styling of the hidden menu:** deleted. The menu is now simply `display:none`.
- **Left on purpose, do not delete:** the menu itself (`#m3nav`) with its two remaining groups ("People & places", "What I lived") and the Think it through link, plus the six colour lines `.m3-circle … .m3-writing`. The room bar at the top of every inner room copies its group name, tabs, icons and colours from them.
- why.html: 2,083,882 → 2,074,535 characters (9 KB less; 141 KB less since the clean-up began).

## CG-10 · Clean-up, stage I1: the Inner Life page inside My Why (8 Dec 2026, why.html)
Inner Life was merged into My Why (IW-1, 8 Nov). It still carried what it needed when it stood alone. Nothing on screen changes; before-and-after pictures of all five inner rooms (Diary, Life Timeline, Trips, Writings, Think it through) and of an open page of each kind, on desktop and phone, are the same. Only the inner page was touched; the rest of why.html is byte-for-byte as before.
- **Its own app lock (PIN screen):** deleted. Its first line said "inside My Why, stop", so it never ran. My Why's lock covers the inner page.
- **"If I'm standing alone" halves:** removed in the address reader, the leave-the-page link, the reload, the room-follows-address hook, the room bar and the glue. **The inner page now assumes it is inside My Why.** It cannot be lifted out and run as its own file again without putting these back.
- **The room-bar code for My Why's own rooms:** this was a copy of My Why's menu code; the half that serves My Why's rooms could never run here.
- **Five never-reached pieces of code** (`ilStampSvg_`, `tripCoChip_`, `chInk_`, `allTags`, `chShade`).
- **The copied button-row helper (BT-1):** kept, trimmed. The audit had called it "likely dead"; reading it showed it places the add-button row in four inner rooms. Only its lines for My Why's rooms, the My Circle wrapper and the My Circle pencil styling were removed.
- **Left on purpose, do not delete:**
  - **The hidden room menu (`#m3nav`) and hidden tab row (`#seg`) of the inner page.** The bar you see at the top of every inner room is built by reading them.
  - The inner page's sign-in card (shown only if the sign-in expires while it is open) and its own copies of shared helpers and styles (a page inside a page cannot borrow from the outer one).
- **Not done:** the ~380 style rules flagged by the crude scan (unconfirmed, false alarms likely).
- New test: before-and-after pictures and a click-through (bar tabs, back to My Why, Think it through, leaving links, open a page, write a page) for the inner rooms.
- why.html: 2,099,491 → 2,083,882 characters (16 KB less; 132 KB less since the clean-up began).

## CG-9 · Clean-up, stage 5: small hidden pieces in the other rooms (7 Dec 2026, why.html)
Nothing on screen changes; before-and-after pictures of all eight rooms and of a dream, decision, knot, pillar and place page are the same.
- **Places:** the hidden add bar, city-chip row and count above the list (the list draws its own add button and city chips).
- **My Mind, a knot's page:** five hidden blocks (the "Right now I…" line and its thread, the ring / stamp / what-helped marks, the progress dashes, the map) and the code that filled them on every open.
- **Pillars:** the up/down arrows on path entries and their handler (hidden everywhere; entries are dragged).
- **Priority:** the hidden heading above "What I closed".
- Styling removed with them: 65 rules.
- **Left on purpose, do not delete:**
  - **The old row of room tabs (`#whySeg`).** It is hidden, but the visible room menu reads it and clicks it. It is the engine behind the menu, not dead code. My audit had listed it as removable; reading the code showed otherwise.
  - Mantras: the hidden "+ New mantra" card (dragging anchors on it) and the two hidden formatting toolbars (the editor needs them).
  - Pillars: the seal, "since" line, poster and step bars are hidden only in some views.
  - Two style rules that name a deleted piece inside a bracketed list, e.g. `:is(.a, .b)`: too easy to break by machine.
- The style-pruning tool now splits selector lists only at top-level commas and never rewrites a bracketed list. (Earlier stages were checked afterwards: no selector was damaged.)
- why.html: 2,110,725 → 2,099,491 characters (11 KB less; 116 KB less since the clean-up began).

## CG-8 · Clean-up, stage 4: the old Bucket List room deleted from why.html (7 Dec 2026)
The old room that read the `bucket_items` table (dropped 22 Sep 2026) had stayed in the file, "asleep". It is gone. **The live room called My Bucket List is untouched**: that one is the dreams side of My Dreams & Decisions, over `why_decisions`.
- Deleted: the old room's panel and its "Add a dream" pop-up, its own page (title, status, dates, stars, note, history, copy / download / print), the Arrange button, 22 pieces of wiring to those parts, 30 pieces of program that only that room used, and 90 style rules.
- Two print leftovers went with it: an empty "My Bucket List" heading that sat in the My Priority print code, and a print branch for a room that could no longer be opened.
- An old link with `?sec=bucket` still lands in the live dreams room, as before.
- How the dead code was found: by reachability, not by name. The program's structure is read, and anything that nothing live can reach is dead, even when dead pieces call each other. A name search would have been unsafe here, because the short name "bk" is shared with live parts (the dreams room head, the month list, the journey line on a decision).
- Before-and-after pictures of all eight rooms, in reading and in Edit, on a computer and a phone, are the same.
- why.html: 2,152,868 → 2,110,725 characters (42 KB less; 104 KB less over stages 1, 2 and 4).

## CG-7 · Clean-up, stage 2: the old circle-page machinery deleted from why.html (7 Dec 2026)
Nothing on screen changes; before-and-after pictures of the page (full, blank, phone, the edit pop-up, the index) are identical.
- **The four old buttons under the name and their pop-up panels** (retired 19 Nov, R1): the buttons, the dimmed backdrop, the open/close state, the Close and Add buttons in each panel head, and the Back-button step they used to add.
- **Old writing rooms** nothing opened any more: About, the old My read, Who they are / How to deal, Their people.
- **The old type-and-Enter add lines** and the old table-style edit rows, with the code that kept half-typed text when you left the page. Every part now adds through its own pop-up or writing room, so there was nothing left for it to keep.
- **Hidden bits on the name card:** the circle pill, the stamp, the two old pills (Edit details, My read & key facts).
- **The tag-chip row on the index**, hidden since the index was redrawn, and two branches of code that could never run.
- Styling removed with them: 89 rules. Four names were left alone because another room still uses them.
- why.html: 2,181,288 → 2,152,868 characters (28 KB less; 62 KB less over both stages).
- Data untouched. The Inner Life page inside the file untouched.
- Still to do: stage 3, styling, one room at a time, by hand. The other rooms (Decisions, My Mind, Minds, Places, Pillars) have had only the never-called scan, not this kind of read-through.

## CG-6 · Clean-up, stage 1: retired code deleted from why.html (7 Dec 2026)
**The rule from now on: when a feature is retired, its code is deleted in the same build, not hidden.** Hidden code piles up, and it can be brought back by mistake (on 7 Dec a mock redrew Conversations from code that was still in the file). GitHub keeps every old version, so nothing deleted is lost.
- Deleted: **Conversations** (the section, its Record pop-up, the days-since count), **Rising** (button, strip, marks, move-inward), **How often** (field, chips, the list of rhythms, the overdue sum), the flat Edit lists for Parts IV and VI, the old ring list that sat after a `return` in the index drawing code, the four lines switched off earlier in the day, and 19 pieces of code that nothing called (found by reading the program's structure, not by text search).
- Styling removed with them: 61 rules that only styled those things.
- **Data is untouched.** Saved conversations, rising dates and rhythms stay in the database. The pop-up no longer sends the rhythm column at all, so a saved value is never changed. Saved conversations still appear in Print and in the downloaded copy of a person's page.
- The Inner Life page inside the file was not touched.
- why.html: 2,215,545 → 2,181,288 characters (34 KB less). The gain is clarity, not speed.
- Still to do: stage 2 (the four old buttons and their pop-up panels, old writing rooms, old add-lines, hidden bits on the name card) and stage 3 (styling, one room at a time, by hand).

## CG-5 · My Circle page: jump buttons in two rows, small ＋ Add on the road, more room (7 Dec 2026, picks J1 + G2, why.html)
- **Jump buttons on a computer:** five or more sit in two even rows (6 = 3 + 3, 7 = 4 + 3, 5 = 3 + 2). Four or fewer stay on one row. The phone is unchanged.
- **The road in Edit:** ＋ Add under Soon, Next and Someday is a small pill, the same as Parked.
- **Space between the parts:** 52 on a computer, 34 on a phone (was 22). The same gap applies before Part I and before the long note.

## CG-4 · My Circle: one pen on the name card, a two-tab edit pop-up; Rising and "How often" retired (7 Dec 2026, why.html)
Locks: E2, C1 (without How often), S2, H2, A2, Rising removed. No SQL; nothing is deleted from the database.
- **Name card in Edit:** one round pen in the lower right corner. The "Edit details", "My read & key facts" and "Mark as rising" pills are gone.
- **Add a photo:** a small camera on the corner of the photo frame, in Edit, only while there is no photo. Once a photo exists, the photo and its tools show in Edit as before.
- **The pop-up when editing** has two tabs, Details and My read & key facts, and one Save for both. Adding someone new keeps its two steps (AD-1).
- **Details tab:** the six circles are one row with short names (two rows of three on a phone); tags show only this person's own, with "＋ add a tag" to open the full list and the typing box.
- **My read & key facts** is no longer a full-page writing room. The small pen beside "My read of them" in Part IV opens the pop-up on that tab. If the person's page is open, the page saves itself the usual careful way; if not, the pop-up writes the page with the details.
- **"How often" is retired (H2).** The field is gone from the pop-up, the word no longer shows beside the circle name, in print or in the downloaded copy. Saved values stay in `why_circle.rhythm`, untouched: an edit never writes that column.
- **Rising is retired.** The button, the Rising strip on the index and the ⬆ marks no longer show. Saved `rising_since` values stay; moving someone to another circle still clears it, as before.
- Fixed on the way: the tag picker was painted before the person's tags were loaded, so their own tags did not show as chosen the first time the pop-up opened.

## CG-3 · My Circle Part VI: parked things are one pale line while reading (7 Dec 2026, pick K2, why.html)
- Reading: no cards, no ticks, just "parked · A · B" in pale italics under the road. Edit shows them as cards with their ＋ Add, as before; to tick or change one, turn Edit on.
- Parked things are no longer counted: "N on the list" and the Love to do jump button count SOON, NEXT and SOMEDAY only.
- If everything is parked, reading shows the pale line alone, not an empty road.

## CG-2 · My Circle: the pinned line is a paper slip on the dark name card (7 Dec 2026, pick Q2, why.html)
- CG-1 made the name card dark and turned the pinned line's writing white, but its strip stayed near-white: white on white, unreadable. Missed because the test person had no pinned line. **Lesson: when a background changes, test every piece that can sit on it, including the optional ones.**
- Now a cream slip taped to the card, tilted a touch, dark handwriting, signed in the circle's colour. Dark on cream reads on every circle colour, and highlighted words keep their marker. CSS only, on screen only.

## CG-1 · My Circle page: tinted Parts IV–VI, the road, a deep name card (7 Dec 2026, why.html)
Locks: B (tints), S1, P1 (pop-up), W1, D3, T2, R1/L1, U1/N1, P1 (name card). No SQL; nothing stored changes shape.
- **Backgrounds.** Parts IV, V, VI repeat the three tints of Parts I, II, III in the same order. (B2, one tint for all three, was locked and then dropped the same day.)
- **Name card.** A deep shade of the circle's own colour (`--p-acc`), white name. On screen only; print stays light. It follows the band, so it is teal only for the close circle.
- **Part IV in Edit keeps the reading design** (two notes, three boxes). Each has its own ＋ Add; a tap on a line opens the same small pop-up filled in. Empty boxes show in Edit so you see what is missing. This replaces the flat list of EW-ALL for this part only.
- **Don't note** is a soft red (#fae4df, label #a0392f). This bends PP-1 ("no red on a person's page") on purpose: that rule was about priority tags making a person look like an emergency. DO / DON'T / TRAITS / BEHAVIOURS / BIASES labels are underlined in their own colour.
- **Their people.** The add row is the same row as every other part ("＋ Someone close to …"). A blank page in Edit shows the empty Family and Wider circle rings. The pop-up has an olive header; the Who they are pop-up has a teal-violet header that names the box you tapped.
- **Part VI is "Things I'd love to do for <first name>"** (was "What I want to do for them"); jump button "Love to do". These are joys, not tasks: the stages read SOON / NEXT / SOMEDAY / PARKED (were NOW / NEXT / LONG GAME / NOT NOW). Same stored keys q1–q4.
- **The road.** SOON, NEXT, SOMEDAY along a dotted line, PARKED below; on a phone it runs top to bottom. Edit keeps the road: ＋ Add under a stop opens the writing room already set to that stop; a tap on a card opens it to change. Reading stays read-only (EO-1).
- Conversations (K1) stays removed.

## LE-1 · My Library: entries are written on the page, not in pop-ups (7 Dec 2026, picks E1 + C1, favourites.html)
- On a book, podcast or movie page, ＋ Add or a tap on a line opens a writing card **in place**, where the line will sit. Covers: big idea / character, highlight, lived it (book); snip, takeaway, lived it (podcast); reason, dialogue, scene (movie).
- The forms and their saving are the old ones, untouched. Only where they show changed (`peMount_` moves the form into the page; class `pe-inl`). If no place is found it falls back to the old pop-up.
- One card at a time. With unsaved typing in a card, tapping another line is stopped ("Save or cancel this entry first"). Done and Back save the open card first, so typing is not lost.
- Esc closes the card only, never the whole page; with unsaved typing Esc does nothing.
- Movie page: a photo caption and a recording's name are typed on the spot (`peCap_`): Enter or tapping away saves, Esc cancels. The browser's own box is gone.
- Left as pop-ups on purpose: "Delete this?" confirmations (a safety stop); the note on a line marked inside the book reader (it sits over the book's text); "Add a book / New podcast note / add a movie" on the index.

## SN-1 · The safety net: unsaved writing is kept on the device (7 Dec 2026)

- Picked O2 from O1 a bar that stays / O2 the bar plus a copy kept on the device / O3 work fully offline. (Step 3 of the audit, item C2. This closes the audit.)
- **The copy.** Before any of the saves below goes to the database, the writing is also put in the browser's own storage on that device. It is removed the moment the database confirms. If the save fails, or the app is closed or the phone dies first, the copy stays.
- **The offer.** The next time that page opens, if a copy is there and differs from what the database holds, a box says "Unsaved writing found on this device", with the page's name and the time. Four choices: Put it back, Show me first (shows the words), Throw away (asks once more), Later (asks again next time). If the database's version was saved after the copy, the box says so in red before anything is replaced.
- **The bar.** While a save is failing, a red bar stays at the foot of the screen: "Not saved yet · N changes waiting · kept on this device", with "Try now". It retries by itself every 10 seconds and the moment the connection returns, and the browser warns before the page is left.
- **Covered:** decision answers; a decision's story; a Minds I follow page (all of it, long note included); a journey story; a pillar page (essay and lists); a Circle person's page; an Inner Life page's writing (diary, trip, timeline, writings); a trip's day book; a Think it through question.
- **Not covered:** photos; headings and details edited in pop-ups (names, dates, tags); mantras; priorities; places; My Mind; the whiteboard and thinking-board notes; the decision checklist. These still show "Could not save" and nothing more.
- **Limits, on purpose:** the copy lives on that one device and in that one browser; clearing the browser's data removes it; anyone who can open the browser on that device can read it; it is not in any backup. "Put it back" replaces the whole page's content with the copy (for a decision: all its answers), not just the changed part.
- This is not offline working: pages still need a connection to open.
- Code: `snPut_`, `snOk_`, `snFail_`, `snBar_`, `snRetry_`, `snOffer_`, `snText_` (in both documents); storage keys `myday_unsaved:<user>:<kind>:<id>`; `dcStorySave_` is new (one way to save a decision's story).
- Rule: a new kind of long writing gets all three: `snPut_` before the save, `snOk_` when the database confirms, `snOffer_` when its page opens.

## BN-1 · The Bin: deleted things wait 30 days (7 Dec 2026)

- Picked N2 from N1 undo for 10 seconds / N2 a bin emptied after 30 days / N3 a bin kept until emptied. (Step 3 of the audit, item C4.)
- Deleting a whole item in My Why no longer destroys it. The item is first copied, whole, into a new table `why_bin`, and only then removed from its room. Its photos are left untouched.
- **What goes to the Bin:** a pillar; a pillar item or trail entry (with its steps and story page); a mantra or musing; a Circle person; a Mind I follow; a priority; a My Mind knot; a place (with its visits); a decision or dream; an Inner Life page (diary, trip, timeline, writing); a Think it through question.
- **What still deletes at once:** a single visit, a single answer, a moment, a whiteboard or thinking-board note, a photo, a heading picture, a checklist question. These are parts of an item, not items.
- **The Bin page:** a bin button with a count appears at the foot of My Why when the Bin holds something. Each item shows what it is, when it was deleted and how many days are left, with "Put back" and "Delete now".
- **Put back** returns the item exactly as it was (same id, so its photos, history and thinking board reconnect by themselves). A pillar item goes back into its pillar's list; its pillar must exist.
- **After 30 days** the item is removed for good, together with its photos. This happens when My Why is next opened, not on a timer. "Delete now" does the same at once, after asking.
- **If the Bin cannot be reached** (no connection, or the table is missing) the delete does NOT go ahead silently: it asks "delete for good instead?". No = nothing happens.
- The Bin is in the backup (`why_bin` is in the backup list, `audit.html`, `restore.html` and `sql/myday_setup.sql`), so photos of binned items are not counted as orphans by the Hub's sweep.
- A binned item is not in the readable book or in My Why's export; it is in the data file.
- Code: `binPut_` (both documents), `binLoad_`, `binSweep_`, `binRestore_`, `binPurge_`, `binPaint_`, `#binBtn`, `#binWin`; BIN_DAYS = 30. `sql/add_why_bin.sql` is the one-time step for the live database. The live database now has 23 tables.
- Rule: a new kind of whole item gets `binPut_` before its delete, and its photos are never removed at delete time; only `binPurge_` removes photos.

## BB-1 · The readable backup book carries all of My Why (7 Dec 2026)

- Picked F1 from F1 one book with every chapter / F2 one file per room in a zip. (Step 3 of the audit, item C7.)
- The Hub's backup makes a data file (complete) and a readable book (`.md`). The book had Favourites, Inner Life, mantras, pillar essays, Minds and Circle only. It now also has:
  - **Pillars in full**: status, notes, current focus / next / parked with their steps, the trail, and each item's journey story under it.
  - **My Decisions** and **My Bucket List**: the state, dates, stars, key points, every answered question, the story.
  - **My Priority**: the four quadrants, then what was closed and how.
  - **My Explore List**: places by city, each with its visits.
  - **My Mind**: every knot, where it stands, the next step, what was taken from it, and the answers written at its desk.
  - **Think it through**: each question as an outline, with the answer, first step and look-again date.
  - **Whiteboard and thinking boards**, and each **trip's day book** under the trip.
- Limits, on purpose: photos are named in the album zip, not shown in the book. My Day's daily logs and My Wealth stay in the data file only. In My Mind the desk answers sit under short labels here; My Why's own export prints them under the full question.
- A "first ten" question appears in the book as it was typed (with its "1/10:"); hiding that is a screen-only thing (DZ-5).
- Code: `note-editor.js` exportLibrary. `index.html` only carries the new `?v=20261207b` stamp for it.
- Rule: a new room or table that holds the user's own words gets a chapter here in the same build.

## AUD-3 · The 40-year audit of My Why: eleven fixes (7 Dec 2026)

A full audit of My Why (saves, deletes, exports, photos, dates, what breaks over decades) found 17 things. Eleven were pure fixes and are built here. Six files change together: `why.html`, `index.html`, `attachments.js`, `restore.html`, `note-editor.js`, `DESIGN.md`.

- **A1 · The Hub's "orphan photos" sweep counted real photos.** Every heading photo (it is never named inside a page's text) and every photo inside a pillar essay or a Circle person's page (those pages are kept as JSON inside a text column, so the token reaches the sweep escaped twice) was listed as an orphan; "Clear them" would have deleted them. Now a heading photo is never an orphan and the token is found at any depth of escaping. `attachments.js` sweepFrom_.
- **A3 · Restore.** (Correction, same day: the audit said the bucket list was missing from restore. That was wrong. `bucket_items` was retired on 22 Sep 2026 and the table no longer exists; dreams live in `why_decisions`. The line added for it was taken out again.) In `restore.html` a failed batch of 100 is retried row by row so one bad row cannot sink the rest; photo records are re-pointed to the signed-in account; and a new step 4 puts the photo FILES back from the album zip (safe to run twice). The small preview is put back as a copy of the full picture.
- **B1 · The 1,000-row limit.** Supabase returns at most 1,000 rows per request and says nothing. Every list in My Why and Inner Life now reads to its end, page by page (`supaAll_`). Before this, a diary written daily would have started hiding its oldest pages in about three years, and My Why's own export would have been short.
- **B2 · Journey stories.** "Story saved" is said only after the database has confirmed; on failure the writing stays open. A story that could not be READ is no longer shown as an empty page (writing into that would have replaced the real one).
- **B3 · Dates.** "Today" was taken in London time in 22 places, so anything stamped between midnight and 5:30 am in India got yesterday's date; two "plus N days" sums were one day short. All now use the India date (`istToday`) or the device's own calendar (`ymdLocal_`).
- **B4 · Minds I follow in the exports.** My Why's export now carries `minds.json`, `minds-i-follow.md` and a chapter in the readable book; the Hub's readable backup has a "Minds I follow" chapter (before, minds showed under My Circle with one line each).
- **B5 · Two devices.** Decisions, Minds I follow, Think it through, trip day books and journey stories now notice when another device changed the same thing since it was opened. Decision answers merge by themselves, answer by answer (an answer changed elsewhere and not touched here is kept; if both changed the same answer, this screen wins). The others ask: OK keeps this screen, Cancel shows the other version. `casWrite_`, `dcQaSave_`.
- **C1 · A room that could not load says so**, with "Try again", instead of looking empty (mantras, circle, priority, explore list, bucket list, decisions).
- **C3 · The decision checklist** is written first and the old rows removed only after; a failure in between can no longer leave it empty. If the checklist could not be read, it cannot be saved over with the defaults.
- **C5 · No outside site needed.** If jsDelivr cannot be reached, the database library and the zip library load from the app's own `lib` folder (My Why, Inner Life, the Hub, restore).
- **C8 · Typing is not lost when the app is put away.** Saves waiting on their short timer go out the moment the page is hidden (decision answers, the Minds note, Think it through, trip day books).
- `note-editor.js` and `attachments.js` changed: their `?v=` stamps in `why.html` and `index.html` are now 20261207a. Any page that loads them must carry the new stamp.

**Still open from the audit (not built):**
- **C2** no offline safety net · **C4** deletes are permanent, no bin · **C7** the readable backup still leaves out decisions, the bucket list, priority, places, My Mind, Think it through and journey stories (the data file has them) · **C6** photos are stored shrunk; originals are never kept (by design).
- Not protected against a second device: a decision's story (it has History instead), mantras, bucket list, priority, places, My Mind.

**Closed the same day (step 2):**
- **A4** `config.js` now holds the publishable key (`sb_publishable_...`). Tested live by Rahul: sign-in, save, reload, photos. The old keys were switched off in Supabase on 8 Dec 2026 (see KEY-1). Supabase deprecates old-style keys by the end of 2026 (corrected 8 Dec; this line first said early 2027).
- **A2** `sql/myday_setup.sql` is rewritten from the LIVE database's own description of itself (Rahul ran a read-only query; the result is the source). It was run twice on a real Postgres 16 and the result compared with the live description: 360 of 360 lines identical (every column, default, key, check and the row-security switch). `sql/after_restore.sql` is new: run once after a restore so the five self-numbering tables hand out fresh numbers.
- **The live database, as read on 7 Dec 2026:** 22 tables, row security ON for all 22, every rule is "only the owner's rows" (`auth.uid() = user_id`). The photo cellar `myday-album` has three rules (read, add, delete), each limited to the owner's own folder. No table is open.
- **22 tables, not 23.** `bucket_items` was still named in the backup list (`note-editor.js`) and in `audit.html`; it is removed from both, so backups no longer ask for a table that is not there.
- `why_circle.band` only accepts six values and "minds" is not one of them; that is why Minds I follow are stored as band `wider` with `"kind":"mind"` in the page (MF-4). Leave it so.
- `why_decisions`, `why_mantras`, `why_decision_points`, `attachments` and `note_versions` have no `updated_at` column. Never write a save for them that depends on one.

**Rules that come out of this:**
- Whenever a table or column is added in Supabase, `sql/myday_setup.sql` is updated in the same sitting.
- A list is never read with a plain select. Use `supaAll_`.
- A save is never trusted without reading its `error`. Supabase does not throw; it returns the error.
- A date for "today" never goes through `toISOString()`.
- Anything that deletes files must prove, on sample data, that it cannot name a file a page still uses.
- All of the above was tested against a stand-in database. The first real backup, the first real two-device edit and a trial restore into a scratch project are the true tests.

## DZ-5 · Decision page: dark heading with the state's colour; "The first ten" reads as the first ten (6 Dec 2026)

- Picked K3 + F1 + X1 from K1 one slate for all / K2 a dark shade of each state colour / K3 slate with the state's glow; F1 "of 10" under the number / F2 a label in each card / F3 Roman numerals; X1 hide the arrows / X2 keep them.
- The heading sits on the diary's dark slate (#36425f to #44527a) with the state's own colour glowing from the top-left corner and on the top line: gold = thinking it through, violet = decided, teal = it happened, red = walked away. Text is white; the line under the title, the lit step and the main button take a light tint of the state colour.
- "The first ten" tab: every card is one warm brown (no rotating colours), and the number carries a small "OF 10" under it.
- A first-ten question is shown without its typed "3/10:" at the start and without the ">>>" at its end, on the card and on the writing page. Display only: the saved text is not changed, and Copy, Download and Print still give it in full. A question that does not start with "n/10" is shown as typed.
- Screen only, decisions only. Print stays on white paper. Dream pages are untouched.
- Code: CSS block DZ-5 (colours come from --dc-sol, so no per-state rules; the journey's --dm-ink is overridden with the light tint --lt); dcQShow_(q, old); data-of on .dq-n.

## MF-8 · Minds I follow index: more room under the Add row (6 Dec 2026)

- Picked R2 from R1 36 / R2 52 / R3 72. The gap between the search / pencil / Add row and the people is 52 (was 18), on computer and phone. My circle is not changed.

## DZ-4 · Decision page: the heading has its own pencil, the thinking board goes last, more room between questions (6 Dec 2026)

- Picked H1 + T1 + G2 from H1 corner pencil / H2 "Edit heading" pill; T1 end of page / T2 a fourth tab / T3 end of The story; G1 24 / G2 32 / G3 44.
- Heading lock, as on the pillar, diary and mantra pages (HL-1, DY-5): Edit opens the BODY only (questions, the story, the thinking board). The heading keeps its reading look. A round pencil at the heading's bottom-right unlocks it (large picture and its tools, "Add a photo", "Edit details", key points, the date, the stars and the line looking back on a lived decision); the pencil becomes a green tick that locks it again. Done locks everything.
- This corrects HL-1's note that the decision page did not need the lock.
- "Yes, I've decided", "Walk away from it" and the other step buttons still work without Edit (EO-1, J1).
- The thinking board now sits at the end of a decision's page, under whichever tab is open, above "Remove this decision". It still shows only when it has notes, or in Edit.
- 32px between question cards (was 16).
- A dream's page is not changed: its heading opens with Edit and its board stays where it was.
- Code: class dc-hd on #dcWin = heading unlocked; dcHdSet_, #dcHdPen (.hd-pen). 46 heading selectors and 8 handler checks moved from dc-editing to dc-hd; for a dream setDcEditing sets both together. #dcBoardHome / #dcBoardEnd hold the board; openDecision moves it. CSS block DZ-4.
- Trap: changing the photo, name or dates is now two taps (Edit, then the pencil). In print the board also comes last.

## DZ-3 · Decision questions as colour cards, bigger type (6 Dec 2026)

- On a decision page each answered question sits on its own soft colour (teal, gold, violet, rose, then repeating) with a large number beside it. An unanswered question stays white with a dashed edge and a grey number.
- The colours only rotate. They carry no meaning; do not start reading meaning into them.
- Bigger type: the question is about 30% larger, the answer about 35% larger, in the same hand and ink, still on ruled lines.
- The dashed line down the left and the round number badges are gone on screen. Applies to both "My questions" and "The first ten", with Edit on or off.
- Screen only, decisions only. Print, exports, the writing page, "The story" tab and dream pages are untouched.

## MF-7 · A photo on a Minds I follow page (6 Dec 2026)

- A mind's page takes one photo, exactly as a My circle page does: Edit shows "Add a photo"; once added, the big picture carries Change, Fill/Fit, Size, Caption, Remove, and a tap on the picture sets where it centres.
- When reading, the photo sits inside the small taped print at the top right in place of the initial. No big picture when reading.
- The photo is kept in the same store as My circle photos (`MyAlbum` room `circle`, the row's id). Removing a mind removes its photo too.
- Index seats and tiles still show the initial, not the photo.
- Nothing changes until Edit is on (EO-1).

## DZ-2 · Decision heading: the photo moves to the empty right side (6 Dec 2026)

- When a decision has a photo and Edit is off, the photo shows as a taped print on the right of the heading, a little larger than the old thumbnail, with its caption underneath. The small thumbnail beside the title is hidden.
- Tap the print to see the photo full size.
- Phone: a smaller print at the top right; the title and the line wrap beside it.
- No photo: the heading is exactly as before (right side stays empty). Edit on: the large picture with its tools, as before. Dream pages are untouched.

## MF-6 · Minds I follow: their people in plain words, the long note, a lighter index (6 Dec 2026)
- **Their people (R1).** The pop-up's "THEY… / Learns from / Works with / Also on my list" was unclear and is gone. It now reads "Someone close to Arjun": name, *who they are to Arjun · tap one* (Mentor, Teacher, Partner, Co-founder, Co-host, Friend, Family, Student, + other for your own word), and an optional one line. On the page all of their people sit in one row, each with that word; a name that matches someone in Minds I follow still opens their page. The heading line reads "3 people around Arjun". Earlier entries keep their word; the old group is simply no longer shown.
- **The long note (N1).** My circle's note box at the foot of the page, after Their people: folded to one line with its word count, opened by a tap on the heading. In Edit it shows the shared writing tools (no photo or video buttons here) and saves as you type. Hidden when reading if nothing is written. Stored as `note_html` in the page; included in Copy / Download .md and in print.
- **Index shade (S2).** The soft indigo on the Minds I follow index is now about a third as strong, close to My circle's paper.
- **Build note.** The page's foot (Copy · Download · Print · Remove) and the note box now sit outside the redrawn body, so the note's editor keeps its place while entries are added.

## MF-5 · Minds I follow: the page made like a My circle page (6 Dec 2026)
- **Why.** A blank page in Edit showed six large empty headings and lines like "0 questions". The My circle person page was studied in every state and its ways copied, in indigo.
- **Adding is two steps (as My circle).** Step 1: name, what they do · where, following since, the one-line why → "Next — where I follow them". The person is saved at this point. Step 2: "… is in Minds I follow" with the handles → "Skip for now" or "Open …'s page". Both land on the new page, opened in Edit so the first "+" rows are there. "Edit details" (page and index pencil) is one form with everything.
- **The page in Edit.** Each part is a titled card (title between two thin rules) with one white "＋ …" row ("＋ Why I admire Arjun…", "＋ Write what Arjun said…"). Written entries show as plain lines with a small pencil. No count line on an empty part. The heading gains two small chips, "Edit details" and "+ Add a handle".
- **Washes (W1).** The first three parts — Why I admire them, If we ever met, What I liked most — sit on the same soft colour washes as My circle's first three; the other three on plain paper. Reading and Edit both.
- **Writing pages replace the pop-ups.** A "＋ …" row or a pencil opens a full page: Close · the part's name · Save, a question as the heading, a hint, a ruled writing field, then that part's extra lines (What I liked most: where, link, my note in the hand, saved on; In their words: on, when; What I've learned: where from). "Delete this" at the foot of an existing entry. Esc and the phone's Back close the writing page only.
- **Their people** keeps its small pop-up, as My circle does.
- **Kept out, as before:** photo upload, History, the long note, pinning a quote.

## MF-4 · Minds I follow: adding a person failed on the live database — a second way to store, and errors that say why (6 Dec 2026)
- **What happened.** "+ Add mind" answered "Could not save" on the live app. The build had only been tested against a fake database. The likeliest cause: the live `why_circle` table accepts only the six table keys in `band`, so `band = 'minds'` was refused. (Not confirmed — the live database cannot be seen from the build side.)
- **Fix.** Every mind now carries the mark `"kind":"mind"` inside its `page`. Saving tries `band = 'minds'` first; if the database refuses, it stores the row under `band = 'wider'`. A row is a mind if its band is `minds` **or** its page carries the mark (`mdIs_`), so it still never enters the tables, counts, tags or Rising.
- **Errors say why.** "Could not save" / "Could not remove" now add the database's own message. A fault in redrawing after a successful save is reported as "Saved, but the page could not redraw", never as a failed save.
- **Trap.** An old copy of the app (before MF-1) would show a mind stored under `wider` inside The Wider World. Lesson for `ways of working`: anything that writes a new kind of row must be tried once on the live app before it is called done.

## MF-3 · Minds I follow: the same tool row as My circle (6 Dec 2026)
- **M3 with M2's pencil.** Under the heading: the short coloured divider, a "search minds…" line, the round pencil, and a solid indigo "+ Add mind" button. This replaces MF-1's quiet "+ Add" outline (B1).
- **Search** filters the seats and the name list together as you type; it looks at the name, what they do and the one-line why. The table's centre reads "1 of 5" while filtered. It is not saved between visits.
- **Pencil** turns on a simple edit list (navy with a tick while on): each name shows "Edit details" and "Remove". A name still opens the page. Each person's own page keeps its Edit as before.

## MF-2 · My Circle: the two sections told apart — switch above the heading, plain paper, soft indigo (6 Dec 2026)
- **Switch (T3 · S2).** The switch between *My circle* and *Minds I follow* moved above the heading, so you choose the section first and the heading names it. It is a white two-part control: the name in the heading font with the count beside it ("94 people"); the chosen side fills with its own colour, rose for My circle and indigo for Minds I follow. It replaces MF-1's small grey pill under the heading. It still hides while Circle's own Edit is on, and in print.
- **My circle background (W2).** The soft rose wash and the faint people drawing (CB-3, 25 Nov) are removed; the room sits on the same plain paper as every other Why room. The tables, seats and cream place cards are unchanged.
- **Minds I follow background (K1).** The index sits on a soft indigo wash; the orbits stay behind the heading.

## MF-1 · My Circle: Minds I follow — people I admire and have never met (6 Dec 2026)
- **What it is.** A second view of My Circle for people followed from afar. Picks: N5 the name, P1 a switch under Circle's heading ("My circle · n / Minds I follow · n"), A3 one table with a seat each, G1 a page in parts, B1 a quiet "+ Add" outline button, C2 an ice-blue names card, I2 faint dashed orbits behind the index heading and in the corner of each page heading.
- **Index.** The table shows up to 14 seats (then "+n"); the card beside it lists every name with what they do. A seat or a name opens the page. Circle's own search, Edit, tags and Rising are hidden in this view.
- **A page.** Heading: name, what they do, "following since", the one-line why, handles as chips that open the profile, an initial on a polaroid. Six parts: Why I admire them · If we ever met · What I liked most · What I've learned from them · In their words · Their people (Learns from / Works with / Also on my list — a name that matches another mind opens that page). Empty parts are hidden when reading and listed in one faint line.
- **Edit only.** Nothing changes until Edit is on. Edit shows an add button under each part, makes each item tappable (change or delete), and shows "Edit details" and "Remove … from Minds I follow".
- **Pop-ups.** "Someone I admire" (name, what they do · where, following since, handles one per line, the one line). One small pop-up per item; "Something I liked" asks where, link, what it is, my note, saved on.
- **Links.** Only http(s) links are opened; a bare "@name" becomes the profile link on X, YouTube, Instagram and LinkedIn. Saved items are typed by hand — nothing is pulled from any feed.
- **Data.** No new table. They are rows of `why_circle` with `band = 'minds'` (band is free text); the one line is the row's `note`; the rest is the row's `page` JSON `{ v, role, since, handles[], why[], ask[], liked[], learn[], words[], people[] }`. `loadCircle` splits them into `minds`, so they never enter the tables, the counts, the tags or the Rising strip.
- **Also.** Copy, Download .md and Print / PDF (the page as the screen). The one search names these hits "Minds I follow".
- **Left out on purpose.** Priorities, Conversations, How to deal, rhythm, table number, Rising, photo upload, History, pinning a quote.

## DZ-1 · My decision page, roomier: fewer pieces in the heading, the body in three tabs (6 Dec 2026)
- **Heading (H3).** The status was said three times (top line, stamp, "you are here"); now the three steps say it once. The top line, the gold date pill, the stamp and the "you are here / in progress" chips are hidden. One plain line under the title carries the rest: "Decide by 15 Jan 2027 · 40 days left · 7 of 21 answered". Decided pages read "Decided … · to happen by …"; a past page reads "It happened 1 Dec 2026 · target was 15 Jan 2027". Late dates turn the line red.
- **Heading, air.** More padding, the title back up to 25px (19px on the phone; this replaces DH-1's smaller title), a clear gap before the steps, and "Have you decided?" as a plain row on a dashed line instead of a pill box.
- **Body (M3).** *My questions*, *The first ten* and *The story* are three tabs with their counts; one shows at a time and a page opens on the first. A page with one set of questions shows two tabs. The pill headings above each set are hidden on screen (the tab says it).
- **Body, air.** The column is as wide as the heading, cards have more padding, and the gaps between questions are larger.
- **Empty story.** The Story tab says "No story written yet. Press Edit to write it."
- **Print** is unchanged: all three parts print, with their pill headings.
- **Scope.** Decisions only. A dream's page (Bucket List) is untouched.

## VB-5 · Pillar page: the long game's goal tiles wear a dark top (6 Dec 2026)
- **U3.** The top band of each goal tile in "For the long game" is a dark gradient of the goal's own colour (near-dark falling to the deep shade), in place of the mid-tone band. The pale lower part and the board are unchanged.

## TQ-2 · Think it through: "Close this question" is quiet until it is time (6 Dec 2026)
- **C3.** On an open question the Close button is a grey outline while any path is still open. It turns solid green by itself, as you type, once every path is settled and at least one ends in an answer.
- It can be tapped in both states; the existing checks (a question at the top, at least one answer) still apply.
- The italic caption "when the paths that matter are settled" is removed.

## TQ-1 · Think it through: the index is a contents page; one Back on the question page (6 Dec 2026)
- **Index (I1 · R1 · D2).** The list of questions is now a contents page, not cards on a spine: a number, the question, a dotted leader, and the clarity % alone on the right. The state ("2 paths open", "1 waiting" in amber, "Ready to close", "Not started") sits on a quiet line under the question. No rings, no capitals on the right.
- **Divider.** Two titles in the heading font on a thick rule, with the count: *Still thinking* (violet) and *Closed* (green). Closed rows show the answer in italics and the closed date.
- **Top row.** Counts on the left, "＋ Start thinking" on the right. The tagline and the short gradient line under the heading are gone.
- **Delete** stays as a faint × at the end of each row (asks before deleting).
- **My Whiteboard** is one dashed line on the index ("MY WHITEBOARD · N NOTES ›"). A tap opens the board with Pin a note; a tap on the title folds it again. A search hit on a whiteboard note opens it.
- **Question page (B1).** The "← All questions" chip is removed. On an open question the bar's button reads "← BACK" and returns to the index; on the index and in every other room it is "← MY WHY". "Saved" moved onto the clarity line.
- **Kept.** The strip of pillar dots under the bar is shared by every room and stays. Data shape unchanged. Old `.tk-it / .tk-sec / .tk-ring` styles are left in the file, unused.

## FC-1 · Think it through: the question page is a free-flow chart (6 Dec 2026)
- Asked for: free flow, no fixed questions, like a flowchart with yes / no, until it is clear - simple, clean, focused. Picked V1 (the whole chart, top to bottom) from V1 / V2 one path at a time / V3 left to right, after a first round (five fixed steps / outline / three lists) was set aside as the wrong idea. Tried as a live mock before the build. Answer layout: B3 from B1 three boxes in a line / B2 two side by side / B3 boxes only when used.
- The page: the question on top, then boxes joined by lines. One "+" at the end of each open path offers Thought, Split, Find out, End (End then offers Answer or Drop this path). Tap any box to rewrite it. The small x on a box deletes it and everything under it (two taps).
- Kinds, down from six to these: a thought (plain box); a split (pointed box) that forks into labelled paths - YES / NO to start, labels can be renamed, "+ path" adds up to four; a find-out (amber) for something to go and check, with "found" turning it into a thought; an answer (green) that ends a path; a dropped path (grey, struck through).
- "not sure?" on a thought gives it a dotted border - a guess, not a fact.
- An answer starts as one box with "+ first step" and "+ unless" chips; each becomes its own small box only when used, and folds back if left empty.
- Clarity is now counted in paths: settled = ended in an answer or dropped; a path with a find-out on it shows as waiting. "2 of 4 paths settled · 1 waiting". The old per-box "clear / not yet" ticks, fold, the decision record at the bottom (because / first step / look again on) and the "still not clear" list are gone from the page. The list page says "N paths open".
- "Close this question" sits under the chart. It needs at least one answer; the closed card shows the answers the chart reached (joined) and the first "first step". Reopen and "Show my thinking" work as before (the chart shown dimmed).
- DATA: nothing is re-stored and no old field is removed. The saved shape is still { v, tree:{ id, type, text, kids }, final, closed }. Added: kid type 'br' = a path's label (.branch) with its boxes as kids; types 'note' (thought), 'find', 'drop'; .unsure on a thought; .step / .unless on an answer. Older pages open as they are: why / what if / I know / option boxes are drawn as thoughts (their kind-word no longer shows; .clear stays in the data unused); a yes/no box with its two labelled boxes is a split; several boxes hung under one box are drawn side by side as unlabelled paths; final.text / step / when stay in the data.
- Code (inside #iwSrc): tkEnds_, tkGaps_ (now the open path ends), tkClar_, tkMeterTxt_, tkBox_, tkAnsMore_, tkTail_, tkFlow_, tkChart_; tkWire_ rewritten with one delegated listener per render; tkCard_, tkRecord_, tkEndsSplit_ removed; TK_TY gains note / find / drop / br; tkOutline_ (print, export) reads the new kinds. CSS block FC-1 (.tkf-*). The list page and My Whiteboard are unchanged.
- Traps: every older open question now shows a lower clarity (often 0%) until its paths end in answers. On a phone, more than two levels of forks - or one three-way fork under a yes / no - scroll sideways. Not built: inserting a box between two boxes, moving a box, undo. The print of this room is still the outline, not the chart.

## PA-2 · Print as the screen across My Library (6 Dec 2026, favourites.html)
- Picked P2 + X2 + B1, the same as My Why (PA-1).
- Section Print now prints the room as it looks for My Favourites, Podcasts, Movies / Shows, Music, Wisdom Library, My Learning Diary, English, Marathi and Lenses: the top bar, tabs, search row, add buttons and the footer row are left out; the room is scaled to 72% for A4; white page, no shadows. What the search box and filter chips show is what prints, as before.
- Books keeps its own print (MB-25, 3 Dec): cards as on screen with up to three highlight lines each.
- Pages: every page in the Library reader now prints as it looks - Wisdom, Learning Diary, Favourites and Music pages join Book, Podcast, Movie / Show, English and Marathi, which already did (P1, 12 Nov; the same bk-print rules). A lens prints as its page.
- X2: any folded <details> is opened for the sheet and folded again. No other folds were found in testing. Printing leaves Edit first.
- Code: sxPrint_, sxUnfold_ (the PA-1 engine, copied into this file); printLibrary_ returns early into it for every room but Books; frPrint always calls bkPrint_; lnPrint's button prints #lnPage as .sx-target. The old plain-sheet builders (the rest of printLibrary_, the body of frPrint, lnPrint_) stay below, unused, as the fallback. CSS block PA-2, all inside @media print under body.sx-print.
- Traps: tested as PDFs from simple sample entries on desktop Chrome only. The Lenses ROOM showed no cards with the sample data, so its room print is unverified (a single lens page was checked). Real covers and long notes may break pages differently. Colours need "Background graphics". An empty page prints its "Nothing written yet" line.

## HL-1 · Heading lock on the pillar, mantra, chapter and writing pages (6 Dec 2026)
- The diary rule (DY-5) carried on: Edit opens the BODY only; the heading keeps its reading look; a small pencil on the heading unlocks it; the pencil becomes a tick that locks it again. Checked page by page first: needed on pillar, mantra, Life Timeline chapter, writing and trip; not needed on decision (pop-up), dream (own pencil), knot ("Knot" button, own writing pages); person page skipped (nothing typed in its heading).
- Pillar page: Edit no longer opens the chip, the big line, the status box or the picture tools. The pencil sits at the heading's bottom-right (the picture owns the top-right). Each heading field still saves when tapped away from, as before.
- Mantra page: Edit opens only "What it means to me". The line itself, mantra / musing, and the source open through the pencil (top-right of the card). The line's formatting bar shows only while the mantra is unlocked.
- Life Timeline chapter and writing pages: Edit swaps only the body for its editor, with the editor bar pinned above it; the heading stays in its reading dress. The pencil goes on to the full editor of before (title, italic line, date, photo); its tick saves the title and returns to the body. On a phone the bar is one swiped row.
- NOT done: the trip page. Its body is a set of day cards with their own editor, and there was no sample trip to test against - it keeps today's Edit. A brand-new chapter or writing still opens in the full editor (title first).
- Code, why.html: body classes rm-hd (pillar) and mt-hd (mantra) = heading unlocked; rmHdSet_, mtHdSet_, #rmHdPen, #mtHdPen (.hd-pen). 31 pillar CSS lines that dress the heading in Edit moved from body.rm-editing to body.rm-editing.rm-hd (body:not(.rm-editing) to body:not(.rm-hd)); heInline_ runs only when unlocked; the three picture handlers check rm-hd. Inside #iwSrc: body class rd-bedit = body-only editing (reading page + editor swapped in); rdLockKind_, rdBodyEdit_, rdCommitP_; dyTbSync_ and the #dyHdPen handler extended; setRdEditing clears rd-bedit. The diary keeps its own rd-hd road. CSS blocks HL-1 (both documents). No data change.
- Found, not changed: on the pillar page "+ add a step" under each focus note works without Edit.

## PA-1 · Print as the screen across My Why (6 Dec 2026)
- Picked P2 + X2 + B1 from P1 colour / P2 light ink; X1 print what is open / X2 open every fold for the sheet; B1 one build / B2 three batches.
- Section Print now prints the room as it looks, for Priority, Pillars, Circle, Mantras & Musings, Mind, Decisions and Bucket List (dreams): the page chrome, tabs, search boxes and add buttons are left out; the room is scaled to 72% so its desktop layout fits A4; page background white, no shadows; cards are kept whole across page breaks where the browser allows.
- Pages: a knot (My Mind) and a mantra print as their page; a dream page now prints through the decision page's screen print (DH-1) instead of the plain sheet. Pillar, person and decision pages already printed as the screen (PR-2, PR1, DH-1) and are unchanged.
- Inner Life rooms (Life Timeline, Diary, Writings, Trips) print as the screen through the same engine inside the frame. "Think it through" keeps its outline print.
- NOT changed, on purpose: a single diary / timeline / writing page still prints through PR-2 (25 Nov), which was already drawn to follow the screen on A4; a single trip page and the pillar's "print the story" keep their old sheets; the legacy bucket page print (bkPrint) is untouched.
- X2: priority's "What I closed" and any folded <details> are opened for the sheet and folded again afterwards. The other rooms had nothing folded in testing.
- Code: sxPrint_(classes, prep), sxPage_(id, cls), sxUnfold_, sxSection_ in why.html; iwSxPrint_ inside #iwSrc. Body classes sx-print + sx-sec / sx-pg (+ sx-<room>); a printed page's overlay gets .sx-target. Everything is put back on afterprint. All rules sit in CSS block PA-1 inside @media print. printSection() and the dream branch of the decision print still hold their old plain-sheet code below an early return - unused now, kept as the fallback to restore if a room prints badly.
- Traps: colours and card edges need the browser's "Background graphics" option. Tested as PDFs from sample data on desktop Chrome only - not on a real printer, a phone, Safari or Firefox (the 72% scale uses CSS zoom). A long room runs to several sheets. Dark blocks (pillar notes) keep their own print rules.

## DY-5 · My Diary page: heading on dark slate; Edit opens the body, a pencil unlocks the heading (6 Dec 2026)
- Picked R2 + S1 from R1 ink / R2 dusk / R3 slate (the heading's colour) and S1 corner pencil / S2 "edit heading" link. Earlier ideas dropped on the way: a dark list-page heading (D1-D3, a misreading of the ask), a slim heading strip (F1) and a hidden heading with a pop-up (F3).
- A single diary page's heading (label, date seal, title, chips, the facts row) sits on a soft dark blue-slate, #36425f to #44527a, with white and pale-blue text. The writing page below stays cream. Screen only - print keeps its paper.
- Edit (top right) now opens the BODY only. The heading keeps its reading look and cannot be changed. The editor bar sits just above the page and stays pinned while scrolling.
- A small round pencil appears in the heading's top-right corner while editing. A tap unlocks the heading as before (title box, chips, written date, cover photo, the editor bar inside it); the pencil becomes a tick. The tick saves the title and locks the heading again. Done closes everything; a heading left open is saved on Done as before.
- On a phone the diary's editor bar is one row swiped sideways, not three stacked rows.
- Diary pages only. Life Timeline, Trips and Writings pages are untouched (their Edit still opens title and body together).
- Code (inside the embedded Inner Life source, #iwSrc): body class rd-hd = "heading unlocked". The diary's layout rules that used to follow rd-editing now follow rd-hd (49 selector lines switched: body.rd-dy:not(.rd-editing) became :not(.rd-hd), body.rd-dy.rd-editing became .rd-hd) - except the ruled #readerBodyInp rules and .dy-nav, which still follow rd-editing. New: #dyHdPen, #dyTbSlot, dyTbSync_ (moves #rdToolbar between the heading and the slot), dyHdSet_, dyH1Paint_, flag dyHdOpen_. setRdEditing returns early for a diary page so the title is not made editable; leaving Edit with the heading never opened repaints (openReader) instead of committing the title, because a locked title may be the drawn date, not plain text. CSS block DY-5. No data change.
- Trap: the full heading stays on screen while writing, so on a phone the page starts lower than a slim strip would give; it scrolls away as you type. Chips can still be added on the reading page without Edit, as before.

## EO-1 · Decision page: nothing changes until Edit is on (6 Dec 2026)
- Reported: after QL-1 and KP-1 a question, a key point and the date could all be changed on the reading page. Rule restored: a decision's page is read-only until Edit is pressed.
- Reading page: a tap on a question or a key point does nothing but say "Press Edit to write / change this"; "answer >" is hidden on unanswered rows; the date pill and band no longer open the pop-up.
- Edit on: a tap on a question opens the writing page; an answer can also be typed where it sits; a tap on a key point or the date opens "Edit this decision".
- This corrects QL-1's line "no need to press Edit first".
- Picked J1 from J1 (step buttons stay live) / J2 (hidden until Edit): "Yes, I've decided", "Walk away from it", the stars, "Change the line" and "Undo" still work on the reading page, as before. They are actions that move a decision forward, not typing, and each asks before it commits.
- Code: the #dcQA click handler, dcPtsOpen_, and the #dcBand / #dcCd clicks all check .dc-editing first. CSS block EO-1.

## KP-1 · Decisions: key points are given in the pop-ups, read on the page (6 Dec 2026)
- Picked K1 + B + E1 from K1 (one line, add as you go) / K2 (three numbered lines) / K3 (the dashed pill); A (keep the pill on the page) / B (pop-up only); E1 (edit inside "Edit this decision") / E2 (a small key-points pop-up).
- "A new decision" pop-up: a "Key points (optional)" row under the date. Type a point, Enter or ADD - it joins a small list; x removes it. A point typed but not added still saves when the decision is opened. Not shown for a dream.
- On the page the "+ ADD THE KEY POINTS" pill, the inline add line and the Edit-mode x are gone. Points show under the title; a decision with none shows nothing (the heading is one row shorter). A tap on any point opens "Edit this decision" with that point selected.
- "Edit this decision" pop-up: a "Key points" row under the date - every point is a line to retype, x removes it, the last line adds one. Save writes the points with the rest; Cancel drops the changes. A decision with no points gets its first ones here (Edit, then "Edit details").
- Code: dcFKp_ / dcFKpPaint_ / dcFKpAdd_ (new pop-up), dcEKpRow_ / dcEKpAdd_ / dcEKpRead_ (edit pop-up), dcPtsOpen_ (the tap); dcPtsPaint_ now only lists; dcPtsAdd_ and the old #dcPts handlers removed; dcPtsSave_ unchanged and used by both pop-ups (the insert itself does not carry points, so a missing points column still fails softly with its old message). #dcNewModal .modal.dcf may now scroll. CSS block KP-1. No data change (why_decisions.points as before).
- Trap: on a decided decision the Edit pop-up is long; the points sit under the dates and may need a scroll on a phone.

## DH-1 · Decision page: a smaller heading in the same design, and print as the screen (6 Dec 2026)
- Picked S2 + P2 + U1 from S1 / S2 / S3 (heading size), P1 colour / P2 light ink (print), U1 print unanswered as rows / U2 leave them out.
- Heading (S2): title 1.375rem (phone 1.1875rem) for every length - the old 2.125rem / 3rem "short" sizes no longer apply on a decision; stamp at 68% (phone 62%); smaller step dots and names; slimmer "Have you decided?" row; the short underline (.dc-sig) is gone; tighter gaps. An open decision's heading went from 388px to 265px on desktop, 534px to 381px on phone. Same colours, same parts, same order.
- Decisions only: every rule is scoped #dcWin:not(.dm-page), so a dream's boarding pass (My Bucket List) is untouched.
- Print: a decision now prints as its page looks - heading, the one line, cards in the hand, the story - with every button, bar and tool removed. Light ink: white heading, outlined circles and pills. Unanswered questions print as rows (a sealed page's folded ones too), so the sheet can be written on.
- Code: dcPrintScreen_() prints the live page: class dcq-print on body, window.print(), class off on afterprint (and on dcClose_). All print rules sit in CSS block DH-1 inside @media print under body.dcq-print, so nothing shows on screen and no other room's print changes. Leaves Edit and closes the writing page first. A dream keeps the old plain print sheet (prOpen_). Copy and .md exports unchanged.
- Trap: colours and the card edges need the browser's "Background graphics" print option; print-color-adjust:exact is set, but some browsers ignore it.

## QL-1 · Decision page: all questions on one line, each written on its own page (6 Dec 2026)
- Picked Q2 + W2 from Q1 / Q2 / Q3 (line styles) and W1 / W2 (where you write). Answers keep their hand exactly as before: Caveat, 1.25rem on 1.35 ruled lines, pen ink #1f3d7a (measured 20px / 27px on desktop and phone). The first mocks looked wrong only because the mock's web font did not load - mocks now carry the font inside the file.
- Both groups sit on one dashed vertical line. Each group begins with a pill and its count: "My questions · 4 of 11" (teal #23677a) and "The first ten · 3 of 10" (umber #7a5c2e). A page with one set shows one pill.
- An answered question is a white card with the group's colour on its left edge and a filled number; an unanswered one is a slim row with a hollow number and "answer ›".
- Open decision: a tap on any question opens the writing page (no need to press Edit first). The writing page fills the screen: back to the decision, one dash per question (phone: "5 / 21"), "Done for now"; then the question, ruled lines in the hand, Back, "Save · next" ("Save · done" on the last), "skip for now". Typing saves as before (0.7s after the last key, and on every move). Esc closes.
- Sealed decision (decided / lived): the page is read-only; unanswered questions fold into one line per group ("7 unanswered at the time ›"). Edit unlocks everything as before - an answer can be typed where it sits, or opened on the writing page.
- Code: openDecision's checklist block became dcQaPaint_() (also run when Edit ends and when the writing page closes); new dcQaOrder_, dcQaSave_, dcWrOpen_/Paint_/Go_/Close_/Flush_; #dcWr is made on first use, a child of body (z-index 900, above #dcWin 880). Every stop keeps class dc-qa and its answer index (data-dqi; textarea data-dcq) - nothing is re-stored. "NEW" marking after "Bring them in" now goes by the answer's index, not page order. CSS block QL-1. No data change; print and exports untouched (they build their own pages).

## MK-3 · My Mind knot page: every stop is written on its own full page (5 Dec 2026)
- Picked P3 + N1 from P1 (centre pop-up) / P2 (bottom sheet) / P3 (full writing page); N1 (save, then the next stop) / N2 (save, then back to the page). Reason: the page is used on a phone, often late and worried - one question with nothing else in view, and the whole screen for the keyboard.
- A knot now opens on its reading page (the thread), never straight into a form. A tap on any stop - a blank row, a written sheet, a name in a settled knot's fold - opens that stop on the writing page.
- The writing page fills the screen: a slim bar (back to the knot, the progress dashes, "Done for now"), then the question and its boxes exactly as before. "Save · next" saves and moves to the next stop without leaving; "Done for now" and the back arrow save what is typed and return to the thread. The last stop's button reads "Save · done".
- A knot just made (the "Something's on my mind" pop-up) opens straight on its first stop's writing page: openMmPage(id, true).
- Code: the open stop is not moved in the page - .mm-stop.now is dressed as a fixed full-screen layer (CSS block MK-3), so mmCollect_ and every existing handler work unchanged. mmGo_ learns 'close'. renderMmFlow_ no longer auto-opens the first unwritten stop. No data change.

## MK-2 · My Mind knot page: the journal look, and a closed loop for the ending (5 Dec 2026)
- MK-1 looked bland on real knots: one ink, tall empty boxes, an ending made of blanks. Picked V2 (the journal) with V3's ending (the closed loop) from V1 (the colour of the door) / V2 / V3 (the loop).
- The page sits on warm paper (#fdfbf4). The heading keeps MK-1's layout; a hand-drawn stroke in the door's colour replaces the short rule.
- A written stop is a sheet of ruled paper in the hand, its name on a typed tab, its stamp inked and tilted. An unwritten stop on an open knot is one slim dashed row reading "a blank page" (was a tall box saying "left unwritten"). The check's answers are paper tags, in both views. A settled knot's fold now reads "5 pages left blank: ...".
- Earlier endings fold behind one link ("4 earlier endings"), on open and settled knots (mmEndingsHtml_ wraps them in details.mm-early).
- A settled knot ends in one closed loop under the thread (#mmEndSlot now sits after .mm-flow): the outcome and date inside the ring, "The loop closed after 4 weeks.", then only what was written - the line, what helped, next time. Empty fields no longer show. Without a line, "+ add a line for the record" asks for one (a single prompt) and saves settled_line.
- "Reopen this knot" holds the right corner of the foot on every width.
- Code: one CSS block (MK-2, scoped to #mmPage, after MK-1); renderMmPage_ (the loop), renderMmFlow_ (the fold's words), mmEndingsHtml_, one click listener on #mmEnd. No table or column change. Print and exports (mmKnotDoc_) are unchanged.

## MK-1 · My Mind knot page: clean heading, one thread of stops, the ending last (5 Dec 2026)
- Picked H1 + S2 + E2 from H1 (centred heading) / H2 (left heading with a seal); S1 (zig-zag thread like the bucket list) / S2 (one-side index); E1 (ending on top) / E2 (ending as the last stop).
- H1: the heading matches the other My Why rooms. A small label (door, second door, pillar), the knot in large serif, one quiet status row, a short rule. The box, the ring, the "Right now I ..." sentence and the dark NEXT bar are gone from view. The next step, KNOW BY, "living with it", "been here before" and "reopen" stay in the status row as quiet links. The row now also says "open 7 days · 4 of 6 written" (the count the ring carried).
- S2: every stop sits on one dashed thread at the left with a numbered stamp: filled = written, ringed = the one open, hollow = not yet. The side list and the progress dashes are hidden. Each part (The desk, the second desk, The check, Then) wears a pill with its count. The open stop opens in place; a tap on any other stop opens it, as before. The check is still one row until you enter it.
- A settled knot keeps no empty boxes: stops never written fold into one quiet line per part ("2 left unwritten: Mine · not mine, Instead"), and an untouched check into "4 left unchecked: ...". Each name in the line is a link that opens that stop.
- E2: once settled, "how it ended" (what happened, what helped, next time, the look-back, earlier endings) is the last stop on the thread under a green tick stamp. On an open knot, earlier endings stay in the heading.
- Code: one CSS block (MK-1, scoped to #mmPage) at the end of the first stylesheet; renderMmFlow_ (labels in both views, stamps, the fold); renderMmPage_ (status words, #mmEnd moves into #mmEndSlot when settled). No data change. Print and exports use mmKnotDoc_ and are unchanged.

## LN-T1 · Pillar page: the long note's editor bar sits above the divider (5 Dec 2026)
- In Edit the order under "The long note" was heading, short divider, editor bar, text. It is now heading, editor bar, short divider, text.
- One line moved in the page markup (#rmToolbar now comes before .rm-div.short). Reading view, print and exports are unchanged; the bar still hides when the note is folded.

## DK-A2 · Pillar page: Current focus notes on dark paper (5 Dec 2026)
- Picked A2 from A1 (dark cinema tiles, serif line) / A2 (the same notes on dark paper) / A3 (one wide dark frame per habit, like the movie dialogues).
- The Current focus notes keep their pin, tilt, handwriting, steps and big number; only the paper changes: near-black (#141a24, the movie dialogue frame), words in white, underline, tick boxes and number in a pale shade of the pillar colour. Done steps go grey.
- CSS only (one block after HB-2, scoped to #ppS_toward .pp-notes). The notes print dark on purpose (print-color-adjust:exact), otherwise white words would vanish on paper. Exports are text and unchanged.

## TP-B1 · Person page: Their people in Edit looks like the screen (5 Dec 2026)
- Picked B1 from B1 (cross on the chip corner) / B2 (pen and bin inside each chip) / B3 (edit in place under the ring). Undo strip (D1) taken as the default over a confirm box (D2).
- Edit no longer swaps the three rings for a list. The rings stay; each chip (and each In memory name) carries a small red cross on its corner, and the up / down arrows stay for order. A tap on a chip opens the same small form as the reading view; "+ Add someone" opens it empty.
- The cross removes at once and a strip offers Undo for six seconds (pplDelUndo_). The form's own Delete button still asks first.
- Retired: ewPplList_ (the Edit list). Left in place but no longer reachable from this page: the "ppl" branch of the writing room (ewOpen_). Remove it or wire it back on purpose.

## IW-C1 · Person page: In their words opens as the full list (5 Dec 2026)
- Picked by default: C1 (full list first, stack kept) over C2 (stack removed).
- pIw_.all now starts true and is set true each time a person opens. The link under the list reads "See as a stack" (was "Back to the stack"); the stack still offers "See all".

## DQ-1 · Decision page: "Have you decided?" as a slim pill (5 Dec 2026)
- Picked Q1 from Q1 (slim pill row) / Q2 (just a centred button) / Q3 (one quiet line).
- The next-step box (#dcWin .dm-q) is now one soft, see-through pill with a faint gold border. It holds the question (0.98rem), the small links ("walk away from it", "back to thinking it through") and a small rounded button.
- The explanation line under the question is dropped. On a phone the pill wraps to two lines.
- Applies at every stage that uses the box: "Have you decided?", "Did it happen?" / "It was due …", on decisions and bucket-list dreams alike.

## DP-3 · Decision page: the photo becomes a small print beside the title (5 Dec 2026)
- Picked R3 from R1 (polaroid on the right) / R2 (banner across the top) / R3 (small photo beside the title).
- Reading a decision (and a lived page), the heading photo is a small white-framed print tilted -2°, 120px wide (84px on a phone), left of the title in a new #dcNameRow. The caption is hidden; tapping the print opens it full size, as before.
- In Edit the photo goes back to its full-size spot in the heading, so the change / fit / size / caption / remove tools have room. Done returns it to the small print (setDcEditing → dmPlacePoster_).
- "Have you decided?" and the journey row now sit about half a screen higher.

## PE-3b · The empty-part fold applies in the reading view too (5 Dec 2026)
- The empty Trail (and any empty part) still showed in the reading view as "The trail is empty" with its dashed box, because PE-3 only applied in Edit.
- Empty parts now hide in both views, and the "Still empty" strip shows in both, so you can add from either. Print is unchanged.

## PE-3 · My Why pillar page: empty parts fold into one strip in Edit (5 Dec 2026)
- Picked E3 from E1 (no boxes, quiet line) / E2 (one add, not two) / E3 (fold empties into a strip).
- In Edit, any empty part (Current focus, For the long game, Park, The trail) hides completely: no heading, no dashed box, no corner "+ Add" pill.
- One "STILL EMPTY · N PARTS" box sits just above the long note, with a chip for each empty part (its name plus its nudge, e.g. "＋ The trail · Log the first step you took").
- A chip opens that part's own add window (data-ppadd → sxaOpen_). Once a part has its first item, it takes its usual place on the page and the strip shrinks.
- With one empty part the box becomes a slim pill; with none it disappears. The reading view and print are unchanged.
- Known gap: a hidden part keeps its PART number, so a page can show PART I, II, IV.

## FV-P1s · My Favourites: the star comes first (5 Dec 2026)
- Picked P1 from P1 (star column) / P2 (star on the coloured edge) / P3 (star only on starred cards).
- Every card now has a narrow 16px column before the icon. Starred cards show a blue ★ (#2F5A94) there; unstarred cards leave it empty, so icons and titles stay in one straight line.
- The old ★ badge on the icon's corner is removed.

## FV-O · My Favourites: "Other" in walnut (5 Dec 2026)
- Picked O4 from O1 charcoal / O2 mauve / O3 indigo ink / O4 walnut.
- Other (Link) is now walnut #6a5d4d (was navy #2f5187), with secondary colour #9a8c7a. It shows on the card edge and tint, the icon square, the filter chip and the legend dot.

## FV-S2 · My Favourites as soft cards, words first (5 Dec 2026)
- Picked S2 from S1 (soft app tiles) / S2 (soft cards) / S3 (soft labels).
- Each favourite is a card with a pale tint of its kind colour (9%), a soft border and a 4px coloured left edge.
- **Inside each card:** a small tinted icon square (44px) on the left; the title large beside it (1.02rem, up to 2 lines); the site underneath in the kind colour. The ★ badge sits on the icon, and ✎ sits top-right in Edit.
- 2 cards across on desktop, 1 on a phone. The board background is now white; the colour legend underneath stays.
- Replaces the solid-gradient app-icon tiles (FV-H), so the eye lands on the words, not the colour.

## FV-C · My Favourites: Audiobook in bronze (5 Dec 2026)
- Picked C2 from Now (slate) / C1 plum / C2 bronze / C3 indigo / C4 deep ocean.
- Audiobook's colour is now bronze #8a6040 (was slate #5a6b8c). It shows on the tile, the filter chip, the legend dot and in the Keep / Edit windows.
- Its secondary colour (kb) is now #b08866, replacing the old rose #c0707e, which leaned red.
- It's the only warm colour in the row, which is the point: the dark 🎧 shows up better on it.

## FV-S · My Favourites: ★ Star it in Edit (5 Dec 2026)
- The Edit favourite window now has the same "★ STAR IT" checkbox as the Keep a favourite window, bottom-left beside Close.
- Ticking or unticking it stars or unstars the favourite straight away (toggleFav); the ★ badge on the home-screen tile updates.

## FV-I · My Favourites: new Audiobook and Article icons (5 Dec 2026)
- Picked A1 + R2 from A1–A4 / R1–R4.
- Audiobook is now 🎧 (was a line drawing of a book and headphones, the only non-emoji icon in the row). Article is now 📄 (was 📰).
- They change everywhere the kind icon shows: filter chips, the K1 "Keep a favourite" picker and the home-screen tiles. LK_ICON_AUDIOBOOK is kept but no longer used.

## WL-F2 · Wisdom Library quotes in handwriting (5 Dec 2026)
- Picked Q2 (Kalam) from Q1 Caveat / Q2 Kalam / Q3 Cormorant Garamond / Q4 EB Garamond / Q5 Dancing Script / Q6 mix.
- Quotes on the Wisdom Library index (wax-seal line) are now Kalam 400, 1.05rem/1.55, ink #2c3550 (was Newsreader italic). Titles, author line and seals are unchanged.
- Kalam includes Devanagari, so a Marathi quote matches the English ones. Kalam is added to the Google Fonts link, with Caveat as the fallback.

## TK-7 · My Whiteboard spacing (5 Dec 2026)
- Picked C1 from C1 (centred, roomy) / C2 (extra roomy + tilt) / C3 (spread evenly).
- Notes are centred in each row, so on a phone they no longer hug the left edge.
- Gaps between notes are 24px side to side and 26px between rows on desktop (16px on a phone). The board's inner padding is 26/22px on desktop and 18/12px on a phone.

## TK-6 · My Whiteboard notes are free size (5 Dec 2026)
- Picked F3 from F1 (tidy rows) / F2 (packed board) / F3 (grows both ways).
- Each note is as wide as its longest line (title or text), kept between 150px and 320px (or the board's width on a phone). It's as tall as its words.
- It grows live as you type. The drag grip and the scrollbar are gone.
- Notes wrap like real stickies of different sizes; on a phone most become full width. The width is measured from the real font with a canvas, so it also works where CSS field-sizing isn't supported (Safari).

## TK-5 · My Whiteboard returns at the end of Think it through (5 Dec 2026)
- Picked W1 from W1 (open board) / W2 (folded bar) / W3 (sliding strip). The name stays **My Whiteboard**.
- **Heading:** a small handwritten pill in the notes' blue, "My Whiteboard (N)", with *quick notes, half-thoughts* beside it.
- **＋ Pin a note** is on the right and always visible. It replaces the old dashed "+ pin a new note" tile, which only showed in Edit.
- **Notes:** a soft white board holding the sticky notes, about a third of their old height, in a grid (2 across on a phone, 3–4 on desktop). Same colours, pin dot and handwriting as before.
- × delete still shows only in Edit. "Nothing pinned yet" shows when the board is empty.
- Always shown on the list page, even with no notes; hidden inside a question.
- Print and the my-why.html export call the section "My Whiteboard" again.

## TK-4 · Think it through gets a room heading (5 Dec 2026)
- Picked H1 from H1 (classic) / H2 (flowchart mark + pills) / H3 (handwritten accent).
- The heading matches Diary and Mind: "THINK IT THROUGH" eyebrow · **Until it's clear** · *one question, box by box*, then a short purple→green rule.
- Under the rule are the counts "N THINKING · N CLOSED" (moved up from the old top-left line).
- **＋ Start thinking** sits on the right just below the heading. The heading shows on the list page only, not inside a question.

## TK-3 · Think it through: new list page (5 Dec 2026)
- Picks, in order: L1 thinking spine → K3 closed → G2 slate gray, smaller → B lilac boxes with the earlier ring → D2 headings made small and subtle → button N5 "Start thinking".
- **Top row:** "2 thinking · 1 closed" on the left, **＋ Start thinking** on the right.
- **Section headings:** a small handwritten pill (Caveat) with a count circle and a faint italic line beside it:
  - "Still thinking" in pale lilac, with "still open on my desk".
  - "Closed" in pale sage, with "done and decided".
- **Open questions** hang on a purple line. Each has a plain purple clarity ring (% only). Cards have a lilac border, a soft tint and a shadow, plus "N boxes" and a lilac "N not clear yet" pill. An empty question reads "Untitled — tap to write the question" in faint italic.
- **Closed questions** sit on a slate-gray line. Each is a small slate card with a 3px gray edge and a soft sage ✓ circle. Below it: the question in small grey italic, the answer in gray handwriting, and a tiny line with the date, % clear and box count.
- **Loose notes:** now a dashed bar with a count chip and Open › / Close ×.
- In Edit, × delete still shows on every card.

## TK-2 · Think it through: room to think before the record (5 Dec 2026)
- Picked S1 from mocks S1 (open space + dotted line) / S2 (grid paper) / S3 (record docked at the bottom).
- After the last box the flow carries on as a dashed line through an open space at least ~2/3 of a screen tall. A faint "keep going — tap ＋ on any box · this space is for thinking" sits in the middle.
- A "WHERE I LAND" divider, then the Decision record and the "still not clear" list at the very end of the page.
- The space is the same height however long the flow gets. It isn't printed, and a closed question doesn't show it.

## TK-1 · My Why: the Whiteboard becomes "Think it through" (5 Dec 2026)
- Picked after mocks F1 / T / C → T, then vertical layouts V1 / V2 / V3 → **V1 flow down**, then endings E1 / E2 / E3 → **E3 decision record**.
- Room renamed everywhere: index button, rooms bar, search label, export. New icon: a small flowchart (box → two branches).
- **List page:** ＋ New question (the only add point). "Still thinking" cards with a clarity bar, box count and "N not clear yet"; "Closed" cards with ✓ CLOSED seal, answer, first step, look-again date. × delete shows only in Edit.
- **Question page:** ← All questions, clarity meter, then the flow: navy question box → boxes down with arrows. One ＋ ADD UNDER THIS per box opens the six choices (Why? · What if? · I know · Option · Yes/No? · Answer). A Yes/No box gets ＋ YES / NO PATHS, which split into two columns. Every box: ✓ CLEAR / ? NOT YET, ×, fold.
- **Ending (E3):** paths join into a Decision record: my answer · because (filled in from boxes marked clear — WHY? and I KNOW) · first step · look again on. "Still not clear" list underneath; tap one to jump to it. Close asks first if boxes are unclear. Closed → one card, with Show my thinking / Reopen.
- **Clarity %** = 85 × (clear boxes ÷ all boxes) + 15 once any answer is written.
- **Storage — no new table:** each question is one `wip_notes` row with `scope='think'`. heading = the question; body = the whole flow as JSON (`{v, tree, final{text,step,when}, closed{on,p}}`). Saves 0.7 s after typing, at once on add/remove/clear/close. Needs the `scope` column (migrate_board.sql — already used by decision boards); without it the page says so.
- **Old whiteboard notes** are kept untouched in a "Loose notes · N · from the old whiteboard" fold at the bottom (hidden if none).
- Search finds questions by any box text. Print: an open question prints as an outline + record; the list prints every question, then loose notes. Export: inner zip adds think-it-through.json; my-why.html adds a "Think it through" section.
- Trap noted: very deep yes/no inside yes/no gets narrow on a phone (two columns) — fold branches you're done with.

## AU · Library audit fixes (5 Dec 2026, "fix all")
- AU-1 Headings: a note heading counts as a part only when it IS the part's name (optional "my", ":" or a count) - "Quotes from friends", "Characters I liked", "Lines that hit me" stay your own headings (they used to be pulled into Highlights / Who's who on the next quick change). Your own headings before Notes are kept, inside Notes.
- AU-2 Quick changes (☆ / 📌 on the reading page, adding snips to an episode) first check the note is still the latest; if another device changed it nothing is written - the latest is shown and you do it again. Highlights keep bold / italic / links when the note is re-written.
- AU-3 A note that can't be saved (no signal) says "Not saved · kept on this device" and is kept in this browser; it is sent when the connection returns, when the app opens and every minute. If the entry changed elsewhere meanwhile, its page shows "Unsent draft from … - Use the draft / Discard". A save that finishes after the page is closed still goes to the right entry.
- AU-4 Bin: every Delete in the library (entry page, row editor, Learning ×, lenses, podcasts bulk, music) moves the entry to a 30-day Bin (section "bin" + tags "__bin:<room>", "__binon:<date>" - no database change). Files, photos and chapters stay until it leaves the Bin. "Bin · n" button by Export (only when not empty): Restore / Delete for good. After 30 days it is deleted for good (then files, photos, chapters go). If the database ever refuses a "bin" section, Delete asks before deleting for good. Chapter deletes stay immediate.
- AU-5 Learning Diary: "Move the whole diary to the Bin (n, archive included)" shows only in Edit, offers an Export first, needs CLEAR, and moves to the Bin instead of erasing.
- AU-6 Export (now my-library-YYYY-MM-DD.zip): every entry keeps its id; bin.json (what's in the Bin); photos-index.json (every photo's record - path, caption, entry); rooms/<Room>.html (each room readable with whole notes); index.html; Wisdom links right even when two pages share a title.
- AU-7 Notes are cleaned before they are shown, in an inert copy first (no script, frame, on… handler or javascript: link can run); all note parsing happens in an inert document.
- AU-8 Lenses: a save only overwrites the version the page was opened on; if another device saved in between, "Keep mine" or show theirs.
- AU-10 Colours: yellow stars / badges / edit borders are now blue (#2F5A94), the count badge is navy with white text; red delete / warn colours are slate (#3d4e6e). Highlighter marks unchanged.
- AU-11 Pasted big headings (h1 / h2 / h4–h6) become note headings instead of plain text.
- Not done (on purpose): loading notes on demand (AU-9) - today 5,000 entries draw in under 0.1 s per room; it is a large change that touches search, export and every shelf, so it waits until the library actually slows.
- Note: other MyDay pages that read the bookmarks table directly (hub pickers, backup page) don't know about the Bin yet - binned entries could appear there until they are taught to skip section "bin".

## MV-P1 · Movies & Shows = a poster wall (5 Dec 2026, pick P)
- `renderMv_`: the teal list is replaced by tall 2:3 posters (5 across, 3 on phone): a gradient in the kind's colour (or your cover photo, darkened at top and bottom), kind in small caps, the kind icon, the title in big capitals (scales to the poster width so a long word never breaks), the year, ★ as a white badge; ✎ on hover / in Edit. Order as before (★ first, then newest). Tap / Enter opens it.
- Kind colours (no red / orange / mustard): Movie plum #5b4a86 · Series sea-blue #2b7a9a · Drama / Play navy #2f5187 · Stand-up teal #2f6f73 · Concert green #35624d · Documentary sage #4f7a5a · Other slate #5a6b8c.
- The "New movie or show" bar under the wall is gone (empty shelf only); ＋ opens the same window.

## FV-H2 · No "▶ VIDEO" badge on favourites (5 Dec 2026, fix)
- The small "▶ VIDEO" tag on YouTube / Netflix / Prime icons is removed; icons show only the kind glyph and ★.

## FV-P1 · "Keep a favourite" is a window (5 Dec 2026, pick K1)
- The inline form and the "Keep a favourite" bar under the home screen are gone (bar only on an empty shelf). ＋ (and the bar) open `fvAddOpen_`: LINK first - the kind is picked from it ("✓ picked from the link — tap to change"), NAME, the eight kind chips, "★ STAR IT", Cancel / Keep. Enter in LINK moves to NAME; Enter in NAME keeps. Saves type, url, ★ as before.

## FV-H / FV-K · My Favourites = phone home screen, eight kinds (5 Dec 2026, pick F1 + A, Course / Tool dropped)
- Kinds (`LK_KINDS`, `LK_ORDER`, `LK_SAVE`): ♪ Music teal #2f6f73 · 🎙 Podcast & talk purple #6b5b95 (talks merged in) · Audiobook slate #5a6b8c · 📖 E-book green #35624d · 📰 Article forest #2E6640 · ✈ Travel sea-blue #2b7a9a · 🎬 Movie & doc plum #5b4a86 · 🔗 Link navy #2f5187. No red / yellow. `lkKindOf_` also reads talk / TED / lecture / interview → Podcast & talk; movie / film / documentary / doc / series → Movie & doc; travel / trip / vlog / tour → Travel; article / essay / blog / newsletter → Article. `lkGuess_` from links: Netflix / Prime / Hotstar / IMDb → Movie, Medium / Substack → Article, ted.com → Podcast & talk. Old "Podcast" favourites stay where they were.
- Index: one soft home-screen panel, every favourite a rounded app icon in its kind colour (6 across, 3 on phone), name (2 lines max) and the app in small caps under it, ★ as a white corner badge, "▶ VIDEO" badge for YouTube / Netflix / Prime / Hotstar / Vimeo / TED links (not YouTube Music). Kind chips above filter; a colour key at the bottom like a dock. Tap / Enter opens the link.
- Edit: a small ✎ on each icon opens "Edit favourite" (the same inline form - name, link, kind chips, Save, ⊘ delete) in a window.

## WL-V2 · Wisdom Library: no "Upload a saved page" bar (5 Dec 2026, fix)
- The dashed "+ Upload a saved page (.html)" bar under the wax-seal line is removed; the ＋ at the top already opens the same .html picker (tested). The bar stays only on an empty shelf.

## WL-V1 · Wisdom Library = bucket-list line with wax seals (5 Dec 2026, pick V1)
- The tinted note cards are replaced (Wisdom only; other "notes" shelves unchanged): a thin double rule down the centre like a manuscript margin, "❦ From the old books ❦" pill on it, cards alternating left / right (parchment #fffdf8, colour bar on top, pill corners toward the line, title in small capitals, summary in italic, "— WHOSE WORDS" in the card colour). On the line, a wax seal per page in its colour with a Roman numeral (any length; long ones get smaller). ☆/★ top-right (blue), ✎ on hover / in Edit. Order as before (★ first, then newest).
- Tap a card (or Enter) opens the saved page; ＋ / "Upload a saved page" unchanged. Phone: line on the left, cards full width, smaller seals. Print: colours kept, ✎ hidden, a card never splits.

## LN-X1 · Lenses: ＋ opens "Write a lens of my own"; × deletes in Edit (5 Dec 2026, pick D1)
- The dashed "Write a lens of my own — its name / family / Add" bar under the chart is gone (kept only on an empty shelf, where there is no ＋). ＋ opens a small window: NAME, FAMILY as five handwritten pills in their colours (tap one), "Add & open" → the lens opens in Edit as before; an existing name just opens that lens. `lnAddOpen_` / `lnCreate_`.
- In Edit only, a small grey round × sits after each name in the eye chart (darkens on hover, a little bigger on phone); tap → "Delete this lens?" (asks first) → deleted, chart redraws, Edit stays on. Hidden in read mode and print. `lnDelAsk_`.

## LN-H5 · Lenses family headings = handwritten name in a coloured pill (5 Dec 2026, pick "H4 in an H2 pill")
- The tiny "— THINKING · 10 —" caps are replaced: the family name in white Caveat handwriting (1.6rem) inside a filled pill of the family colour with a soft shadow, the count in a small translucent bubble. Prints in colour.

## LN-E1 · Lenses index = an eye chart (5 Dec 2026, pick G3)
- `renderLenses_`: the five family lists become one white card like an optician's chart. Each family is a centred block "— THINKING · 10 —" with its names in the family colour (Thinking navy #2f5187, Decisions green #35624d, Biases purple #6b5b95, Systems forest #2E6640, Life teal #2f6f73 - no red / amber here). Size = how much it's yours: MINE 1.7rem bold, USING 1.3rem, LEARNING 1rem, DRAFT .88rem grey; within a family the order is mine → draft. "N×" uses as a small superscript. A key line at the bottom.
- Hover shows the lens's one line + status; tap opens the lens. Status chips, search, ＋ and "write your own" unchanged. Phone: same chart, names wrap centred, bigger tap padding.

## LD-T1 · Today's three = three index cards side by side (5 Dec 2026, pick T1)
- The gold stack with ‹ 1/3 › is replaced by all three at once: small cream ruled cards, slightly tilted, a colour band for the category (same 7 notebook inks), the learning (tap / Enter opens it), "21 days ago · never recalled" in grey italic, ✓ I KNEW IT. Remembered today → green ✓ stamp, card fades a little, button "KNEW IT TODAY". Header: "Today's three" handwritten, ✓ N OF 3, ↻ SHUFFLE. Phone: one under another.
- Same recall logic (MyRecall); after a tick the three stay in view (no auto-advance).

## ED-1 · Edit stays in its own room (5 Dec 2026, fix)
- Edit (body.editing) used to carry over to every room. `libEditOff_()` now turns it off (button back to "Edit", Learning / Podcast archive views and picks closed) whenever you open another room - room bar, index tiles, the old section chips, browser Back - or go back to the index. Re-opening the same room keeps it.

## LD-N1 · Learning Diary = one notebook page, numbered, no dates (5 Dec 2026, pick L1a)
- `renderLearning_`: the framed cards and month dividers are gone. One cream page "My notebook" (handwritten title), a blue margin line, newest first; each learning on its own ruled line with a handwritten number (1. 2. 3.) in the margin, the heading (rich formatting kept), ★ in blue, its categories as a coloured dot + label at the right (phone: under the line). Category colours: 7 blues / greens / purple / teal in A–Z order (no gold).
- Read: hover a line → ⤴ share (+ ✎) at its right. Edit: ⤴ hidden, "↓ Archive" and × under each line. Today's three, chips, search, Archive door, import / clear unchanged. Print: actions hidden, lines never split.

## MU-U1 · Music index: vinyl timeline for singles, record crate for playlists (5 Dec 2026, pick U1 + PC)
- Singles: the My Why bucket-list zig-zag - dashed centre line, cards alternating left / right (colour bar on top, pill corners toward the line, name ★, singer in handwriting, tag chips, ▶). On the line, a small vinyl record per song with its number on the coloured label; "◉ SINGLES · N" pill on the line. All songs shown (the 7-song fold is gone). Phone: line on the left, cards full width.
- Playlists: record sleeves (colour gradients, name, "SUBTITLE · APP", ▶) standing slightly tilted in a wooden crate labelled PLAYLISTS; hover lifts a sleeve; many playlists scroll sideways.
- Tap a card / sleeve (or Enter) opens the link as before. Edit: ▲ ▼ ✎ on each card and sleeve, ▶ hidden, Add a song / Add a playlist rows as before. Seven-colour palette (blues / greens / purple / teal).

## MV-D1 · Movie dialogues = subtitles on screen, all shown (5 Dec 2026, pick M1)
- "Dialogues I loved" is no longer a stack: every line is shown, each a dark cinema frame (#141a24, soft top glow) - "SCENE 01" top-left, ★ top-right when bookmarked, the line centred in white Newsreader like a subtitle, "— SPEAKER" below in a light tint of that speaker's ink, "⤴ Share" pill bottom-right (same share picture as before).
- `mvDlSub_`; Edit unchanged (cards with ★ / 📌). Print: frames print dark (colours kept), Share hidden, a frame never splits across pages. Phone: smaller text, Share below the line.

## EN-C · English Reads index = a Contents page, newest first, no dates (5 Dec 2026, pick N3a)
- `renderMr_` (English only): one white "Contents" box - numbered rows (01, 02… / 001 past 99) newest added first, "Title ★ ········ Author" (author in a colour picked from the source), the first line / my take in grey with "· N min" under it. No dates, no month groups, no Aa covers. ★ stays in place (no longer floats to the top).
- Search, tag chips and author chips above work as before; tap a row → the article; ✎ appears on hover (faint, always there on phone). Phone: author under the title, the line clamped to 2 rows. Marathi keeps its cards.

## BI-4 · Intro first, as name chips (4 Dec 2026, pick O2)
- Who's who / Big ideas is now the first section on the book page (I), then Highlights; jump bar and Edit follow (Edit: intro I, Highlights II, Chapters III, Lived it IV; pen-mode ＋ ADD lists it first).
- Read page shows a centred row of pill chips (badge · name · ROLE); tap one → its full card opens below (tap again closes); "show all ▾ / hide all ▴" opens every card. Hint: "tap a name for their intro" (ideas: "tap an idea for its details").
- Print shows every full card (chips and hint hidden). Edit keeps the full cards so they can be tapped to edit.

## BI-3 · Intro Edit pop-up with separate boxes (4 Dec 2026, pick E1)
- `bkInOpen_`: Fiction → NAME + ROLE (optional) side by side, INTRO below (stacked on phone). Non-fiction → IDEA, then DETAILS. Enter in a box moves to the intro. No name → asks for it; both empty → removes the entry. Delete asks first.
- Still saved as one line, now "Name (Role) — intro" / "Idea — details"; old lines (any of the BI-2 shapes) open split into the right boxes.
- Parser: an em dash " — " is the separator when present; a plain " - " only counts in older hand-typed lines, so "Lively - funny" in an intro stays whole. Em dashes typed inside an intro are saved as " – ".

## BI-2 · Intro cards read pasted lines the usual ways (4 Dec 2026, fix)
- A line like "Toru Watanabe (Narrator): The protagonist…" was shown whole as a giant bold name. `bkInParts_` now also reads "Name (Role): intro", "Name: intro", "Name (Role) — intro", strips bullets and ** marks; "Name — role — intro" still works.
- Cards in Edit stay white (the general .tap hover grey no longer paints them).

## BI-1 · Book intro section - "Who's who" / "Big ideas" (4 Dec 2026, pick C1)
- A new part on the book page, just before Chapters. Its name follows the book's Kind: Fiction → **Who's who** (main characters, initials badge SF/AF), otherwise → **Big ideas** (main concepts, 01/02 badge). Two-column cards (one on phone): round badge, name, small role in caps, a short intro. Six badge colours (blue / green / purple / teal family). Jump bar gets 👥 WHO'S WHO / 💭 BIG IDEAS. Empty = not shown; prints and exports like the rest.
- Stored in the note as `<h3>Book intro</h3>` then one `<p>` per entry: `Name — role — short intro` (role optional; " - " is turned into " — "). The reader also accepts headings Who's who / The cast / Characters / Big ideas / Main concepts.
- Edit: its own frame (II) with ＋ Add a character / Add a big idea, tap a card to edit or delete; several lines at once add several. Chapters became III and Lived it IV in Edit. In the pen-per-part Edit it has its own ✎ and a ＋ ADD chip.
- Safety: every place that rebuilds the note (edit split, takeaways move, podcast add-to-existing, podcast edit) carries the intro along, so nothing drops it; W-3 Edit finds each part by its ＋ button, not by position.

## LB-1 / LB-2 · Bookcase opens the book notes directly; "continue reading ›" under the cover (4 Dec 2026)
- LB-1: tapping a book on the bookcase now opens its book notes page straight away; the centred pop-up (MB-31) is no longer used.
- LB-2: under the cover's ▶ ── % reading line, a small italic "continue reading ›" (or "start reading" / "read again"), right-aligned in soft green; underlines on hover; hidden in print. The whole line still opens the reader.

## PH-1 · Podcast pinned line = "on air" panel, tap to jump (4 Dec 2026, pick H1)
- The 📌 heading line on a podcast page is now a deep purple panel (#3b2f63→#5b4a86): green live dot + "PINNED · ON AIR · KIND", the line large in white Fraunces, its first point in italic, a white waveform, "SEE THE SNIP ↓" top-right (below the line on phone, hidden in print).
- Tap / Enter → `pdPinGo_` scrolls to that snip in the Highlights track list (visible match by title) and flashes it lilac for ~2s. Replaces the old mic-disc `.hero` (class now `.pdpin`).

## PR-1 · Book & podcast pages print as on screen (4 Dec 2026, pick P1) + Replay renamed Margin quiz
- The HS-1 / HS-3 / HS-4 / HS-5 highlight styles were `@media screen` only, so print fell back to the old stacked / boxed cards. They now apply to print too: book = zig-zag line with 01/02 and % stamps, podcast = numbered track list.
- Print leaves off Share, ⋯, ✕, Listen and Transcript buttons; transcripts stay out (T1); colours print as on screen (print-color-adjust:exact); a card never splits across pages; headings keep with what follows.
- Podcast "↻ Replay" is now "🃏 Margin quiz" everywhere you see it (tab, section heading, share picture, ★ tooltip, "QUIZ PICK" tag in Edit). The note still stores `<h3>Replay picks</h3>` so nothing old breaks.

## PD-MD · Podcast notes from a Snipd .md file (4 Dec 2026)
- Podcasts ＋ menu has a third option, "From a Snipd .md file" (between the PDF and Type it myself). It opens the same Review the snips sheet, with Keep / Takeaway / Skip and ★, duplicate check and Add-to-existing all as for PDFs.
- `pdParseMd_` reads Snipd's Markdown export: Show, Episode title ("Episode | Guest" → guest), publish date, then each "### [mm:ss] ⭐️ Title" as a snip with its bullet points, ⭐ → ★, and the transcript fold (speaker + text from the blockquotes). Show notes are ignored.
- One reader `pdRead_` for PDF and .md, so the PDF picker, "add more" on an episode and the many-files import also take .md files.
- Fix: with no episode number, the year in "· Aug 2026" was being saved as "#2026" in the title; now only "#123" or a bare leading number counts.
- Tested on the BigDeal / Seth Godin export: 17 snips, 7 ★, 17 transcripts, guest and date filled.

## HS-5 · Book highlights on a zig-zag timeline (4 Dec 2026, pick V1)
- Book read page only (screen; print and Edit unchanged). A dashed line runs down the centre; highlight cards alternate left / right like the My Why bucket-list index, with pill corners facing the line.
- A round double-ring stamp sits on the line for each card, number only: typed lines count 01, 02, 03… (CSS counter, shifts if a line is deleted); marked-while-reading lines show % read (or the PDF page number) from a new `data-p` on `.mb-rc`.
- Typed highlights have no label; the existing "N MARKED WHILE READING" heading becomes a dashed pill on the line and is the only divider.
- Width 760px. Phone: line at the left, cards full width indented 64px, stamps 50px.
- Note: an older rule masked `.hl.pr::after` with a book icon; HS-5 clears the mask.

## HS-4 — Typed book highlights wear the "marked while reading" card (M1, 4 Dec 2026)
- Book reading page: typed highlights are now the same cards as lines marked in the reader - white card, colour edge on the left in the line's colour, big coloured quote mark, the line in Fraunces, page number (gold ★ for starred), dark SHARE at the bottom right. Typed first, then "N MARKED WHILE READING" with the reader's cards; both groups 680px wide. Replaces the D2 ribbons (HS-3). Screen only - print keeps its cards.
## HS-3 — Book highlights as a clean numbered list (D2, 4 Dec 2026)
- Book reading page: like the podcast track list - each highlight has a small bookmark ribbon in a deeper shade of its line colour with a white 01 / 02 / 03, the line in the book serif, the page number under it (gold ★ for starred), Share as a small pill, and a hairline between highlights. Replaces HS-1 BK2 / HS-2 (no left rule, no shade). Screen only - print keeps its cards.
## PD-11 — Episode number found in more title shapes (4 Dec 2026)
- Bug: the mic showed "EP" unless the title ended in "#403". Now the number is read from "… #403", "#403 …", "Ep 403" / "Ep. 403", "Episode 403:", "E403" (at the start or after a | · : - separator) and "403. …". The number is taken out of the shown title and shown large under the mic.
- No number at all: the reading page shows nothing (no "EP"); the edit page says "no episode number - add #123 to the title".
## HS-2 — Book highlights without the highlighter shade (N1, 4 Dec 2026)
- Book reading page: the soft colour wash under each highlight's words is gone; each line stays in the book's serif with its thin colour rule at the left, page number (gold ★ for starred) and Share. Podcasts unchanged.
## HS-1 — Every highlight shown, no stack (BK2 books, PD2 podcasts, 4 Dec 2026)
- Reading page: the stack, ‹ n / N › and "See all" are gone - the full list always shows (screen only; Print keeps its card look from MB-22).
- Books (BK2, a marked-up page): no cards - each line in the book's serif with a soft highlighter wash under the words in its colour, a thin colour rule at the left, then the page number (gold ★ for starred) and a small Share.
- Podcasts (PD2, a track list): each snip a numbered track - a round 01 / 02 / 03 in its colour, bold title, points, then time · kind on its own line, 📚 Transcript (opens in place) and Share as small pills; a thin line between tracks; ★ snips keep their gold mark.
## PD-10 — A podcast's edit page = its reading page with quiet edit marks (E1, 4 Dec 2026)
- Edit now uses the book's W-3 rules, scoped to podcasts: no boxes or corner brackets around parts; centred TRACK 01 / 02 / 03 headings with the sound-wave bars at the book's part size; centred sub-line; "+ Add a snip", "⇪ Add more from a PDF", "+ Add a takeaway", "+ Add something I changed" as quiet text on the right after the last item; My take quiet (dashed only on hover).
- Snips keep the slim cards on the coloured rail with the subtle ☆ and 📌 (heading line) and the HEADING tag; tap a snip to edit it.
- The square tile is replaced by the show's studio mic, name and #number (as on the reading page); under it "▶ Listen link ✎" (or "Add a listen link") jumps to the LINK box. The hero says "📌 PINNED AS HEADING LINE".
- An empty part is one thin line: "My takeaways · nothing yet ＋ ADD" (tapping it adds, as the old button did).
- The long note (reading and edit): centred heading at the part size with fading rules, no box (books' MB-19 / MB-21 now cover podcasts too).
## PD-9 + LH-8 — Podcasts as studio mics (Q1 + C3); मराठी heading; English boxes (4 Dec 2026)
- Podcast index (not in Edit): one card per show, biggest first ("No show" last) - a studio microphone in the show's colour (12 muted inks, picked from the show name; no red/yellow) with the show's initials on the band, the show name and episode count; beside it the episodes as slim lines: tiny sound-wave mark, #number, title, ★ for favourites, snips, month. Newest 5 (in the chosen sort), then "+ N more episodes" / "↑ show fewer". The show chips are gone (the mics are the shows). Edit keeps today's tick / archive / delete list.
- Episode page: the small square tile is replaced by the show's studio mic (bigger), the show name and a large #number under it; ▶ Listen is a full-width purple button under the mic (only when the episode has a listening link) - no longer a small link after the guest.
- मराठी room heading: आवडलेले लेख · Marathi articles I kept.
- English article boxes: the मराठी wash in English's indigo - white fading to #f3f4fb, border #e0e3f2 (EN1).
## LH-7 — Room heading = My Why's heading, number for number (4 Dec 2026)
- Checked against My Why's #prHead ("What matters today"): the title was already the same size on desktop (2.1rem = 33.6px). Now everything else matches too: line height 1.5, italic line .95rem (was 1rem), phone title 1.7rem (was 1.5rem), 42px above (38px phone), rule 12px under.
- Note: "My shelf, page by page" is longer than "What matters today", so it spans wider at the same size.
## LH-6 — मराठी before English; new room headings (4 Dec 2026)
- What I read order: Books · मराठी वाचन · English Reads (index cards and room tabs).
- Headings: Books — My shelf, page by page · every book I opened and kept. English — Worth a second read · the articles I didn’t want to lose. Podcasts — Podcast notes · what I learned, episode by episode. Movies & Shows — Screen and stage · films, dramas, comedy, and live shows I loved. Music — Songs on repeat · the music I keep returning to.
## LH-5 — My Library in My Why's backgrounds (4 Dec 2026)
- Behind the page: My Why's wash, linear-gradient(165deg,#fbfcfe,#e9eef6), fixed (was #E0E7F0 with a dot pattern).
- The sheet (index and every room): linear-gradient(165deg,#f9fafc,#f2f4f9), no border, radius 22px, shadow 0 20px 50px rgba(20,30,60,.14) - as My Why's rooms. Room bar corners follow.
- Room heading: 42px above it (38px on phone), as My Why's room headings.
## LH-4 — Library index at My Why's exact sizes (4 Dec 2026)
- Index now uses My Why's ix-X3 numbers: group column 150px, label 1.05rem italic / sub-label .48rem mono; cards 12px padding, radius 14, icon circle 38px (svg 18), name .72rem bold with "My" at 500 / 70%; 8px gaps, row max 560px; side margins 38px. Phone: icon 34px, name .66rem, card 10px padding. The sticky note is .85rem like My Whiteboard (on phone it sits on its own line above the first group).
- The "n KEPT" counts are gone - My Why has none.
## LH-3 — No flash of the old Library page while loading (4 Dec 2026)
- Bug: until the library had loaded, the old chip row and search showed for a few seconds before the new index appeared.
- Now the index (or, with ?room=, the room's bar and heading) is painted as soon as the page opens; the counts fill in once the library has loaded. The old chip row is hidden for good.
## LH-2 — Library rooms get My Why's bar (M1, 4 Dec 2026)
- Inside a room the navy header gives way to a white bar that stays on top while scrolling: ← MY LIBRARY pill (back to the index, where ← Hub was), the group name in italics, the lavender My Favourites note on the right; under it the group's three rooms as tabs (icon + name), the open one underlined in its ink - one tap between Books / English Reads / मराठी वाचन, etc. Favourites shows only the pill and its name (no tabs, no note).
- The old "← MY LIBRARY" link above the room heading is gone (the pill replaces it). The index keeps the navy header with ← Hub.
## LH-1 — My Library opens on an index like My Why; every room gets a heading (4 Dec 2026)
- Opening My Library shows an index (the old chip row is gone): three groups with an italic label on the left and three room cards each - What I read (Books, English Reads, मराठी वाचन), What I watch & hear (Podcasts, Movies & Shows, Music), What I learn (Learning Diary, Lenses, Wisdom Library). Cards: icon in a soft circle, "My <room>" in the room's ink, "n KEPT". My Favourites is a lavender sticky note at the top right. Search all of My Library… under the groups lists matches from every room; tap one → its room and the entry open.
- Each room opens with ← MY LIBRARY and a centred heading: MY LIBRARY / title / italic line / colour rule. Books: Every book I have lived with · read, marked, kept. English: Words worth keeping · articles I came back to. मराठी: माझ्या मनातलं मराठी · the Marathi that stayed with me. Podcasts: Voices worth a second listen · the episodes that stayed. Movies & Shows: Stories on screen · what I watched, and why it stayed. Music: The soundtrack of my days · songs I keep returning to. Learning Diary: What I learned · a diary of getting better. Lenses: Ways of seeing · the models I think with. Wisdom Library: Ideas that outlast me · timeless lines, kept close. Favourites: The links I come back to · my corner of the internet.
- Hero line: "What I read, what I watch and hear, and what I learn."
- Address: ?room=<key> opens a room directly; the browser Back returns to the index. ?open=<id> still opens an entry. On the index, Edit and Print hide (they belong to a room); Export and Sign out stay.
## MB-31 — Book pop-up (P2), bookcase without its box (B1), ❦ under the reading shelf (L1) (4 Dec 2026)
- Tapping a book on the bookcase opens its spread as a pop-up in the middle of the screen (phone and desktop) over a dimmed page; the bookcase no longer moves. Closes with ×, a tap outside, or Esc; Continue reading / Open book notes close it first. The page behind doesn't scroll while it is open.
- The bookcase has no cream box any more - piles stand on the page with their wooden bases, like My Reading Shelf.
- Under My Reading Shelf: the long wooden ledge is replaced by a ❦ chapter-break ornament with hairlines fading out to each side.
## MB-29 + MB-30 — Spread buttons; reading shelf without a background (R1, 3 Dec 2026)
- Open spread: the ✎ Edit button is gone (the notes page has Edit). "Open book page" is now "Open book notes →".
- My Reading Shelf: no dark box any more - the covers stand on a wooden ledge like the bookcase below; label and progress in the page's own inks. The empty-shelf message is a quiet line.
## MB-28 — Bookcase tweaks (3 Dec 2026)
- The open spread shows one line (the heading line, else the first line kept), "A LINE FROM THIS BOOK", then "+ N MORE IN THE BOOK".
- No ribbons: removed the mint ribbon on My Reading Shelf covers and the one hanging under a book in its pile (it marked books on the reading shelf - the shelf itself already shows that).
## MB-27 — Books index as a bookcase (A2, 3 Dec 2026)
- Library → Books no longer lists big cards. Books lie flat in piles (Life Timeline look), names reading straight; one pile per book's first tag (else Fiction / Non-fiction, else "Other", last). Inside a pile: favourites first, then A–Z (ignoring The/A). Thicker book = more pages; width varies a little per book.
- At the start of each book: its real EPUB cover when there is one (small picture), else a first-letter badge (also shown while a cover loads). ★ = favourite; a mint ribbon = on My Reading Shelf; author surname at the right (desktop).
- Tap (or Enter) a book → a two-page spread opens under its pile: cover, FICTION/NON-FICTION/BOOK, ★, author, status (n% read / Finished / Not started / On paper), file, lines kept, tags, progress; right page: the heading line + 2 more lines (typed + marked while reading, no repeats), "+ N MORE IN THE BOOK"; ▶ Continue reading / Read the book (books with a file), Open book page →, ✎ Edit. Tap again or × closes. The open book stays open across re-renders.
- My Reading Shelf: same books and behaviour (tap opens the reader; a paper book its page; ✕ unpins in Edit), now a dark lit display shelf with a mint ribbon on each cover.
- Kept: + Add a book, ⤓ BOOK FILES, the Add-a-book door, tag chips, search. Search now also finds lines kept while reading.
- Print unchanged: it builds the old cards itself (bbCardHtml_), newest first, with 3 more lines each (MB-25).
## MB-26 — Books audit fixes: safe saving across devices, offline, full export, own library copies (3 Dec 2026)
- **Saving (was: last device to save wiped the other's lines).** Every save now reads what is stored first and joins: highlights and bookmarks by id; a removal is remembered as lens.gone.{hl,bm}[id] = time and an undo as lens.rev = time (later wins; capped 400 each). Other lens fields (pos, pct, done, pin, hdh…) come from this device only if it changed them since its last save. A place saved for an old file is ignored once the file is replaced. Tested: a phone's highlight + bookmark survive a laptop page turn; a removal on one device stays removed; undo works.
- **Offline (was: silent loss).** Until a save lands, a copy waits on the device (localStorage mbPend:<id>). It is sent again when back online, every minute, and on the next app load. One toast: "Not saved yet - no connection…", then "Saved".
- **Export.** The main export now also has chapters.json (every chapter - they were never exported) and books.html (each book: notes, lines marked while reading with colour, bookmarks, chapters, progress; opens in any browser). Book files are a separate download: ⤓ BOOK FILES on the Books shelf head → book-files-<date>.zip (books/, covers/, book-files.json); books.html names each book's file.
- **Own library copies.** lib/ holds supabase.min.js (+ 591.supabase.js), jszip.min.js, epub.min.js, pdf.min.js, pdf.worker.min.js - the same pinned versions. The outside sites load first; if they fail the app uses lib/. Upload the lib folder next to favourites.html. (Other MyDay pages still use the outside sites only.)
- **Replacing a book file** now asks first, and keeps the shelf place and heading line (bookmarks and reading place restart - pages differ). Removing a file keeps the heading line too.
- **Delete from the quick row editor and bulk delete** now also remove the book file and cover from storage.
- Bookmark % in the ✎ list is worked out from the book when it can be (no more 0% for an early bookmark).
## MB-25 — Books list prints as on screen, with a few lines each (pick B, 3 Dec 2026)
- Library → Books → Print: no longer a plain text list. Prints the book cards as on screen (cover, kind, title, author, heading line, tags) under a small centred "MY LIBRARY · Books · N BOOKS".
- Under each heading line: up to 3 more highlights (typed + marked while reading, no repeats of the heading line) in small italic with a thin line in the book's colour; "+ N MORE IN THE BOOK" when there are more.
- Left out: hero, search, tabs, My Reading Shelf, Add a book, ✎, shelf tags (· IN YOUR LIBRARY), "✎ n highlights while reading", "No notes yet…". Follows the active filter. Other sections' print unchanged.
## MB-24 — Page bookmarks (A); shelf mark is now an open book (S2); phone reader bar fixed (3 Dec 2026)
- Reader: a ribbon on the top-right corner of the page (on the printed page itself for a PDF). Faint outline = not kept; tap → it drops in green ("Page bookmarked"); tap again to remove. Several bookmarks per book.
- Saved in the book's lens as bm[] - {id, cfi (EPUB) or pg (PDF), pct, ch (chapter name / "Page N"), at} - so phone and desktop share them. An EPUB page shows the ribbon if any bookmark falls inside it.
- ✎ panel: two tabs, BOOKMARKS n / HIGHLIGHTS n. Bookmark rows (in book order): chapter, % (and page for PDF), date; tap to jump, ✕ to remove.
- Shelf mark (reader "On shelf ✓" and the book page button under the cover) changed from a bookmark shape to an open book, so the bookmark shape means only a page bookmark.
- Fix: since MB-23 the phone reader bar pushed Aa off the screen. On phone the EPUB/PDF tag hides and "On shelf ✓" shows as the icon + ✓.
## MB-23 — Reader: straight to the book page; "On shelf ✓" readable (A + P1, 3 Dec 2026)
- Reader top bar: a "▤ Book page" button sits beside "← Shelf" (icon only on phone). One tap closes the book and opens its book page. Hidden when you came from the book page, since Back already says "← Book page".
- "On shelf ✓" was dark green on the wood desk - nearly invisible. Now soft mint glass: light mint text, faint mint fill and outline (same in night theme).
## MB-22 — Print shows every highlight (pick A, 3 Dec 2026)
- Bug: with 2+ typed highlights the page shows a card stack, and Print / PDF printed only the top card.
- Now print leaves out the stack and its ‹ 1/N › / See all / Share buttons and prints the full list - one card per line, same colours as on screen. Also covers podcasts' snips (same stack) and hides the ⋯ / Share / Remove buttons on lines marked while reading.
## MB-21 — The long note without a box (pick A, 3 Dec 2026)
- Book page, reading and edit: the long note is plain text on the page (no white box, border or rounded corners), like the other parts.
- Edit: the formatting row is a faint strip with one hairline under it (full strength on hover/typing); the writing area has no border. An empty note shows faint "Write your long note…" so you can see where to type. Podcasts untouched.
## MB-20 — Chapter "＋ ADD" fixed; long note goes last (3 Dec 2026)
- Bug: in a book's Edit with no chapters, tapping "Chapters · nothing yet ＋ ADD" opened the add menu and the same tap closed it straight away (the click reached the page, which shuts open menus). Now the tap stops there; the menu stays and "Type or paste a chapter" opens a new chapter.
- Book reading page order is now: Highlights → Chapters → Lived it → Margin quiz → The long note. Podcasts keep their old order.
## MB-19 — The long note heading matches the other parts (3 Dec 2026)
- Book page (read + edit): "The long note" is no longer a white card with a coloured top bar. It now uses the same heading as Highlights / Chapters / Lived it — centred Fraunces 600, 1.45rem (1.3rem on phone), thin side rules in the book colour.
- Word count and ▾ OPEN sit as one small centred line under it. Tap-to-open/fold unchanged. Podcasts untouched.
## MB-18 · A quieter book heading: a round bookmark before the cover (S-1) and a thin ▶ ── % line under it (Q-3b) (3 Dec 2026)
- favourites.html only. Replaces MB-10's two green pills under the cover.
- `mbHcol_` now builds `.mb-hwrap`: the bookmark (`mbPinBtn_`), then `.mb-hcol2` holding the cover and the reading line (`mbContBtn_`). The ids `#mbPin` / `#mbCont` and their wiring are unchanged.
- **Bookmark** (`.mb-pin2`):
  - a 30px round button (26px on phone) just left of the cover;
  - filled green on pale green = on my reading shelf; grey outline = not;
  - tap to keep / remove (toast as before);
  - paper books show it too.
- **Reading line** (`.mb-cline`, books with a file):
  - exactly the cover's width: ▶, a 3px bar, then the % (START before beginning, DONE when finished);
  - the whole line is the tap target (a soft green wash on hover) and opens the reader where you stopped.
- Edit is unchanged (the F-1 file box under the cover; no bookmark).
- **Tested** on desktop and phone: off → tap → on (saved as a pin); the line opens the reader; Edit shows the file box. No errors.

## MB-17 · ＋ Add after the very last line; reading lines line up with your note's lines in Edit (3 Dec 2026)
- favourites.html only, in a book's Edit.
- **Chapters:** "＋ Add a chapter" moved inside the Contents card, right under the last chapter row, small and on the right (before "N CHAPTERS · N MIN").
- **Highlights:** "＋ Add a highlight" comes after the last line, below the "marked while reading" cards when there are any (reverses MB-16's order); still on the right.
- **Alignment in Edit:** the "marked while reading" cards line up exactly with your note's highlight cards (same left and right edge, measured equal on desktop and phone).
  - Same padding: 16 / 76 / 14 / 18, or 14 / 40 / 12 / 14 on phone.
  - Text in the same size (Fraunces 400, 1.15rem; 1.04rem on phone).
  - The ⋯ menu is hidden in Edit.

## MB-16 · Book Edit polish: centred sub-line, ＋ Add on the right after the last item, quiet "my take", confirm before deleting, delete chapters on the page (3 Dec 2026)
- favourites.html only, scoped to a book's Edit.
- Part sub-lines ("in the book's words") are centred.
- **＋ Add …** lines sit on the right (`display:block; margin-left:auto; text-align:right`) after the last item: Highlights, Lived it, Chapters.
  - In Highlights, "＋ Add a highlight" now comes right after your note's highlights; the "marked while reading" cards follow it.
- **Chapters:**
  - The header "＋ Chapter" is hidden in Edit; "＋ Add a chapter" sits on the right after the Contents list (`.ch-add2` → `chMenu_`). An empty list stays the thin line (MB-15).
  - In Edit, each chapter row has a small ✕ (`.ch-x`); `chDelAsk_` asks, then deletes the chapter and its pictures.
- **My take in one line:** no label, no dashed box; a small grey placeholder that shows a dashed underline only on hover / focus.
- **Ask before deleting** (`mbAsk_`, a small sheet: "Keep it" / "Delete"):
  - a note highlight (Delete in its dialog, `bkHlD`);
  - a Lived it line (`bkItDel`);
  - a line marked while reading (✕ Remove on the page, `mbHlAskRm_`);
  - a chapter.
  - The reader's own ✎ list keeps Undo instead.
- **Tested** on desktop and phone: chapter ✕ → ask → Keep leaves 2, Delete leaves 1; reading-line Remove asks and removes; note-highlight Delete asks and removes; add lines right-aligned in order; my take quiet. No errors.

## MB-15 · A book's Edit is the whole page at once again, clean, with empty parts as thin lines (W-3) (3 Dec 2026)
- favourites.html only. Replaces MB-11 / MB-14's part-by-part Edit: `mbE2On_` now returns false (the E-2 code stays but is unused).
- **Tap Edit** and the full editor (`bkRenderEdit_`) opens with everything editable together:
  - title, tags, heading line, my take;
  - author / kind / came from;
  - every highlight (★ / 📌), every lived-it line;
  - chapters and the long note.
  - Top-bar Done saves as before.
- **Clean** (scoped to `body.fr-editing.fr-book… .bkp`):
  - no corner brackets (`.bl` / `.br` and `::before` / `::after`) and no part borders;
  - "+ Add …" is a quiet grey text line, not a dashed box;
  - the EDITING hint is small and grey.
  - F-1's book file box stays under the cover.
- **Empty parts** (`mbW3_`) stay in place as one thin dashed line, "**Chapters** · nothing yet ＋ ADD":
  - Highlights and Lived it go straight to their add dialog;
  - Chapters opens the chapter menu (an empty chapter list hides via `data-edq`, and its line shows through CSS `#bkS_ch.hidden + .mb-thin`);
  - The long note opens the note editor.
- Lines marked while reading appear inside Highlights with ✕ Remove (and ↗ Share).
- **Tested** on desktop and phone: a full book shows thin lines only for Chapters and Long note; a blank book shows four thin lines; the Highlights line opens Add a highlight, Lived it opens Add something I changed, Long note opens the editor; the reading line shows with Remove; no brackets. No errors.

## MB-14 · A clean book Edit (C-1): grey ✎ by each title, one "＋ ADD" line, no empty boxes (3 Dec 2026)
- favourites.html only. Replaces MB-11's yellow chips and dashed "Nothing here yet" placeholders (`mbE2_` rewritten). Opening a part in place, ✓ Done, and F-1's file box are unchanged.
- **Page:**
  - A quiet grey "EDITING" label on top.
  - A small grey ✎ circle (`.mb-e2p`) beside the book title (opens the heading: title, tags, author, heading line, my take, author / kind / came from), beside Highlights, Lived it and The long note.
  - Chapters keep their own ＋ Chapter.
- **One add line** (`.mb-e2add`) under Author / Kind: **＋ ADD · Highlight · Chapter · Lived it · Long note** (dashed pills).
  - Highlight / Lived it open that part and go straight to its "add" dialog.
  - Chapter opens the chapter menu (type / from PDFs).
  - Long note opens the note editor.
- **Empty parts are not shown in Edit.** An empty chapter list hides too (`data-edq` in `chLoad_`). A blank book is just the heading, the file box, Author and the add line.
- **Tested** on desktop and phone: pencils on the title / Highlights / Lived it; no placeholders; blank-book Highlight → the Add a highlight dialog; Chapter → its menu; Long note → editor; Lived it → open. No errors.

## MB-13 · Fix: the pinned reading line shows on the Books card; "Open in book" leaves the card footer (3 Dec 2026)
- favourites.html only.
- **Shelf card:** `bkShelfLine_` now returns the line pinned as heading while reading (`mbHdOf_`) first. Before, the card kept showing the note's old 📌 / first ★ line even after a reading line was pinned (MB-12 only changed the book page).
- **Card footer:** the "Open in book →" button is removed from the "marked while reading" cards; it lives in the ⋯ menu now (MB-12). The footer keeps the %, the HEADING LINE tag and ↗ Share (✕ Remove in Edit).
- **Tested:** the shelf card changed from the note's line to the pinned "Save. Just save."; no Open-in-book buttons on the cards; the ⋯ menu still offers it. No errors.

## MB-12 · A quieter heading-line label (L-1); pin a line marked while reading as the heading from a ⋯ menu (P-3) (3 Dec 2026)
- favourites.html only. **No SQL.**
- **L-1:** in the heading editor, "— your 📌 heading line" (big italic, red pin) becomes `.mb-hdl`: a thin grey outline pin with **YOUR HEADING LINE** in small grey mono caps.
  - The E-2 chip "Pick a heading line" uses the same grey pin (`MB_PINS_`).
  - The empty placeholder reads "pin a highlight to show it here".
- **P-3:** each "marked while reading" card on the book page (reading mode only; hidden in Edit) has a faint **⋯** top-right. It opens a small menu: **Use as heading line** (or **Remove as heading line**), **↗ Share as picture**, and **Open in book →** (when there is a file).
- **The pin:**
  - It is stored as `lens.hdh` (the highlight's id) and wins over the note's 📌 (`mbHdOf_`) in the read hero and in the heading editor.
  - The hero's by-line adds a grey "· MARKED WHILE READING"; the pinned card gets a navy **HEADING LINE** tag.
- **One heading line at a time:**
  - Pinning a reading line also clears a 📌 in the note (`bkNoteSave_`).
  - Pinning a note line in the editor clears `lens.hdh` (`mbHdClear_`).
  - Unpinning brings back the note's own heading line.
- **Tested** on desktop and phone: menu opens; pin → hero becomes the reading line with the "marked while reading" mark and the card tag; the heading editor shows the same line with the new quiet label; unpin restores the note's line. No errors.

## MB-11 · A book's Edit is its reading page with ✎ on each part (E-2); the book file sits under the cover (F-1) (3 Dec 2026)
- favourites.html only, for section **books** (podcasts, Marathi articles, movies and doc pages keep their own editors). **No SQL.**
- **Tap Edit** (`mbE2On_`): `bkRender_` draws the **reading page**, built from the live, unsaved edit (`frNoteHtml_()`), then `mbE2_` adds:
  - an "✎ EDITING · TAP ✎ ON ANY PART" pill on top;
  - under the heading: **✎ Edit heading**, plus **✎ My take in one line** when it is empty and **📌 Pick a heading line** (which opens Highlights) when there is none;
  - **✎ Edit** under Author / Kind;
  - **✎ Edit this part** under Highlights and Lived it, and **✎ Edit the long note** on the long note;
  - Chapters show their own ＋ Chapter (`data-ed`);
  - empty parts become dashed placeholders ("Nothing here yet" + one ✎ button): Highlights ("· or select words while reading" when there is a file), Lived it, The long note. A blank book is a checklist.
- **F-1:** where Continue reading + Keep on my shelf sit, Edit shows a soft green **BOOK FILE · EPUB · 1.7 MB** box with ⇪ Replace / 🗑 Remove.
  - With no file, a dashed **NO BOOK FILE · ⇪ Attach EPUB or PDF**.
  - The same box sits under the cover in the heading editor.
  - On a phone it becomes one line under the title block.
  - Removing a file now keeps its shelf pin.
- **One part opens at a time** (`bkPart_` = head | hl | lv | long; `mbE2Open_`):
  - That part's block in the reading page is swapped for a slot (`.mb-e2slot`, a pale-gold outline). `bkRenderEdit_(r, slot)` draws the full old editor inside it, and `mbE2Post_` hides everything but that part (it runs after every editor redraw, so adding and reordering keep working).
  - The rest of the page fades (`.mb-e2dim`).
  - **✓ Done with …** closes it. Closing the heading saves a changed title at once.
  - Highlights also lists the lines marked while reading, each with ✕ Remove.
  - The long note opens the note editor (`bk-lnfold` off).
  - Read-view ids that the editor reuses (`bkS_ch`, `bkLong`) are renamed while a part is open.
- **Highlights fix:** "marked while reading" cards show **✕ Remove only in Edit**; reading mode shows ↗ Share and Open in book. Before this, Edit did not show them at all.
- Edit on/off and opening a page reset to no part open; top-bar Done works as before (the note is composed back into one).
- **Tested** on desktop and phone: pencils on a full book; heading open → title edited → Done → new title shows and stays after Edit closes; Highlights open (2 marked lines, Remove → 1, slot stays open); Lived it open; long note open with the note editor showing; Edit off → no pencils, Continue back; blank book shows the Highlights / Lived it / Long note placeholders and NO BOOK FILE; its Highlights placeholder opens the editor. No errors.

## MB-10 · Continue reading + "Keep on my shelf" move into the book heading (H-1, W-6) (3 Dec 2026)
- favourites.html only. MB-5's separate row under the heading is gone (`mbActsRow_` returns '').
- **Placement** (`mbHcol_`): in the book page's read view, the cover sits in a column (`.mb-hcol`), and `.mb-hb` under it holds:
  - **▶ CONTINUE READING · 61%** (or START READING / READ AGAIN; the format is no longer shown);
  - the shelf button below it.
  - Small mono pills: .56rem, uppercase.
  - A paper book (no file) shows only the shelf button.
- **Phone:** `.mb-hcol` is `display:contents` and `.row1` wraps, so the title keeps its full width and the buttons sit on their own line, right-aligned under the cover.
- **Wording (W-6)**, the same idea everywhere:
  - **Book page:** button "Keep on my shelf" → "On my reading shelf ✓".
  - **Reader top bar:** Keep / On shelf ✓.
  - **Toasts:** "On your reading shelf" / "Off your reading shelf".
  - **Shelf:** the row heading is **MY READING SHELF**; the head count reads "· N ON MY SHELF"; a card's kicker reads "· ◆ ON MY READING SHELF". The empty line says to tap "Keep on my shelf".
  - Data is unchanged (`lens.pin`).

## MB-9 · Share a highlight as a picture (3 Dec 2026)
- favourites.html only. **No SQL.**
- **Where:**
  - **↗ Share** in the reader's THIS HIGHLIGHT bar (green; Remove shrinks to a 🗑);
  - a green **↗** on each line of the ✎ list, beside its ✕;
  - **↗ Share** on each "marked while reading" card on the book page, before ✕ Remove.
- **The picture** (`mbShDraw_`, canvas 1080 × 608), fixed as chosen: **Clean white**, **Wide 16:9**, **Book** font (Newsreader), **left**-aligned.
  - A 16px stripe down the left in the accent colour, and a big Fraunces opening mark in the same colour.
  - The line in navy; long lines shrink to fit, and anything longer still ends in "…".
  - Footer: the book's real cover (downloaded as a blob so the canvas stays shareable; cloth colour + initial if none), title (Fraunces), then author · % or PAGE n (Plex Mono).
- **The sheet** (`mbShareOpen_`):
  - A live preview.
  - **Colour:** five dots, starting at the highlight's own colour (old mint / sky / lilac map to green / blue / purple).
  - **Show:** My note (greyed "none yet" when the line has no note), Book cover, Title & author, Where in the book, Big quote mark, "My Library" mark. Ticks are remembered per device (`localStorage mbShare`); the default is all on except the mark.
  - **Buttons:** **↗ Share** (phone: the system share sheet with the PNG; a desktop without file sharing saves instead), **Copy image** (clipboard; falls back to save), **Save image** (`<Book-title>-highlight.png`). On a phone, Share is full-width on top.
- The picture is made on the device and never uploaded.
- **Tested** on desktop and phone: share from a book-page card (preview with the real cover; colour / tick changes redraw; Save downloads; ticks remembered) and from a tapped highlight in the reader. No errors.

## MB-8 · Lines marked while reading read as pull-quotes (F-2); the stray grey bar is gone (3 Dec 2026)
- favourites.html only.
- **Book-page cards** (`.mb-rc q`): Fraunces 500, 1.12rem (1.04rem on phone), upright, ink `#1d2b4a`.
  - A big opening mark (`::before`, Fraunces 2.2rem) in the highlight's own colour (`--hc` from the card's colour class) opens each line, so the inline quote marks are dropped.
  - The note, %, Open in book and Remove are unchanged.
- **Fix:** `#typeTabs` (the old category strip, always empty since tags replaced categories) kept its grey background and padding, so it showed as a thin grey bar between the section chips and the tag pills. `#typeTabs:empty { display:none }`.

## MB-7 · Removing highlights (U-3); marks no longer drift; the other device's lines show when you open the book (3 Dec 2026)
- favourites.html only. **No SQL.**
- **Tap a highlight.** It gets a navy outline (`g.mb-hsel` for EPUB, `.mb-hlay .sel` for PDF), and the docked bar becomes **THIS HIGHLIGHT**: its colour ringed, ✎ Note, **🗑 Remove**.
  - A tap on a highlight never turns the page. `mbHlAt_` hit-tests the marks before the edge-tap rule runs.
- **Select over a highlight.** If a selection touches existing highlights, the bar reads **ALREADY HIGHLIGHTED** (or "N HIGHLIGHTS IN YOUR SELECTION") and adds 🗑 Remove, which removes them all.
  - EPUB checks overlap with `contents.range(cfi)` against the selection range; PDF checks rectangle overlap on the same page.
- **Lists.** Each line in the reader's ✎ list gets a ✕. Each "marked while reading" card on the book page gets **✕ Remove**.
- **Undo, every time.** `mbHlRemove_(r, ids, where)` saves at once.
  - **In the reader:** the docked bar shows "Highlight removed · Undo" for 4.5 s.
  - **On the book page:** a navy pill toast with Undo (`#mbUndoT`). The page redraws, and Undo puts the lines back.
- **Fix: marks landing between lines.** epub.js drew the highlight before the book's font (Newsreader, loaded inside the book) arrived; when the text reflowed, the marks caught up only on the next resize. `mbRedraw_` now re-renders every view's marks pane:
  - when the iframe's `document.fonts.ready` settles;
  - 400 ms after each page renders;
  - after each page turn.
- **Fix: other device.** `mbFresh_(r)` refetches that one book's `lens` (2.5 s cap; skipped if a save is pending or it fetched in the last 5 s):
  - before the reader opens, so you get the latest lines and place;
  - after the book page draws, which redraws the page if anything changed.
  - Before this, a highlight made on the phone showed on desktop only after the Library page was reloaded.
- While reading, the app's toasts drop from the top, so they never cover the docked colour bar.
- **Tested** on desktop and phone: tap → THIS HIGHLIGHT with outline; Remove → Undo → back; select-over → ALREADY HIGHLIGHTED → removed; ✕ in the list; ✕ Remove on the book page with Undo toast; a line saved "on another device" shows when the book opens. No errors.

## MB-6 · Reader: an open book on a desk (P-2), five highlighter colours (B), colour bar docked (S-2), phone selecting fixed (3 Dec 2026)
- favourites.html only. **No SQL.**
- **Highlighter (B).** Five colours, each clearly its own: yellow `#ffd43b`, red `#ff8787`, green `#69db7c`, blue `#74c0fc`, purple `#b197fc`.
  - Rahul asked for red and yellow here. This is the **one place they are allowed**; the rest of the app keeps no red / no yellow.
  - ✎ Note on a new selection uses yellow. MB-2's mint / sky / lilac show as green / blue / purple, so old highlights keep working.
  - EPUB marks are drawn at 50% (42% at night). Book-page cards, the reader list and the PDF layer use the same colours.
- **Page (P-2).** The reader is a wooden desk (`#6a5644 → #4a3b2e`; darker at night) with a paper sheet (`.mb-sheet`, which wraps `#mbPage`): faint grain, a soft drop shadow, and paper / sepia / night page colours (`MB_TH_.bg` is now the page).
  - **Desktop ≥900px, EPUB:** two facing pages. epub.js uses `spread:'auto'`, `minSpreadWidth:760`. A shadowed spine runs down the middle, with page edges on both sides.
  - **Phone:** one page with the spine shadow on its left.
  - **PDF:** stays the printed page on the desk.
- **Colour bar (S-2).** `.mb-pop` docks at the foot of the screen (centred, above the safe area) on phone and desktop, so it never sits over the words or under the phone's own Copy bubble. `mbPopAt_` ignores the selection's position.
- **Fix: selecting on a phone.** The invisible tap strips over the left and right quarters of the page (`.mb-tap`) swallowed long-presses, so nearly half the page could not be selected. They are gone. A quick tap is now read from where it lands (`mbTapAt_`): the outer quarters turn the page and the middle shows the bar. This works for taps inside the EPUB (from the rendition's click) and for taps on the desk.
  - **Tested:** the left edge of the text is now the book itself (`IFRAME`). Tapping the right edge turns the page; on desktop, two pages turn at a time.

## MB-5 · Pin and Continue reading get their own row, right corner (R-3) (3 Dec 2026)
- favourites.html only. On a book page, the jump bar (`#bkSb`) holds only the section chips again (Highlights, Chapters, Long note, Margin quiz), and it is hidden as before when there's only one.
- **New row:** `.mb-acts-r` (`mbActsRow_`) sits under the bar, right-aligned: **Pin to Reading now**, then the green **▶ Continue reading · EPUB · 61%**. A paper book shows the pin alone.
- **Phone:** the pin reads **Pin** / **Pinned ✓** (`.mb-l1` / `.mb-l2`), with tighter padding and spacing, so both buttons fit on one line at 390px.

## MB-4 · Reading now shows only the books you pin (P-3) (3 Dec 2026)
- favourites.html only. **No SQL.** A pin is `lens.pin` = the time it was pinned. A book with only notes gets a `lens` holding just `{ pin }`, which doesn't count as having a file. This replaces MB-2b's automatic rule (every unfinished uploaded book).
- **Row:** shows only pinned books, newest pin first, under "READING NOW · PINNED BY YOU".
  - **A book with a file:** shows its real cover. It reads NN% READ with a bar, or NOT STARTED. A tap opens the reader.
  - **A book on paper (no file):** shows a PAPER cover in its cloth colour, labelled "ON PAPER · OPENS ITS PAGE". A tap opens its book page.
  - **Nothing pinned:** a dashed line reads "Nothing pinned. Open a book and tap “Pin to Reading now” to keep it here".
  - The shelf head reads "N BOOKS · N READING NOW". A pinned card's kicker adds "· ◆ READING NOW".
- **Pin and unpin:**
  - **Book page:** a "Pin to Reading now" pill in the jump bar before Continue reading. Pinned, it turns green and reads "Reading now ✓". Every Books page now keeps its jump bar, the pill included.
  - **Reader:** a Pin / Pinned button in the top bar, before ✎ N.
  - **Shelf, in Edit:** a navy ✕ on each cover in the row, and the header shows "✕ UNPINS".
- **Tidies itself:** reaching the last page (EPUB end, PDF last page) marks the book finished and unpins it.
- **Tested** on desktop and phone: pin from the page, pin a paper book, unpin and re-pin from the reader, paper book opens its page, ✕ in Edit unpins. No errors.

## MB-3 · Books show their real cover on the card and the book page, dressed as a book (C-2) (3 Dec 2026)
- favourites.html only. **No SQL.** It uses the cover already saved on upload (`lens.cover`: the EPUB's cover, or page 1 of a PDF, at `userId/mybooks/<t>_c.webp`).
- **Which covers change:** a book with a file and a cover marks its list cover (`.bb-cv`) and its book-page cover (`.bkp .cv`, read and Edit views) with `.mb-cvr` + `data-cov`. Books with only notes keep their cloth cover.
- **`mbCovers_` changes:**
  - It now fills every `[data-cov]` from cached signed URLs, fetching only the missing ones (before, it skipped filling when nothing was missing).
  - On a C-2 cover it adds the image, a spine shadow (`.mb-edge`) and a sliver of page edges on the right (`.mb-pgs`), then marks the cover `.has-img`. That hides the cloth title, author and gold line.
  - If the image fails to load, the cloth cover comes back.
- **Look:**
  - The card cover tilts −2°; the book-page cover tilts 4°.
  - Corners are 2px/6px, with a deeper drop shadow.
  - On a phone, the page edges are 4px and the letter cover gives way to the image.
- **Trap:** a PDF's "cover" is its first page, which may be a plain title page.

## HS-2 + LF-1 · Priority and Bucket List headings match the Why Pillars index; the page no longer jumps when Priority opens (3 Dec 2026)
- **HS-2 replaces HS-1.** HS-1 only pushed the headings down, so they still looked smaller and tighter than Why Pillars. Now `#prHead` and `#bkHead` (Bucket List) copy `#duHead` exactly:
  - same space above (42px desktop / 38px phone);
  - same title size (2.1rem desktop / 1.7rem phone) and line height (1.5);
  - same kicker, sub-line, rule and gap to the tools row.
  - **Measured from the coloured dots** (desktop / phone, all three the same): kicker 43 / 39, title 58 / 54, sub-line 113 / 100, tools 161 / 148 px.
- **LF-1, the jump.** Opening Priority from the My Why home jumped the page down to Today's to-do, then straight back to the top.
  - **Cause:** RP-3 writes `?sec=priority` into the address *before* `showSection` read it to see which room you had landed on (IW-S5). Every first visit was taken for a landing, so the morning-band scroll fired, and the new page's own scroll-to-top (60ms) then undid it.
  - **Fix:** `window.__whyLand` is now read in a tiny script before any other, straight from the address the page was opened with.
  - The landing scroll waits 140ms, so a real landing on `why.html?sec=priority` (the Hub's morning link) moves once to Today's to-do and stays there.
  - **Tested:** opening Priority from home gives no scroll; landing on `?sec=priority` gives one scroll (0 → Today).

## MB-2b · Fix: ▶ Start reading was hidden, and new books now show in Reading now (3 Dec 2026)
- **Found:** once the chapter list loaded, it hid the book page's jump bar whenever the bar had fewer than two buttons ('few'). With no notes there was nothing in the bar except ▶ Start reading, so the bar and the button disappeared. That check now leaves out `.mb-cont`, and a bar holding it always shows.
- **Reading now:** books with a file that are not finished now appear here even before you start them. Books you are reading come first (last opened first), then unstarted books (newest first) labelled NOT STARTED. The header reads "TAP TO START" when none are started yet. The head's "N READING" still counts only started books.

## MB-2 · Books and My Books are one shelf (M-2), and you can highlight while reading (H-2) (3 Dec 2026)
- favourites.html only. **No SQL.**
- **One Books chip.** The My Books chip is gone, and a book is one card: its notes and, when uploaded, its file. A book with a file is an ordinary `books` row: `type` = author, as on every book. Its `lens` holds the file (`{ mb:1, fmt, path, cover, bytes, pages, pos, pct, done, at, hl }`). The note is never touched.
- **One-time merge (`mbMerge_`, runs after each load while any `mybooks` row is left).**
  - An old My Books file whose title matches a book with notes joins it. The match ignores "The/A/An", case and punctuation; if both sides have an author, the surnames must also match. The file moves onto the notes row and the old row is deleted.
  - Any other file becomes its own Books row (`essence` → `type`; `category` is cleared, because on Books that field is "came from").
  - A toast says "My Books is now part of Books · N joined to your notes".
- **Shelf (`renderBooks_`).**
  - The head reads "N BOOKS · N READING" with the +.
  - **Reading now** sits in a white box: covers of books with a file that are started but not finished, last opened first, each with "NN% READ" and a bar. Tapping a cover opens the reader straight away.
  - The list below is today's cards. A book with a file adds "· ▤ IN YOUR LIBRARY · EPUB" to its kicker. If there is no note line, the card shows the first line kept while reading, else "No notes yet · highlights you make while reading land here". A green foot shows NOT STARTED / FINISHED and "✎ N HIGHLIGHTS WHILE READING". Tapping a card opens the book page, as before.
- **+ and the shelf door ("Add a book")** ask once: **Upload the book** (the MB-1 upload sheet) or **Write notes on a book** (the old new-book-note form).
- **Uploading joins your notes.** If the checked title matches a book with notes but no file, a green note says the file joins that book and the button reads "Join to my notes". A multi-file upload joins automatically ("✓ JOINED TO NOTES"). New books are saved as `books` rows.
- **Book page.**
  - The jump bar gains **▶ Continue reading · EPUB · 61%** (or Start reading / Read again), and the bar now shows whenever the book has a file.
  - **Part I · Highlights:** the note's own lines stay as the stack. Under them is "N MARKED WHILE READING": cards edged in the highlight's colour, with the line, your note, its % (or PAGE n), and **Open in book →**, which opens the reader at that line with a brief flash. A book with only reading lines gets a Part I of its own.
  - Reading lines join the **Margin quiz** (`PQ`) and the HIGHLIGHTS count.
  - **Edit mode:** under Author / Kind / Came from there is a BOOK FILE row: **⇪ Attach EPUB or PDF** (it opens the upload sheet aimed at this book), or **Replace** / **Remove**. Remove asks first; your notes and kept lines stay, only their places in the old file go. Deleting a book also deletes its file and cover.
- **Reader highlights.**
  - **Selecting words** opens a navy bar with three colours (mint, sky, lilac; no yellow, no red), **✎ Note** and **Copy**. **Tapping a highlight** offers recolour / ✎ Note / Remove. A note is written in a small sheet: "Why it matters to you".
  - **✎ N** in the top bar opens "My highlights · In this book". Tap a line to jump to it, or tap **See all on the book page →**.
  - **Back** reads "← Book page" when you came from the page, and closing refreshes that page.
  - **EPUB:** each highlight is stored as a CFI range and drawn with epub.js annotations, so it stays on the same words at any size or font.
  - **PDF:** pdf.js lays the words over the page as an invisible text layer (`renderTextLayer`). A highlight is stored as page + rectangles (as parts of the page) and drawn under the text layer. Taps on the outer quarters still turn the page; finishing a selection never does.
  - Stored in `lens.hl` as `{ id, c, text, note, pct, at, cfi | pg + rects }`.
- **Traps:**
  - Scanned PDFs have no words, so nothing can be selected.
  - A PDF highlight is tied to its page shape: it stays right through zoom, but replacing the file keeps the lines and loses their places.
  - The merge trusts title + surname. A different edition with a subtitle (e.g. "Atomic Habits: An Easy…") won't match; attach it by hand from Edit.
  - Lines kept while reading show on the page and in the quiz, but are not written into the note text, so a search inside notes won't find them.

## MB-1 · My Library gets "My Books": your own EPUB and PDF books, read on a calm page (2 Dec 2026)
- favourites.html only. **No SQL**: a book is a `bookmarks` row with section `mybooks` (title, essence = author, category = EPUB | PDF). Its details sit in the `lens` jsonb column that My Lenses added: `{ mb:1, fmt, path, cover, bytes, pages, pos, pct, done, at }`. `pos` is the EPUB place (a CFI) or the PDF page; `pct` runs 0..1; `at` is when it was last opened.
- Files go in `myday-album` at `userId/mybooks/<t>.epub|.pdf`, and the cover at `<t>_c.webp`. The limit is 50 MB, the same as the rest of the Library (allow_media.sql already allows any type).
- **Chip:** "My Books" (open-book icon, forest green `#35624d` / `#e0ebe4`) sits right after Books (Books = notes about books; My Books = the books themselves).
- **Shelf:** covers in a grid (3 across on phone) with an EPUB/PDF badge, title, author, and "NN% READ" with a bar, "NOT STARTED" or "FINISHED". Order is reading (last opened first), then not started, then finished. The head reads "N BOOKS · N READING · N FINISHED" with a +, plus a dashed "⇪ Add a book · EPUB or PDF" door at the foot. A book without a cover gets a coloured one with its title (palette has no red or yellow).
- **Adding (U-1 + U-2 in one sheet):** choose or drop files.
  - **One file (U-1):** title, author, page count and cover are read from the file (epub.js metadata and cover; pdf.js metadata plus page 1 as the cover). You check or fix them, then "Add to shelf" with a progress bar. Junk PDF titles and authors ("Microsoft Word - …", "anonymous") fall back to the file name or a blank.
  - **Several (U-2):** a list where each file goes WAITING → READING → UPLOADING % → ✓ ADDED, or ✕ NOT ADDED with the reason in a toast.
- **Reader (R-B):** full screen on paper `#f4efe4`. "← Shelf", the format badge, the title and **Aa** fade after 2.4 s; a tap in the middle brings them back. Tap the outer edges or swipe, or use the arrow keys / PageUp / PageDown, to turn the page. Esc closes. A 3px progress line sits at the foot.
  - **EPUB** (epub.js 0.3.93 from jsDelivr; JSZip already on the page): paginated, one column, max 640px wide. Aa has size 80–170%, font Book (Newsreader) or Clean (IBM Plex Sans), and page paper / sepia / night. The foot reads "42% · 3 pages left in this chapter". The whole-book % needs the book measured once, which is kept per device in localStorage `mbLoc:<id>`.
  - **PDF** (pdf.js 3.11.174 via `pdLoadLib_`): the printed page on a canvas. A desktop shows the whole page; a phone fits the width and scrolls. Aa has zoom − / Fit / + (60–300%) and the same three page colours (sepia and night are CSS filters). The outer quarters of the page turn it, so scrolling a zoomed page never turns it by mistake. The foot reads "PAGE n OF N".
  - Where you stopped saves 1.5 s after each turn and straight away on close or when the tab is hidden, so it follows you to another device. Reaching the last page marks the book finished. Reading settings are per device (localStorage `mbPrefs`).
  - A book opened or added on a device is kept in that browser's cache (`mybooks-v1`), so it opens next time without downloading again.
- **Edit mode:** each cover shows "✎ EDIT". Tapping it opens a sheet to change the title and author, Mark as finished / not finished, and Delete. Delete asks first ("The book file, its cover and where you stopped all go"), then removes the row, both storage files, the cached copy and the saved measurements.
- Search finds books by title and author. Print lists them; Export carries `lens`.
- **Traps:**
  - The first open on each device downloads the whole file, and books then take browser space on that device.
  - The EPUB % shows only after the book is measured, which takes a few seconds on the first open.
  - Reopening an EPUB can land one page before where you stopped (an epub.js quirk).
  - A scanned PDF is pictures of pages: it reads, but zoom is the only help.
  - DRM-locked EPUBs (Kindle, Google Play) will not open; only DRM-free files work.
  - There is no table of contents or highlights yet.

## HS-1 · Space above the heading on Priority and Bucket List (2 Dec 2026)
- After BT-1 moved the add row under the heading, these two headings sat about 30px higher than in every other section. `#prHead` now has a 40px top margin and `#bkHead` 39px (36px on phone), so the kicker line starts at the same height everywhere (about 200px on desktop).

## BT-1 + CE-2 · Add buttons sit under the heading in every Why section; Circle's Edit is a small pencil (2 Dec 2026)
- **BT-1:** in all 11 Why sections other than Mantras & Musings (which already worked this way), the tool row moves from the top corner to just under the heading. Where a section has a stats line, the row goes under that. The row is right-aligned and keeps its own buttons, search and Edit.
- **How:** a small observer script (added to the main page and to the `iwSrc` frame page as `<@script>`) moves each tool row after its heading on every render. It marks the row `.bt1-row` (flex, right-aligned, static, 12px/18px margins).
  - Pairs: `.px-tools`/#duHead, `.pr-tb`/#prHead, `.dc-toolrow`/#bkHead|#dcHead, #mxTools/#mnHead+#mxStats, #ciTools/.ci-head, `.tr-tools`/.tr-head+.tr-sum, `.ex-tools`/.ex-head+.ex-sum, `.lt-tools`/.lt-head+.lt-sum, `.dy4-tools`/.dy4-hd+.dy4-sum, `.wr2-tools`/.wr2-hd+.wr2-sum.
  - Circle's list re-renders, so `renderCircle` is wrapped to park #ciTools outside #circleList before each render.
- **CE-2:** `#ciEditBtn` is a 30px pale pencil in a faint circle, with no label. It turns navy while editing.
- **Circle search on phone:** it now sits on the same row, before Edit and Add someone; before, it wrapped onto its own line.
- **Trap (accepted):** content starts one row lower on each section.

## MI-2 + IL-3 · My Mind index laid out like its siblings, on an untangling thread (2 Dec 2026)
- **Why:** Mind looked like a card on the page. Its add button and count sat inside a grey framed box (`.mm2-room`), unlike Mantras & Musings and Decisions.
- **Layout:**
  - **+ Something's on my mind** (`#mmAddBtn`) moves to the top right (`.mx-tools`).
  - The heading gets the short underline (`.mx-ul`).
  - A stats line follows (`#mxStats`: N OPEN · [N LIVING WITH IT ·] N SETTLED), filled where `#mmCount` is set.
  - The grey frame, its shadow and the white sentence card are gone. "Right now I…" is a section heading (Fraunces 1.15rem, hairline under it), and the chips sit straight on the page.
- **IL-3:** the neuron web is replaced by `.mx-il`, one faint thread (55% opacity) that starts as a tangle on the right and runs out straight and calm to the left: a knotted mind becoming clear. It sits behind the content.
- **Unchanged:** the nine sentences, their colours, open/closed loops, the knot pop-up and the safety line. The closed-loops panel keeps its own small web.

## R-2 + DY-A · More room between boxes; Diary's tonight box becomes a pill (2 Dec 2026)
- **R-2 spacing:**
  - Priority's four squares: `.pr-mx` gap 11 → **34px**.
  - Bucket List tickets: `#dcDeskList.bkj .bp-card` margin-bottom 18 → **52px**.
  - Trips (in its own page): `.trB-row` margin-bottom 30 → **70px**.
  - Boxes are unchanged.
- **DY-A:** the Diary's "TONIGHT · Write a page…" dashed box (`.dy4-tn`) is now a small white pill (1px border, 999px radius, inline) on the timeline. It still opens tonight's page. The other children of `.dy4-road` stay left-aligned.
- **Cancelled:** the background-unification idea (option Y). All backgrounds stay as they are.
- **Trap (accepted):** Bucket List and Trips scroll noticeably longer on phone.

## SD-1 + EB-1 · Pillar status as one quiet line; a faint Edit on the index (2 Dec 2026)
- **SD-1** replaces the ST-1 pill, which mixed tiny mono caps, a dot and big italic on different baselines. `#rmStatus` is now a plain inline italic line in Newsreader (1.2rem, 1.05rem on phone) under the ❦: a 9px dot in the state colour, the state word in italic 600 and its colour, an em dash, then the status text.
- **"Not set" is never shown** (`.st-nostate` hides the word and dash). With no text, only the dot and word show (`.st-notxt`). With neither, the line is hidden.
- **EB-1:** the index's `#pxEditBtn` has no outline. It is pale grey (#8a94a8 at 80%) and darkens on hover; while editing it reads **Done** in bold navy. + Add a why is unchanged.

## PX-1 + PC-1 · Delete a why from the Why Pillars index (2 Dec 2026)
- **PX-1:** in Edit (`body.editing`), every index card has a small **✕ DELETE** chip at its bottom right (`.px-dx[data-pxdel]`), the same chip as on the pillar page (D-2). It is hidden outside Edit.
- **PC-1:** the chip opens `#pxdPop` (the calm `.sxa.dcf` sheet). It reads "Delete a why · P2 · Delete this whole pillar?", shows the pillar's chip and line with its colour edge, and lists what goes:
  - focus / long-game / parked counts;
  - trail entries and their story pages;
  - the long note and picture.
- It then says "All of it goes for good. P3 to P7 move up one place." The buttons are **KEEP IT** and **DELETE** (navy). Esc or a tap outside counts as Keep it.
- **Delete** removes the `why_pillars` row, its roadmap album, and the `why_journeys` story pages (and their albums) for every entry, then reloads the index. Codes renumber from the order.
- The ✎ pop-up keeps its own Delete for now.

## AW-1 + ST-1 · Index gets Edit + Add a why at top right; the pillar's status state shows as a word (1 Dec 2026)
- **AW-1:** above the Why Pillars heading, `.ci-tools.px-tools` holds an outlined **Edit** (`#pxEditBtn` → `toggleEdit`, shows Done while editing) and a filled navy **+ Add a why** (`#pxAddBtn` → `openModal(null)`), matching My Circle. Add works without Edit. The old bottom `.add-row` is hidden.
- **Status bug:** the state saved correctly, but the page showed it only as a 7px dot, with no word, so a change looked like nothing happened.
- **ST-1:** `#rmStatus` is now a soft pill in the state colour (`--sd`): ● **ON TRACK / WATCH / SLIPPING / NOT SET** · status text. `stPaint_(p)` runs from `openRoadmap` and `heRepaint_`. The pill is hidden when there is neither state nor text, and the "·" and text are dropped when there is no text.
- **Fix:** Done now clears the In-a-line's edit outline (`heInline_(false)`).

## S-1 + HE-B · New-why pop-up, the heading typed in place, status colours without amber or red (1 Dec 2026)
- **S-1:** **+ Add a why** (and the index's ✎) now open `#modalOverlay` as the calm sheet (`.sxa.nwy`). The head is the code seal (P8) with "New why · P8" / "Edit why · P2" and "A reason worth building for". Then come Heading and In a line as underlined fields, a dashed rule, Current status, and Status state as four tap pills (`hxPills_`, which keep the hidden `#mState` select in step). Field ids are unchanged, so `savePillar` still reads them.
- Its colour is the pillar's own (for a new why, the next one in the order). The button reads **Create & open →** for a new why and Save when editing.
- **Create & open:** the insert now returns its id (`.select('id').single()`); after `loadPillars()`, `openRoadmap(newId)` opens the new pillar page straight away.
- **HE-B:** on the pillar page, **Edit** makes the heading chip (`#rmEyebrow .pl-n`) and the In a line (`#rmStands`) typeable in place, with a soft outline. Placeholders show when they are empty, Enter finishes, and paste is plain text. Each one saves on tap-away (`heSave_` → `why_pillars.update`, then `renderSpine`).
- Clearing both the heading and the line is refused ("Keep a heading or a line").
- Under them, a hint and the status editor (Current status textarea + the four pills) replace the status row while in Edit. **Done** repaints the hero (`heRepaint_`), the bar title and the index.
- **Status colours** (index dot and pillar status pill): Watch `#c08a1f` → blue `#4C7BB5`, Slipping `#a8443e` → plum `#8C61A0`; On track stays green.
- **Left alone:** the red used by Delete buttons and danger text elsewhere in the app.

## PR-2 · Pillar page prints as it looks on screen, ink-friendly (1 Dec 2026)
- **Print** (`#rmPrint`) no longer builds a plain text document. It adds `body.rm-printing` and calls `window.print()`. The class comes off on `afterprint`.
- Print CSS shows only `#roadmapWin`, static and full height, on a named page `@page rmp { A4, 12mm }` so other prints keep their margins. The inner page is zoomed to .72 so the desktop layout fits A4.
- **Ink-friendly:** white page, no shadows, text-shadows, filters or tilts, a light border on notes, and a lighter parking-lot fill. Colours print exactly (`print-color-adjust:exact`).
- **Left out:** the top bar, pillar dots, jump bar, + Add Journey and the section add buttons, empty sections, ✕ DELETE chips, step inputs, fold toggles, "back to the stack", the note toolbar and the footer.
- **Always shown:** the trail entries (even when folded on screen) and the long note in read form. Each section is kept whole (`break-inside:avoid`).
- The old text-print builder (`ppPrintHtml_`) is left in place but no longer called from here.
- **Trap:** a very long section (many goals) that can't fit one A4 page still breaks, because the browser has no choice.

## J-1 + D-2 + DC-1 · Pillar page: Add Journey in two steps, a delete chip in Edit, a calm delete confirm (1 Dec 2026)
- **J-1:** **+ Add Journey** now opens `#jxPick`, "Add journey · step 1 of 2 · Where does it belong?". It shows four tiles in the section colours (✓ focus, ➔ long game, P park in permit blue, ✦ trail). A tile opens that section's own P-B pop-up (`sxaOpen_`). The old `#ppLogModal` is now used only to edit trail entries.
- **D-2:** in Edit, every item carries a small **✕ DELETE** chip (`.dx[data-ppdel="sec:id"]`): focus notes, goal cards and parked permits (bottom centre), and trail entries (top right). It is hidden outside Edit.
- **DC-1:** the chip opens `#dcfPop`. Its head reads "Delete from <section> · Delete this?". It shows the item in its pillar shade with its steps, then a plain line ("It goes for good, with its N steps[ and its story page]. Nothing is moved to the trail."). The buttons are **KEEP IT** and **DELETE** (navy, no red). Esc or a tap outside counts as Keep it.
- Deleting removes the item from its list or the trail, clears its story page (`why_journeys` row + album) and saves. It replaces the browser's plain `confirm()` for these chips. The older item and trail edit windows keep their own Delete.

## P-B · Pillar page: each section's add button opens its own pop-up, with steps (1 Dec 2026)
- The section buttons (+ ADD A FOCUS / + ADD A GOAL / + PARK ONE / + ADD TO TRAIL) now open **`#sxAdd`**, a calm white pop-up with a section-coloured head: an icon (✓ ➔ P ✦), the kicker, and the section's name. The colour is the pillar's heading-chip colour (`hue.deep`); Park uses permit blue `#3f5a85`.
- **No example text.** "What is it?" starts empty, and Current focus titles are written in Caveat. Enter in the title jumps to the steps.
- **Steps:** type and press Enter to add, ✕ removes. A step still being typed counts when you tap Add. Steps are saved as `{t, done:false}` on the new item, the same shape as SS-1.
- **Trail:** a month picker (defaults to this month). Saved as `k:'done'` in `pp.log`.
- **Park:** steps are kept on the parked goal, but show only once it moves back to focus or the long game.
- + Add Journey still opens the old one-door window (`#ppLogModal`), unchanged. Esc or a tap outside closes the pop-up.

## RO-2 · Pillar page: add from the reading view, quietly (1 Dec 2026)
- **+ Add Journey** and the four section buttons (AB-1) now show in the **reading view** too. Adding works there and saves at once. Editing, moving and deleting stay in Edit.
- In the reading view they are **quiet text buttons**: no outline, 75% opacity, with the outline and white fill on hover. Edit keeps the outlined look.
- **Empty sections always show** their PART heading and box (`renderPp` no longer checks for Edit), and so does the empty trail. In the reading view the boxes are lighter, with a dotted edge and no fill.
- **Trap:** quiet buttons are easier to miss on a phone, and every pillar page now always shows all four PART headings.

## PK-FIT · Park lot on desktop never shows an empty bay (1 Dec 2026)
- **Bug:** on desktop the parking lot always drew 3 bays, so 1 or 2 parked goals left blank bays.
- **Fix (desktop only; phone was already one bay per row):** the lot has exactly as many bays as goals. 1 → one bay, 2 → two, 3 → three, 4 → 2 + 2. For 5 or more, rows of 3, and the last row's bays widen to fill the row. The lot narrows to fit (`max-width: cols × 280px + 40px`).
- **How:** a 6-track grid. `pkSpans_()` (run in `renderPp`) gives each bay `--pk-sp` and marks the last bay of each row `.pk-end` for its right-hand white line. `pkCols_(n)` sets `--pk-n` on `.pk-lot`.

## AB-1 · Pillar page: an add button on every section, empty sections keep their heading (1 Dec 2026)
- **In Edit only**, like + Add Journey (which stays): each section has its own outline button at its right corner. They read **+ ADD A FOCUS**, **+ ADD A GOAL**, **+ PARK ONE** and **+ ADD TO TRAIL** (`.sx-add[data-ppadd]`, styled like `.pp-aj`).
- A section button opens the same Add Journey door (`ppOpenLog`), preset to that section. The "Where" picker is hidden, and the title reads "Add to <section name>". The trail also shows its When month.
- **Empty sections in Edit:** `renderPp` still renders the PART heading (`.sx-none`) with a dashed box, e.g. "Nothing in focus yet · + PICK ONE HABIT TO START". The trail (`.pr-arch.tr-none`) shows too, with its own empty box. Wording lives in `SX_ADD`.
- `setRoadmapEditing()` now re-runs `renderPp()`, so empty sections appear on Edit and vanish on Done. The reading view is unchanged.
- **Trap:** on phone the button sits close to the PART label, though it doesn't cover the title.

## HB-2 · Pillar page: Current focus notes in the heading box's shade (1 Dec 2026)
- The Current focus sticky notes drop the yellow and peach. Every note now wears the **heading box's own background**: `linear-gradient(160deg, 8% --rm-deep tint, #fff 65%)` with a soft 22%-tint border. Its double underline (`--nd`) is in the pillar colour.
- No coloured left edge, so they still read as paper notes. The pin, the "P2 · 1" tag and the big handwritten number are unchanged (SN-C).
- **Trap (accepted):** very pale notes stand out by their shadow and tilt only.

## H-2 · Why Pillars index cards head like the pillar page (30 Nov 2026)
- Each index card now opens like the pillar page's first box: a **near-white card** (faint pillar-colour gradient) with a **5px coloured left edge**, the **Heading in a filled chip** (mono, uppercase, white on the pillar colour), the **In a line big and bold** (Fraunces 1.32rem, 1.18rem on phone) and a **short 44×4px underline** in the pillar colour. A dashed rule follows, then IN FOCUS.
- **Replaces:** the HF-2 tinted wash, the K-2 "P2" line and the L-3 italic In a line.
- **Fallback:** a pillar with no Heading shows no chip, and its In a line is the title. A pillar with a Heading but no In a line shows the Heading as the big title.
- The folded corner, the faint P watermark, the seal and the G-2 spacing are unchanged.
- **Trap (accepted):** without the tinted head, pillars are told apart by the edge, chip and underline colour only.

## G-2 · Why Pillars index: more room between pillar boxes (30 Nov 2026)
- The vertical gap between one pillar box and the next goes from about 40px to **about 90px on desktop** and **72px on phone**. The boxes themselves are unchanged.
- Desktop: `.snode.y2.y2 { padding-bottom:90px }`. The doubled class is needed to beat an older `!important` padding rule. The last pillar keeps 26px.
- Phone: `margin-bottom:54px`, and the dashed hop (`::after`) is stretched to 54px so the chain still connects.
- **Trap:** the page is about 10% longer.

## K-2 · Why Pillars cards: the small line shows only the P code (30 Nov 2026)
- The small coloured line above each card's title now reads just **P1, P2…**. It no longer shows "P1 · HEALTH", because the Heading is already the big title right below it.
- `renderSpine` leaves `.y2-pl` empty; `pHeadFill_` still sets its `data-w` (P code), and CSS `.y2-pl::before { content:attr(data-w) }` shows it.
- **Trap (accepted):** the P code now appears three times on a card: the seal, this line and the faint watermark.

## L-3 · Why Pillars index cards show focus, not status (30 Nov 2026)
- **Locked after mock rounds PX → AC → W → T → A → D → U → L.** Rahul kept the live design and today's Leonardo background; only the card content changed.
- **Tinted wash (top of each card):** P-code kicker, the **Heading** (`num`) as the title, then the **In a line** (`label`) in italic Newsreader (`.y2-why`). A pillar with no Heading falls back to its In a line as the title, with no italic line.
- **White part:** a small mono "IN FOCUS" label (`.y2-fk`), then the pillar's Current focus items (`roadmap.pp.now[].t`) handwritten in Caveat with a dot in the pillar colour (`.y2-fi`). When nothing is in focus, it shows a faint "nothing in focus yet".
- **Status row removed** from the index (`.y2-ft` is no longer rendered), including the "N in focus" count. Status still lives on each pillar's own page.
- `pHeadFill_()` now ends the wash 2px above `.y2-fx` (falls back to `.y2-ft`), so the band always stops above the focus list on desktop and phone.
- **Trap:** a very long focus line wraps under the faint P watermark. The text sits above it (z-index 1), so it stays readable.

## EN-A2 (30 Nov 2026): English articles - English and indigo throughout (favourites.html)
- **Marathi wording removed from the English path:**
  - "Type it myself": AUTHOR / SOURCE labels with "who wrote it?" and "The Atlantic, a blog…" placeholders, and a https://… link hint.
  - The article editor placeholder reads "Write or paste the article here…".
  - English OCR keeps Latin lines; before, it dropped every line without Devanagari.
- **Type:** the English page and its Edit use Fraunces and Newsreader, not Noto Serif Devanagari (title, byline, take, the facts inputs, the empty-page line). The add, paste, review, PDF and import windows use Newsreader.
- **Colour (indigo #4a52a3 instead of sage or gold) on English only:**
  - the Edit header line, the facts underlines, the editor's quote line and the THE ARTICLE label;
  - the Done button (.eb.hot);
  - the review window's Save pill and line hover, the PDF progress bar, kept pages and the picture outline, and the import ticks.
- Marathi and the rest of the library are unchanged.

## EN-A (30 Nov 2026): My Library - English articles, "The Long Read" (favourites.html)
- **A new section 'english'** (bookmarks.section; no SQL), placed after मराठी. Its chip is "Aa English" in indigo #4a52a3 on #e5e7f6. It is built on the Marathi article machinery: `isMr_()` is now true for both sections, and `isEn_()` / `body.fr-en` carry the English differences. Same fields: type = author, category = source, source_url = link, learned_on = date, note = the article, essence = my take.
- **Shelf** (`renderMr_`, EN branch): "N LONG READS · ARTICLES", author chips ("All N"), and magazine cards. Each card has an indigo "Aa" cover tile with cover lines and the month, a "LONG READ · N MIN" kicker (230 words a minute), a bold serif headline, author · source · month, and my take (or the first sentence) as an italic quote.
- **The + menu** is the same as मराठी: From a link (the r.jina.ai reader), Type it myself, From a PDF, Import articles (.json).
  - From a PDF: a page with 120+ Latin letters is read directly, otherwise OCR in **English** (Tesseract 'eng').
  - All forms are in English and in indigo (`.en-ov` on #mrAddOv). Saves go to section 'english', and the import checks duplicates against English titles.
- **Page** (`mrRender_`, EN branch): a centred cover-story head with "MY LIBRARY · ENGLISH · SOURCE", a large serif headline, and "BY AUTHOR · SEP 2026 · N MIN READ · ↗ ORIGINAL". My take sits in a soft indigo box, then a rule.
  - The article is a 700px Newsreader column: an indigo drop cap, centred pull-quotes between indigo rules, ■ ■ ■ breaks, and a footer "SOURCE · … / COPY KEPT ON …".
  - Edit is the Marathi edit with English labels (Author / Source / Date / Link, THE ARTICLE). Focus and Print work as on Marathi.
- The Newsreader font is added to the page's Google Fonts link.
- Trap: the English chip makes row 2 of the chips one longer; on a phone it wraps as before.

## SN-C + PK-A+ + LG-1 (27 Nov 2026): Pillar page - focus notes pinned with P#, Park as a parking lot, the long game the same in Edit
- **SN-C:** each Current focus sticky note (#ppS_toward .pp-notes > .pp-itrow; the ids are swapped by SW-1) loses its tape. Instead it gets a pin in the pillar's colour (--pp-sol) with a tag "P2 · 1" (`pNo` = P + pillar index + 1, then the note's place), and a big faint Caveat 1, 2… in its lower right. In Edit too.
- **PK-A+:** Park · not as of now is a parking lot.
  - Layout: the ✦ strip "Not urgent. They wait here, safe, until you bring one back.", then a grey dotted lot (.pk-lot) with a road-sign **P** and the plate "PARKED · N / no rush, no meter running", white painted bays (three across; stacked on a phone), a kerb stone and a big 01 02 03 under each, and a dashed road edge.
  - Each goal is a permit inside its .pp-ittxt (click still opens its page): "PARKED · SINCE NOV 2026" with a P badge and a perforated tear line, the goal in Fraunces, then "UNTIL · SOMEDAY" with a months-parked meter (THIS MONTH / 1 MONTH / N MONTHS). The done circle sits at the permit's corner, and the drag grip shows in Edit.
  - The subline reads "N parked · no rush". The fold (▾ HIDE / ▸ OPEN) is kept.
  - **New field:** a parked item carries `pk` (YYYY-MM), set the first time it is drawn in Park and cleared when it moves to Focus or the long game; itemize keeps it. Goals already in Park start counting from the month this shipped.
- **LG-1:** the VB-4 dream board rules now apply in Edit too (`body #roadmapWin`, where before it was `body:not(.rm-editing)`): the "The life I'm building" board, the big first goal, the tilts and the 01/02 numbers. ppAlign_ leaves natural heights in Edit as well. The grip, steps and circle work as before.

## RW-B (27 Nov 2026): My read of them is back in Who they are while editing
- In Edit, a small centred card sits above the Who list (`ewReadCard_`, .ew-rdc): MY READ OF THEM, the line in Newsreader italic with *word* highlights (pReadHtml_), and a ✎. When there is no read yet it shows a grey placeholder ("Asha, in one line…").
- Its ✎ opens a small room (`ewOpen2_('read:0')`): "Asha, in one line", a ✦ strip ("How you'd sum Asha up to a friend. *word* to highlight."), and one lined line. It saves to `pData.read`, the same field that "My read & key facts" edits.

## LB-3 (26 Nov 2026): Field labels in the writing rooms and the add-someone card are readable
- The labels (THE STORY, WHEN, ON, BIRTHDAY, WHICH CIRCLE…) were 0.5rem pale grey. They are now IBM Plex Mono 700 at 0.64rem, letter-spacing .16em, in the room's own colour (--t in .ew-dl > span; --a in .ad-sl and .ad-fg > span), with a short 22×2px rule underneath at 45% of that colour.

## DL-A (26 Nov 2026): Circle person page - remove someone from their own page
- **In Edit only**, a quiet link sits at the very end of the page, under Copy / Download / Print: "Remove Asha from my circle" (#pRemove, plum, underlined), with "Asks before removing" in small italics under it. The name is set in openPerson.
- **It opens a calm confirm card** (`pRemoveAsk_`, #dlCf, z-index 4000): a plum top band, "REMOVE FROM MY CIRCLE", "Remove Asha?", a line saying the page and everything on it go too and it can't be undone, then **Keep Asha** (the teal main button, focused) and a quiet **Remove Asha** link.
- **A gentler choice in the same card:** "Drifted apart? Move Asha to The Wider World instead — the page stays". It saves the page, sets band 'wider' (sort_order and rising_since cleared) and re-opens the page. It is hidden when they are already in The Wider World.
- **Remove:** deletes the why_circle row and the photos (MyAlbum.deleteAll), then stops any pending page save (pTimer, pDirty, pBaseline, pId = null) so nothing writes into the removed page. It closes the page (going back in history if the page pushed a step), reloads the circle and toasts "Asha removed".
- Esc or a tap outside the card closes it and keeps them.

## AD-1 (26 Nov 2026): Adding someone - name and circle, then a few facts, then their page opens
- **#circleModal is rebuilt as a calm card** (.ad-m) in the chosen circle's colour (--a = BANDS.acc): a 6px colour band on top, then STEP 1 OF 2.
  - **Step 1 (#adStep1):** the "SOMEONE NEW IN YOUR CIRCLE" kicker, a big Fraunces name field with a live initial avatar, and a ✦ strip ("The people who matter — so you never lose touch."). The circle is six tappable cards with a ring icon (#fBandCards → hidden #fBand), and the band's one-line meaning shows under them. Rhythm is chips (#fRhyChips → hidden #fRhythm). Tags use the existing tag picker plus a small typed line, then an optional one-line note.
  - "Next — a few facts →" stays disabled until there is a name, and Enter in the name does the same.
- **Saving a new person:** `insert(...).select('id').single()`, then loadCircle. If no id comes back, it falls back to the newest row with the same name. Then **Step 2 (#adStep2)**:
  - "Kavya is in your circle" with "Added to My Confidants 6–15 · monthly", and the ✦ strip "A few facts now save guessing later…".
  - Fields: My read of them (*word* to highlight), Birthday, Work, How we met.
  - **Skip for now** or **Open Kavya's page →** (`adFinish_`): closes the card and calls `openPerson(id)`. If any facts were typed it writes `pData.read` and `pData.facts` and saves, then toasts "Kavya added to My Confidants".
  - The person is already saved at step 1, so closing at step 2 keeps them.
- **Editing someone** (Edit details): the same card, with "EDIT · NAME" as the kicker, no steps, no strip, one step and Save; Delete shows as a quiet link.
- The ids (fPerson, fBand, fRhythm, fTag, fTagPick, fRel, circleSave, circleCancel, circleDel, circleModalTitle) are kept, so savePerson, deletePerson and renderTagPicker work unchanged.
- **On phone** the card is a full-screen sheet and the circle cards stack in one column.

## MH-B (26 Nov 2026): Circle writing rooms - a warmer moments heading; the line under every heading is a ✦ note strip
- **Our moments room:** the heading is now "A moment with Asha worth keeping", where before it read "What happened between you and Asha?", which could sound like a fight. The room's colour is teal #2f6f6a, where before it was brownish-gold #8a6d3b, so it stays clear of yellow.
- The line under the heading (.ew-h.ew-strip) is a soft note strip: ✦, Newsreader italic, an 8% tint of the room's colour, a 3px left bar and a 0 10px 10px 0 radius. It appears in Our moments, In their words, What I learnt, Who they are and For them.
- **Their people** gets a new strip under the name: "The people who matter to Asha — so you remember them too."
- **My read & key facts** keeps its plain pointer line ("Name, circle and rhythm live in Edit details"). It is a direction, not a thought, so it has no strip.

## EW-ALL (26 Nov 2026): Circle person page - every section edits like In their words
- In Edit, every section except the long note is a **calm list**: one line each, a small ✎ pen, and one dashed ＋ line at the end. Each ✎ or ＋ opens a **writing room** (`ewRoom2_` is the shared shell; `ewOpen2_(op)` opens one, by `data-ew2` = section:id, via a capture listener on #personWin, Edit only).
  - **Heading:** a new "✎ My read & key facts" button (#pAboutEd, Edit only) opens "ABOUT ASHA": My read of them (*word* to highlight), Birthday, Work, How we met, and Family only while it still holds text. "Edit details" (name, circle, rhythm, via openCircleModal) stays as before and is linked from the room. In Edit the key-facts row shows as text, no inputs, and the My read input in the Who box is gone.
  - **Our moments:** the list shows the date and the moment. The room asks "What happened between you and Asha?", with The story (new `st`) and When as day / month / year (stored as yyyy, yyyy-mm or yyyy-mm-dd, as before). In reading, the story shows as an italic line under the moment.
  - **Who they are:** DO, DON'T, traits, behaviours and biases form one list with a coloured tag each. The room has a "This is a" chip row (Do / Don't / Trait / Behaviour / Bias), and the room takes that colour; changing the kind moves the note between `deal` and `who`. It also has Where I saw it (`seen`) and When (`on`); `deal` now keeps `seen`, `on` and `why`. Reading is unchanged: green DO and lavender DON'T boxes, then the chip rows.
  - **Their people:** each row is a dot, the name, the relation · age, ★ INNER CIRCLE or IN MEMORY, faint ▲▼ to reorder (kept), and ✎. The room has a big name, relation chips (＋ opens an inline box for any other word), Born as day / month / year, A note, Circle (★ Inner / Not inner) and In memory (with a year). Reading stays as the TC-B2 rings.
  - **For them:** each row is the tick box (the existing close-it flow and ledger, unchanged), the plan, a NOW / NEXT / LONG GAME / NOT NOW badge and ✎. The room has the plan, Why it matters (new `why`) and When as Q1–Q4 chips, and the room takes that colour.
- In Edit, the section "+ Add" pills, #pIntAdd, #pMomAdd and the "tap the circle…" hint are hidden, since the ＋ line replaces them.
- Every room: Save needs words (it refocuses when empty). "Remove this" asks first. Close and Esc ask only if something changed, and Esc stays inside the room.
- **Data fixes:** pParse now keeps a person's order `o` (the ▲▼ order was being dropped on reload), an intent's `why`, and a deal's `seen`, `on` and `why`.

## EW-C (26 Nov 2026): Circle person page - a calm writing room for In their words and What I learnt
- **Edit is now a calm list** (.ew-cl): each quote or lesson is one handwritten line, with a small caps line under it (ON topic · month · ✦ THEIR LINE · ✎ STORY) and a small ✎ pen. At the bottom is one dashed line, "＋ Write what Asha said…" or "＋ Something Asha taught me…". The ED-2 in-place cards (topic chips, month box, Their line and ✕ on every card) are retired. `pEd2Mount_` is now a no-op.
- **The writing room** (`ewOpen_(k,id)`, #ewRoom, a full-screen overlay at z-index 3000) opens from ✎ or ＋:
  - The top bar has "✕ Close", the kicker "IN THEIR WORDS · ASHA" and a Save pill.
  - The page asks a big Fraunces question ("What did Asha say that stayed with you?" / "What did Asha teach you — by words or by example?") with a soft italic hint, then a lined page in Caveat (textarea).
  - Below, details are listed: THE STORY (italic textarea), ON (topic chips; ＋ opens an inline "a new topic" box, no browser prompt), WHEN (month), THEIR LINE (✦ Show under Asha's name, exclusive). Quotes only get ON and THEIR LINE.
  - "Remove this" sits at the foot for an existing item.
  - Lessons take their seal colour as the room's tint.
- **Behaviour:**
  - Save writes plain text (`h` cleared), then re-renders and repaints their line.
  - Saving with empty words removes the item, after a confirm.
  - Close or Esc asks only when something was typed. Esc stops there and doesn't also close the person page.
- **Data:** a quote gains `st` (the story behind it), kept by pParse. A lesson's existing `seen` is its story.
- **Reading:**
  - A quote's story shows as a small italic line under the words, both in the stack and in See all.
  - A lesson's story is now an italic line under the lesson; the small caps line shows only the month, where before it ran "MONTH · STORY" in capitals.
- **Fixes:**
  - Since F3, a comment had swallowed the `x.h` update, so edits to a formatted quote could look lost. This is gone with the plain-text room.
  - A local `const pFirst_` in renderPersona shadows names, so the new helper is `pFirstName_()`.

## LB-2 (26 Nov 2026): Circle person page - What I learnt boxes tinted by their seal
- Each lesson card (#pLrn .lt-c) has a 7% tint of its own seal colour (--lk, which cycles teal #2f6f6a, blue #3f6b8a, violet #5a4f9c, plum #7a4f86), in place of white. The outline, border, seal and Caveat text stay as they were.

## PX + IS-1 (26 Nov 2026): Circle person page - pinned strip clears the photo; In their words cards tinted
- **PX:** on desktop (≥641px) the pinned-line strip (#pQuote) has margin-right 190px, so it stops before the polaroid and a long line wraps instead of running under the photo. On phone the strip already sits below the photo.
- **IS-1:** the In their words stack cards (.iw-stk > .c) and the See all list (.p-qs .p-q) take the same soft tint as the pinned strip (7% page accent over white). The green side bar and the thin border stay.
- F3 gap fixed: the See all list (.p-qs .p-q) is now handwritten too (Caveat 1.55rem). It had been left in Fraunces italic.

## PN-C (26 Nov 2026): Circle person page - pinned line small on a tinted strip
- Their pinned line in the heading (#pQuote) is now small: Caveat 1.35rem (1.3rem on phone), down from 2.2rem. It sits centred on a soft strip (7% page accent, 12px radius, 10px 16px padding), and the hairlines above and below are gone. "— Name, on topic" stays under it.

## TC-B2 (26 Nov 2026): Circle person page - Their people as their own circle (three slim rings)
- #pPpl now groups people into three slim bands instead of KEY PEOPLE / EVERYONE ELSE (IP-3): **◉ INNER CIRCLE** (★ key people, x.pin), **◎ FAMILY** (relation matches PPL_FAMW) and **○ WIDER CIRCLE** (everyone else). Tints step down from 13% to 7% to 3% of the page accent; the wider ring is dashed. An empty ring is not shown.
- Each band is one row: the label on the left (96px), the people as the existing TP-2 dot chips on white. On phone the label sits above the chips.
- Taps, the Edit-mode order arrows, "In memory" and "＋ Add someone" all work as before. In a band, a key person's chip drops the tint and ★, because the ring says it.

## F3 (26 Nov 2026): Circle person page - handwritten words, no editor toolbar
- **Handwritten (Caveat)** for their pinned line under the heading (#pQuote q, 2.2rem; 1.9rem on phone; the "— Name, on topic" line stays small), the In their words stack and See all list (1.75rem), and What I learnt cards (1.45rem). DO/DON'T notes were already Caveat, so the page reads as one set of their notes.
- **ED-2 editor toolbar removed:** `pEd2Mount_` no longer mounts NoteEditor and `.ed2-tb` is hidden. Cards are plain contenteditable, shown in Caveat while editing. A paste comes in as plain text. `x.t` is now taken from textContent (no &nbsp;). Formatting already saved in `h` still shows.
- **No yellow:** the person page's active "Done" button (#pEdit.hot) is teal (#e8f3f1 / #2f6f6a), not amber.
- No font picker: Rahul locked one font (F3) over the per-person picker.

## DM-B (26 Nov 2026): diary page - the date not the time; desktop reads like the phone
- The WRITTEN fact in `dyPagePaint_` now shows the date (e.g. "23 Nov 2026") instead of the time. The repeated small "Written <date>" line (#readerDates) is hidden while reading a diary page; it stays in Edit, where it holds the date picker.
- Desktop (≥641px): the DP-3 two-page spread (300px facts column + page) is retired. The heading plate sits on top and the lined page sits below at full width, as on the phone. The three facts (WRITTEN · WORDS · THIS YEAR) sit in one centred row (max 560px) with dotted dividers.
- The phone layout and the ED-3 edit view are unchanged.

## WB-B (26 Nov 2026): "Begin a writing" opens a magazine title card
- "+ Begin a writing" (both #wrAdd2 and #wrAdd) no longer uses the browser's prompt() box. `wbOpen_()` opens an in-app card (`.wb-ov`/`.wb-cd`) on a cream #fffdf9 background with a plum top rule.
- The card shows the kicker "MY WRITINGS · NO. NN · A NEW PIECE", a large serif headline input (#wbT), an optional italic one-line standfirst (#wbS, saved as `essence`), the note "You can change both later.", a Cancel link and a plum "Begin writing →" pill.
- Enter in the headline moves to the standfirst. Enter in the standfirst begins. Esc, Cancel or a tap outside the card closes it.
- An empty headline does not begin: the input gets a violet underline (.wb-need) and the cursor goes back to it.
- On Begin: `quickInsert('writing', title, {essence})`, then the page opens in Edit with the cursor in the text, as the diary does.

## AF-1 + PH-A (26 Nov 2026): Explore filter Apply · no empty photo box on diary/writing headings
- **AF-1 (My Explore List):** the open Filter panel now has a footer, with **Clear** (underlined, left) and a teal **Apply** pill (right). Ticks in SHOW, KIND and CITY are staged in `plPend_ {k,c,s}` and the list does not change. **Apply** commits them to plKind_, placeCity and plShow_ and folds the panel (plFOpen_ = false). **Clear** resets the staged ticks, which still need Apply. Closing the bar without Apply throws the staged ticks away and keeps the old filter. The bar's summary always shows the applied filter.
- **PH-A (diary + writing pages):** when there is no cover photo, `tpPaintCover_` no longer draws the big dashed "📷 Add a photo from it" box. It sets `body.pc-none` instead, and the date line carries a small dashed "📷 ADD A COVER PHOTO" pill (`.pc-lk`, `data-pcadd`) that shows only in Edit and opens MyAlbum.pickCover. Reading shows nothing. Chapters and trips keep their existing empty-photo box.
- **No yellow:** the quote line in the diary/writing editor (`#readerBodyInp blockquote`) is plum #6D4E66.
- Trap: `isWriting()` is a stub that always returns false. Use `displayKind(r.kind) === 'writing'`.

## ED-2 · Their words and lessons: read-only taps, written in place with the Learning Diary editor (26 Nov 2026, why.html, outer page)
**Reading:** tapping a quote or lesson never opens a form. The click handler returns early for data-pnform="adv:*" or "lrn:*" while not editing. The stack still flips on tap.

**Edit (Part I, In their words):** each quote is an in-place card (.ed2-q):
- The text is written straight into the card with NoteEditor.mount, the same toolbar as the Learning Diary page, minus the image and divider buttons.
- Under the text: topic chips (existing topics plus Family, Friends, Work, Money, Health, and + for a new one), a month input, "✦ Their line" and ✕.
- "✦ Their line" sets the quote's pin (one at a time) and repaints the line under the name at once (pPaintLine_), highlights included.
- "+ Add their words" adds a blank card at the top and focuses it.

**Edit (Part II, What I learnt):** each lesson is a numbered card (.ed2-l, seal colours cycling) with the same editor, a month input, "what happened" (seen), and ✕. Order stays newest first by month.

**Behaviour:**
- Only the card you are in shows the toolbar (.act).
- Every keystroke updates pData and debounces the save. Blank quotes and lessons are dropped on Done.

**Data:**
- Advice and learn items gain h (sanitised HTML) only when the text carries formatting.
- t stays the plain text, so exports, print, search and counts are unchanged.
- pParse keeps h.
- Reading renders h through pRichInline_ on the stack card, the See-all list, the lesson cards and the line under the name.

## FR-2 · A person's page goes fresh like the pillar page (26 Nov 2026, why.html, outer page)
- **Why:** the pillar page reads fresh because it sits on clean cool white and uses many soft colours at once. The person page was on warm beige paper and used one colour throughout.
- **Background:** #personWin becomes #fbfcfe, the pillar page's white. This replaces BG-P2's #fbf7ee.
- **Panels:** In their words (#psAdv), What I learnt (#psLrn) and Our moments (#psMom) each sit on a soft multi-tint gradient panel, 20px rounded with a hairline border.
  - Their words: sky → lavender → blush.
  - What I learnt: blush → cream → mint → lavender.
  - Our moments: mint → sky → lilac.
- **Lesson seals:** they cycle four inks (teal, slate-blue, violet, plum) via --lk, with matching ❦, outline and dotted tie. The cards stay white.
- The quote cards peeking behind the stack are tinted mint and lavender.
- The heading, chips and Parts IV to VI are unchanged.

## IW-2 + LT-1 · A person's page: their words as a highlight stack; what I learnt as mantra cards (26 Nov 2026, why.html, outer page)
**Part I, In their words (IW-2), while reading:**
- One quote card sits on top (white, a left edge in the circle's colour, a soft quote mark), with the person's initial, name, and ON TOPIC · month. Up to two cards peek behind it.
- **Flipping:** the ‹ › buttons, a tap on the left or right half of the top card, or a swipe on phone. It loops, and the counter shows n / N.
- **See all:** "SEE ALL N ↓" opens the full tappable list (tap a quote for its form), with "Back to the stack ↑" to fold it.
- **Edit:** always shows the full list with "+ Add their words".
- **State:** pIw_ {at, all}, reset when a person opens. The order is unchanged: newest first, pinned last.

**Part II, What I learnt from them (LT-1):**
- The Mantras index grammar: framed white cards (an outer line in the circle's colour at 40%, offset 3px) with ❦ and the lesson in bold serif.
- The month and "seen at" sit in small caps; months are written out (JUN 2023).
- The cards zig-zag down a dashed thread, each with a numbered seal in the circle's colour tied by a dotted line. On phone the thread runs down the left.
- Tap a card for its form, as before.
- The old numbered-line rail (#pLrn::before) is off.

## IP-3 + WH-1 · A person's page: key people, and only what's written in "Who they are" (26 Nov 2026, why.html, outer page)
**IP-3 key people:**
- The person form's pin toggle is now "★ Key person". It was 📌 "Show on the button", but that button is no longer shown. The data field is still x.pin.
- In Part V, key people sit in their own first row under a tiny "KEY PEOPLE" label, with ★ before the name and a 14% tint plus a hairline ring.
- Everyone else follows under "EVERYONE ELSE".
- The labels appear only when there are both key people and others.
- The 📌 on the chip is gone.

**WH-1:** while reading, Part IV shows only what is written.
- An empty DO or DON'T note is hidden. A lone note runs full width (.w-dd.one), and if both are empty the box is not drawn.
- Traits, Behaviours and Biases rows with nothing in them are hidden. One row left runs full width (.w-n1); two rows sit side by side (.w-n2, stacked on phone).
- "My read of them" still shows in Part IV when written.
- In Edit, every box shows as before, so you can add to any of them.

## PP-1 · A person's page: one warm paper for every circle, quieter chips, no red (25 Nov 2026, why.html, outer page)
- **Page background (PG-1 + BG-P2):** #personWin is warm paper #fbf7ee for every circle. It was the circle's wash at quarter strength.
  The heading card keeps its circle's colour: left edge, tint, eyebrow, underline.
- **Tag chip (CS-1):** the chip next to the name (.p-tag1) is a size smaller (.62rem, 1px 8px), on an 8% wash of the circle's colour with a hairline border. The pTag box background is cleared.
- **Their people (TP-2):** the chips (#pPpl .pp-row) have no border.
  - Each sits on an 8% wash of the person's colour.
  - The initial becomes a 7px dot, the name is in sans, and the relation is in soft grey.
  - Family inks: husband/wife and children change from rust #a4553f and gold #b08a3e to teal #2f6f6a and blue #2f5f8a. Parents, siblings and the rest are unchanged.
- **No red on a person's page:**
  - PERSON_Q q1 "Current priority" (the NOW tag and edge) changes from rose #9c3f4a to violet #5a4f9c.
  - q3 "Long game" changes from amber #a06a2c to slate-blue #3f6b8a.
  - The Biases ink changes from rust #9a6a55 to plum #7a4f86.
  - The DON'T note changes from pink to lavender #efedf7, with a violet label.
  - PRI_Q (the Priority room) is untouched.
- **Polaroid caption:** the caption stays on one line with an ellipsis (it used to spill over the photo). On phone it is .74rem, so a long caption ends in "…".
- The CSS block sits after the Part V rules so it wins over them.

## XF-1 · Explore List: flat background, one Filter bar, three-column panel, soft mint selection (25 Nov 2026, why.html, outer page)
- **Background:** #secExplore sits on the flat #f8fafc of My Trips instead of the body's darkening blue-grey gradient.
- **Filter bar (phone and desktop):** SHOW, KIND and CITY fold into one bar (.xf-bar, max 620px, centred) under the counts.
  - It reads "Filter" with a funnel icon and a summary line: kind · city · n of 3 shown.
  - It is folded by default; tap to OPEN, tap again to CLOSE. The state lives in plFOpen_ for the session.
- **Open panel (OF-2):** three short columns, SHOW | KIND | CITY, labelled from data-lb.
  - Each column has one item per line with its count on the right.
  - On phone, SHOW and KIND sit side by side and CITY becomes a two-column list below.
- **Selection (SL-1):** a soft mint wash #f1f8f6 with a 3px sage bar #7fb5ac and deep-teal text #1f5a55. The tick boxes are soft sage #5f9e95.
- Filtering logic, chips and data are unchanged; only the wrapping and the look changed.

## CB-3 · My Circle gets a people constellation behind it, and place-card tiles (25 Nov 2026, why.html, outer page)
- **Background sheet:** #secCircle gets a faint drawing behind the room, like the Bucket List's compass sheet.
  - The drawing: small figures and dots joined by dotted lines, like a star map or family tree, with a little tree sketch at the side.
  - It is an inline SVG on ::before at inset 80px 0 0, opacity .17, ink #4c6a9a, sized 100% width.
  - A soft rose radial wash sits behind it.
- **People tiles:** each person (.ci-nm) becomes a cream place card (#fffaf0) with a 1.5px dashed border in the table's colour (--a at 40%).
- No glow. Layout, tables, seats, colours and words are unchanged.

## RB-1 · The restaurant receipt gets warm till paper (25 Nov 2026, why.html, outer page)
- The Explore List restaurant receipt (.zrc) and the same receipt heading on its place page (#plObj .zrc) change from white to warm cream #fffaf0.
- The zig-zag edge, the teal outline, the ink and the spacing are unchanged.
- Reason: plain white floated on the pale page with no body.

## PR-2 · Print / PDF of a chapter, a diary page and a writing follows the screen, set for A4 (25 Nov 2026, why.html, inner page)
- exportEntryPrint now asks prPr2Html_(r) first. For a life chapter, a diary page or a writing it opens a print sheet in the page's own design. Trips and musings print as before.
- **Shared:**
  - A4 with 18mm margins, on white.
  - Colour only on the small things: the spine, the seal, the kicker and the drop cap. print-color-adjust:exact keeps those.
  - A fixed footer on every sheet: room · PRINTED date.
- **Chapter:**
  - The book spine (numeral, name, years, in the chapter's chK_ colour) sits down the left margin.
  - Then "MY LIFE TIMELINE · CHAPTER n", the name, and the italic line.
  - YEARS / AGE / LENGTH / STATUS in one row between rules, then the text.
- **Diary:**
  - Header row: the round date seal (dyInk_), "MY DIARY · PAGE n OF N", the date, and WRITTEN time · words · #tags.
  - Then the writing on 28px ruled lines with an ink edge.
- **Writing:**
  - A double rule over "MY WRITINGS · No. n | N MIN READ", the headline, the essence and the #tags.
  - The text in two columns with a drop cap; blockquotes are side-ruled.
  - Then ❦ and a one-line colophon: first drafted · last revised · words.
- Save as PDF comes from the browser's print dialog, as before.

## WR-2 + ED-3 + NS-2 · My Writings as a magazine; a diary page edits in its own spread (25 Nov 2026, why.html, inner page)
**NS-2: search rows.** My Diary (body.av-dy) and My Writings (body.av-wr) have no search row, like Trips and the Timeline. Any leftover search is cleared on entering either room.

**WR-2 index (renderShelf, rewritten):**
- **Top:**
  - "+ Begin a writing" sits at the top right.
  - Heading "MY WRITINGS · Pieces I published · words worth keeping".
  - Count line: pieces · words · minutes of reading (230 wpm).
- **Contents card (.wr2-toc):** cream paper with a "Contents" masthead under a double rule and "N pieces, newest touched first".
  - Sections: FAVOURITES ★ and ON THE DESK, each sorted last touched first.
  - Each line (.wr2-it) shows a big pale number, then the title with ★ and dotted leaders to the minutes ("JUST BEGUN" when empty).
  - Below the title: the essence in italic, then #tags · words · touched date.
  - "+ BEGIN A WRITING" sits at the foot, using the same prompt → quickInsert → edit flow as before.
- The piece number (wrNum_) is the creation order: No. 1 is the first piece ever written, so numbers never shift.
- Tags in the index no longer act as search links, because the search row is gone.

**WR-2 page (wrPagePaint_ from openReader for writings; wrPageClear_ for other kinds):** body.rd-wr.
- **Heading:**
  - The plate drops its box.
  - Kicker "MY WRITINGS · No. n" and a big left headline.
  - The essence as an italic standfirst.
  - A huge pale piece number in the top-right corner.
  - A byline rule: last revised date (or written date) · words · min read.
  - Tags (the existing chip row, still editable).
- **Text:** serif, with a drop cap on the first paragraph. Blockquotes become plum side-ruled pull-quotes. Two columns with a rule at ≥900px; one column below that.
- **After the text:**
  - A ❦ end mark.
  - A COLOPHON: first drafted · last revised. The revision count is not shown, because it would need the history store.
  - Copy / Download / Print.
  - "← PREVIOUS PIECE / NEXT PIECE →" in contents order.
- The old round reading seal (rdMark) is hidden on this page. Edit mode returns to the normal editor.

**ED-3: diary page in Edit (body.rd-dy.rd-editing).**
- The spread turns into one paper sheet.
- **Left (96px margin):** the date seal (56px), with "MY DIARY · PAGE n OF N" running up the margin.
- **Right:**
  - The title box, photo, tags and date picker, then the formatting row.
  - Then the writing on 34px ruled lines, and Copy / Download / Print.
- Facts and "a year ago" step away while editing.
- **Phone:** the seal and the kicker sit in one row on top, and everything else runs full width.

## DY-4 roomy + DP-3 · My Diary index as a thread of pages; a diary page as a notebook spread (25 Nov 2026, why.html, inner page)
**Index (renderDiary, rewritten):**
- **Top:**
  - The search bar shrinks to a quiet underline on the right (body.av-dy restyles .toolbar). It still searches all of My Why.
  - "+ Write a page" (#dyWrite → openTonight) sits under it.
  - Heading "MY DIARY · Pages I kept · written when it mattered".
  - Count line: pages · years · last written N days ago.
  - On This Day as quiet centred lines, then the tag filter, centred.
- **The road (.dy4-road):** a dashed thread down the middle; on phone it runs down the left.
  - The Tonight card sits at the top (#tonightBtn → openTonight).
  - Years are pills on the thread. There are no months and no calendar, since writing is occasional.
  - Pages (.dy4-pg) zig-zag left and right. Each is cream ruled paper with an ink edge, a weekday + date eyebrow, the first line in italic, tags, and ★ (violet).
  - Each page has a small round date seal on the thread: 48px, 40px on phone, day + month only.
  - A faint pen / ink-pot / script-loop sketch sits behind.
  - Roomy spacing: 44px between pages, 30px rules.
- **Colours:**
  - Page ink comes from DY_INK (6 blues/teal/violet/plum). dyInk_ counts from the first page, so a new page never repaints old ones.
  - CHIP_HUES: gold, rust and brown are replaced by teal, blue and violet. The hash is unchanged, so each tag keeps its slot.
  - The .dy-dv month underline goes from gold to slate.
  - The favourite star (.rd-star.on) goes from rose to violet.
- Empty pages read "Nothing written yet" in a faint italic, inside a normal card. The old centred odd row is gone.

**Page (dyPagePaint_, called from openReader for diary; dyPageClear_ for every other kind):**
- body.rd-dy. On desktop .reader-inner becomes a two-column spread: a 300px left page (the rd-sticky plate) and the right page (#readerBody, and #rdAlbum when it has photos).
- **Left page:**
  - "MY DIARY · PAGE n OF N".
  - A 72px round seal (day, MON ’YY).
  - The date as "Weekday, / D Month". A title the user wrote shows as written.
  - Tags, then facts: WRITTEN time, WORDS, THIS YEAR page n of YYYY.
  - The editable written-date line.
  - "A YEAR AGO TODAY" (or N YEARS AGO), shown when an earlier page shares the day. It is tappable.
- **Right page:** the writing on 34px ruled lines; the first line is semibold.
- **Under the spread:**
  - Copy / Download / Print as before.
  - #dyNav: "← EARLIER PAGE / LATER PAGE →" cards, each with its date circle and first line.
- **Phone:** the left page stacks on top of the writing.
- **Edit mode (body.rd-editing):** the spread steps aside and the normal editor layout returns.

## VS-1 · The Life Timeline shelf stands up: one flat pile, newest on top (25 Nov 2026, why.html, inner page)
- renderTimeline: the horizontal shelf is gone. That means the upright .bk2 books, the sideways scroll, the dashed ghost slot (#ltGhost) and the 5-year age ruler. In their place, .ltS holds one .fb2 per chapter, lying flat. The oldest sits at the bottom on a wooden base (.ltS-base) and the newest is on top.
- **Each book:** numeral badge, the full name read straight (no head-tilt), and the years on the right. The book takes the chapter's colour (chK_, so an NC-1 pick is kept). A longer chapter makes a thicker book (38px + 3px per year, max 80px). Widths vary from 70% to 91% so the pile looks hand-stacked. A chapter still being lived carries a white ribbon.
- **Tapping a book (or Enter/Space):** rings it (.sel) and opens the existing two-page spread below (#ltOpen, unchanged), with the SC-2 scroll and glow.
- The newest chapter is open by default.
- **Phone:** books are 22% wider, names wrap to 2 lines and the gold bands are hidden.
- New chapters come only from "+ New chapter" (the NC-1 pop-up), or "Add a chapter" when there are none yet.
- Old shelf CSS (.ltD-shelf, .bk2) is left in place, unused.

## NC-1 · New chapter opens as a blank-book pop-up (25 Nov 2026, why.html, inner page)
- Three buttons now open the pop-up #ncPop instead of the old inline form (#chAsk): "+ New chapter", the shelf's empty ghost slot, and "Add a chapter" on an empty shelf.
- The pop-up is an open book:
  - **Left page:** "CHAPTER N" with the next number, and the new book's spine. The spine builds as you type: the name runs down it, the years sit at the foot ("now" when still living it), and it takes the colour you pick.
  - **Right page:** its name (required), the years, a "✎ still living it" toggle (which clears and greys out the end year), one line beneath it, and a colour from CH_INK. The colour defaults to the next one in order.
  - "Put it on the shelf →" saves through quickInsert('experience', …) with the same columns as before (title, years_from, years_to, essence).
  - The pop-up then closes, the shelf redraws, the new book is selected, and its open spread scrolls to the middle of the screen and glows (the same as SC-2).
- On phone the two pages stack, with the spine on top.
- Keys: Esc or a tap outside cancels; Enter saves. An end year before the start year is refused with a toast.
- **Colour storage:** the chosen colour is saved in user_prefs.prefs.ch_ink { chapterId: index }. This is a read-merge-write, so other prefs are kept, and no SQL was needed. chK_(r, i) returns that pick and otherwise falls back to the order colour. It is used by the shelf books, the open spread, the chapter page (chBookPaint_) and chInk_. loadChInk_ runs once when the timeline first draws.
- The old #chAsk markup and the chGo handler are left in place, unused.

## PH-HEAD + PH-Q · A lived dream's photo sits in its heading; sharper covers (7 Nov 2026, why.html + attachments.js)
- why.html: on a lived dream the poster (#dcPoster) moves into the heading plate. It goes into #dmCvSlot under the line looking back, where "Add a photo from it" sits (dmPlacePoster_). It returns home before the flow is redrawn (dmPosterHome_) and on every decision page.
- Inside the heading it is a white frame (.dc-poster.inhead): 10px mat, sizes M/L/XL 220/300/420px (phone 150/200/270). The Edit tools (change, fill/fit, size, caption, remove, tap-to-centre) are unchanged.
- attachments.js: pickCover now keeps covers at a 2400px long edge and WebP quality 0.88 (was 1600 / 0.78), with a 480px thumb. Every resize uses high-quality smoothing. This applies to dream, pillar, decision and trip covers picked from now on; existing covers stay as uploaded (re-pick with CHANGE to get the sharper copy). Album photos are unchanged at 1600 / 0.78.
- Both pages show the full-size file, not the thumb.
- why.html and introspection.html load attachments.js?v=20261107a, so browsers fetch the new copy.

## TP-PICTOOLS · The trip photo can be changed, sized, captioned and removed (7 Nov 2026, introspection.html)
- In Edit (body.rd-editing) the trip's heading photo has the lived dream's tools along its top: ↻ CHANGE (MyAlbum.pickCover), ▣ FILL / ▢ FIT, ↕ SIZE M/L/XL (220/300/420px; phone 150/190/260), ✎ CAPTION (captionCover) and ✕ REMOVE (removeCover, with a confirm).
- In FILL, tapping the picture in Edit sets where it centres (the hint shows). Outside Edit a tap opens the picture full-screen.
- Settings are kept on the cover's own row (setCoverCfg cover_cfg), the same as dreams and pillars. No SQL.

## TP-HEAD · Trip heading built like a lived dream's; day book off the page (7 Nov 2026, introspection.html)
- Inside the heading plate (body.rd-trip): a spaced mono top line, a 2.9rem title (1.75rem on phone), and a short thick 88×6 bar in the trip ink (the reader-sig). Then the places, a dashed rule, and the line as a quote (readerLead with “ ”). The days stamp is 104×112 (64×72 on phone), with the company stamp under it.
- Photo (#tpCover, tpPaintCover_): the album cover for room 'iw' (MyAlbum.cover) in a white frame with its caption. With none, an "Add a photo from it · One picture you'll want to see in ten years." box opens MyAlbum.pickCover('iw', id). It is the same as a lived dream's, in the trip ink. Hidden on every other kind of page.
- The day book (#rdDays) is hidden on trip pages. Existing day books are kept in the data and still go into the .md and print. No SQL.

## TP-PAGE · The trip page matches its index card (7 Nov 2026, introspection.html)
- The top line reads "TRIP n · dates · days · AGE". n is the trip's number in tripSort order, as on the card. The plain company pill leaves the top line.
- The page's mark (#rdMark) stacks the days stamp and the company rubber stamp (tripCoStamp_) under it, on desktop and phone. On the phone the tag is small and wraps, and the title is padded 78px on the right so it wraps before the stamps.
- The WRITTEN date line (and "edited …") is hidden on trip pages (body.rd-trip #readerDates). Trip dates stay editable by tapping them in the top line.

## TP-TELL · The "TOLD AS" pill is removed (7 Nov 2026, introspection.html)
- A trip page always shows both parts, the day book then the story. A part with nothing in it is simply skipped.
- A trip with a day book but no story no longer shows "Nothing written yet". The print/PDF and .md export always use both, skipping empty parts.
- The saved `telling` column is now ignored. New trips still write 'both', and the export JSON still carries it. No SQL needed.

## TP-P3 · Phone trip cards: one clean column (7 Nov 2026, introspection.html)
- Phone only. The card is a single column. The date line opens with "TRIP n ·" (.tpx, hidden on desktop).
- The days stamp and the right column (.tpc-mk) are hidden; the days already show in the date line. The corner badge (.tpn) is retired.
- The AGE pill and the company stamp (.tp-cost.inb) share one row at the foot (.tpc-ft), which wraps on narrow phones. The title is 1.2rem.
- Desktop is unchanged: big TRIP number on the left, days and company stamps on the right.

## TP-M1 · Phone: the trip number as a corner badge (7 Nov 2026, introspection.html)
- Phone only: the TRIP number column (.tpc-l) is hidden. The number becomes .tpn, a 28px circle filled in the trip ink with a white ring and a white numeral, on the card's top-left corner (-10px/-10px). The card grid is minmax(0,1fr) / 64px with 16px left padding. Desktop keeps the big TRIP number.
- The caption line and the + New trip button don't wrap; the caption's right part trims with an ellipsis on narrow phones.

## TP-FIT · Trip stamps never spill out on a phone (7 Nov 2026, introspection.html)
- Cause: an older phone rule (P1 plate era) still floated the days stamp (absolute, 60×70) and padded the date and title by 66px. Together with the rotation, the stamps could push past the card's right edge.
- Fix: a last-word phone block. The card grid is 40px / minmax(0,1fr) / 64px. The stamp column is a fixed 64px, the days stamp is 54×62, both stamps tilt -4°, the tag is max 60px wide, and the old 66px padding is cancelled. Checked at 320, 360, 390 and 414px with a long title and two-word tags.

## TP-S2 · My Trips in one colour; tag stamp under the days stamp on phone (7 Nov 2026, introspection.html)
- Every trip uses My Trips' own sea blue (#2F6B8A): cards, pins, year headings, days stamps, the trip page and the pop-up preview. tripDecShade_ returns it for all trips, so the decade inks are dropped for trips. The Life Timeline keeps its decade inks.
- The company stamps keep their own inks.
- Phone: the company stamp sits under the days stamp, as on desktop. It is set small (0.4rem, max 64px wide), and two-word tags wrap onto two lines. The beside-the-AGE-pill copy is removed.

## TP-R1 · My Trips cards laid out like the Life Timeline's (7 Nov 2026, introspection.html)
- Card grid 90px / 1fr / auto with the timeline's padding (16px 18px). On the left, "TRIP" over the trip's number (.tpc-l), counted from your first trip (tripSort order), in the trip's ink.
- The company stamp leaves mid-card (.tpc-mid is gone). Desktop: it sits under the days stamp (.tp-cost.mk). Phone: it sits beside the AGE pill (.tp-cost.inb), so the stamp column stays narrow.
- The places line is light grey (#8B97AC, 0.55rem). Phone grid is 44px / 1fr / auto, and the days stamp is 54×62.

## TP-POP · New trip pop-up; colours back to one per decade (7 Nov 2026, introspection.html)
- "+ New trip" (top right) opens a pop-up (#tpmOv), shaped like "A new decision" in My Why. It has a blue top edge, "A new trip" with the gold underline, and the subtitle "where you went, and when".
- Fields: the trip, from–to, where (optional), who with (optional), one line (optional).
- Who with: the four company stamps. Tap to ink in, tap again to clear.
- A days-stamp preview in the corner fills itself from the dates in the decade's ink.
- "Open it" creates the trip (company saved too) and opens its page in edit. Cancel, a click outside or Escape closes it. The old inline form at the foot is gone. The dashed "+ Add a trip" box shows only when the room is empty, and it opens the same pop-up.
- Colour is back to TP-Y2, one ink per decade by the Life Timeline's rule. tripYearShade_ is removed.

## TP-NEW + TP-Y1 · New trip button; one ink per year (7 Nov 2026, introspection.html)
- A filled "+ New trip" button (.tp-newbtn, My Trips blue #2F6B8A) sits at the right end of the caption line, like "+ New decision". It opens the same short form at the foot of the list and scrolls it into view. The dashed "+ Add a trip" box is hidden while there are trips, and stays as the way in when the room is empty.
- Colour is now per year (tripYearShade_), replacing per decade: the four inks in turn by year % 4 (2024 ocean, 2025 amethyst, 2026 bronze, 2027 sky). It applies to the year heading, pin, card, days stamp and the trip page. Undated trips are slate. Trips no longer share colours with the Life Timeline's decades.

## TP-TAG · The company becomes a second rubber stamp (7 Nov 2026, introspection.html)
- Words (TRIP_COMPANY): SOLO, FOR BUSINESS, WITH FAMILY, WITH FRIENDS. The saved values (solo/business/family/friends) are unchanged. The trip page chip, the picker and prints use the new words.
- On a trip card the company leaves the date line. It becomes a small rubber stamp (.tp-cost) in its ink: double frame, spaced capitals, tilted -6° like the days stamp.
- Desktop: the stamp sits mid-card (.tpc-mid; the card grid is 1.3fr / auto / 1fr).
- Phone: the stamp sits under the days stamp (.tp-cost.ph). The card is a 1fr / auto grid, and the days stamp no longer floats over the corner.

## TP-LINE + TP-Y2 · My Trips in the Life Timeline's grammar (7 Nov 2026, introspection.html)
- A quiet caption at the top (.tpsum): "5 TRIPS · 2019 – 2026 · 37 DAYS AWAY". Days are summed from tripDaysN_; an undated trip adds 0 days and stays out of the year range.
- The year headings and cards sit in .tpjr, one line down the left. Year headings are large serif with an underline in the decade's ink (--yc).
- Each trip hangs from a map pin in its ink, with a white dot in the pin's head.
- Colour, Y2: tripDecShade_ gives a trip the ink of the decade it began in, by the Life Timeline's rule (chDecShade_: 1990s ocean, 2000s amethyst, 2010s bronze, 2020s sky). Undated trips are slate. The trip page uses the same ink. TRIP_PAL is no longer used for colour.
- The days stamp (.tpc-post) is the rubber stamp, in the list and on the page: a solid frame, a thin inner frame and bold type. The AGE pill on a trip card is the gold pill.

## TL-S1 · Life Timeline: quiet summary, no "born", a real stamp (7 Nov 2026, introspection.html)
- The "4 chapters" summary line (.tl-sum b) is set in the same small grey mono type as the birth-year line.
- The "1992 · born" cap is removed. The line starts at the first decade heading.
- The years stamp (.ch-post) inks like a rubber stamp, in the list and on the chapter page: a solid 3px frame with a thin inner frame, bold numerals (800), YEARS in spaced capitals, the span in bold mono, tilted -6°, 92% opacity with multiply.

## TP-BORDER + TL-LINE · My Trips border; My Life Timeline line (7 Nov 2026, introspection.html)
- My Trips: each trip card (.tpc) has a 1.5px border in its own ink (42% mix) and a soft shadow in the same ink, instead of the faint grey edge. Nothing else changed.
- My Life Timeline: the decade headings and chapter cards sit inside .tljr, one line down the left like Past decisions in My Why. It opens at "1992 · born" (the birth year; without one, the first chapter's year · where it began).
- Each chapter hangs from a round ✦ orb in its own ink (radial fill, dashed-style inner ring). The chapter being lived (.tl-card.live) pulses. Numerals, AGE pills, bars, stamps and decade headings are untouched.
- Phone: the line takes 40px (orbs 30px), so cards are narrower.

## DC-S1 · Past decision pages: no steps, bigger stamp, centred on phone (6 Nov 2026)
- A past decision's page (It happened, Walked away) hides the three steps (.dc-journey.dcpast .dm-steps). The small Undo / Bring it back links remain the way back.
- The page stamp beside the title is about 20% bigger: 132px wide on desktop and phone (was 110).
- Phone: on a past page the stars, their caption, the line and the small links are centred under the centred stamp. Desktop keeps them left-aligned.
- Harness: h_dcclean.js.

## DC-F14 · Leftover words and dead code (6 Nov 2026)
1. Exports use the pages' words. The whole-My-Why export uses dcSummary_ (decisions) and dmSummary_ (dreams). The room print uses the headings Thinking it through / Decided / Past decisions (dreams: Someday and making up my mind / On the way / Lived and let go). "On the desk", "Work in progress", "target", "not yet lived" and "The trail" are gone from what you read.
2. Import past decisions: "nothing is saved until you press Add", the button "Add to past decisions", preview tags THINKING IT THROUGH / ✦ PAST / ✕ WALKED AWAY, and the confirm and toast without "seal".
3. The old "How was it decided?" box (#dcDecideModal) and its code are removed. The flow on the page decides.
4. The old rail / tag / trail-card list that sat unused after renderDecisions' early return is removed, along with dcVerdict_ ("FINALIZED WITH …").
- Harness: h_dcclean.js (room print words; old box gone).

## DC-H1 + PA + B2 · Decision page heading like an index card; live dot on phone (6 Nov 2026)
- The D circle is gone from decision pages (all of them are decisions). Dream pages are untouched.
- The heading is a row (.dc-hrow): top line, title, date pill and coloured line on the left; the mark (#dcHMark) on the right, centred, like an index card. Thinking it through and past pages show their stamp; a decided page shows the calendar leaf (TO HAPPEN BY · 15 Mar 2027 · 4 MONTHS TO GO).
- The old side column (seal, stamp, head stars, date band) is hidden on decision pages. The date pill under the title now shows on desktop too, and a tap on it opens the details form (the band's old job).
- PA (phone): the mark drops to its own row under the heading, before the steps, centred (C1). A decided page shows its DECIDED stamp there, not the leaf (the pill already gives the date).
- B2 (phone): ongoing decisions in the list have a blinking dot in their colour before the title. Reduced motion stops it.
- Harness: h_dcclean.js.

## DC-J3 · Past decisions as a life journey (6 Nov 2026)
- Past decisions hang on one line, like the My Why pillars spine: newest at the top, back to "2023 · where it began" (the oldest one's year) at the foot.
- Each decision has a small orb on the line (sea glass ✦ for It happened, rose ✕ for Walked away, the pillar orbs' dashed ring) and its month and year (happened, else decided) just above its card.
- No TODAY mark: the Past decisions heading opens the line. J2 (year chapters) was tried and dropped for this.
- Ongoing decisions are untouched. Harness: h_dcclean.js.

## DC-Z1A · The leaf shows the whole date; past decisions keep their box, minus the top line (6 Nov 2026)
- The calendar leaf on a decided decision now reads TO HAPPEN BY / "15 Mar 2027" on one row / "● 4 MONTHS TO GO". Late: WAS DUE / "1 Sep 2026" / "● 9 WEEKS LATE" in amber. A lone big day read as a count ("11 days?"), so it went.
- Past decisions are back to their earlier box (decided line, stars, Looking back) and the C1 list change no longer touches them, but the top line (IT HAPPENED · … / WALKED AWAY · …) is gone: the stamp says it.
- The Walked away stamp now carries its date on a second line, like It happened (happened_on, else decided_on). It is the same stamp on the decision's page.
- Y1 phone rules are scoped to ongoing rows (.dcl-og); past rows keep their earlier phone layout, except the title, which is the same size as an ongoing one (1.05rem) on the phone.

## DC-C1 + X1 + Y1 + M1 · My Decisions, cleaner list and phone heading (6 Nov 2026)
- C1: list boxes lose the eyebrow line; each keeps the title, at most one small line, and its mark. Thinking it through: "Decide by 15 Dec · …" (the rest of this line was lost in an earlier edit).

**X1 (9 Nov 2026) · "Are you sure?" in the app's own voice.** Deleting a knot no longer uses the browser's confirm box. Delete (in the knot form, or the × on a loop in Edit) opens a soft rose strip right under it (mmAskDelete_): "Delete '<title>' for good? Its desk and notes go too. If it's simply over, settling it keeps the record." (the settling line is shown only for open loops), with **Keep it** and a red **Delete**. mmDelete_ now refuses unless it has been asked. No SQL.

**My Priority: no handwriting (21 Nov 2026).** Today's to-do is back in the normal font too - the Caveat rule for #secPriority is removed; no task in My Priority is handwritten now.

**BK-J · Bucket List as boarding passes on a flight path (21 Nov 2026).** Built from the approved mocks: JR-3 (dashed flight path down the middle, cards zigzag left/right, seal on the path), TT-3 title ("MY WHY / One life, many stamps / collect the ones that matter"), EU-2 map background, EU-5 group chips (tinted, filled count dot, ✈ / ⚑ for Lived), CD-1 boarding pass (stub with full-height tear line and two identical half-circle notches, DEPARTS line, GATE code, barcode) plus the coloured route strip pinned to the top of every card ("✈ NOW BOARDING · FLIGHT A1"; DECIDING, SOMEDAY, ARRIVED, CANCELLED). Phone: path as a left rail, seals on it, no notches. Everything is scoped to bucket mode: renderDecisions calls bkJourney_(on), which toggles .bkj on #dcDeskList and .bkj-on on #secDecisions, adds #bkHead once, sets .zr on odd cards and data-route / data-gate. My Decisions (the ledger) is untouched - #bkHead is hidden there.

**SC-2 · Tap a book, go to it (25 Nov 2026).** Tapping a book on the Life Timeline shelf smooth-scrolls the open spread (#ltOpen) to the middle of the screen and gives it one soft glow in the chapter's ink (spGlow, 1.4s).

**BS-1 + DC-0 · Bookshelf fixes (25 Nov 2026).** The shelf starts at the first book (it was centred, so an overflowing shelf hid the first book off the left edge) and scrolls sideways; decade bookends removed (the age ruler still shows the years); the current chapter stands straight (ribbon kept); the open book gets a ring in its colour instead of jumping up; 10px between books; spine titles wrap to at most two lines then end in … (full title in the open book).

**LT-3+ · My Life Timeline as a bookshelf (25 Nov 2026).** renderTimeline: + New chapter (slate) top right, heading "WHAT I LIVED / The story so far / a life in chapters, written as I go", summary (chapters · start–now · years); no search bar (body.av-trip now also covers the timeline). A warm reading-room shelf: one leather-textured volume per chapter (width by its years, gilt bands, gold numeral seal, title down the spine, years at the foot), wooden bookends per decade, the open chapter leaning with a white ribbon, a dashed empty slot at the end (+ → the add form), an age ruler under the plank (every 5 years; ages when the birth year is set). Sideways scroll only (headroom for the lifted book). Tap a book → it lifts and opens below as a two-page spread (title + line | YEARS / AGE / LENGTH / STATUS + "Read this chapter →"); the newest opens by default. Chapter inks CH_INK by position: #2f5f8a, #5a4f9c, #2f6f6a, #7a4f86, #3f6b8a, #4a5a70 (no gold).

**CP-1 desktop + CP-3 phone · A chapter's page as its book (25 Nov 2026).** #rdSticky gets class chbk (chBookPaint_): wide screens = the book lying open (cream page, chapter-ink top edge, soft gutter; title page centred on the left, facts on the right); phones = cream page with the book's own spine down the left edge and the facts in a row. Facts are buttons: YEARS → _editChapterYears, AGE → birth year. Old years stamp and gold age pill hidden. Writing starts with a drop cap in the chapter ink (body.rd-exp). In Edit on desktop the facts page steps aside.

**AP-1 · Add a place, tap don't type (25 Nov 2026).** #placeModal rebuilt in this order: five kind tiles (icon + name, coloured by kind; the modal takes that kind's colour), the name in large serif on an underline, stay-type chips (stays only), city pills from your cities + a "+ new city" pill you type into, and three big status buttons (○ To try / Been / ✓ Keeper - Keeper fills solid). Last went + ★ What you order (Keeper) and earlier undated visits appear only once Been/Keeper; note and map link fold under "+ Note and map link" (open when editing a place that has them). The tiles/pills write into the existing hidden fKind / fCity / fPlaceStatus, so savePlace is unchanged. Button reads "Add place" ("Save" when editing).

**CT-1 + SF-3 · Explore List cities and status filter (25 Nov 2026).** Numbers line now reads cities · places · keepers. Under it, "SHOW ☑ Want to try ☑ Keepers ☑ Been there" tick boxes with counts (plShow_, a Set; at least one stays on) hide or show whole sections. City line is soft pills (pale grey, pin icon, count; chosen = white with teal edge), one sideways-scrolling row on phone. Filters combine: kind × city × status.

**BX-2 · Outlined Explore objects (25 Nov 2026).** Each object on the Explore List (and the big one on a place's page) has a thin outline in its kind colour that follows its shape: bill via a drop-shadow outline on its row (so the torn zigzag is traced), coaster ring, ticket border + stub line, key tag as a double line (white gap + colour). Bills are always restaurants (teal). Also: #bkRoomPlaces is flow-root with 36px bottom padding so the last object stays inside the card.

**SP-3 · Bucket List gets room to breathe (21 Nov 2026).** 46px between passes (phone 40px), group chips 38px above / 32px below (phone 34/28). On desktop the stamp sits at the vertical middle of its pass, not the top corner, so it never crowds the chip or the pass above. Rules sit right after the BK-J block, same .bkj scope.

**TL-2 · Bucket List text clears the tear line; tinted stub (21 Nov 2026).** Desktop: the k2 zigzag padding (58px) was beating the boarding-pass padding, so text ran under the dashed tear line. The stub side now has 96px padding (text starts 23px past the line) and the 74px stub gets a 9% wash of the card colour. Phone unchanged (no tear line there).

**HP-2 · A dream's page heading is its boarding pass (21 Nov 2026).** #dcPlate.bp only (decisions untouched): route strip on top with the same NOW BOARDING / FLIGHT code as its list card (looked up by data-dc in #dcDeskList; no code if the list isn't rendered), a 200px tinted stub on the right with a dashed tear line and two half-circle notches, the stamp centred in it with GATE + barcode, the date as DEPARTS, the four steps as a dashed flight path with a plane on the current step and mono capitals, and the index's faint map behind the page (.dc-pgwrap:has(> #dcPlate.bp)). Phone: strip on top, stamp top right, no stub.

**WS-3 · Why Pillars index cards become folios (22 Nov 2026).** Square-cornered (12px) cards, set 70px back from the spine on desktop with a dashed line in the pillar colour tying each to its P stamp; eyebrow reads "P1 · HEALTH"; a folded corner on the outer top (phone: the side away from the stamp); a big faint P1 numeral bottom-right like a page number. Stamps stay P1-P7 (no W). pHeadFill_ sets data-w on .y2-pl and .scontent.

**PT-3 · My Priority as a dispatch desk (22 Nov 2026).** Each quadrant box is a work-order slip: a coloured strip on top ("Q1 · DO FIRST · 2 OPEN", Q2 DECIDE A TIME, Q3 HAND IT OFF, Q4 PARK IT; set as data-strip in renderPriority) with two punch holes, replacing the small label inside; squarer top corners; ruled lines under the tasks (a rule under each task plus one blank ruled line). Faint grid paper behind the four boxes. The Today card is a memo pinned with a red pin, tilted -0.6deg (flat in print).

**NT-1 · Bucket List loses its count strip (22 Nov 2026).** .bp-tally (desktop) and .bp-road (phone) hidden in bucket mode; the title leads straight into the flight path and each group chip keeps its count.

**CX-1 · Let-go passes get a CANCELLED stamp (22 Nov 2026).** .bp-card.canx::after: a small double-ruled CANCELLED rubber stamp, tilted -12deg, faded rose #a8323f at 50%, beside the title (desktop: inside the tear line; phone: top right).

**PS-2 · Let-go dream page gets the CANCELLED stamp, stamped across (22 Nov 2026).** #dcPlate.bp.canx .dc-plate-b::after: the CX-1 stamp at page size (1.25rem, 32% faded rose, -14deg) across the middle of the pass over the journey line; phone centred (.95rem). Only let-go dreams.

**DX-1 + RH-3 + PD-1 · My Decisions becomes a road (22 Nov 2026).** Title "HOW I THINK / Every turn, one road / choose the ones that matter" (#dcHead). Live decisions zigzag either side of a grey road with a dashed centre line; each card is a signpost board pointing away from the road (clip-path), with a round marker on the road: ? amber for Thinking it through, arrow purple for Decided - on the way. Group labels are chips on the road with a filled count. Past decisions: the road carries on, a little faded; Past decisions is a chip on it; each past decision sits either side with a milestone stone on the road (teal DONE / red LEFT) and its month above; "2026 - where it began" marks the start. Phone: road on the left, stamps under the text. Scoped by .dcj on #dcDeskList (toggled in bkJourney_ when the ledger is shown), so the Bucket List is untouched.

**RM-2 · Roomier My Decisions road (22 Nov 2026).** 64px between boxes (phone 48px), group chips 22px above / 40px below, Past decisions chip 40/44px; road markers stay centred on their box via --pb.

**BG-1 · Why Pillars: one background, not two (22 Nov 2026).** The blue wash (.ms-bg) started with a hard top edge under the title. .ms-bg now fades in over 180px (mask), and each Leonardo sheet (.ms-bg i) fades out at its edges (radial mask).

**DB-1 · Key points under a decision's title (22 Nov 2026).** New column why_decisions.points (jsonb array of strings; SQL: `alter table why_decisions add column if not exists points jsonb not null default '[]'::jsonb;`). Title stays the heading; under it a bullet list in the state's ink. Index (ledger rows, live and past): first 3 points + "+N MORE". Page heading (#dcPts, decisions only, never dreams): all points; "+ ADD THE KEY POINTS" when empty (a dashed pill, made bigger on 22 Nov after it was too faint to find) opens an input (Enter adds); with points, Edit mode shows the add row and a x per point. Saved per change (dcPtsSave_); without the column it toasts "Key points need the one-line Supabase update first". Included in the export JSON, both print/PDF views and Download .md.

**ST-1 · Mantras as a stack (23 Nov 2026).** Only Mantras change, Musings untouched. The same .mt-tile cards (colours, quote marks, meaning, source unchanged) piled like the Why pillar stack: one on top, two peeking behind (sp0/sp1/sp2), small ‹ n / N › arrows and a click on the left / right fifth of the top tile flip, See all N opens today's two-across grid (Back to the stack folds it). Every mantra is in the stack, so no MORE fold; searching or Edit mode shows the plain grid / list. State in mtSk_ (place and open view survive re-renders). Print shows the grid.

**FIT + MU-3a · Mantra tiles size to fit; musings become tinted torn scraps (23 Nov 2026).** Stack: the top tile sits in flow (its own height), the ones behind are absolute to its size. Musings (.mt-jr, not in Edit mode): a scrap torn from a page - torn top edge (mask), 8% wash of its own ink over cream, dotted rule, italic line; the timeline dot stays. A musing's page (#mtWin.mu-pg, set in openMantra when kind = musing): the same tinted torn scrap as the heading, eyebrow MY MUSING · Nº nn in its ink with a dotted rule, italic line, faint leaf; the title bar says My Musing (it said My Mantra before). Print drops the torn edge.

**MZ-1 + clear border · Musings like the Why pillar index (23 Nov 2026).** Not in Edit mode: .mt-jl gets a dashed centre line; the torn tinted scraps alternate left / right at half width (26px apart), each tied by a dotted line in its ink to a 34px leaf seal in its ink on the line (the old timeline dot, .mt-jr::before). A clear 1.5px border in its ink (60%) on the sides and bottom; the torn top stays open. Phone: line on the left at 16px, scraps full width, no ties.

**PT-B + TC-3 · Mantras turn like book pages (23 Nov 2026).** mtSkFlip_: forward, the top tile turns over from its left edge (rotateY to -178deg, 1s, cubic-bezier(.42,0,.22,1), backface hidden, a soft shadow) with the next tile already showing beneath (.sp1.rev); back, the previous tile (.spx) turns back over onto it. Triggers: a tap on the right / left third of the top tile (the middle still opens the mantra), the small arrows, keyboard left / right (not while typing or with a page open), or dragging the tile (it follows the finger; past 20% it turns, else springs back; the click after a drag is swallowed). TC-3: a soft grey chevron fades in inside the tile on the hovered side - no custom cursor. Reduced-motion: instant.

**MX-1 + MS-A · Mantras and Musings on a stage (23 Nov 2026).** Replaces the mantra stack and the musing zigzag in normal view (Search and Edit keep the old grid / list). Each shelf: a framed card (inner rule, soft radial wash) holding one line - TODAY'S MANTRA / MUSING · n OF N, a big serif line, its meaning in italic, the author, a fleuron; below, every line as a numbered roll in two columns (one on phone). Today's line turns through the list by IST day (mxToday_); a tap on the roll puts that line on the stage (mxPick_), a tap on the stage opens its page. Mantras: own ink per line, Roman numerals, a big quote mark. Musings: one slate #5f6b85, italic, a leaf, plain numbers.

**UG-3 · Mantras & Musings upgrade, two colours (23 Nov 2026).** One colour per section: Mantras navy #2f4f8a (--cm), Musings violet #6a4c93 (--cu) - stage wash, frame, eyebrow, quote mark / leaf, numerals, chosen row and the section heading. Stage: corner flourishes inside the frame, line 2.6rem (musings 2.2rem), ‹ › step buttons with dots (an n / N count past 14 lines) via data-mxstep; the fleuron goes. Roll: white index cards with a coloured left edge, round number badge (filled on the chosen one), lift on hover.

**SP-3 + ST-3 · Explore place page as stamps (25 Nov 2026).** #plPage gets class spg: the old plate (#plPlate) and "+ Add a visit" hide; #plObj shows the place's own index object made big (bill / coaster / key tag / ticket, with its KEEPER · n× or TO TRY tab, ★ fave, note, LAST · visits · nights · ₹/night, MAP). #plLedger becomes a quiet bar ("4 VISITS" left, "+ Stamp a visit" right → Today / Yesterday / Another day; stays: Tonight / Last night) over a grid of perforated postage stamps in the kind colour (month, big day, year, kind icon), each with a paper tag on a string: WITH (who), TRIED/DRANK/ROOM (good), FELT (note when it is Loved it / Good / Okay / Not again, else NOTE), NIGHTS (stays), and the line. Undated earlier visits are one grey +n stamp. Today/Yesterday insert the visit at once (new stamp thumps in) and open #plStampSheet; Another day opens it with a date first. Sheet: WITH WHOM chips (Solo, Family, Friends, Work + names used before + "+ someone"), what I tried, HOW WAS IT chips, a line, nights stepper for stays (sets until_date); all optional; More… opens the full visit editor (dates, ₹/night, delete). No new columns.

**KP-3c · Keepers vs Want to try on the Explore List (25 Nov 2026).** Each object gets a tab on its top edge (.ztab): a Keeper's is solid in the kind colour - "✓ KEEPER · n×" (visits); a Want to try is hollow, dashed grey - "○ TO TRY". Been there has none. Tab sits inside the bill and ticket (they clip), on the edge of the coaster and key tag; object carries data-st.

**EX-2 · My Explore List as things you bring home (25 Nov 2026).** renderPlaces rewritten: + Add a place (teal) top right; heading "PEOPLE & PLACES / Places worth going / tables, bars and beds I want to know by heart"; summary (places · keepers · cities); kind filter with icons (plKind_); city line (placeCity) when there is more than one city. Old chips, count and pl-tb hidden. Sections Want to try / Keepers / Been there as pills on a dashed line; places alternate sides (left line on phone), ordered by kind. Objects by kind: restaurant = torn paper bill (city, name, ★ fave, note, total VISITS/LAST/STATUS, "thank you, come again"); pub = round beer coaster; stay = room key tag with ring (stay type, ★, n× STAYS · nights); sight/event = ENTRY / ADMIT ONE ticket stub. Each has MAP, + Went today (keepers, edit mode) and the delete × (edit mode). Tap → the place's page (unchanged). PL_KIND_HUES: pub amber → indigo #4a4f9c, event rose → green #3f7a4a (eat #2f6f6a, stay #7a4f86, see #2b6fc4) - also recolours the place page.

**NS-1 · No search bar on My Trips (25 Nov 2026).** The inner page's "Search all of My Why…" bar (.toolbar with #searchInput) is hidden while My Trips is open (body.av-trip, set in render()); any leftover search is cleared on entering Trips. Diary, Timeline and Writings keep it.

**PG-1 · Trip page heading as its luggage tag (24 Nov 2026).** On a trip's page the heading plate (#rdSticky.plate) gets class tagpg (tpTagPaint_, run in the trip branch of the reader): cream tag with clipped left corners, eyelet, who-with band down the left side in TRIP_COMPANY_INK (or TRIP in sea blue), the big three-letter code (tripCode_) above TRIP n · dates, then title, place, your line and a barcode. The days postage stamp and the who-with rubber stamp (rd-mark) are hidden on trips - days live in the dates line, who-with in the band. Edit mode is unchanged inside the tag (dates tap to edit; where / line / who-with / photo / toolbar), barcode hides while editing. Other kinds (diary, writing, timeline) drop tagpg.

**TR-2 · My Trips index as luggage tags (24 Nov 2026).** renderTrips: + New trip (sea blue, #tpNew) top right; heading "PEOPLE & PLACES / Where I have been / every road out, and what each one gave me"; summary (n trips · first–last year · n days away); filter by who-with (All + each company with a count; tpCo_). Year pills (sea blue) sit on a dashed vertical line; each trip is a cream luggage tag tied to the line with string, alternating sides (desktop), all on one side by a left line on phone: eyelet, vertical band in the who-with colour (FOR BUSINESS / SOLO / WITH FAMILY / WITH FRIENDS, or TRIP), big three-letter code from the place (tripCode_ skips South/North/Valley…), TRIP No., name, place, DATES / DAYS, your line in quotes, barcode. Tap → reader. TRIP_COMPANY_INK changed to slate #4a5a70 / violet #6a58a8 / green #3f7a5a / blue #2f7fa8 (no red or yellow) - this also recolours the who-with stamps on trip pages and the New trip pop-up. Old .tpc/.tpsum cards no longer rendered.

**TG-3 · Quiet tag line on guest cards (24 Nov 2026).** Under each guest's name, tags are plain small grey words (IBM Plex Sans .66rem, normal case, #8a93a8) with a 5px dot in the tag colour; 8px between tags. The capitals/colour-text style is gone; colour lives in the dot and the split seat.

**MT-1 · Two tags, split seat (24 Nov 2026).** A person with two or more tags gets a split seat on the table: left half (ring + plate) in the first tag's colour, right half in the second; one tag = whole seat; untagged = grey. The seat tooltip lists all tags; guest cards keep one coloured dot per tag. Same drawing when the index is filtered by a tag or searched. Initial has a faint dark outline so it reads across the split.

**TC-A + EB-1 + CP-1 · My Circle tag colours and quiet edit buttons (24 Nov 2026).** TAG_PAL is now TC-A: ten bright colours that never match a circle colour (violet, cyan, emerald, orchid, azure, turquoise, indigo, green, lavender, sky) - no red, orange or yellow anywhere. CP-1: in Edit, a "TAG COLOURS" row lists every tag with its dot; tap one → a small card with the 10 colours; the pick is saved to user_prefs.tag_colours ({tagKey: index}, no SQL) and tagColour() honours it everywhere (filter chips, seats, guest cards, edit rows, person tag picker). Untouched tags keep their automatic colour. EB-1: edit-row ↑ ↓ and pencil are ghost buttons (no box, light grey #b3bacb, tint to the circle on hover); the red emoji pencil is now an outline SVG.

**CI-TAG + CE-1 + LN-2 + RM-2 · My Circle refinements (24 Nov 2026).** (1) Family / Friends / Colleagues removed: the filter row is your own tags (all of them, by count, tagColour ink); seats take the first tag's colour (grey #8a93a8 if untagged); guest cards list every tag as dot + word. ciKindOf_/CI_KIND removed; ciKind_ now holds a tag key. (2) "Edit" button (#ciEditBtn) between search and + Add someone; it calls toggleEdit() and reads "Done" (dark) while editing. (3) CE-1: Edit mode is a compact roll (renderCircleEdit_) - one thin header per circle (name · range · n / cap, underline in the circle colour) and one ~38px row per person: initial, name, tags, ↑ ↓ (Close only; others alphabetical), ✎ (data-cedit); row tap opens the person; search works; Rising strip shows here only; old tag chips (#circleChips) always hidden. (4) LN-2: phone shows one guest per row so names are never cut; overflow-wrap:anywhere + minmax(0,…) as a safety net. (5) RM-2: 76px between tables (46 phone), card padding 28/30, guest boxes 12/15 with 32px initials, more space under heading and filter. Phone toolbar: buttons first, search on its own row.

**CI-D+ · My Circle index as dinner tables (24 Nov 2026).** Read mode of #secCircle: search (TB-2 underline) + "+ Add someone" (rose) top right; heading "PEOPLE & PLACES / The ones who hold me / family, friends, and the people I work with"; All · Family · Friends · Colleagues filter; key (seat taken / seat still free). Each circle is a round table (SVG: tablecloth wash in the circle colour, candle, "n OF cap SEATS") with people as seats coloured by kind, up to 3 dashed free seats, "+ N more seats free" / "table full"; over 12 people the last seat reads +N. Beside it a cream place card (numbered badge, TABLE n · range, circle name, its desc in italics) with guests as mini cards in the table's colour; kind as a dot + word, note in italics, ⬆ for rising. Cards zigzag on a dotted thread (desktop); stacked on phone. Seat tap → scrolls to and glows that guest; guest tap → opens their page (data-open). Kind is read from tags (ciKindOf_: family words → Family, work/office/client/colleague → Colleagues, else Friends) - no new column. Edit mode keeps the old ring list (move, edit, Rising strip, tag chips); search hides there. Colours changed at source (BANDS + CHIP_INK): Active Circle slate-blue #456b7e, Near Community stone #76706a, Outer Community light plum #82698a (AC-8 + swaps + OS-1). #secCircle is flow-root so the top gap stays inside.

**FB-2 · Bucket List background from the dot bar (24 Nov 2026).** TB-2's margin on .dc-toolrow collapsed out of #secDecisions, leaving a lighter strip above search / + New dream. #secDecisions.bkj-on is now display:flow-root so the wash starts under the bar; its ::before compass gets margin-top 26px (20px phone) so it stays where it was.

**TB-2 · Space above add buttons + underline search (24 Nov 2026).** + New decision / + New dream / + Add a task / + Add a place sat flush on the colour-dot bar; .dc-toolrow, .pr-tb, .pl-tb now get 26px above (20px phone). The search box (.dc-search) loses its white pill: transparent, thin #c9d1e0 underline, turns blue on focus.

**EV-3 · You've been here before, as a note (24 Nov 2026).** #mmAid's three boxes become one cream note (A note from you, to you … — you): "This year you have settled N loops." / "Of your fears, you have settled N of 3. Settle three and you will see how many never came true." (once three are settled: "Of the fears you settled, N/M never happened.") / "What helps you most:" + the chips. Dots, bars and captions hidden. CSS only (pseudo-content on the existing markup).

**GP-2 · Room above the HOW I THINK titles (24 Nov 2026).** #mnHead and #dcHead 34px, #mmHead 40px above (they sat ~6px under the colour-dot strip).

**YR-B + DP-3 · Year chip on phone; Right now I… as one sentence (24 Nov 2026).** Phone: the Closed loops year (.mm2-yr) is a green pill on the line, count beside it, no rule. The room's door picker (#mmDoors only; the pop-up picker unchanged): one white sheet, a small key (ROUND - INSIDE ME · SQUARE - OUT IN THE WORLD), group labels hidden, every ending inline as a tinted pill (inside me round, out in the world 14px corners), Not sure on the next line.

**LB-2 + phone line fix · Open loops glow (24 Nov 2026).** Open loop cards: no edge, 22px radius, a radial glow of the door colour from the side facing the line, title 1.25rem, the next-step chip becomes an arrow link with a dashed underline, age in the door colour. Phone: the brainwave line is a straight 2px thread. Fix: the zigzag rules were also catching the "Right now I…" room (it also uses .mm2-in) and drew the line through it - now scoped to .mm2-closed .mm2-in.

**MI-2 + MN-3 + SP-2 + FW-1 · My Mind like Decisions, on a brainwave (24 Nov 2026).** Index: #mnHead (HOW I THINK / One loop at a time / name it, work it, let it settle). Open loops (.mm2-loops) and closed loops (.mm2-in) zigzag left / right of a centre line drawn as a brainwave (EEG pulse SVG, repeat-y); each card has a 6px edge in its door colour facing the line, its ring (open) or letter orb (closed) sits on the line as a 44px seal, tied by a dotted line. Phone: line on the left, cards full width. Writing step (step 2): the card falls away - a quiet white sheet with a soft blue glow at the top and a faint neuron web in the corner, 720px wide; the chosen sentence small at the top, the question large and centred (1.75rem), and #fMmTitle is now a multi-line textarea on ruled lines (1.3rem / 34px). Phone: the step fills the screen.

**New lines go last (24 Nov 2026).** A new mantra or musing (quick-add or a blank new page) takes sort_order = largest + 1 in its line-up (mmNextLast_), so it joins at the end instead of the top; if some lines have no place yet, the current order is written down first (0, 1, 2...).

**SR-1 + TP-1 + ED-1 · Source / Reference, moving lines, the tablet heading, the toolbar on top (24 Nov 2026).** The old source was a 10px contenteditable span - it saved, but was nearly impossible to find or tap on a phone. Now #mtSrc is a real input labelled SOURCE / REFERENCE (Edit only; Enter or leaving it saves), read as "— SOURCE" in the line's ink (#mtSrcRO). Musings take a source too (page, quick-add, and the index card). A MANTRA | MUSING switch (Edit only, needs why_mantras.kind) moves a line between shelves (update kind, re-render, reopen). A mantra's page heading is its index tablet (cream #fbf8f0, 3px double border in its ink, star seal on the top edge, centred; the line goes left while editing); --mti is its index ink. Editing: .p-sticky no longer pins; only the formatting toolbar pins, above the heading (display:contents + order:-1 in a flex .pin). Inner-world musings unchanged.

**MC-2 · Musings get a watercolour wash (23 Nov 2026).** Each torn musing scrap: linear-gradient(150deg) from 26% of its ink over cream at the top-left to 9% by 70%; the leaf mark up to 32%. Mantra tablets untouched.

**HB-1 · Mantras & Musings heading and ruled-notebook background (23 Nov 2026).** #mmHead above #mantraList: HOW I THINK / Lines I live by / and the things I keep noticing (same type as #bkHead / #dcHead). #secMantra::before: faint ruled notebook paper (lines every 34px, 20% slate) with a double red margin line, masked to fade in over 160px under the title and out after 70%. Hidden in print.

**MZ-C · Mantras as tablets in the zigzag (23 Nov 2026).** Replaces the MX-1 stage in normal view (Search / Edit keep the grid / list). Mantras use the Musings layout (.mt-jl.mzm: dashed centre line, cards alternating left / right, a dotted tie to a seal) but read as mantras: cream #fbf8f0 tablets with a 3px double border in each mantra's ink, centred upright serif line under a small fleuron, meaning in italic, author in its ink; the seal is a star in its ink (Musings keep torn paper and leaf seals). All mantras show, no fold. A tap opens the mantra (data-mxopen).

**FS-2 · My Mantras font two steps smaller (23 Nov 2026).** Stage line 1.2rem (phone 1.08), quote mark 2.6rem, meaning .88rem, roll text .86rem. Box, inks and layout unchanged.

**SZ-A (again) · MX-1 mantra card scaled down (23 Nov 2026).** Stage padding 26/34/20 (phone 20/18/16), line 1.55rem (phone 1.3), quote mark 3.2rem, meaning 1rem; roll rows 7px 10px, text .95rem. Each mantra keeps its own ink; Musings untouched.

**Back to MX-1 as first mocked (23 Nov 2026).** UG-3 and SZ-A are taken out: Mantras return to the original MX-1 - each mantra in its own ink, the big framed stage with the quote mark and fleuron, the plain numbered roll in two columns; Musings stay as the torn-paper zigzag with leaf seals and clear border (MU-3a + MZ-1), as in the MX-1 mock - MS-A is not used. (The entries below are kept for the record.)

**SZ-A · Mantras & Musings scaled down (23 Nov 2026).** The UG-3 stage and roll were too big. Stage padding 26/34/20 (phone 20/18/16), line 1.55rem mantras / 1.4rem musings (phone 1.3 / 1.2), quote mark 3.2rem, leaf 22px, step buttons 26px; roll cards 8px 12px, text .95rem, number badge 22px.

**BT-1 + Today-only handwriting (21 Nov 2026).** why.html only, no SQL. The dream board's "The life I'm building" is quieter: 1.15rem, weight 500, slate #5a6680 (was 1.9rem navy), with "— one goal at a time —" kept above. In My Priority only Today's to-do keeps the sticky-note handwriting; tasks in the four quadrants are back in the normal font.

**SG-1 + TS-1 removed (21 Nov 2026).** why.html only, no SQL. SG-1: when the long game has a single goal, the dream board's hero tile sits in the middle (columns 2-5 of 6) instead of the left two-thirds; phone unchanged. My Priority's faint time sheet (TS-1) is removed - element, image and glow gone - and the quadrant cards are solid white again.

**PR-3 + TS-1 · My Priority restyled (21 Nov 2026).** why.html only, no SQL. A title above Today ("MY WHY / What matters today / four boxes, one sun", #prHead). Each quadrant is a white card with its colour on the top edge, headed by a round ink stamp like the pillar stamps (priStamp_: code in the middle, the verb and "N OPEN" round the rim) and its sub-title in serif with "Q1 · DO · 2" above; the big count and pill are hidden. Every task - in the matrix and in Today - is in the sticky-note handwriting (Caveat 1.32rem). What I closed is folded on every visit behind a long-note style box ("What I closed · N TASKS · SINCE yyyy · ▸ OPEN"; on a phone the meta drops to a second line); tap or Enter opens the tag row and the years. Behind it all, TS-1: the time sheet (a small hourglass, a sundial, pen strokes) drawn in soft blue at 11%, on a pale blue glow; hidden in print. Traps: handwriting wraps long tasks to two lines; "Where the years went" stays outside the box; five round marks (four stamps and the sun) on one screen.

**VB-4 + MV-1 + IX-2 · Long game as a dream board; a bigger index (21 Nov 2026).** why.html only, no SQL. VB-4: when the long game is laid out (not folded, not in Edit) it is a dream board - a soft rainbow board titled "The life I'm building / one goal at a time", a 6-column grid where the 1st of every 5 goals is a big hero (4 columns, 1.5rem title), the 4th and 5th half-width, the rest a third; slight tilts; each banner numbered 01, 02... (CSS counter, replacing the flag). ppAlign_ skips the equal-banner rule while the board shows. Phone (MV-1): one column, tiles stepping 14px left and right. Edit and the folded stack keep the plain cards, so dragging works. A single goal (no stack wrapper) also shows as the board (fixed 21 Nov). IX-2: on desktop the index cards are 430px, stamps 72px, the line 1.36rem, 40px between pillars, title 2.1rem. Traps: the hero is always the first goal (reorder in Edit to change it); MV-1 is a long scroll; IX-2 shows about four pillars per laptop screen.

**DU-1..4 · Why Pillars index: design-only upgrades (20 Nov 2026).** why.html only, no SQL. DU-1: on desktop every index card is 330px wide, so the zigzag reads as two even columns. DU-2: the spine runs in each pillar's colour, segment by segment (--spg built in renderSpine from each node's --hd); on a phone the dashed hops are 3px. DU-3: a title above the index in the pillar-page style - MY WHY / "Seven reasons I live" (the number follows how many pillars) / tap one to open it, with a small rainbow rule (#duHead). DU-4: cards rise in one by one on open (~0.5s total; off for reduced-motion and print); on hover a card lifts and its stamp straightens. Traps: short lines leave white space in the even cards; the animation replays every time the index re-renders.

**BL-1 · Why Pillars index: the Renaissance sheet in soft blue (20 Nov 2026).** why.html only, no SQL. The Vitruvian figure, the handwriting strips and the bottom strip are re-tinted from sepia to a soft blue (CSS filter: grayscale, sepia, hue-rotate 180deg), the notebook sketches are drawn in #5b78a8, and the parchment glow becomes a pale blue (rgba 214,226,244). The images themselves are unchanged. Trap: none beyond the sheet's own (small source image).

**HF-2 + BG-1 · Why Pillars index: coloured card heads; the sheet reaches the bottom (20 Nov 2026).** why.html only, no SQL. HF-2: each index card's head (the name and the line) sits on a soft wash of its pillar colour (13% of --hd); the wash stops just above the status line, measured per card by pHeadFill_ (--hbh) after render, on resize and after fonts load. BG-1: a strip of Leonardo's handwriting (.ms-bt, the top strip reused) is pinned 30px above the bottom of the index, and the notebook sketches are a touch stronger (12%), so the last pillars on a phone always sit on the manuscript. Trap: yellow and orange heads are close in colour.

**ZD-2 + ZM-2 + MS-2 · Why Pillars index: a zigzag on Leonardo's sheet (20 Nov 2026).** why.html only, no SQL. Same .snode markup and handlers (open, edit, move); restyled under #secPillars #spine, and each node now carries --hd (its pillar colour) and a "N IN FOCUS" count from Current focus. Desktop (ZD-2): the spine runs down the middle; pillars alternate left and right; each card has a coloured top edge and runs into its 54px IS-3 stamp on the spine with a rounded end, like a seal on a tag. Phone (ZM-2): stairs - cards 84% wide stepping left and right, the 46px stamp pinned on the outer top corner, a dashed hop in the pillar colour to the next card. The Heading is small coloured capitals (no pill), the arrow is hidden. Background (MS-2, .ms-bg inside .spine-hold): the real Vitruvian figure (cropped from Rahul's 301x450 poster image, public domain, ~18 KB) faint and edge-faded at the top, three strips of its handwriting further down (one mirrored), drawn notebook sketches (compass circles, golden spiral, triangles) fading in below; a soft parchment glow; hidden in print. Edit tools sit on each card's top edge. Traps: the source image is small, so the figure is soft on desktop; the handwriting strips repeat; ~45 KB of images now live in the CSS.

**BN-2 · Pillar page: lists open by default; a smaller long-game banner (20 Nov 2026).** why.html only, no SQL. Current focus and the long game open laid out (ppSk_.all now/toward true); "Back to the stack ↑" still folds them for the visit. Laid out (and in Edit), long-game cards are 255px like the sticky notes, three to a row on desktop and centred on a phone, with the row's 700px cap lifted. The banner is smaller (title 1.02rem, 12px padding) and the circle with its ring moves to the card's bottom-right corner in the goal's colour, so the title has the whole banner (~82px, all equal). Traps: the fold choice is not remembered between visits; the circle sits far from the title.

**LG-A + PC-1 · Pillar page: long game under banners; Park as chips (20 Nov 2026).** why.html only, no SQL. LG-A: each long-game goal (the card section, #ppS_now) has a coloured banner in its own colour's solid shade (--cf-acc, so white reads on yellow) with a ⚑ flag, the white title, and the circle with its white ring in the banner's corner; the step count, line and steps sit on the card below. Every banner is the same height as the tallest (ppAlign_ now equalises all of them at every width and in the stack, See all and phone; it re-runs after fonts settle). PC-1: Park items are small dashed grey chips, all shown, with a tiny dashed circle; Park no longer stacks (ppStackInit_ only stacks Current focus and the long game). In Edit the chip grip sits inline. Traps: one very long goal makes every banner tall; chips are small tap targets.

**SW-1 · Pillar page: designs swapped - Current focus as sticky notes, the long game as coloured cards (20 Nov 2026).** why.html only, no SQL. Data, headings, order (Current focus is still PART I), actions and saving stay with their section; only the look moves. In renderPp, isCard(sec) (= 'toward') now decides the card look - CF-1 colours, ring, step count and line, NO STEPS YET, ticked-first steps (TM-1); Current focus gets the sticky-note look (UL-3 underline, no count, HD-2 quiet add line and circle). The ids follow the look: #ppS_now is the card section (the long game), #ppS_toward the notes section (Current focus), so every card/notes rule (AL-2, MB-1, SK-1 stacks) applies unchanged; the jump pills map each label to its new id. Traps: daily habits lose their progress ring and step count; ids no longer match their names (ppS_now holds the long game) - read this note before touching those rules.

**IS-3 · Why Pillars index: the coins become the page stamp (20 Nov 2026).** why.html only, no SQL. On the Why Pillars spine each coloured P1/P2… coin is now the pillar page's dark-blue ink stamp (pStampSvg_: ink filter, MY WHY round the top, SINCE year from the pillar's roadmap or · · ·, the code in the middle), tilted -8° like the coin, with a 3px white gap and a 2px ring in the pillar's colour (--hd). Each stamp has its own filter/path ids. The code is kept as hidden text for screen readers. The row of coloured dots at the top is unchanged. Traps: the ring text is too small to read at index size - it reads as stamp texture; the colour cue is now only the thin ring and the tag.

**MB-1 · Pillar page: Current focus less crowded on a phone (20 Nov 2026).** why.html only, no SQL. At 640px and below: the stacks sit 18px in from each side (the peeking cards no longer touch the screen edge), the focus circle is 36px (ring 48px), card padding is tighter, the title is 1.02rem, and AL-2's equal title heights are skipped (ppAlign_ returns early on a phone) so each card is only as tall as its own title. Desktop unchanged. Trap: cards in a stack can be different heights on a phone, so the stack's outline shifts a little as you swipe.

**SB-1 · Pillar page: a quieter edge pointer (20 Nov 2026).** why.html only, no SQL. CU-2's round ‹ / › pointer is now smaller (26px, was 32) with a thin light-grey ring (#b4bccb), a near-white fill and a grey arrow (#7a8396) instead of navy. Trap: on the pale cards it is quiet enough to notice only when looked for.

**CU-2 · Pillar page: a round ‹ / › pointer at card edges (20 Nov 2026).** why.html only, no SQL. Over the left or right fifth of a stack's top card the mouse pointer is a small white round button with a navy ‹ or › (inline SVG cursor, hotspot centred, falls back to the hand) instead of SZ-1's sideways resize arrow; the separate faint ‹ › side hints are hidden. Desktop only - taps are unchanged. Trap: a custom pointer may show at a fixed size on high-resolution screens.

**SZ-1 · Pillar page: one stack width; edge clicks move the stack (20 Nov 2026).** why.html only, no SQL. Current focus, long game and Park stacks are all 380px wide (focus was 460, Park 340); the focus card design is unchanged. A click on the left or right fifth of the top card goes back or ahead (ppSkZone_/ppSkTop_); clicks on buttons, steps, inputs, links, the title or the grip keep their own job, and Edit / See all ignore edges. On desktop a faint ‹ or › shows at the edge under the mouse (.sk-hint, deck .hl/.hr). Traps: the left edge only works on empty space, since tick boxes sit there; the focus card is still taller than a sticky note.

**QB-2 · Pillar page: quiet stack controls, quiet share line, long note always reachable (20 Nov 2026).** why.html only, no SQL. The stack's ‹ › are small borderless grey arrows, "1 / 3" tiny, "SEE ALL 3 ↓" small faint capitals (all darken on hover). "⋯ SHARE · SAVE" is tiny and pale with no dashed line. The long note heading (unchanged design) now shows while reading even when the note is empty (the rm-noempty hide rule is gone); tapping it opens the note, and an empty note shows the existing "Nothing written yet — tap Edit to begin." Traps: the stack controls and share line are easy to miss on a phone; an empty pillar now always shows "The long note" box.

**SK-1 + PK-3 · Pillar page: Current focus, long game and Park as stacks (20 Nov 2026).** why.html only, no SQL. Like a book's highlights (BK-S3 in favourites.html): each list with 2+ items becomes a stack - one card on top, two peeking behind at a tilt, ‹ n / N › or a sideways swipe, and "See all N ↓" for the laid-out view ("Back to the stack ↑"). ppStackInit_() wraps each list after render (sk-stk / sk-deck, sp0/sp1/sp2/spx/sph); the card in front and the open view are kept in ppSk_ so ticking a step does not jump back to card 1. Edit always shows the lists laid out, so dragging still works. PK-3: Park items are grey dashed tiles with the dashed circle on top (a grid in See all and Edit), and the stack hides with Park's fold. List order is kept (no star-first). AL-2 alignment still applies in See all. Traps: only one focus is visible at a glance - seeing all of them takes a swipe or See all; long-game notes sit wider in the stack (up to 460px).

**HD-2 · Pillar page: long-game "add a step" and circle almost hidden (20 Nov 2026).** why.html only, no SQL. On long-game sticky notes "+ add a step, press Enter" is small (0.8rem) at 30% with no dashed line, and the done circle is a 10px 1px ring at 30%; both brighten to 80% when the note is hovered, the input is focused or the circle is keyboard-focused. The circle keeps a 34px invisible tap area (::after, inset -12px) so it is still easy to hit with a thumb. Traps: on phone there is no hover, so both stay faint until tapped - you have to know they are there.

**UL-3 · Pillar page: long-game titles underlined, no count (20 Nov 2026).** why.html only, no SQL. Long-game sticky-note titles drop the TF-3 solid label: dark ink with a double underline in the note's colour (olive #7a6420 on yellow, rust #8a4636 on pink; --nd). The "N OF M STEPS" count and its line are hidden on the notes - each note goes title, steps, add. Current focus keeps its labels, count and line. Traps: a long goal's progress shows only through its ticked steps; on a two-line title the double line sits under each line.

**TF-3 · Pillar page: focus and long-game titles as solid labels (20 Nov 2026).** why.html only, no SQL. The title of each Current focus card and each long-game sticky note sits as white words on a solid label, line by line (an inner span pp-itin, box-decoration-break:clone). Focus cards use their own colour's solid shade (--cf-acc - the slightly darker shade than in the mock, so white stays readable on yellow); sticky notes use deep olive #7a6420 on yellow and deep rust #8a4636 on pink. Park and trail titles unchanged. Traps: the loudest of the four options - it competes with the top band and circle; long titles become a dense block of label lines.

**DL-1 + TM-1 · Pillar page: a plain colour line; ticked steps first (20 Nov 2026).** why.html only, no SQL. DL-1: on each Current focus card the step bar no longer fills - it is a plain 2px line in the card's own deep colour (--cf-band); the ring round the circle alone shows progress, and "N OF M STEPS" stays above the line. TM-1: on Current focus, ticked steps are listed first (struck through), then the ones still to do. Display order only - steps stay saved in the order they were added, and each button keeps its saved index, so unticking puts a step back in its place. Long-game notes keep the added order. Traps: ticking makes a step jump to the top; many done steps push the next to-do down the card.

**CF-1 · Pillar page: each Current focus in its own colour (20 Nov 2026).** why.html only, no SQL. Each Current focus card takes one of the seven My Why colours (RAINBOW) by its place in the list - blue, green, yellow, violet, orange, indigo, red, then round again - as a soft wash over the whole card (22% of the light shade), with its top band, big circle, ring, step bar, dashed lines and ticked boxes in that colour. Set per card as --cf-* variables in items() (class pp-cf); long game, park and trail are unchanged. Traps: a focus's colour follows its place, so dragging a card changes its colour; the 7th focus is red, which matches P1's own red; the yellow card sits close to the yellow long-game sticky notes.

**SU-A + AL-2 · Pillar page: a quieter long-game tick; Current focus steps line up (20 Nov 2026).** why.html only, no SQL. SU-A: the long-game sticky note's done circle is a thin faint ring (20px, no fill, the ✓ shows only on hover); "ALL STEPS DONE — tick the circle…" is one small grey line with no green fill (ochre on sticky notes). AL-2: on desktop every Current focus heading in a row grows to the height of the tallest one (ppAlign_, re-run on render, resize and font load), so the step counts, bars and checklists start in one line; a focus with no steps shows a faint "NO STEPS YET" and an empty bar to hold its place. Phone is one column, unchanged. Traps: one very long heading pushes every card's steps down; short headings float with space around them.

**LG-S + TR-1 · Pillar page: long-game steps; the trail as cards with their steps (20 Nov 2026).** why.html only, no SQL. LG-S: each long-game sticky note carries steps like Current focus - a handwritten checklist (tick to strike through, "+ add a step" and Enter, × in Edit), "N OF M STEPS" and a thin bar; the bottom-right circle still moves the goal to the trail. Completing a focus or goal now records where it came from (pp.log[].from = 'now' | 'toward') and carries its steps. TR-1: the trail is a line down the left with small year markers; each entry is a card on it - a filled ✓ orb (done) or a hollow ✎ (note, dashed card, italic) - with its month, the words and a FOCUS / LONG GAME tag; a card with steps shows "▾ N STEPS", opening to its checklist (✓ done, ○ not done). Tapping the words still opens the entry's page. Traps: more room per entry; entries completed before today have no FOCUS / LONG GAME tag.

**SP1 + DG-1 · Pillar page: the seal first; drag to reorder (20 Nov 2026).** why.html only, no SQL. SP1: the dark-blue ink seal now opens the heading card - at its top-left (96px, 72px on a phone), then the pillar name pill, then the pillar's line, bar and where it stands; the polaroid stays top-right. DG-1: in Edit the ▲▼ arrows are gone; each Current focus tile, Long-game sticky note and Parked row has a faint ⠿ grip at its top-left - press it and drag (mouse or touch) to a new place in the same list; it saves on release. Traps: the heading card is about 100px taller; dragging works within one list only (moving between lists still uses the item's form).

**ST-B + SS-1 · Pillar page: a dark-blue ink seal; steps under each focus (20 Nov 2026).** why.html only, no SQL. ST-B: the round postmark becomes a filled ink seal - the whole disc in dark blue #1f3a6e, its rings and words (MY WHY, the code, SINCE 2026) knocked out in paper-white, with a hand-pressed grain (an SVG noise filter, the same on every pillar). SS-1: each Current focus tile can carry steps - a small checklist under a dashed line in the tile: a tap ticks a step (a filled square, the words struck through) or unticks it; "+ add a step, press Enter" adds one, in reading or Edit; Edit shows × to delete a step. With steps, the tile shows "2 OF 4 STEPS", a thin bar, and a ring round the big circle that fills; when all are ticked a green "ALL STEPS DONE — tick the circle to move it to the trail". The big circle still moves the whole focus to the trail; its steps go with it (the trail shows "4 steps"). Steps are stored on the focus inside the pillar's passbook (pp.now[].steps {t, done}) and survive a reload (ppFrom_ keeps them). Traps: tiles grow tall with many steps; steps cannot be reordered yet; moving a focus to Moving toward / Parked keeps its steps but only Current focus shows them.

**F2 + BG-P · Pillar page: Share · Save folded; the podcast page's background (20 Nov 2026).** why.html only, no SQL. Copy / Download .md / Print / PDF at the foot of a pillar page fold behind one quiet centred line "⋯ SHARE · SAVE" (grey mono, dashed rule above); a tap opens the three buttons centred under it; it folds again on each pillar. The page background is the podcast page's flat cool near-white #fbfcfe for every pillar (replaces B2's 3% tint). Traps: one extra tap to print; every pillar page has the same paper.

**B2 · Pillar page background, the lightest tint (20 Nov 2026).** why.html only, no SQL. The pillar page's background is the pillar's light colour at 3% on white (was 12%) - a warm white that shifts only slightly per pillar; the colour lives in the card, postmark and lines. The Circle page keeps its own (25%) background.

**S2 + P1b + CF-1 · Pillar page: a postmark, the picture only in the heading, focus centred (20 Nov 2026).** why.html only, no SQL. S2: the round P1 / P2 seal is replaced by a round postmark in the pillar's colour - a ring with a dashed inner ring, MY WHY on top, the code in the middle, SINCE 2026 at the foot (the passbook's since year), tilted - set at the card's middle height just before the polaroid (at the right when there is no picture; under the polaroid on a phone). P1b: the big picture below the heading is gone in reading and in Edit; the picture lives only in the heading's polaroid. In Edit the polaroid gets a dashed outline and its tools sit under it - Change · Fill/Fit · Caption · Remove (Size dropped: the polaroid is one size) - and a tap on the polaroid sets where the picture centres (Fill); a pillar with no picture shows "+ Add the picture" as a dashed polaroid. Reading, a tap on the polaroid opens the picture large, as before. CF-1: the Current focus tiles are centred as a group on desktop. Traps: choosing the centre on a small polaroid is less precise; on a phone in Edit the postmark hides behind the tools.

**P1 + T2 · Pillar page: the picture in the heading; the trail by year (20 Nov 2026).** why.html only, no SQL. Fix: PL-2's new heading only reached pillars without a picture (its rules were scoped to the empty mural), so most pillars still showed the old plate - it now applies to every pillar. P1: a pillar's picture is a taped polaroid at the top right of the heading card (the same picture, its caption in handwriting underneath); the P1 / P2 seal shrinks and sits on the polaroid's top-left corner; "since" is hidden when there is a picture. Reading hides the big picture below the heading; Edit still shows it with Change / Fill / Size / Caption / Remove. A pillar without a picture keeps the big seal with "since" in handwriting. T2: the trail is grouped by year - a small year heading in the pillar's colour, then each entry led by its month only (MAR, or MAR–JUN for a range), the ✓ / ○ orb and the words; "N months ago" is no longer shown. Traps: the polaroid picture is small; the trail no longer says how long ago.

**PL-2b + LN1 · Pillar page: Current focus as tiles; defaults (20 Nov 2026).** why.html only, no SQL. Current focus / Living now (PART I) shows each habit as a white tile - the pillar colour along the top, a big 46px tick circle, the habit in bold, side by side on desktop, stacked on a phone; Edit's ▲▼ sit top-right. On the long-game sticky notes the tick circle sits in the bottom-right corner (Edit's arrows bottom-left). Parked for later now opens by default; the trail starts folded (tap its heading - ▾ SHOW). Trap: tiles are tall; five or more habits take room on a phone.

**PL-2 · A Why Pillar page in the Circle page's style (20 Nov 2026).** why.html only, no SQL. When the pillar has no picture (the plate): the pillar's colour as a 10px spine on the left (7px on a phone); the number pill and side word on top, the pillar's line as a big heading with a colour bar; the round seal moves to the right, larger, with "since Jan 2026" in handwriting under it (from the passbook's since); where it stands is the centred line under a ❦, its state dot kept. The page background is the pillar's light colour at 12%. Centred jump pills (Living now · Moving toward · Parked for later · The trail · Long note, with counts). The lists become PARTs with centred headings and an italic line: PART I Living now - clean rows with a pillar-colour edge; PART II Moving toward - taped sticky notes in handwriting (yellow / pink); PART III Parked for later - folded behind its heading (tap ▸ OPEN); then The trail as the next PART - open (was behind Show), oldest first, date + "8 MONTHS AGO" on the left, a ✓ (done) or hollow (note) orb, the entry. The long note is folded behind "The long note · N WORDS ▸ OPEN" (reading and Edit; hidden in reading when empty). A pillar with a picture (the mural / poster) keeps its head as it was. Adding, ticking (the "when" form), renaming, moving, journey pages and History are unchanged. Traps: a longer page; handwriting on goals is slower to read; the trail's order is now oldest first.

**AU · My Circle audit fixes (20 Nov 2026).** why.html only, no SQL. A full click-through of My Circle (list, filters, Edit, add / move a person; a person's page in reading and Edit - adding to every part, closing a priority into the ledger, facts, the long note, Back / Esc / browser Back, Copy / Download / Print) on phone and desktop. Fixed: (AU-1) a person's page now owns one history step - the phone's Back (and ← Back, Esc) closes it and stays in My Circle; before, Back changed the page underneath and left the person open on top. Esc no longer closes the whole page while a form is open on it. (AU-2) the "Not written yet" line and the Download .md headings use the page's own names (In their words, What I learnt from them, Our moments, What I want to do for them); moments in the .md go oldest first. (AU-3) a long name wraps instead of running under the polaroid; the one-line note under the name now shows on a phone too (an old compact-header rule hid it); a little air under the eyebrow. Checked and fine: saves carry every change; no stale data between people; no sideways scroll on a phone; no script errors.

**PR1 · Circle page: Print prints the page as it is on screen (20 Nov 2026).** why.html only, no SQL. The person page's Print / PDF no longer builds the plain separate document; it prints the live page (pPrintScreen_ + an @media print block scoped to body.p-print): the ring-tinted background, the top card with spine and polaroid, the facts, PART I-VI with speech bubbles, sticky notes, chips and the moments timeline, and the long note opened. Left out: the top bar, jump pills, Copy / Download / Print, Edit-only Add boxes and the ledger. A4, 12/10mm margins; a section never splits across pages (its heading stays with it). Waits for fonts (Caveat) before printing; the long note folds back after. The old plain print code is kept but unused. Traps: the tint uses ink on every page; a section that doesn't fit leaves a gap at the foot of a page.

**NF-1 · Circle page: the long note stays folded in Edit (20 Nov 2026).** why.html only, no SQL. Pressing Edit no longer opens the long note; it stays folded (with its ▸ arrow) until you tap its heading, in reading and in Edit alike; tapping again folds it. A jump pill to Long note still opens it. Trap: to write in the long note you tap its heading first.

**LG-1 + ADD-1 · Circle page: the ledger folds; + Add someone only in Edit (20 Nov 2026).** why.html only, no SQL. In PART VI What I want to do for them, the ledger (closed items, by year) is folded behind its heading - "▸ THE LEDGER · 1 CLOSED" - and opens only when tapped (▾); it folds again on each new person, and is not shown at all when nothing is closed. In PART V Their people, the "+ Add someone" box shows only in Edit; reading shows the chips alone. Trap: to add a person you now press Edit first.

**CT-1 · Circle page: jump pills and Key facts centred (20 Nov 2026).** why.html only, no SQL. The jump pills row and the Key facts row (reading) are centred, like the PART headings below them; Edit keeps the facts boxes left-aligned for typing.

**P1 · Their people: pinned first, no Family / Others labels (20 Nov 2026).** why.html only, no SQL. The chips flow as one set: the pinned people (📌) first, then family (spouse, children, parents, siblings… or your ▲▼ order), then everyone else. The FAMILY · n / OTHERS · n labels are gone. Edit's ▲▼ arrows still move a person within family or within others. Trap: no visible line where family ends.

**C2 · Circle page: Their people as name chips (20 Nov 2026).** why.html only, no SQL. PART V's small polaroids become compact rounded chips that wrap: a coloured initial (the relation colour), the name, the relation in small caps, the age, and 🎂 "turns 9 on 2 Dec" when a birthday is near; Family and Others keep their group labels; ＋ Add someone stays below. The one-line note and IN MY CIRCLE → are no longer on the chip - a tap opens the person's form as before; Edit's ▲▼ arrows sit at the chip's left. Trap: less warm than the polaroids; the note needs a tap.

**BG1 + M1 · Circle page: a lighter background; moments by date (20 Nov 2026).** why.html only, no SQL. The person page's background is the ring's wash at a quarter strength on near-white (color-mix 25% with #fdfeff; was 55% with #fbfcfe) - still that ring's page, airier; the speech-bubble and heart rims follow it. Our moments now show oldest first by their date (2004 → 2012 → 2019 → 2026), undated ones last in the order typed - in reading and Edit; the saved order is untouched (Export / Print keep it). Trap: a moment can no longer be placed out of date order.

**K1 · Circle page: Conversations removed (20 Nov 2026).** why.html only, no SQL. PART VII Our conversations no longer shows, in reading or Edit, and its jump pill ("Our talks") is gone - it needed a Record after every call to stay true. Nothing is deleted: past talks stay in the person's page data and still appear in Export and Print. The rhythm (weekly, monthly…) stays as a plain word in the eyebrow and never turns red (the overdue check needed the talks). Trap: no reminder when someone close has gone quiet.

**H1-F1 · Fix: Key facts showed the last person's facts on everyone (20 Nov 2026).** why.html only, no SQL. H1's facts style forced the Key facts row to show (display:flex !important), which overrode the inline display:none that hides it for a person with no facts - so the previous person's Birthday / Work / How we met stayed on screen. The !important is gone; nothing was saved wrongly, it was display only.

**R1 · Circle page: the four pop-ups become PART IV-VII (19 Nov 2026).** why.html only, no SQL. The four buttons (Who they are & how to deal, Their people, Priorities, Conversations) and their dimmed pop-ups are gone; the four boxes now sit on the page after Our moments, before the long note, in the PART style: PART IV Who they are & how to deal · PART V Their people · PART VI What I want to do for them (was Priorities) · PART VII Our conversations; their counts become the italic line, the Add / Record button (Edit only, as before) a dashed pill under it. Empty parts hide while reading (pR1Has_), all show in Edit. The jump pills now cover them too (Who they are · Their people · For them · Our talks). Insides: IV - my read as a centred quote, DO / DON'T as two taped sticky notes in handwriting, Traits · Behaviours · Biases as three coloured boxes (one column on a phone); V - their people as small polaroids (initial on the relation colour, handwritten name, relation, age, 🎂, IN MY CIRCLE →); VI - one list instead of the 2x2 grid, Q1 first, each with a coloured edge and a NOW / NEXT / LONG GAME / NOT NOW tag (renderIntents; the ledger below is unchanged); VII - three numbers on top (days since we talked - red when past 1.5x the rhythm - my rhythm, talks this year), then the talks on a line. Talks still save only a date and a note (no call / met / text kind - not asked for yet). Traps: the longest page; adding to a part still needs Edit.

**H1 · A Circle person's page reads like a Library book page, with a human touch (19 Nov 2026).** why.html only, no SQL; words say "their / them" (no pronoun field). Top card: the ring colour as a 10px spine on the left (7px on a phone), the book head's tinted card; the rubber ring stamp is gone; a taped polaroid top-right (#pPol: the person's photo via the round avatar's --pav-img, else the initial on the ring colour) with a handwritten Caveat caption "Asha · since 2004" (year from How we met). Reading hides the big heading photo (it lives in the polaroid); Edit still shows it with its tools. Their pinned line sits under a ❦ in italic serif, signed in handwriting "— Asha, on health · May 2026". New jump pills (#pJump, the book's style) - In their words · What I learnt · Our moments · Long note, with counts, shown when 2+ sections exist; the four drop-downs follow with dashed edges. Facts lose their box: underlined mono labels; a readable birthday adds "· in N days" (pBdayIn_). Sections become PART I / II / III centred headings between fading lines, renamed In their words · What I learnt from them · Our moments, with an italic line under ("2 quotes · their words to me", "1 lesson · and introspection", "2 moments"). Their words are speech bubbles (ring-colour edge, gold for the pinned one) with their initial at the corner; lessons keep the numbered thread; moments show a ♥ on the line and "22 YEARS AGO" under the date (moAgo_). Traps: Caveat handwriting is new to My Why; a long first name can take two lines on the polaroid; the drop-downs and jump pills make two rows of buttons.

**U3 · Circle: Mantras-style cards and proper ring headings (19 Nov 2026).** why.html only, no SQL. The ring colours are unchanged (teal Close, blue Confidants, brown Active Circle, plum Near, slate Outer, grey Wider World). Cards: each person's letter circle is filled with the ring colour, letter in white (was pale ring tint with a coloured letter); the card carries the Mantras tile's wash (150deg, ring colour 11% fading to white by 62%) and a firmer 1.5px edge (ring colour 50%, was 40%). Ring headings (.bhead): the name is a serif 1.0625rem bold heading in the ring's colour with the range small in mono beside it, then a 2px line in the ring's colour fading right (.ln, --hc) to the count; the seat dots (Confidants, Active Circle) or the fill bar (Close, Near, Outer) sit on their own line underneath; the empty bar of the uncapped Wider World is hidden; rings are 26px apart (was 18). Traps: about 20px more per ring; on a phone a long ring name leaves only a short line; a long Outer Community list is a column of solid dots.

**B3 + E2 · Bucket List and Decisions match Explore List (19 Nov 2026).** why.html only, no SQL. Bucket List: every dream box (.bp-card) has a clear 1.5px edge in its stage colour (violet On the way, amber Making up my mind, blue Someday, green Lived, grey Let go); the group labels (.bp-sub: ON THE WAY, MAKING UP MY MIND, SOMEDAY) run a 2px line in their colour to the count at the far right (the "·" is gone). Decisions: every box (.dcl-row) has the same edge in its state colour (amber thinking it through, violet decided, teal it happened, rose walked away); the open decisions get labels again (.dcl-sub) - THINKING IT THROUGH (amber) and DECIDED · ON THE WAY (violet), each with the coloured line and count - partly undoing LD-4 (4 Nov), which had removed them. Past decisions keep their own journey line, no label. Traps: Bucket List is now the most colourful room; the labels repeat what the stamps already say.

**B3 + E2 · Explore List: clear box edges and coloured kind lines (19 Nov 2026).** why.html only, no SQL. Every Explore box (.px-c in #placeList) now has a clear 1.5px edge in its kind's colour (color-mix of --a at 50%) in place of the pale grey #e3e8f0, like the Musings cards. Each kind row (RESTAURANTS, PUBS & BARS, STAYS, SIGHTS, EVENTS) runs a 2px line in the kind's colour, fading to the right (.px-kl), to its count at the far right (the "·" before the count is gone) - the same shape as the room's "Want to try ——— 7 PLACES" headings. Traps: the most colourful version (five coloured lines plus tinted edges); Bucket List's dream boxes still have the pale grey edge.

**T2 · Bucket List's count line becomes a road on a phone (19 Nov 2026).** why.html only, no SQL. On a phone (≤640px) the one-line count (.bp-tally: Lived · On the way · Making up my mind · Someday · Let go), which wrapped into two or three ragged lines, is replaced by .bp-road: four stops on one coloured line in the order a dream travels - Someday (blue) → Making up my mind (amber) → On the way (violet) → Lived (green) - each count in a filled 30px circle of its colour, the name in small caps below; Let go stands apart after a dashed rule as a hollow stone-grey circle. Desktop keeps the one-line count unchanged. Traps: on a phone the order runs the other way from desktop (Someday first); the names are small (about 7.5px caps) and "Making up my mind" takes two lines.

**MM-1 + MM-C2 · My Mantras & Musings: two shelves, My Mind's colours (19 Nov 2026).** why.html only, no SQL. The Mantras · Musings pill switch is gone. The room now reads like Bucket List and Decisions: a tool row at the top right (a "search lines…" box that filters both shelves as you type, and a navy **+ New line** button), then two shelves on one page, each under the shared gold-underlined heading (.dcl-dv): **Mantras** ("8 · LINES I LIVE BY", tiles, two across, one on a phone) and **Musings** ("4 · THINGS I'VE NOTICED", the thread). Each shelf folds - 6 mantras (3 on a phone), 3 musings - with "N MORE ▾" (navy / violet); Edit or a search shows everything; a My Why search hit unfolds its shelf. **+ New line** opens a pop-up (#mmNewModal): "Mantra or musing?" (A MANTRA navy / A MUSING violet), then the line, "What it means to me" (or "A note") and, for a mantra, the source; Enter or Save adds it at the top of its shelf (mmQuickAdd_ now takes the note and source). The dashed quick-add row is gone. **Colours (C2):** inside the room, My Mind's shades - the six card inks are My Mind's deep navy, wine, green, amber, violet, teal (M_SHADES, from MM_HUE) in place of the pale rose/sage/sky/gold/plum/teal; mantras navy #2f4f8a, musings violet #6a4c93 (--mto/--mtu); the meaning line a neutral grey. The room's tab and its My Why grid tile stay olive, so Mantras and Mind stay tellable apart. Traps: adding takes two more taps than the old Enter row; on a phone the musings start below three mantra cards; the room's tab (olive) and its inside (navy) differ by design.

**RP-PB · The why-pillar dots in every room's bar (19 Nov 2026).** why.html only, no SQL. The seven pillar dots (the row from Pillars, "Tap a why for its roadmap") now sit in a slim strip under the tabs of the RP-3 bar (.rp-dots, 14 px dots, 15 px on a phone, centred, pale ground), in all 12 rooms and the Whiteboard page - so they stay on screen while scrolling. The strip is a copy of #pchips, kept in step by a MutationObserver (the Inner Life frame copies the parent's row); a tap opens that why's roadmap (openRoadmap; from the frame, parent.openRoadmap). The big #pchips row and its caption are hidden whenever a room page is open (html.rp-in), so there is one row only - this also ends MT-D2's hiding of the dots on Mantras & Musings. A roadmap opened from an Inner Life room now shows above the frame (html.iw-on .rmw.show z-index 1100) and Esc inside the frame closes it. Traps: the bar is about 30 px taller (about 120 px on a phone); smaller dots than before and no caption.

**RP-3 · Every My Why room is its own page (19 Nov 2026).** why.html only (My Why and the Inner Life frame), no SQL. My Why itself is now just the header, the 3 × 4 room grid (L2), the sticky Whiteboard note and the search - no room under it. Tapping a tile opens that room as its own page: the header and grid go, and a white bar stays stuck on top - ← MY WHY, the group in serif italic, the group's three rooms as tabs (icon + name, the open one underlined in its colour) and the W3 sticky Whiteboard note at the right of the bar's top row (hidden in the Whiteboard itself, which shows "My Whiteboard" and no tabs). Inside, every room is unchanged. History: opening a room is one Back step (the phone's Back or ← MY WHY returns to the grid); a tab between sister rooms replaces that step, so Back always goes to the grid; arriving on why.html?sec=<room> (a Hub link, a refresh) opens that room page, and ← MY WHY then shows the grid and clears the address. Inner Life rooms (Trips, Life Timeline, Diary, Writings, Whiteboard) show the same bar inside their frame; their tabs to My Why rooms (e.g. Trips → Circle) and their ← MY WHY step back out of the frame. The IX-3 fold bar is gone (no longer needed). Traps: a room in another group is two taps away (← MY WHY, then the tile); on a phone the bar takes about 90 px at the top of every room; Inner Life rooms still show their own search box under the bar.

**IX-3 + L2 + W3 · My Why's room index: a folding tile grid, a new line-up, the Whiteboard as a sticky note (19 Nov 2026).** why.html only (both copies of the index - My Why's and the Inner Life frame's), no SQL. Line-up (L2, "Roots · Now · Next" down the columns): WHY I LIVE My Why Pillars · My Priority · My Bucket List (Bucket List moved up from People & places); HOW I THINK My Mantras & Musings · My Mind · My Decisions (Mantras moved in from Why I live, first as asked); PEOPLE & PLACES My Circle · My Trips · My Explore List; WHAT I LIVED My Life Timeline · My Diary · My Writings. W3: My Whiteboard leaves the groups and is a small yellow sticky note with a strip of tape, slightly tilted, in the index's top-right corner (on the WHY I LIVE line). IX-3: the twelve rooms are a 3 × 4 grid of even tiles (round icon in the room's colour, name under it, the open room solid in its colour), group names in serif italic (a left column on desktop, above each row on a phone). Tapping a room folds the whole grid into one slim bar - a dot and the room's name in its colour, and "All rooms ▾"; tapping the bar opens the grid again. Arriving on the page (or from a Hub link) shows the grid. Checked: no room moves between rows (M0) - each sits in its true home and three per row keeps the columns. Picked IX-3 over IX-1 (four cards with a line per room) and IX-2 (grid that never folds); L2 over L1 (Priority first) and L3 (What I lived second); W3 over W1 (ink pill) and W2 (dashed). Traps: one extra tap to switch rooms; My Priority is no longer the first tile; the sticky note is the only tilted thing on the page.

**T5-H1b · No "✓ n OF n" in the Today's five heading (18 Nov 2026).** index.html only, no SQL. The small green count of Learning Diary cards ticked today is gone from the heading's top-left; ↻ SHUFFLE stays top-right. A ticked Model / Truth still shows its ✓ on its little deck. Trap: no single place shows how many you ticked today.

**T5-H1 + T1 · Today's five gets a title-page heading; Timeless truth gets its own colour (18 Nov 2026).** index.html only, no SQL. H1: the small grey "TODAY'S FIVE · FROM YOUR LIBRARY" line becomes a centred title page - ✓ count top-left and ↻ SHUFFLE top-right, a tiny "FROM YOUR LIBRARY · WED 18 NOV" (today's date), a big serif "Today's five" with "five" in italic fading through the five cards' colours, and a row of little dots, one per card shown, in each card's colour; "tap one to read it" is dropped. T1: Timeless truth was the same gold and bulb as Mental model - it is now wine-rose (#9b4058) with an hourglass icon, on its little deck, in the pop-up card and in the dots; Model keeps gold and the bulb. Picked H1 over H2 (shelf + brass label), H3 (folder tab) and H4 (five-part progress bar); T1 over T2 (forest green) and T3 (dark bronze). Traps: the heading is about 70 px taller than before; wine-rose sits a little near the podcast purple in dim light; Book and Movie are still two close teal-blues (each matches its own page).

**T5-RP-A · The podcast little deck always says PODCAST (18 Nov 2026).** index.html only, no SQL. When the day's podcast pick is a Replay line, its little deck in the Today's five row showed "↻ REPLAY", which read like a replay / refresh button. It now always shows the mic and PODCAST; that it is a Replay line shows only inside the opened card ("FROM A PODCAST · REPLAY"). Picked RP-A over RP-B (small ↻ in the corner) and RP-C ("replay pick" under the name). Trap: from the row you cannot tell a Replay line from a highlight.

**T5-S1 · Today's five pop-up holds the five as a stack of prints (18 Nov 2026).** index.html only, no SQL. The pop-up is now a light panel (rounded, soft shadow) over the dimmed page: "TODAY'S FIVE · n OF 5" and a round ✕ on top, then all five as the same stack of prints as book / podcast highlights (the card you tapped on top, the next two peeking, tilted; one grid cell, s0/s1/s2 positions), and ‹ n / 5 › under it. ‹ ›, swipe and the little decks behind turn the stack in place (no repaint; the tapped little deck follows); ✕, a tap outside or Esc closes. Replaces the single floating card with white dots. Picked S1 over S2 (stack straight on the dimmed page) and S3 (bottom sheet on phones). Trap: the panel is a frame around the cards.

**T5-P1 + D2 · Today's five opens as a pop-up; no line twice on one day (18 Nov 2026).** index.html, recall.js (v=20261118a; favourites.html only carries the new version number); no SQL. P1: tapping one of the five little decks no longer opens the card under the row - the page dims and the same card floats in the middle (max 420 px), with dots and ‹ n / 5 › under it (and swipe left / right) to go through all five without closing; ✕ CLOSE, a tap outside the card or Esc closes it; the page behind does not scroll while it is open; "✓ I knew it" and Open › work inside it. The Hub row never changes height now. D2 (recall.js): a Learning Diary entry that is both Mental model and Timeless truth takes turns - it can only be the Model card on odd days and only the Truth card on even days - so it never fills both cards; Truth also never repeats Model's entry or the very same words (a quote saved twice). A saved set from before the fix that shows the same line twice gets its Truth card drawn again on the next load. Picked P1 over keeping the card under the row, and D2 over D1 (Model first, Truth always takes another). Traps: one extra tap to close; a two-chip entry comes round in each card only on its days; if it is your only Timeless truth, on odd days the Truth card is left out.

**T5-R1 · Today's five folds into a row of five little decks (18 Nov 2026).** index.html only, no SQL. The Hub's TODAY'S FIVE no longer shows one big stacked deck with ‹ › arrows: it shows one row of five small stacked cards (BOOK · PODCAST · MOVIE · MODEL · TRUTH, each in its colour with its icon; a Replay pick shows ↻ REPLAY), and "tap one to read it". A tap opens that card - the same card as before - under the row (the little card turns solid with a small arrow); a tap on it again or "▴ CLOSE" folds it; tapping another swaps it. Mental model / timeless truth ticked "I knew it" today get a ✓ and fade. Shuffle redraws all five. The open card is not remembered after a reload (starts folded). Picked R1 over R2 (pills + slide-up sheet) and R3 (peek row with the first words). Traps: folded, no line is visible, so it is easy to skip; the box grows while a card is open; one open at a time; swipe and ‹ › are gone.

**MR-F1 · Fix: pictures in a मराठी article showed in Edit but not when reading (18 Nov 2026).** favourites.html only, no SQL. Cause: the मराठी reading page is a copy of the article body, and the photo album only filled in pictures in the body itself, so the copy kept empty picture frames. Now the album also watches the reading page and fills its pictures every time it is drawn (and again after Edit → Done). A picture on a reading page no longer gets the dashed edit outline. Also: the import file no longer adds a tag (the "अनिल अवचट" tag had made a tag-chip row appear in मराठी). Trap: none - this also covers books and other library pages that hold pictures.

**MR-P1 + MR-I1 · Marathi articles from a PDF, and an article import (18 Nov 2026).** favourites.html only, no SQL. मराठी's + menu gets two items. "From a PDF": pick a PDF; each page shows as a small picture (tap a page to keep it as a photo in the article); a PDF with real Marathi text is read directly (pdf.js), anything else - a scan, or an old pre-Unicode font that turns into gibberish - is read from the page picture on the phone (Tesseract.js, Marathi, column-aware), with a progress bar; then the usual "Check the text" step, title / author / source, and Save (kept pages go in as photos at the top). "Import articles": pick a .json file ({articles:[{title, author, source, date, link, take, tags, html, pics}]}); a checklist shows each article with its word count and flags any already in मराठी by title; Add saves them as normal मराठी rows (author → by, source → where from, date → the date), photos uploaded into the album and placed where the file marks them. First import, done by Claude (P2): "सुनंदाला आठवताना" (the Sunanda Avachat book - 5 pieces: पुस्तकाविषयी, सुनंदाला आठवताना, माझी आई-मैत्रीण, प्रिय राजाराम, आई, मी आणि पत्रं; italic letters and poems re-typed from the page pictures) and "दोस्त गुरुजी" by सुहास कुलकर्णी (महा अनुभव, Nov-Dec 2020 - 21 scanned pages with repeated pages and the continuation from p.34 to p.160 put in order, pull-quotes and captions dropped, 6 photos kept). Traps: on-phone OCR is slow (about 10-30 s a page) and makes small mistakes, so always read it through before saving; OCR'd text loses some single quote marks; the import does not stop you adding the same file twice (it only warns).

**T5-F1 · Today's five fills its empty slots (17 Nov 2026).** recall.js (v=20261117c) only. Today's saved set (prefs.recall_hub) was drawn before the movie slot existed, so the Hub kept it all day and never showed a movie card. Now a slot that is empty in the saved set - a new one, or one with nothing ★ when it was drawn - is filled as soon as there is a ★ line for it; the cards already shown stay as they were. A slot is still left out when nothing in it is ★ (E1).

**MV-S1 + MA · The movie / show page like a podcast's; T5 · Today's five (17 Nov 2026).** favourites.html, index.html, recall.js (v=20261117b); no SQL. Movie page: no boxes but the ticket heading (facts in a row, labels underlined in a tint of ink teal); centred openers numbered "REEL 1, 2, 3" by a CSS counter over the parts that show, the name between little film strips (two rails, sprocket holes), the count in italics. New order: Trailer (movies) → Dialogues I loved → Scenes I loved → a show's highlights / recordings → Why I loved it (last) → the long note. Scenes and Why I loved it are centred (scene number on top; each reason in italics under a small ♥, fine lines between). Dialogues work like podcast highlights: ★ = bookmark on many (stored as "★ " after any "📌 " in the line; gold print, first in the stack), 📌 = the one heading line (the quote in the ticket heading - the old "top line"); reading shows them as a stack of prints (film-frame symbol, the line in italics, "— WHO", ⤴ Share → a picture via pdShareCanvas_ with a film icon and MY LIBRARY · MOVIES / SHOWS); Edit gives each dialogue ☆/★ and 📌 with a HEADING tag; the dialogue form has "★ Bookmark it" and "📌 Use as the heading line", each on its own row (scenes: "📌 Use as the heading line"). T5: the Hub's Today's four becomes TODAY'S FIVE - book · podcast · movie / show · Mental model · Timeless truth; the movie card comes only from ★ dialogues of non-archived movies / shows (📌 alone doesn't count; none ★ → left out), showing the line, "— WHO", the title, director · language and Open ›. Picked MA over MB ("SCENE 01" with clapper stripes). Traps: Why I loved it is now the last part reached; no dialogue is ★ yet, so the movie card appears only once you star some.

**E1 + Q-A + RP-P1 · Today's four reads only what you kept (17 Nov 2026).** index.html + favourites.html, no SQL. E1: the Hub's book and podcast cards now come only from ★ bookmarked highlights / snips of non-archived books and episodes (the learning cards are unchanged - non-archived Mental model / Timeless truth, no ★ needed); with nothing ★ anywhere, that card is left out. Q-A: a ☆ beside ⤴ on each Margin quiz card toggles that highlight's own ★ (the card is the highlight). RP-P1: a ☆ on a Replay card keeps a "Replay pick" - the snip's title + the one line the card shows (its first point) - separate from the snip's ★ (either, both or neither). Picks live in the note as <h3>Replay picks</h3><p>title — point</p> (bkParse_ → P.rp, bkEd_.rp, written back by bkCompose_, dropped when their snip is gone). In Edit a snip with a pick shows "↻ ★ REPLAY PICK". On the Hub, ★ snips and Replay picks are separate entries in the podcast pool (still one podcast card a day); a pick shows as FROM A PODCAST · REPLAY with ↻, the title and its one line. Quiz / Replay ★ changes are saved straight from the reading page (bkNoteSave_), with a short note "★ Kept - it can now come up in Today's four". Trap: the highlights stack on the same page only shows a new ★ after the page is reopened.

**HL-P1b · The ★ / 📌 ticks each on one row (17 Nov 2026).** favourites.html, CSS only. On a computer the book highlight form squeezed "★ Bookmark it" and "📌 Use as the heading line" into a thin column beside PAGE (one word per line). Now PAGE sits on its own line and each tick has its own row with its short hint, in the book and podcast forms alike, phone and computer. Picked R1 over R2 (two toggle pills).

**HL-P1 · ★ bookmarks many, 📌 picks the one heading line (17 Nov 2026).** favourites.html only, no SQL; books and podcasts. ★ is now a bookmark - on as many highlights / snips as you like (gold print, ★ tab, first in the stack; the old "only one ★" rule is gone, in the forms, the edit list and imports - every ★ from a Snipd / Notion export stays). 📌 picks the ONE heading line: the epigraph / ✦ line at the top of the page and the shelf card's quote. Kept in the note as its own section, <h3>Heading line</h3><p>the line</p> (bkParse_ → P.hd; bkCompose_ writes it from the pinned item); matched to its highlight by text (★, quotes, spaces ignored). No 📌 → the first ★, else the first line - exactly as before, so nothing moves until you pin. In Edit each highlight / snip carries ☆/★ and 📌 buttons (top-right; the card's corner ornament steps aside) and the line on top shows a HEADING tag; the highlight and snip forms get "★ Bookmark it" and "📌 Use as the heading line" (one - pinning moves it); an edited pinned line stays pinned. Picked M1 over M2 (choose from the heading) and M3 (first ★ in order). Trap: if you rewrite a pinned line outside the form (e.g. raw note), the pin falls back to the first ★. Movies keep their own single "top line".

**HUB-O1 · My Wealth after My Library (17 Nov 2026).** index.html only: the spine now runs My Why → My Library → My Wealth → Keep (the two rows swapped; nothing else depends on the order). Today's four stays where it is, under Today - picked NOW over L2 (inside the spine under My Library), L3 (after the spine) and L4 (under Today, folded to one line).

**T4 · Today's four (Hub) and Today's three (Diary), apart, as stacks (17 Nov 2026).** index.html, favourites.html, recall.js (v=20261117a); no SQL. The Hub and My Learning Diary no longer share one set: the diary keeps prefs.recall_today, the Hub has its own prefs.recall_hub (MyRecall stores are now namespaced 'diary' / 'hub'; the old todays()/shuffle() calls are the diary's). Hub = TODAY'S FOUR · FROM YOUR LIBRARY: one book highlight, one podcast snip (read from the Highlights section of their notes; a seeded pick avoiding the last ~120 highlight picks), one Mental model and one Timeless truth (the least recently recalled in that category, as before). Diary = TODAY'S THREE as before (three different categories, weighted by size - Startup comes up like any other). Archived learnings / books / episodes ('__arch') never come up in either. Both are stacks of open prints (B): kind chip, symbol (book / mic / bulb), the line in italics, where it's from, ‹ n / N ›, swipe, ↻ Shuffle; ✓ I KNEW IT on learnings (counts in both - same learning; the next card then comes forward), Open › on highlights (opens the book / episode). A missing category leaves its slot out (shown when 2+ cards). The old face-down flashcard CSS stays unused. Picked B over A (face-down recall deck) and C (blurred until tapped); Diary "as earlier" was my default (not answered). Trap: no "try to remember first" any more - reading, not recall. The Hub now also reads books' and podcasts' notes once per visit.

**HT-F1 · Today's three: no more "shadow" under the cards (17 Nov 2026).** Bug fix, index.html only, CSS only. A learning whose title is a whole paragraph (e.g. "Backfire Effect — Subtype of the confirmation bias…") spilled its blurred hint out past the foot of the face-down card - it looked like a smudged shadow over the page below (it started once such long entries reached the three). The card face now clips (overflow hidden) and the hint stops at 3 lines (2 on a phone) with "…", so TAP TO REVEAL stays inside the gold line. The turned card already clamped its line at 5. Same fix in favourites.html for My Learning Diary's own Today's three (.ldc), which shares the design.

**RQ-S2b · The quiz / Replay ⤴ moves onto the card (17 Nov 2026).** favourites.html only. The share button left the controls (it looked odd on the left) - it is now a small round ⤴ in the top-right corner of the top card (Replay's leaf steps left, the book card's label keeps clear). Tapping it shares; tapping elsewhere on the card still reveals (the controls' clicks stop there). The controls row is back to ‹ Back · count · Reveal / Next. Picked L1 over L2 (link under the controls) and L3 (round ⤴ beside Reveal).

**RQ-S2 · Share a Margin quiz / Replay card as a picture (17 Nov 2026).** favourites.html only, no SQL. A ⤴ (now on the card, see RQ-S2b) opens the same Save image / Share sheet as highlights with a picture drawn on the device (rcShareCanvas_): the book / mic symbol and "FROM MY MARGIN QUIZ" / "FROM MY REPLAY"; the card answered - book: cream ruled paper with the book colour on top, "P. N", the line in quotes; podcast: the snip card (kind, underlined title, the point) - with the words the card hides marked bold on yellow; then the book (author · page) or episode (show #no · guest) and "MY LIBRARY · BOOKS / PODCASTS". Works before or after Reveal; the marked words are the ones this card hid. Picked Q2 over Q1 (gaps left empty) and Q3 (answer upside-down). Trap: close to a plain highlight share.

**RQ-F1 · Margin quiz cards grow to fit (17 Nov 2026).** Bug fix, CSS only. On a phone a long book highlight in the Margin quiz ran past the card's foot - book quiz cards had a fixed height (220px, 240px on a phone). Now the top card sets the height (min 200px) and the two cards behind follow, as RP-R1 already did for podcast Replay (checked: podcasts fine).

**PD-B1 + HB + PD-S3 · The podcast page like the book page (17 Nov 2026).** favourites.html only, no SQL; podcasts' reading page (edit view unchanged). B1: no boxes except the heading card - Show / Guest / Episode in one row with labels underlined in a tint of purple; Highlights, Lived it, Replay and the long note straight on the page. HB: centred section openers like the book's, numbered like an album - "TRACK 01 / 02 / 03" from a CSS counter (the roman .n text hidden), the name between sound-wave bars (repeating 2px bars fading outwards, echoing the wave under the ★ snip), the count in italics, all in #5b4a86. PD-S3: 2+ snips sit in the same stack as books (bkStackHtml_ now takes a card renderer and the list's classes) - ★ first, ‹ n / N ›, swipe, "See all N ↓"; the snip prints, transcript folds and ⤴ Share (by index) unchanged. Picked HB over HA ("PART I" in purple). Trap: the wave bars are busier than a fine rule.

**BK-S3 · Book highlights as a stack (17 Nov 2026).** favourites.html only, no SQL; books' reading page, 2+ highlights (one highlight stays a single print; podcasts, Marathi and the edit view unchanged). The prints (frames, colours, ★ tab, ⤴ Share) are unchanged; they now sit as a deck - one on top, two peeking behind (tilted), "‹ n / N ›" under it, swipe left/right on a phone; ★ lines come first, then the book's order. All prints share one grid cell, so the deck is as tall as its tallest print (long or rich highlights fit). "See all N ↓" swaps the deck for the full list of prints (the old view); "Back to the stack ↑" returns. Share keeps the highlight's own index, so the right line is shared from the deck or the list. bkStackHtml_ / bkStkPos_ / bkStkGo_. Picked S3 over S1 (deck only) and S2 (fanned, overlapped list). Trap: one line visible at a time unless you open See all.

**FV-2b · My Favourites' kind chips like every other section's (17 Nov 2026).** favourites.html only, CSS only. On a phone the kind chips no longer slide sideways on one line (Audiobooks was cut off, E-books / Other hidden) - they wrap onto a second line. They are now the plain small pills the other sections use (like Books' All / Fiction / Non-fiction): no symbol, no tint, the picked one dark ink. Picked W2 over W1 (wrap but keep K2's colours) - replaces K2's coloured chips. Trap: the chips no longer echo their cards' colours.

**SG-2 · Library chips in two rows; "My Learning Diary" (17 Nov 2026).** favourites.html only, CSS + two labels, no SQL. "Learning Diary" is renamed My Learning Diary (the chip and the page label; the section key 'learning' is unchanged). The section chips now sit in two rows: row 1 = My Favourites · My Learning Diary · My Lenses, stretched to fill one line (on a phone ≤640px their small symbols hide so the three fit, checked at 360px); a fine line; row 2 = Books · Podcasts · मराठी · Movies / Shows · Music · Wisdom Library, wrapping as before. Done with flex order and a full-width ::before as the dividing line, so the chips stay direct children of #favSeg - every tap, colour and selector unchanged. Picked B over A (three tiles, symbol above) and C (row 2 slides sideways). Trap: no symbols on the three "My" chips on a phone.

**FV-2 · My Favourites: no tags, small kind chips under the count and ＋ (17 Nov 2026).** favourites.html only, no SQL. Tags are gone from My Favourites - the tag row, the tag chips on the cards, and the tags box in the add and edit forms; tags already saved stay in the data untouched (the edit no longer writes tags, so nothing is cleared) and a stale tag filter is ignored here. The kind chips are now small like every section's (≈11.5px, 4px 11px pills) with a tiny symbol and a faint tint of the kind's colour (the heading colour, npHue_(k)[2]; All in the section blue); the picked chip fills with its colour. Order now matches Podcasts: "N FAVOURITES" with the round ＋ on the right, then the kind chips, then the shelf. Picked K2 (coloured small chips) over K1 (plain like Books) - later replaced by the plain chips, see FV-2b. Trap: the chips sit one line lower than before.

**FV-1 · Now Playing is renamed My Favourites, in Music's style (17 Nov 2026).** favourites.html only, no SQL (the section key stays 'all-time', so nothing moves). Renamed: the chip, the page label, the count ("5 FAVOURITES") and the door ("＋ Keep a favourite"). F1: each favourite is Music's single card (mu-xc mu-xs) - the name in bold serif with ★, the app in handwriting, tags as tiny chips, a small round ▶ - kept under the kind headings (♪ Music · 🎙 Podcasts · 🎧 Audiobooks · 📖 E-books), each kind in its heading's colour (--k = npHue_(k)[2]); e-books (and other links) show ↗ instead of ▶. Tapping a card opens the link; in Edit the round button gives way to the ✎ pencil, which opens the same inline edit (title, link, kind, tags, delete) - _rowInlineEdit treats .fv-c like the old .lk-row. Picked F1 over F2 (one list, coloured left edge) and F3 (big cards with a seal). Trap: slimmer cards - the app name is the only hint of where it plays.

**BK-I1 · The book shelf card in the book's theme (17 Nov 2026).** favourites.html only, CSS only, no SQL. Each book card on the Books shelf (.bb, phone and desktop) is now the H1 heading in miniature: a soft wash of the book's colour (--bw, 9% → white), a 6px left edge in that colour, page edges on the right (::after), and the ★ line's quote rule tinted to match. Same layout as before - cover, kind, title, author, ★ line, tags, pencil. Picked U1 over U2 / U2a (cream paper, lighter cream) and U3 (bookmark ribbon): the shelf card matches the book page it opens, teal/red edges tell non-fiction from fiction at a glance, and cream stays for the inside of a book (Contents, chapters). Trap: a long run of fiction reads strongly red.

**BK-H1b · The book page's heading keeps its card (17 Nov 2026).** favourites.html only, no SQL. After B1 took every box away, the heading (title, cover, ❦ epigraph, my take) gets its card back - the book's own card, built like the Marathi heading: soft wash of the book's colour, thick left edge, page edges on the right. Facts, Highlights, Chapters, Lived it, Margin quiz and the long note stay straight on the page. Picked H1 over H2 (plain white card).

**BK-B1 + BK-P1 · The book page without boxes; the ★ line as an epigraph (17 Nov 2026).** favourites.html only, no SQL; books only (podcasts, Marathi, movies and saved-page books unchanged). B1: on a book's reading page the white/cream boxes go - the head (title, cover, ★ line, my take), the facts (now one row: Author · Kind · Came from), Highlights, Chapters, Lived it, Margin quiz and the long-note header sit straight on the page, divided by the PART openers and fine #e3e7ee rules; the highlight prints, the Contents page and the quiz cards keep their own frames. The edit view keeps its frames (they show what can be tapped). P1: the pinned ★ highlight at the top is now an epigraph - a small ❦ in the book's colour, the line centred in large serif italics, "— Author, p. N" beneath (was the yellow-marker line + "IN AUTHOR'S WORDS · P. N"); the edit view shows the same with "— your ★ highlight". Picked B1 over B2 (cream paper) and P1 over P2 pull-quote / P3 gold print / P4 cover band. Traps: less separation on a long page - the PART openers carry it; the epigraph is quieter than the yellow marker was.

**BK-J1 · The jump bar on every book page with two or more sections (17 Nov 2026).** favourites.html only. The row of buttons under the book heading (✍ HIGHLIGHTS · 📖 CHAPTERS · ✓ LIVED IT · 📝 LONG NOTE · 🃏 MARGIN QUIZ, or ↻ REPLAY on podcasts) now shows whenever the page has at least two of them; before, it needed two of Highlights / Takeaways / Lived it / Long note, so books with highlights + chapters, or highlights + quiz, had none. Chapters arrive after the page draws, so chSbSet_ adds/updates their button (with the count) when they load; with fewer than two buttons the bar stays hidden (.few). Order: Highlights, Chapters, Lived it, Long note, Margin quiz.

**BK-G1b · The highlight editor's toolbar matches the Learning Diary heading editor (17 Nov 2026).** favourites.html only. B, I, U, the yellow highlighter (A on yellow - marks the selection as span.hl-yellow, tap again on marked text to remove), | • list, 1. list, “ quote, | Tx - the same buttons and behaviour as the diary's. A single paragraph with any formatting (bold, highlighter…) is kept as a rich highlight so the formatting survives; the yellow marker shows on the print and in the Edit list.

**BK-G1 · Book highlights with paragraphs and bullet lists (17 Nov 2026).** favourites.html only, no SQL; books only (podcast snips unchanged). A highlight can now be several paragraphs, a list, a quote - like a Learning Diary entry. Storage: inside the Highlights section a rich highlight is one <div> - an optional <p>★</p> (the top line), its own blocks, an optional last <p>— p. 133</p>; a one-paragraph unformatted highlight stays the old plain <p> line, so every existing highlight is untouched. bkParse_ returns P.hl (plain text: paragraphs joined, list items as "• …", "★ " and " — p. N" kept so the quiz, the shared picture, the hero and the star logic keep working) plus P.hlh[i] = the highlight's HTML; bkHlItems_ carries it into the editor; bkCompose_ writes it back (round trip checked identical). Editing: in the book's Edit, tapping a highlight or "＋ Add a highlight" opens a small rich editor (bkHlOpen_): B, I, • list, 1. list, “ quote, Tx; the page; "★ Make it the top line"; Delete / Cancel / Save. Reading: the print shows the first paragraph like today's quote (centred serif italic in the print's ink), later paragraphs as normal reading text, lists left-aligned inside the print with ink bullets; the hero (★ top line) shows only the first paragraph. Picked G1 (always in full) over G2 (long ones fold). Traps: a long highlight makes a tall print; the Margin quiz and the shared picture use the plain text (lists flattened into one line).

**BK-H1 + BK-L3 · Book-page section headings as part openers; readable fact labels (17 Nov 2026).** favourites.html only (CSS), no SQL; book pages only (not podcasts, Marathi, movies or article docs), reading and Edit. H1: each section head (Highlights, Chapters, Lived it, Margin quiz) is centred like a printed book's part opener - "PART I" in small serif capitals in the cover colour, the name in serif 1.45rem between two fine rules that fade out in the cover colour, the count beneath in soft italics ("1 line · in the book’s words"); no circle, no bottom border. L3: the AUTHOR / KIND / CAME FROM labels stay mono capitals but semi-bold, darker (#4a5568), a touch bigger, underlined 1.5px in a soft tint of the cover colour. Picked H1 over H2 (running head) / H3 (ribbon), and L3 over L1 (grey underline) / L2 (bold, solid colour underline). Trap: each section heading is taller than before.

**BK-U1 · Contents and chapter, one book (16 Nov 2026).** favourites.html only, no SQL. The chapter page now continues the Contents' cream paper (#fdfaf3, top bar too): the heading is a book-style chapter opener on the paper - a ❦ ornament in the cover colour, the small-caps "MY LIBRARY · BOOK · CHAPTER 3 OF 20" line, the title in the cover colour, the author, words · minutes, a thin rule below - no tinted box (replaces M2's washed card). Accents stay in the book's colour on both pages (numbers, drop-cap, quotes, ✻). The editor boxes stay white on the paper. Picked over U2 (both in the book's wash) and U3 (both white, framed in the book's colour). Trap: cream is a little warmer/darker to read than white.

**BK-K1 + BK-M2 · Chapter index as a book's Contents page; the chapter page like the Marathi page (16 Nov 2026).** favourites.html only, no SQL. K1: the Chapters section on a book page is a printed-book Contents page - cream paper (#fdfaf3) with a stacked-page edge, a ❦ ornament and "Contents" centred in the book's cover colour, a short rule, then one line per chapter: number (cover colour), title, a dotted leader, "6 min" in italics where a page number would be; a foot "6 CHAPTERS · 21 MIN". Tap a line to open the chapter (the old cards are gone). In Edit, "＋ Chapter" stays in the section head. M2: the chapter page is white like a Marathi article page; only the heading card carries the book's soft wash (9% tint, a 5px stripe in the cover colour): "MY LIBRARY · BOOK · CHAPTER 3 OF 20", the title in the cover colour, the author, "1,640 WORDS · 7 MIN · 2 PICTURES". The text sits in a 660px column: serif 1.12rem/1.9, justified on desktop (left on phones), a drop-cap first letter in the cover colour, dark bold sub-headings, quotes as a coloured bar, hr as ✻ ✻ ✻, ‹ previous · next › at the end. Picked K1 over K2 (open-book spread) / K3 (chapter openers), and M2 (white, heading in the wash) over M1 (the whole page washed). Trap: below the heading, chapters of different books look alike; only titles show in the Contents (no first lines).

**BK-E1 + BK-X1 · Book page: Chapters only in Edit when empty; My takeaways folded into the long note (16 Nov 2026).** favourites.html only, no SQL. Order: Highlights, then Chapters, then Lived it, the long note, Margin quiz. Reading a book page: the Chapters section shows only when the book has chapters, as cards with no ＋ (no empty line); a book without chapters shows nothing and the I, II, III… numbers close up (chRenumber_). The book's Edit (✎): a "Chapters" frame stands where My takeaways was, always, with "＋ Chapter" and the "no chapters yet" line. Books no longer have a My takeaways section (reading or editing; podcasts keep theirs): a book that still has takeaways has them moved once to the top of its long note as a bold "My takeaways" line + bullet list - automatically the first time its page is opened (bkTkMigrate_, saved straight away) or when Edit splits the note (bkEditSplit_). A bold line, not a heading, so it is never read back as the old section. Picked over E2 (chapters visible only in Edit) and X2 (just hide the takeaways). Traps: adding the first chapter needs Edit; the moved takeaways are plain note text now.

**BK-CH · Chapter-wise notes for books (16 Nov 2026).** favourites.html + attachments.js (new MyAlbum.addBlob; cache key bumped to ?v=20261116a), no SQL. A book page (not podcasts, not article docs) gets a "Chapters" section after Highlights: L2 cards - number in a circle, title, the first two lines, "N min read · K pictures" - and "＋ Chapter" (menu: ✎ Type or paste a chapter / ⇪ From PDFs…). Data: each chapter is its own bookmarks row - section 'bookch', category = the book's id, sort_order = chapter number, note = sanitized HTML, pictures as album tokens <figure data-at> in room 'library-ch'. loadRows skips section 'bookch' (.neq) so the library stays fast; a book page fetches its own chapters (chFetch_). Deleting a book deletes its chapters and their pictures (chDeleteAllFor_). The chapter page (#chPg, full screen) is T1: a soft wash of the book's cover colour (--bc via bkColFor_ at 7%), "CHAPTER 3 OF 20", the title in the cover colour, the body in the note styles (headings, bullets and quote bars in the cover colour, pictures dressed by MyAlbum), ‹ previous · next › at the foot; ✎ opens number + title + the shared NoteEditor toolbar (its 📷 places a picture at the cursor) with Done / Delete. From PDFs: one PDF per chapter, many at once (ordered by "01 …", "Chapter 4 – …" or the number in the title; numbers editable, ↑↓ to nudge, untick to skip), or one PDF split at its headings (Big / Medium headings / One chapter). chPdfRead_ reads each page's text lines with their size and the pictures with their place (pdf.js operator list + transform); chStructure_ drops page numbers and running headers/footers, takes the body size as the commonest, headings as lines ≥1.2× body (levels by size), joins lines into paragraphs, "•"/"1." lines into lists, treats the one biggest line at the very top as the page title (Notion prints it), and keeps each picture (≥48px; icons skipped) where it stood; pictures are uploaded to the album (WebP, like photos) and their tokens put in the text. Tested with made-up Notion-style PDFs (a book PDF split into 3 chapters with a heading, list and 2 pictures; 3 chapter PDFs in the wrong order put right; the picture came out exact). Traps: not yet tried on Rahul's real Notion export - headings/pictures may need tuning; quotes (Notion's grey bar) come in as plain paragraphs; a picture split into strips by the PDF comes in as strips; every book page shows the Chapters line, even fiction with none.

**LD-Q2 fix (16 Nov 2026):** the QR read r.url, but the diary keeps its reference link in source_url (Notion's "Link"; url holds the older "Also" link), so most pictures had no code. It now uses source_url, falling back to url.

**LD-Q2 · The diary picture carries its reference link as a QR code (16 Nov 2026).** favourites.html only, no SQL. When a learning has a link (its url), the shared picture adds, under "date · category", a centred QR code (about 92px) that opens that exact page, and "SCAN FOR THE SOURCE · en.wikipedia.org" beneath it; learnings without a link are unchanged; a long heading just makes the picture taller. The QR maker (qrcode-generator 1.4.4, cdnjs) is fetched once, on the first share with a link - like the PDF reader; with no internet the picture is shared without the code and a toast says so. Checked: the code in the picture decodes back to the learning's link. Picked over R1 (the website written on the picture) and R3 (the link sent as a caption), and Q2 (centred, bigger) over Q1 (small, beside the date). Traps: about 100px more height for linked learnings; the first QR share needs internet; a QR on a screenshot is fiddly to scan on the same phone (long-press / Lens works).

**LD-S1 · Learning Diary: a lightbulb + share a learning as a picture (16 Nov 2026).** favourites.html only, no SQL. The " at the top of each diary print is now a small lightbulb in the print's ink (gold when ★), next to the podcast microphone and the book. A faint ⤴ (no circle, the print's colour at 60%, bigger tap area) sits at the right end of each print's "date · CATEGORY" line; tapping it does not open the page - it opens the shared sheet (prShareSheet_, now used by podcasts, books and the diary: preview, Save image, Share…). The picture (ldShareCanvas_) holds the learning's heading only - never the page's notes: the lightbulb, the heading with its paragraphs (centred italic), lists (a left-aligned block, • or 1.) and quotes, a dashed rule, "12 Nov 2026 · Money", and MY LEARNING DIARY; ★ = gold frame + star tab. Archive unchanged; hidden in print. Picked lightbulb over sprout / pen nib, and L1 (subtle ⤴ in the foot) over L2 (share from the learning's page). Trap: the ⤴ is faint on purpose - easy to forget it is there.

**PD-Y1 · Book highlights as prints + Share; a subtle symbol on every print (16 Nov 2026).** favourites.html only, no SQL. The " mark at the top of each print is replaced by a small line drawing in the print's ink (gold when ★): a microphone on podcast prints, an open book on book prints (PR_ICON / prIcon_). Book pages now show their highlights as the same framed prints (bkPrintHtml_): book symbol, the line centred in big italic inside “ ”, the page at the foot ("★ P. 47"), ★ = gold frame + star tab, and a ⤴ Share pill; Edit keeps the book cards. Sharing a book line makes the same picture as podcasts: the book symbol, the quote, a dashed rule, the book title, "Author · p. 47" and "MY LIBRARY · BOOKS"; podcast pictures carry the microphone. Margin quiz and print unchanged. Picked over Y2 (tiny icon in the foot line) and Y3 (faint corner watermark). Trap: the " mark is gone from the top (book lines keep their own “ ” quotes).

**PD-H1b · Share picture without the "★ 46:10 · SNIP" line (16 Nov 2026).** favourites.html only, no SQL. The shared picture no longer draws the mono foot line; the ★ tab on top still marks a starred snip, and the time moves quietly into the grey line under the episode: "Modern Wisdom #1145 · Codie Sanchez · at 46:10" (only when the snip has a time). A little more room above the MY LIBRARY mark. The page itself keeps its "46:10 · SNIP" line. Picked over O1 (drop the time altogether). Trap: "at 46:10" means little to someone who hasn't heard the episode.

**PD-H1 · Share one podcast highlight as a picture (16 Nov 2026).** favourites.html only, no SQL. Each print on the podcast reading page has a "⤴ Share" pill beside 📚 Transcript (hidden while the transcript is open, and in print). Tap → pdShareCanvas_ draws the print on a canvas on the device (nothing uploaded; 2× for sharp text, 540px wide, height to fit): white, the double frame in the print's ink (gold #c9a227 + round star tab when ★), the " mark, the title centred in Fraunces italic (wine #6b3a46 when ★), the points as a left-aligned bullet block centred, "★ 46:10 · SNIP" in mono, a dashed rule, then the episode title (serif bold), "Show #no · Guest" and a small "MY LIBRARY · PODCASTS" mark. A sheet "Share this snip" previews it with Save image / Share…: Share uses the phone's share sheet (navigator.share with the PNG file) when the device supports sharing files, otherwise (most computers) it saves the PNG (named after the episode). The transcript is never in the picture. Picked over H2 (designed square card) and H3 (choose a shape each time). Traps: the picture's height follows the snip (a 6-point snip is tall); some desktop browsers can't share files, so they save instead.

**PD-P2 · Podcast highlights as Learning-Diary prints (16 Nov 2026).** favourites.html only, no SQL. On the podcast reading page (not Edit - Edit keeps the tap-to-edit snip cards) every highlight is an LD-B2-style framed print: white, a frame in its ink with a fine second frame inside, soft shadow, a faint " mark, the snip title centred in big serif italic, the summary points as a left-aligned bullet list inside (the Diary does the same for lists), then "time · KIND" in small mono at the foot and the 📚 Transcript pill centred (the fold itself reads left-aligned). The ★ top-line snip gets the gold frame (#d9b44a / #e6cf86) and the round SVG star tab on its top edge. Inks: a known kind keeps its Musings ink; "Snip" / "AI note" rotate the book inks so neighbours differ. No thread line or leaf on prints. Desktop prints are 78% wide and centred; phone full width. Picked over P1 (everything centred, points too) and P3 (only the ★ snip as a print). Trap: mixed alignment (centred title, left list); long snips make tall prints.

**PD-S1 · Sort the Podcasts shelf (16 Nov 2026).** favourites.html only, no SQL. A "Sort: Newest ▾" pill sits in the Podcasts shelf head (between the count and +), and beside the search box in the Podcast Archive. Its menu: Newest first (default, as before - learned_on / created date), Most snips, Fewest snips (ties newest first), Oldest first, A – Z (episode title). The choice is remembered on that device (localStorage 'pdSort', wrapped in try/catch). Starred episodes stay on top in every order. When sorted by snips, each card shows its count as a small badge at the top right ("21 SNIPS"); hidden in Edit, where the tick and ✎ sit there. Works inside a show chip. Picked over S2 (Newest / Most snips switch) and S3 (tap the count). Trap: one more tap to open the menu; the order is per device, not synced.

**PD-A1 · A hidden Podcast Archive, + import straight into it (16 Nov 2026).** favourites.html only, no SQL. Same mechanism as the Learning Diary (LD-A1): an archived episode carries the hidden tag '__arch' (never shown as a tag) and keeps everything - snips, transcripts, notes - but leaves the Podcasts shelf, show chips, the count, the tag row and search. Only in Edit: tick episodes (PD-D2) → the dark bar now has "Archive N" beside Delete → confirm popup "Send 2 to the Archive?" with totals before → after (IN THE ARCHIVE / ON THE SHELF) and the list. At the end of the list, in Edit, a dashed "🗂 Archive · N" door opens the Archive in place of the list (pdArchiveRender_): "← Podcasts" bar with "N hidden", search, show chips, faded dashed cards; tap to tick → floating "Bring back N →" (or "← Podcasts" with picks) → the same popup reversed → shelf shown again with a toast "✓ 1 episode back on the shelf · Archive 1 · Shelf 4". Done closes the Archive. If every episode is archived, the shelf shows a quiet line plus the door. Add-on: in the many-PDFs import sheet each new episode has New page / Archive / Skip, and "Set all: New page · Archive · Skip"; Archive saves the page with the '__arch' tag. An episode already archived shows "already in your Archive" (Add N new still adds to it). Picked over A2 (Archive as a show chip). Trap: two places to look - an episode you can't find may be in the Archive.

**LOAD-ALL · The library reads every row, not just the newest 1,000 (16 Nov 2026).** favourites.html + index.html, no SQL. Bug: loadRows asked Supabase for all bookmarks in one go, newest first; Supabase returns at most 1,000 rows per ask, so once the library passed 1,000 rows (after the bulk podcast imports) the OLDEST rows silently stopped loading - Now Playing and Wisdom Library looked half empty. Nothing was deleted. Fix: loadRows reads in pages of 1,000 (ordered by created_at, then id, so pages never overlap) until a page comes back short. The hub's Today's three reads the Learning Diary the same way (its .limit(5000) was also capped at 1,000). Lesson: any "read everything" query on bookmarks must page.

**RP-R1 + PD-D2 · Replay cards grow; delete episodes from the Podcasts index (16 Nov 2026).** favourites.html only, no SQL. R1: a podcast Replay card no longer has a fixed height - the top card sets the stack's height (min 200px) and the two cards behind follow, so a long summary (Notion "✨ Summary") is never cut off; book Margin quiz unchanged. D2: with Edit on, each episode card on the Podcasts index shows a round tick next to ✎; tapping a card ticks it (it does not open); a dark bar floats at the bottom "2 picked · Cancel · Delete 2" → popup listing each episode with its show and what goes with it (snips, transcripts, takeaways, notes), "This can't be undone", red Delete. Each delete asks Supabase for the row back (a silent 0-row delete counts as a failure and shows its reason; the popup stays with Try again); album attachments of the episode are removed as on the page delete. Picks clear when Edit is switched off. Picked over R2 (scroll inside a fixed card) / R3 (one sentence per card) and D1 (a bin per card) / D3 (swipe). Traps: Replay cards change height from snip to snip, so Next moves; in Edit a tap ticks instead of opening.

**PD-N1 · Two more podcast PDF layouts: Snipd AI Notes email, and the Notion export with transcripts (16 Nov 2026).** favourites.html only, no SQL. pdParseAny_ picks the reader: a Notion export (a line "Your snips", "Snips N" or a share.snipd.com/episode link, and "[mm:ss]" snip headers) → pdParseNotion_; otherwise the old "Your snips for" reader runs exactly as before, and only if it finds nothing and the PDF is a "✨ Your AI Notes for" email → pdParseAI_ (each 1. 2. 3. line becomes an "AI note" highlight; show, episode, # and date read from the email). Notion reader: title from the PDF (#276 prefix / "- Guest - #1145" suffix), Show, publish date; page footers ("<title><page>") dropped; show notes skipped; each "[07:35] Title" (wrapped titles joined; ⭐ = starred, first one becomes ★ top line) → a "Snip" highlight whose points are the summary (✨ Summary, ✨ Key takeaways 1. 2. 3., or the plain lines after "🎧 Play snip" and the repeated title); the 📚 Transcript with speaker names is kept. Transcripts are stored in the note after everything else as an h3 "Transcripts" section: one `<p><b>📚 07:35 · Title</b></p>` line per snip, then `<p><i>Speaker</i> text</p>` paragraphs (bkParse_ reads them into P.tr; bkCompose_ writes them back, so editing a page keeps them; they are never shown in the long note). On the page each snip card whose title matches gets its time in the label and a "📚 Transcript ›" pill; it opens a grey scrollable fold under the card (Close ▴); hidden in print. Importing a Notion PDF for an episode already on the shelf adds the new snips and also any missing transcripts ("Add transcripts" when only transcripts are new). The many-PDFs sheet shows "21 snips · 21 transcripts"; the review subtitle says NOTION EXPORT / SNIPD AI NOTES. Tested on the 7 real PDFs Rahul sent (Codie Sanchez 21 snips, 2 ⭐; Elon 9; Top 10 Lessons 4; Paul Graham 3; Bezos 1; Steve Jobs 1; AI Notes 3). Picked X2 over X1 (transcripts in the Notes) and X3 (no transcripts). Traps: a long episode's page is big (Codie ~66 KB); if a snip title is edited later, its transcript fold no longer matches it (the text stays saved); speaker names are guessed (a short Title Case line after a full stop).

**PD-M2 · Many podcast PDFs at once (16 Nov 2026).** favourites.html only, no SQL. The "From a highlights PDF" picker now takes several PDFs (desktop: drop several on the Podcasts shelf). One PDF still opens today's review. Two or more open one sheet (pdMulti_, #pdMulOv): each PDF is read on the device in turn ("Reading 2 of 5…"), then one row per episode - title, show · # · guest, how many snips (repeats left out) - with New page / Skip, or for an episode already on the shelf Add N new / New page / Skip (snips already on that page are left out). An empty or scanned PDF shows in red and is left out; the same episode twice in one pick defaults the second to Skip. "Review ›" opens today's full review for that one (pdImport_ with a callback) and returns to the sheet marked ✓. "Import N episodes" saves the rest in turn (pdSave_ quiet mode), every snip kept as a highlight, no ★ or takeaways; failures stay on the sheet with a red line. Toast: "✓ Imported 3 episodes · 6 snips". "Add more from a PDF" on an open page still takes one PDF. Picked over B1 (review each in turn) and B3 (only problems ask). Trap: unreviewed episodes come in raw - star and takeaways are set later on the page; many large PDFs take a while to read on the phone.

**RP-U1 · Podcast Replay headings underlined (14 Nov 2026).** favourites.html only, no SQL. In a podcast page's Replay, a snip card that has a heading (title + answer) now shows the heading with a fine 1.5px underline in that card's own colour (70% of its ink), 5px below the words, wrapping line by line. One-line snips (no heading) are unchanged; book Replay cards are unchanged. Picked over U2 (short thick bar), U3 (highlighter band) and U4 (full-width rule). Trap: on a light card a thin underline can look like a link.

**LD-M1b · Archive picks could never reach "Add to Diary" on the phone (14 Nov 2026).** favourites.html only, no SQL. The real bug: the dark "3 picked · Add to Diary" bar was meant to stick to the bottom of the screen, but on the phone it stayed below the last archived card, so after picking nothing visible happened, and "← Diary" only went back (dropping the picks). Fix: once something is picked the bar floats on the screen (position:fixed, bottom, above the safe area, lilac "Add to Diary →" button, list padded so the last card is not hidden). And "← Diary" with picks now opens the M1 popup ("Bring 3 back to the Diary?"); with no picks it just goes back. Trap: the floating bar covers the bottom strip of the list while anything is picked.

**LD-M1 · Moving between Archive and Diary asks first, with the totals (14 Nov 2026).** favourites.html only, no SQL. Add to Diary (Archive view), ↓ Archive (a diary print in Edit) and Move all now open one popup (#ldMvOv, ldMoveConfirm_): "Bring 3 back to the Diary?" / "Send 1 to the Archive?", two boxes with the totals before → after (Archive and Diary), the list of what moves, and when bringing back a Show under choice (moved off the dark bar, which is now just "3 picked · Add to Diary"). After a good bring-back it closes the Archive, clears the category chip and shows the Diary, with a toast "✓ 3 learnings back in the Diary · Archive 211 · Diary 10". Bug fixes: (1) each update now asks for the changed row back (.select('id')), so a silent "0 rows changed" from Supabase counts as a failure instead of a fake success; (2) a failure keeps the popup open and shows Supabase's own words in red, with Try again for the ones that did not move; (3) the ↓ Archive button had been hidden since the framed prints (CSS only showed it on .ld-mc cards) - it now shows on .ld-ban prints in Edit. Picked over M2 (short confirm, totals only after). Trap: one more tap for every move.

**LD-A1F · The whole diary as framed prints (14 Nov 2026).** favourites.html only, no SQL. Every learning in the diary (not the Archive) is now an LD-B2 framed print: white, a frame in its ink with a fine second frame inside, a soft shadow, a small " mark, the words centred in big italic (formatting kept), and "date · CATEGORY" under. A starred one is framed in gold (#d9b44a outside, #e6cf86 inside, a gold glow), with a small round ★ tab sitting on its top edge (an SVG star, so it sits exactly in the middle of the circle on every phone) and a gold ★ before its date. The thread and dots are gone; month headings are centred. Desktop prints are 78% wide and centred; phone prints are full width. In Edit, ✎ ↓ Archive × sit centred under the words. The D1 card style stays in the CSS but no diary row uses it now. The Archive (R1) stays faded and left-aligned. Picked over A2 (smaller single-frame prints, starred bigger) and A3 (prints on a centre line). Traps: centred italic is slower to scan than left-aligned cards; long learnings make tall prints.

**LD-B2 · Starred learnings as a framed print (14 Nov 2026).** favourites.html only, no SQL. In the diary, a ★ learning (favourite) is no longer a D1 card. It becomes a centred banner (.ld-row.ld-ban) that steps off the thread: white, with a 1.5px frame in its ink, a second fine frame inside (like a framed print) and a soft ink shadow. Inside sit a small " mark in the ink, the heading centred in big italic serif (formatting kept; lists centred as a block, left-aligned inside), and "★ date · CATEGORY" with a gold star. Desktop: 78% wide, centred. Phone: full width. In Edit, ✎ ↓ Archive × sit centred under the words. Tapping it opens the page as before. Picked over B1 (soft ink with a seal), B3 (watermark quote) and B4 (deep ink), after S1–S4. Trap: a long starred learning makes a tall banner (no cap yet).

**LD-R1 + LD-D1 · The Archive as its own index; a bolder live diary (14 Nov 2026).** favourites.html only, no SQL. ARCHIVE (R1): no longer a popup. In Edit, the Archive row swaps the diary for the Archive in the same place (ldArView_, ldArchiveRender_), and the shelf head and bottom buttons hide. It shows an "← Diary · Archive · n hidden" bar, its own search box (heading and notes) and category chips, then the archived learnings by month on a dashed grey thread. The cards are faded on purpose: hollow dots, a pale 6% wash, a dashed border, grey heading clamped to three lines. Tap a card to tick it (a round tick turns purple, the card gets a solid purple edge). A dark bar sticks to the bottom: "n picked · Show under (its own category / a chosen one) · Add to Diary". "Move all n diary learnings into the Archive" sits at the foot. ← Diary goes back; Done (leaving Edit) also closes it. DIARY (D1): the live diary goes the other way. The thread is solid (3px #c9c1dc), each card has a 6px ink edge on its left and a stronger 20% wash, and the dots are 13px with a soft halo in the ink. Picked R1 (faded diary) for the Archive, and D1 over D2 (ink headband) and D3 (lifted tinted cards). The LD-A1 rules (__arch tag, hidden from search, chips and Today's three) are unchanged.

**LD-W1 · "What did you learn?" first (14 Nov 2026).** favourites.html only, no SQL. In Learning Diary, the round + (and the "＋ New learning" row in Edit) now opens a popup (ldNewOpen_, #ldNewOv) instead of scrolling to the small box at the bottom. The popup has the heading "What did you learn?", a date that defaults to today and can be changed, and one box with the heading's toolbar: B I U, highlight, bullet and numbered lists, quote, clear. Enter makes a new paragraph or point; the same list fix as LD-T1 applies. Below sit category chips (the diary's categories, most-used first; tap one, or "＋ new") and Cancel / Save. Save stores it like LD-T1: plain lines in the title, the formatted version in essence when it has bold, highlight, a quote and so on. learned_on is the chosen date, category the chosen chip. The new learning lands in the diary (not the Archive), on top by date; notes and photos come later on its page. The diary's bottom buttons (New learning, Import from Notion, Clear the whole diary) now show only in Edit, with the Archive row (CSS: .ld-jl ~ .shelf-door hidden unless body.editing). A diary with no learnings at all still shows them. Picked W1 over W2 (popup with notes and link) and W3 (bottom sheet).

**LD-A1 · Learning Diary: a hidden Archive (14 Nov 2026).** favourites.html + index.html, no SQL. An archived learning carries the tag "__arch" (LD_ARCH, ldArch_). It never shows in the diary, its category chips, the tag row, library search (filteredRows) or Today's three (ldLive_; the hub's loadRecall also reads tags and leaves archived ones out). Normal view has no trace of the Archive. THE DOOR is only in Edit: an "🗂 Archive · n" row at the diary's end (#ldArDoor), and "↓ Archive" on each card. The door opens a picker sheet (ldArchiveOpen_, overlay #ldArOv) with search (heading and notes), category chips with counts, and a tickable list (newest first, headings clamped to two lines). "Show under" keeps the learning's own category or adds a chosen one to its categories; "Add to Diary" brings the ticked ones back. At the foot, "Move all n diary learnings into the Archive" (with a confirm) is the one-time start-fresh step. Writes go 15 at a time (ldSetArch_). When everything is archived, the diary shows a quiet line ("Tap Edit, then Archive…") and keeps the door in Edit. Notion import still matches archived rows (no duplicates) and leaves their tag alone. Picked A1 (inside Edit) over A2 (behind +), A3 (footer link) and A4 (search only). Traps: Today's three is empty until you bring some back; .md export and Print include archived learnings; "Clear the whole diary" in Edit clears only what's in the diary.

**MU-10 · Compact song cards (T4) (13 Nov 2026).** favourites.html only, no SQL. Song cards (.mu-xs) shrink to one line: the name in bold serif (★ if a favourite) and the singer in blue handwriting side by side, then the tags as tiny very-light-blue chips on a short line under them (no tag line when a song has no tags), and a small 34px round ▶ in place of the PLAY seal. The number · tags top line and the app are gone from normal view. The song's number shows only in Edit (.mu-xno), where you move songs, beside ▲ ▼ ✎. About 9 songs per phone screen (was 4–5). Playlists are unchanged (gold cards, big seal). Picked over T1 (chips at the line's end), T2 (small capitals) and T3 (first tag as a label), which cut names short on a phone. Trap: the app isn't shown on songs any more.

**MU-9 · Music card borders (G3) (13 Nov 2026).** favourites.html only, no SQL. Song cards get a 1.5px border in their blue (45% of #3E6BA8 on white). Playlist cards get a 2px gold border (#c9a227) with a soft gold glow (3px #fbf3d9 ring), so they stand out. Picked over G1 (thinner gold, no glow) and G2 (gold on every card). Trap: the gold edge next to the teal seal mixes warm and cool.

**MU-8 · Music cards in the My Why Explore List style (X1 + P1) (13 Nov 2026).** favourites.html only, no SQL. Builds on MU-7's tracklist (same order, fold, Edit, add window), but each song is now its own card (.mu-xc), 10px apart. A card fades from white to a very light blue (#eef3fb) with a thin #e3e8f0 border and a 14px radius, like why.html's .px-c. It shows a mono top line in blue (number · TAGS), the song in bold serif (★ if a favourite), the singer in Caveat handwriting in blue, and the app with its dot. On the right sits a tilted round seal (2.5px ring + dashed inner ring) with ▶ PLAY. Playlists are the same cards in teal (#1f6a63, fade #e9f5f3, ≡ PLAYLIST, seal ▶ PLAYLIST, your note in handwriting), with the PLAYLISTS heading in teal too. Music's tag filter chips are very light blue (#f1f5fb; the chosen one #dbe5f2 with navy text) instead of black. In Edit the seal hides and ▲ ▼ ✎ take its place. Phones: smaller seal (58px) and name. Picked over X2 (plain ▶) and plum / brown / indigo playlists. Traps: about 4–5 songs per phone screen; teal is My Why Explore's colour.

**CH-1 · Library chips match their sections (13 Nov 2026).** favourites.html only, no SQL. Three section chips change colour, and the section's + (and on Now Playing the selected kind chip) follows: Now Playing blue #3E6BA8 on #dbe6f4 (was teal, which nothing on the page used); Books leather brown #7a4a2a on #f1e2d6 (was gold); Music navy #2F5A94 on #dbe5f2 (was raspberry; the page has been navy since MU-6). Picked N-A, B-B, M-A over indigo / slate for Now Playing, slate / wine for Books and lighter blue for Music. Trap: Now Playing, Music and Wisdom Library are now all blues next to each other.

**MU-7 · Music as a clean tracklist (C1) (13 Nov 2026).** favourites.html only, no SQL. Replaces the MU-2/3/5/6 look: the coloured strips, the numbered orbs, the spine and the desktop two columns are gone. Under the top line (count + round +, MU-4), SINGLES is one white box (.mu-list) of rows (.mu-tr). Each row has the number in mono grey (its place in the saved order), the song in serif bold with ★ if a favourite, singer · first tag in small grey, the app with its dot (hidden on phones), and an outlined blue ▶. Thin lines sit between rows. 7 songs show, then a "Show all N songs" pill, which becomes "Show less"; one column on desktop and phone. PLAYLISTS below are the same rows with a ≡ in place of the number and your note as the grey line. Tap a row to play. Edit: everything opens, ▶ hides, and each row gets ▲ ▼ ✎ (MOVE A, sort_order) plus the "Add a song / Add a playlist" rows. Navy (--c #2F5A94) stays Music's colour for the headings and Show all. The add/edit window, ordering and the + are unchanged. Picked over C2 (soft cards), C3 (album tiles) and C4 (two lists side by side). Trap: very little colour, so it is the quietest section. Old MU-2/3/6 CSS stays but is no longer used.

**LD-Q1 · A Quote button in the heading editor (13 Nov 2026).** favourites.html only, no SQL. The learning heading's toolbar (LD-T1) gains " after the numbered list. With the cursor in a line (or the line selected), tapping it makes that line a quote (formatBlock blockquote); tapping it inside a quote turns it back into a paragraph. A quote shows the same on the page and the diary card: a 3px bar in the learning's ink down the left, the words in italic, a little indent. A quote counts as formatting (ldHasInline_), so it is kept in the formatted heading; the plain title has it as an ordinary line. Picked over Q2 (big " " marks) and Q3 (tinted box). Trap: the hub flashcards, Copy and .md show it as a plain line.

**LD-T1 · An editor for a learning's heading (13 Nov 2026).** favourites.html only, no SQL. In Edit on a Learning Diary page, a small toolbar (#ldHtb) sits right above the heading: Bold, Italic, Underline, Highlight (a soft yellow, span.hl-yellow; tap again to remove), bullet list, numbered list, and Clear. It only formats the heading. Enter makes a new paragraph, or a new point inside a list. Chrome's habit of nesting a new list inside the paragraph, with the caret thrown to its start, is undone (the list is lifted out and the caret put back). SAVING (_ldHeadCommit on Done): the formatted heading (NoteEditor.sanitize, empty lines and points dropped) goes in essence, marked "<!--ldh-->" (LDH), only when it has bold / italic / underline / strike / highlight. The title always gets the plain words: one line per paragraph, points as "- " / "1. " (ldHtmlPlain_), so search, the hub's flashcards, Notion and .md export keep working. Without inline formatting the essence is cleared and the title alone carries the layout (LD-H3). SHOWING: ldHeadView_(r) gives the formatted heading if marked, else LD-H3's layout of the title; the diary card and the page use it, so they always match (in Edit each line is its own paragraph). Learning pages hide #frPassage (the essence is the heading now). Search reads a formatted heading's words, not its tags. Picked over T2 (a bar that pops up on selecting) and T3 (the notes toolbar doing both). Traps: the hub's "Today's three" cards, Copy and .md show plain words; headings saved earlier look as before until formatted.

**LD-H3 · Learning cards laid out like the page (H1) (13 Nov 2026).** favourites.html only, no SQL. One formatter, ldHeadHtml_(title), now lays out a learning's heading on both the diary card and its page (ldHeadFmt_ uses it). Your own line breaks become paragraphs. Lines starting with "- ", "• ", "* " or "– " become a bullet list, and "1. " / "1) " a numbered list (markers in the learning's ink). A single long run (over 260 characters, 3+ sentences) shows as paragraphs of two sentences. Cards show the whole heading (no fold) and step down a size when long (ldHeadCls_: over 140 → ln-m, over 260 → ln-l). The ★ moved into the card's date line. Reading only: the saved title and Edit are unchanged (Enter = new line, as LD-P). Picked over H2 (fold at about 5 lines). Traps: lists need their own lines (a Notion import stays one paragraph); long learnings make the diary longer to scroll.

**LD-M1 · Learning Diary hangs like My Musings (13 Nov 2026).** favourites.html only, no SQL. Index (renderLearning_): below Today's three and the category chips, the list is one grey-violet thread (.ld-jl) with the month headings on it. Each learning is a card (.ld-mc): a dot on the thread, washed from the top-left in its ink at about 12%, a 1.5px border in that ink at 45%, a faint leaf top-right, a mono eyebrow (date · CATEGORIES in the ink), the heading in serif, and ★ if a favourite. INK (ldInk_): the first category's place in A-Z order among all learning categories picks one of My Musings' six shades (rose, sage, sky, gold, plum, teal, LD_INKS); no category = grey-violet #6b6f88. The ✎ and × now show only while Edit is on (✎ was always faintly visible). Page (CSS on body.fr-learning, --ldi set by openReader): the LD-H2 quote card keeps its content and size steps but takes the learning's wash and 1.5px border in place of cream, the quote mark top-left in the ink, a leaf top-right, and left alignment. Reading (not Edit), the notes hang on the thread below it with a dot and a WHAT I TOOK FROM IT label. Edit is unchanged inside the tinted card. Picked over M2 (index cards) and M3 (spiral notebook). Traps: fewer learnings per screen (cards); adding a new category can shift the colours of categories after it in A-Z order; colours repeat after six categories.

**MU-6 · Music: headings and playlists in blue (B2) (13 Nov 2026).** favourites.html only, no SQL. The rest of Music follows the MU-5 blue singles. The section colour (--c on .mu-page) is now a deep navy #2F5A94, which colours the SINGLES / PLAYLISTS lines, the Show all / Show less buttons, and each playlist's ribbon, PLAYLIST label and ▶ PLAY. The playlist cards are pale blue (#E4EDF8 → #D3E2F3) with a #A9C2E2 outline, rule and fold corner, and a blue-grey note. Picked over B1 (dark parts in the singles' label blue) and B3 (cards alternating two blues). Trap: the Music tab chip and the add window's kind chips are still raspberry.

**MU-5 · Music singles in Now Playing's blue (C2) (13 Nov 2026).** favourites.html only, no SQL. The singles drop the MU-2 rainbow (P1) for the music colour Now Playing uses: My Why's blue (#7FA8DA family), with a lighter step (MU_BLUE2) on every other song so neighbours still differ. Boxes, numbered orbs, tag labels and ▶ follow that colour, and the spine line is plain blue. The headings, the Show all button and the playlist cards stay raspberry. muHue_ only; MU_P1 is now unused. Picked over C1 (one blue) and C3 (all of Music blue). Traps: colour no longer marks a song's place; the tag labels all look alike; Music mixes blue singles with raspberry playlists.

**NP-B1 · Now Playing: the count and + above the tags (13 Nov 2026).** favourites.html only, no SQL. Now Playing reads: kind chips → "8 LINKS" with the round + on the right → the tags, left-aligned → the links. render() moves the shelf head out of #rowsWrap to just before #tagsRow (class np-top) and removes last render's copy first, as LK-T2 does for the kind chips. Other sections are unchanged (tags above the count). Picked over B2 (tags on the count line). Trap: Now Playing's tags sit in a different place from the other sections'.

**NP-A2 · Now Playing: Audiobooks violet (13 Nov 2026).** favourites.html only, no SQL. Audiobooks move from gold (too close to the e-books orange below them) to My Why's soft violet (NP_KH audiobook:6). The kinds now run: music blue, podcasts indigo, audiobooks violet, e-books orange, other links green. Picked over rose, teal and soft coral. Trap: violet sits a little near the podcasts indigo, but it is warmer and pinker.

**NP-S3 · Now Playing: Music blue, Audiobooks gold (13 Nov 2026).** favourites.html only, no SQL. The NP-N2 green (music) and red (audiobooks) pills read muddy next to indigo and orange, so the kinds were re-coloured: music blue, podcasts indigo (unchanged), audiobooks gold, e-books orange (unchanged), other links green (NP_KH). Pills take --pl, so gold's pill is one step darker (#B8921F), as on My Why. Picked over S1 (lighter pills for those two) and S2 (lighter pills for all). Violet for music was tried and dropped: too close to the podcasts indigo. Trap: the kind chips at the top keep their LK_KINDS colours, so they no longer match the boxes.

**NP-N2 · Now Playing in Music's soft style (13 Nov 2026).** favourites.html only, no SQL. Supersedes NP-N3's full-colour tiles. Each link box is a light tint of its kind's My Why colour fading to white, with a thin outline in that colour. The kind icon sits in a soft tilted orb with a dashed ring (as Music's numbers). The ▶ PLAY / READ pill is filled in the colour. The title is dark serif and the app is in italics. Boxes are 14px apart. One colour per kind, so kinds still read at a glance: music green, podcasts indigo, audiobooks red, e-books orange, other blue (NP_KH into MU_HUES; npHue_, npVars_). Group headings take the same colour. The kind chips at the top keep LK_KINDS' colours. Picked over N1 (every link the next rainbow colour, like Music) and N3 (one rainbow colour per group). CSS block "NP-N2".

**MU-4 · Music: the + back on its own top line (A1) (13 Nov 2026).** favourites.html only, no SQL. Music now opens with the same shelf head as every section: the count on the left ("4 SONGS · 1 PLAYLIST", singular when one; counts what the filter shows) and the round + on the right, which adds a song or a playlist (the link picks which). "SINGLES · n" below is now a plain divider with no +. Picked over A2 (the + alone, no count). Trap: the top count repeats the SINGLES and PLAYLISTS lines.

**MU-3 · Music: two columns on desktop (D1) (13 Nov 2026).** favourites.html only, no SQL. On a screen wider than 640px the singles sit in two columns, numbers running down each (01–04 on the left, 05–08 on the right), and each column has its own rainbow line. Eight show, so both columns end level; under them a "Show all N songs ↓" button opens the rest, and becomes "Show less ↑". Opened, or in Edit, the list re-splits evenly (01–05 / 06–10 for ten), so a song can change column when the list opens. Edit re-draws desktop Music (_libToggleEditing calls render()), so everything opens in the same two columns with ▲ ▼ ✎; the button hides in Edit. The phone keeps MU-2 exactly: one column, 7 then the faded peek. The layout is picked when Music draws and again on crossing 640px (muWide_, MU_MQ; MU_FOLD2 = 8). CSS block "MU-3" (.mu-two, .mu-tog). Picked over D2 (numbers across, row by row).

**MU-2 · Music: singles on a rainbow spine, straight on the library page (13 Nov 2026).** favourites.html + music_order.sql (run once). Supersedes MU-1's look and the Songs/Playlists switch. No cream box and no "Music" heading: the section sits on the library page. A "SINGLES · n" line carries the + on its right. SINGLES, one column on desktop and phone, 14px apart (G2): each song is a box in a soft (L1) tint of its colour, fading to white. The box shows its first tag as a filled label ("SONG" if none), the name in serif with ★ if a favourite, singer · app in italics, and a ▶. Beside each box sits a numbered My Why orb (01, 02… tilted, dashed ring) on a rainbow line (V3). Colours come from My Why's rainbow in contrast order (P1: red, green, violet, yellow, blue, orange, indigo, then round again), so neighbours never look alike. A song's number and colour come from its place in the full list (they stay put under a tag filter and change when it moves). The first 7 show; the 8th peeks half-faded under a "Show all N songs ↓" button (M2); opened, a "Show less ↑" row folds it back (it folds again each visit). PLAYLISTS · n below, as the MU-1 ribbon programmes (fold corner now the page colour). Normal view: no pencils, no "Add a…" rows; tap a song or card to play. EDIT (the page's Edit/Done): everything opens, ▶ and ▶ PLAY hide, each song and playlist gets ▲ ▼ ✎ (MOVE A, one place per tap, saved at once), plus the "Add a song" / "Add a playlist" rows. ORDER: bookmarks.sort_order (new column, music_order.sql). Never-ordered items sit on top, newest first. The first move numbers that whole list 0…n-1; a new song or playlist lands on top once its list is ordered. Without the column, ▲ ▼ say "run music_order.sql". Favourites no longer jump to the top in Music. The add/edit window is unchanged from MU-1. Code: renderMusic_, muMove_, muOrd_, muAllOf_, MU_HUES/MU_P1/MU_FOLD; CSS block "MU-2". Picked through the W4 / L1 / E3 / M2 / MOVE A / P1 / G2 / V3 mocks.

**MU-1 · Music: songs on a music staff, playlists as ribbon programmes (D3 + N1), Raspberry (13 Nov 2026).** favourites.html only, no SQL. The Music shelf has a cream page (.mu-shelf) and a Songs / Playlists switch at the top; it opens on whichever one has something in it. Songs sit on one music staff (treble clef, a raspberry note head per row): the name, the artist in italics, tags, the app with its own coloured dot, a ▶ button and ✎. Playlists are darker blush programme cards with a folded corner and a hanging ribbon: PLAYLIST, the name in large italics, your note, the app, ✎ and ▶ PLAY. Tapping a row or card opens the link. One small window both adds and edits: paste the link and it picks Song or Playlist on its own (playlist, /album/, list=, /sets/ links are playlists; you can tap to change). Then name, artist (song) or note (playlist), tags, ★ favourite; Edit also has Delete. Saved as type 'Song' / 'Playlist', category = artist or note. Older music with no type is sorted from its link, and a "Song — Artist" title is split for display. Colour Raspberry #a3456b (tab #f5e1e9), used because none was picked; it is one constant (MU_COL) plus the CSS block "MU-1" to swap.

**MV-8 · Scenes I loved: the clip in a frame of film (S3) (13 Nov 2026).** favourites.html only, no SQL. A scene with a YouTube link no longer shows a small thumbnail on the right: the words stay on the light scene card and the clip sits under them, full width, inside the same ink-teal film frame as the Trailer (.mv-film.mv-scf, sprocket holes both sides, TAP TO PLAY; plays in place). No clip, no film; non-YouTube links keep the "▶ Watch the scene ↗" pill. Picked over S1 (every scene a film frame) and S2 (one long strip).

**MV-7 · Fix: uploads looked silent (13 Nov 2026).** favourites.html only, no SQL. Cause: every toast sat under the reading page (.toast z-index 300, the page 520), so "Uploading…", "Kept" and every error were invisible on any library page. Toast now z-index 1100 (above the page and the photo viewer) - this also brings back "Saved" etc. on all library pages. Uploads also write a status line inside the section (.mv-upst, mvUpSt_): "⏳ Uploading name · N MB — keep this page open…", then the section repaints on success, or a red "✕ name: reason" stays (storage's own words, e.g. a type or size refusal). Recordings accept phone voice-note files that arrive as video/3gpp or with no type (.3gp/.3ga/.amr/.aac/.m4a/.flac/.webm…), stored with an audio content type.

**MV-6 · Movies get a Trailer section first (13 Nov 2026) · TR1.** favourites.html only, no SQL. Movie kind only. Stored in the note as <h3>Trailer</h3><p><a href="…">▶ trailer</a></p> (mvParse_ reads it into P.tr; mvCompose_ writes it first; bkEd_.tr). Reading page: section I "Trailer" (others renumber) - the YouTube thumbnail inside a frame of film in ink teal with sprocket holes on both sides (.mv-film, mvTrailer_), "<title> — trailer" on top, TAP TO PLAY; a tap plays it in place (youtube-nocookie, via mvWireScenes_). A non-YouTube link shows "▶ Watch the trailer ↗". Edit: a Trailer frame first with the preview and a dashed TRAILER LINK box (Enter / leaving the box saves; empty removes the section). The Add box has TRAILER LINK (optional · YouTube), shown only when Movie is picked. Thumbnails that fail to load hide instead of showing a broken image.

**MV-5 · Fix: Show highlights and Recordings vanished on a new page (13 Nov 2026).** favourites.html only, no SQL. Cause: opening a page paints the reading view and then (for a new entry) switches straight to Edit; the reading view's file lookup finished last and hid the Edit sections (and could leave a fresh upload looking like nothing happened). mvMediaPaint_ now gives up when the mode changed while it was loading (fr-editing vs the mode it was asked for, the same #mvS_hl element, .bkfr in Edit / .sec in reading). A file picker closed without a file no longer leaves its hidden input behind (input.mv-file). Checked end to end in the harness with a stubbed storage: photo and audio upload, both show in Edit, then in reading after Done, the recording plays, and a fresh visit loads them again.

**MV-4 · Movies / Shows: a ticket heading (T2) in one ink-teal colour (C2) (13 Nov 2026).** favourites.html only, no SQL.
- One colour: MV_COL = #2f6577 (ink teal) for every Movies / Shows page and shelf card (bkColFor_, --bc on the page, --pc on the shelf cards) and the tab (--t-bg #dbe9ee, --t-acc #2f6577; was orange #b4541f). Kind colours (MV_KINDS) now live only on the kind chip dots (shelf filter, Add box, Edit). Picked over C3 Sienna; noted that ink teal sits near Now Playing's teal and the non-fiction book covers.
- T2, the heading is a cinema ticket (mvStub_): an ink-teal stub down the left (120px; 70px on a phone) with a clapper, the word up the side and the date you went (26 DEC / 2009; nothing when there is no date), a white dashed tear-line and two round notches cut in the page colour. The word follows the kind: ADMIT ONE for plays, stand-up, concerts and a movie seen out; AT HOME for a series, or a movie whose Where says home / Netflix / Prime / Hotstar / Jio / Zee / Sony / OTT / TV / YouTube…; NOW SHOWING for documentaries and other. Same stub in Edit (reads the Where being typed). The plate is white with a grey edge (.bk1.mv1, padding-left 152px / 88px).
- Chosen after F1–F10 heading touches and T1–T5 ticket takes were mocked.

**MV-3 · Dialogues like podcast highlights, the top line like podcasts (13 Nov 2026) · D3.** favourites.html only, no SQL.
- Dialogues I loved now use the podcast highlights timeline (.thr.pd-mus.mv-mus, mvDlCard_): a thin line with an ink dot per card, soft tinted cards, the speaker small on top (— RANCHO), the line in serif italics, and a pale film strip in the corner (the leaf's place, 20% strength; hidden in Edit where the star sits). Each speaker keeps one ink from BK_INK (mvInks_); a line with no speaker takes the next ink in turn.
- The pin is now the podcast star: reading page "★ TOP LINE" in gold on the dialogue (in its speaker line) or the scene (after its title, .mv-top); in Edit a ☆ in the card's corner, ★ gold when on (.mv-pin); the window says "★ Make this the top line". Still one per page; stored the same way (📌 in the note), so nothing to migrate.
- Heading (mvHero_(P, editing, k)): like the podcast's top snip - round clapper icon (MV_IC.clap) for a dialogue or scene, the line in italics with no quote marks, then FROM THE MOVIE / SERIES / PLAY / SHOW / CONCERT / DOCUMENTARY (mvFrom_) · the speaker (or · SCENE, with what happened under it), then the dashed line. Nothing starred → the first reason with the heart, as before.

**MV-2 · Movies / Shows: a quiet pin, scene videos, show highlights, recordings (13 Nov 2026) · A + V1 + H1.** favourites.html + allow_media.sql (run once).
- A, the pin: the yellow "📌 PINNED" pill is gone. In Edit every dialogue and scene has a small grey outline pin in its corner (.mv-pin, mvPinBtn_); pinned = the same pin filled in the kind colour. Reading page: a tiny coloured pin + "IN HEADING" in grey letters after the speaker / scene title (.mv-ih). The item window's box reads "Show it in the heading". Still one pin at a time.
- V1, a scene's video: the scene window has VIDEO LINK (optional). Stored in the note as a link at the end of the scene line (<p>title — what happened <a href="…">▶ video</a></p>; mvParse_ reads it back into sc[i].url). A YouTube link (watch, youtu.be, shorts, embed, live; mvYt_) shows its thumbnail on the right of the card (i.ytimg.com hqdefault); a tap opens the youtube-nocookie player inside the card, full width, autoplay (mvWireScenes_). Any other link shows a "▶ Watch the scene ↗" pill. Edit cards show "▶ YOUTUBE LINK / VIDEO LINK".
- H1, Show highlights (every kind but Movie): photos and short videos, attachments room 'library-hl' (kind photo | video), sort_order, caption. Mosaic (.mv-mos): the first tile big (2 rows), the rest in a 3-column grid; the last tile stretches so there are no holes (w2/w3); phone 2 columns. Videos show their poster frame (made in the browser at upload) and ▶ length (cover_cfg.dur). Tap = full-screen viewer (mvView_: ‹ ›, swipe, Esc; its keys never reach the page; videos play with controls). Edit: ★ make it first, ✎ caption, ✕ remove; "＋ Add photos or a short video" (several at once).
- Recordings (every kind but Movie): room 'library-rec' (kind audio); name = the file name (✎ rename), length, a play button and a seek bar (.mv-rc); one plays at a time. "＋ Upload a recording".
- Files: photos shrink in the browser (1600px webp + 480px thumb); videos and audio go up as they are, max 50 MB each (bigger refused with a toast: use YouTube unlisted + a scene link). Bucket 'myday-album', path user/room/entry/. Reading page loads them in one query (mvMediaLoad_, signed links 1h, cached ~50 min) and shows the two sections only when they have something; section numbers (I…V) are recounted after (mvRoman_). Deleting a page also clears 'library-hl' and 'library-rec' (all three delete sites).
- allow_media.sql: drops any check rule on attachments.kind (it may only allow photo / youtube / album) and lets the 'myday-album' bucket accept any file type up to 50 MB (a higher limit is kept); ends with two check selects. If an upload toasts "Storage refused it — run allow_media.sql once", that is the cause.

**MV-1 · Movies / Shows redesigned (13 Nov 2026) · A1 shelf + B1 page, added the podcast way, dialogues, one 📌 line in the heading.** favourites.html only, no SQL. The section key stays 'movies'; label "Movies / Shows" (tab, SECTIONS, shelf noun, door "New movie or show").
- Fields: title; type = director; category = language; source_url = watch link (button shows Netflix / Prime Video / Hotstar / YouTube… by host via mvHost_); learned_on = when (full date); tags carry the kind (MV_KINDS: Movie #b4541f, Series #2f6f8f, Drama / Play #8a3b5c, Stand-up #b07d0c, Concert #2a7a6a, Documentary #56703a, Other #5a6680 = no kind tag). Kind tags are kept out of the tag chips (mvTagsShown_, renderTags filter for movies).
- The note holds sections: <h3>Why I loved it</h3><ul> · <h3>Dialogues</h3><p>📌 “line” — who</p> · <h3>Scenes</h3><p>📌 title — what happened</p> · <h3>Cast</h3> · <h3>Where</h3> · <h3>Notes</h3> (the long note). mvParse_ / mvCompose_; an old watch note with no sections shows its plain lines as reasons and is saved structured on its next edit.
- Shelf (renderMv_): podcast rows (.pd-list .pc + .mv-list), kind chips with counts (mvKindF_), square tile = the cover photo (mvThumbsLoad_: one attachments query + signed thumbs) or a kind-colour tile with its icon; meta kind · language · director · date; quote = pinned dialogue / pinned scene (🎬) / first reason; 📍 where; tags. + and the door open mvAddOpen_.
- Add (mvAddOpen_): kind (required) + title (required), language chips (used ones + Marathi/Hindi/English) or a new one, director, when, link → insert → page opens in Edit.
- Page (isBk_ now includes movies; body.fr-mv; bkRender_ → mvRender_, bkRenderEdit_ → mvRenderEdit_, bkEditSplit_/bkCompose_/bkItemOpen_ branch to mvSplit_/mvCompose_/mvItemOpen_; bkEd_ = { mv, why, dl, sc, cast, where }). Plate like the podcast page (no headphones; book-only rules now read body.fr-book:not(.fr-pod):not(.fr-mv)), eyebrow with the kind, "directed by · language", a 2:3 cover tilted 2deg (#mvCv, MyAlbum cover in room 'library'; Edit: + Add a photo / CHANGE · FILL-FIT · REMOVE, tap to centre; reading: tap for full screen). Hero (.mvh): pinned dialogue (quote icon, speaker) else pinned scene (film icon, title + what happened) else first reason (heart); a dashed strip under it. Facts strip (only filled): Language · Director · Actors · Watched/Attended (live kinds)/When · Where · Watch again. Sections I Why I loved it (♥ list), II Dialogues I loved (quote cards, "📌 IN HEADING" tag), III Scenes I loved (clapper-numbered cards), the long note folded.
- Edit: kind chips on the plate, title, tags, facts as underlined inputs (actors + where save into the note), each item opens a small window (mvItemOpen_; reasons take several lines at once; dialogue = line + who + pin; scene = title + what happened + pin). 📌 PIN buttons on every dialogue and scene; only one can be pinned (pinning moves it).

**MR-G1 · Sage at full weight (12 Nov 2026) · Marathi settles on sage, same strength as R1.** Picked over R1 maroon, B1 denim (clashes with Wisdom blue) and Y1 golden (clashes with Books gold). Same design as MR-1; solid booklet tile with white "म" kept. Accent #6b8a6e (chips, buttons, spine via bkColFor_ and --bc, drop cap, blockquote, links, tab --t-acc); tile gradient #8eab8f→#5f7f63, spine shade .14, shadows rgba(70,105,75,…); card tint #f4f8f3, lines #e2ebe0 / #cfdecc, ornament #b3c7b4, dashed buttons #f8fbf7, tab --t-bg #e6efe4. Supersedes MR-R1 and MR-L1 below (MR-L1 was the light-tile sage).

**MR-R1 · Softer maroon (12 Nov 2026) · Sage reverted; Marathi back to its maroon, one step softer.** Same design as MR-1. Accent #a6566a (was #98455a; chips, buttons, spine via bkColFor_ and --bc, drop cap, blockquote, links, tab --t-acc); booklet tile gradient #c47486→#984a5e with white "म" and spine shade .14 (was #b4566c→#7a2e44, .18), shadow rgba(140,60,80,.18); card tint #fcf4f6, lines #efe2e6 / #e8cdd4, ornament #d2b3bb, dashed buttons #fffafb, tab --t-bg #f9e8ec. Supersedes MR-L1 below.

**MR-L1 · Sage (12 Nov 2026) · Marathi goes soft sage instead of maroon.** Same design as MR-1 (booklet tile, card, page spine, drop cap, quote line); only colour changed. Accent #98455a → #5f7d63 (chips, buttons, spine via bkColFor_ and --bc, drop cap, blockquote, links, tab chip --t-acc); card tint #fbf1f3 → #f3f8f1, lines #ecdde2/#e2c4cc → #dde8da/#c9dcc6, ornament #c9a9b2 → #a9c2ab, tab --t-bg #f7e2e7 → #e3eee1. The booklet tile turns light: gradient #e6efe3→#cfe0cc with dark ink #3e5a43 and a fainter spine (.08). Sage chosen because no other section uses green (Music is a yellower olive); marigold would clash with Books, mist blue with Wisdom.

**MR-1 · A1 + B1 + C1 (12 Nov 2026) · Marathi articles redesigned, with "add from a link".**
- Data (no SQL): title; type = author (लेखक); category = source (स्रोत); source_url = original link; learned_on = article date; note = the article (HTML); essence = my take.
- Shelf (renderMr_): article cards - maroon म booklet tile, title in Noto Serif Devanagari, author · source · month · minutes, my take or the article's first sentence, tags; author chips (mrAuthor_) when useful; phone compact rows. Round ＋ / foot door → pdMenuOpen_ (marathi branch): From a link / Type it myself.
- Add (mrAddOpen_): step 1 link + Fetch, or Paste the article text, or Type it myself. Fetch uses the free reader service r.jina.ai (JSON, markdown) - only the link leaves the device; untested against live sites from here. mrBlocks_ turns markdown/pasted text into blocks; MR_JUNK + rules strike out menus/breadcrumbs, link-only and image lines, हेही वाचा / share / follow / ads, tiny fragments; the review window lets you tap a line to keep/remove, and edit title / author (guessed from a लेखक: line) / source (MR_SITES map from the link) / date. Save inserts and opens the page. A refused site falls back to Paste with a message.
- Page (mrRender_): marathi wears the book page (isBk_; body fr-book + fr-mr; never split into sections). Head card with the maroon spine: eyebrow + source, title, लेखक, month · words · minutes · ↗ मूळ लेख, my take. The article in a 660px column (.mr-art): Noto Serif Devanagari 1.14rem / 1.95, justified, Tiro drop cap on the first paragraph, h3 subheads, maroon pull-quote blockquotes, hr as ✻ ✻ ✻; footer source + COPY KEPT ON date. Edit: title, tags, my take, Author / Source / Date / Link fields, then the normal editor for the article text. Focus and the designed Print work as on books.
- Fonts: Google Fonts link adds Tiro Devanagari Marathi and Noto Serif Devanagari 700.

**P1 (12 Nov 2026) · Book and podcast pages print as they look.** Print / PDF on a book or podcast page now calls bkPrint_(): leaves Edit, opens the long note, adds body.bk-print and runs window.print(); an @media print block shows only #frPage in normal flow, keeps all colours (print-color-adjust:exact), hides the top bar, footer buttons, jump buttons, Focus/Edit/★ and Margin quiz / Replay, and avoids splitting cards. afterprint puts the fold back. Other sections keep the plain text print. If colours drop out, tick Background graphics in the print box. No SQL.

**NP-N3 (12 Nov 2026) · Now Playing boxes are full-colour tiles.** Replaces LK-B4a's soft wash: each .lk-row is filled with its kind colour (--kc: teal music, plum podcast, rose audiobook, red e-book, navy other) fading lighter to the right, no border; white title, app/site in soft white, icon tile a white glass square, play/read pill white with kind-coloured text, tags white glass. Headings, kind chips and the Keep a link box unchanged. No SQL.

**PR-C2 (12 Nov 2026) · Podcast Replay now works like the book Margin quiz.** The host/guest bubbles (PR9, PR9-C, PR9-S3) are replaced: podcasts get the same fanned card stack, Reveal (or tap the card) and ‹ Back · count · Next › row as books, but each card is a Musings-style snip card (.rc-stack.sn - wash in the kind's ink, 1.5px border, faint leaf): kind + n OF m, the snip title, then its first point with 1-2 words blanked (title-only snips blank the title). Revealed words in the yellow highlighter. No SQL.

**BR1/PR9-R (12 Nov 2026) · Test me renamed.** The recall section is now called **Margin quiz** on book pages and **Replay** on podcast pages (heading only; behaviour unchanged). Earlier notes that say 'Test me' mean this section. No SQL.

**PR9-S3 (12 Nov 2026) · Podcast Test me: the answer is an indented reply.** The guest's bubble steps in 48px (30px on phone) with a curved line (::before) from the host's question, and the gap between them is 18px. No SQL.

**BR1/PR9-A (12 Nov 2026) · Test me buttons: Back left, Next right.** One row (.rc-ctl.lr): ‹ Back pill on the far left (an empty spacer on the first card, so Next never moves), the 'n OF m DONE' count in the middle, Next › / Reveal / Tap to fill on the far right. Books: the row spans the card width; podcasts: the 640px chat column. No SQL.

**PR9-C (12 Nov 2026) · Podcast Test me centred.** The host/guest bubbles sit in a 640px column centred in the section (bubbles fill it), and the buttons and the 'n OF m DONE' line are centred too, like the book card stack. No SQL.

**BR1/PR9-S (12 Nov 2026) · Shuffle button removed from Test me.** Cards are still dealt in a random order each visit; only the ⤨ Shuffle button is gone. Buttons are now just ‹ Back, Reveal / Tap to fill, Next ›. No SQL.

**BR1/PR9-N (12 Nov 2026) · Test me: just Back and Next.** Again and Got it are gone. After Reveal / Tap to fill there is only ‹ Back and Next ›; before it, ‹ Back (once past the first card), ⤨ Shuffle and Reveal. No score: the line under the card reads 'n OF m DONE', and the done screen says 'All N cards (snips) gone through' with ‹ Back and Start again. No SQL.

**BR1/PR9-B (12 Nov 2026) · ‹ Back in Test me.** A quiet ‹ Back button appears once you've moved on (also on the done screen). It steps to the previous card, shown answered, and undoes its Got it / Again (score and order restored from a history stack S.hist). Start again clears the history. No SQL.

**BR1 + PR9 (12 Nov 2026) · Test me - active recall at the end of book and podcast pages.** New last section (#bkS_rc, next roman numeral) on the reading page when there are 2+ highlights; hidden in Edit, shown in Focus. rcPick_ blanks 1-2 key words per line (longest / not in RC_STOP, deduped; salt changes with ⤨ Shuffle). Book (BR1): fanned stack of ruled index cards, top edge in the highlight's Musings ink, page ref + CARD n OF m; Reveal (or tap the card) shows the words in the yellow highlighter. Podcast (PR9): the host asks 'What did <guest first name> mean by "<snip title>"?', the guest's purple bubble (guest name, or THE EPISODE) holds the snip's first point with words missing; tap to fill. Both: ↺ Again (card goes to the back, not counted) / ✓ Got it; shuffled each visit; a done screen with the score and Start again. Nothing saved between visits. No SQL.

**BP-L3 (12 Nov 2026) · The reading page calls it The long note too.** The folded 'III Notes' section (#bkS_nt) is now the same bar as in Edit: no roman numeral, the accent dash, 'The long note · N WORDS · ▾ OPEN' (▴ FOLD when open), the text opening in a white box below. The jump button reads LONG NOTE. Same text as before, only the name and look changed. No SQL.

**BP-K2 + PD-S3 (12 Nov 2026) · The ★ line gets its own look on each page.** The centred ✦ line with rules above and below (.bk1 .hero) is replaced, and the ✦ marks are hidden on both. Book (K2): left-aligned book text with a yellow highlighter swipe behind it (inline gradient, box-decoration-break so each wrapped line gets its own swipe). Podcast (S3): a round purple mic beside the line in italics, with a fading dashed sound line underneath. Same in reading and edit mode; phone sizes scaled. No SQL.

**BP-B2 + PD-P4 (12 Nov 2026) · Book and podcast top cards get their own top.** The 4px coloured top line (shared with My Circle) is gone from .bk1 on both. Book: a 10px spine in the book's colour down the left (7px on phone) and fine page edges down the right (::after, repeating stripes). Podcast: the card wears headphones - a purple headband arching above it (::before) and two ear cups resting on the top edge (::after and .row1::before); card pushed down 40px (34px phone) to make room. Same in reading and edit mode. No SQL.

**BK-M2 (12 Nov 2026) · Book highlights hang like My Musings too.** Same journal as PD-M2 on book pages (reading and edit): the thread in the book's own colour (var(--bc)), a dot and a washed card per highlight, an open-book watermark instead of the leaf, the page ref in the card's ink. Books have no kinds, so the inks go in turn (BK_INK - rose, sage, sky, gold, plum, teal - the My Musings order). Focus keeps its plain column. No SQL.

**PD-M2 (12 Nov 2026) · Podcast snips hang like My Musings.** On a podcast page (reading and edit) the Highlights list (.thr.pd-mus) is a Musings journal: one purple thread down the left, a dot per snip, each snip a card washed from the top-left in its kind's ink with a 1.5px border in that ink and a faint leaf top-right. Ink by kind (PD_INK / pdInk_): Insight & Idea plum #96789e, Advice & Tip gold #a8935f, Anecdote & Story sage #6f9a86, Quote rose #c0707e, others sky #7086a8 - the My Musings shades. Numbered timeline dots hidden. Focus mode keeps its plain column (scoped body:not(.bk-focus)). Book pages unchanged. No SQL.

**BP-N2 + PD-Q1 (12 Nov 2026) · White pages, one colour.** Replaces BP-W1's blue/lavender boxes. Book and podcast pages: every section box and edit frame is white (#fff, border #e3e8f0); the I/II/III circles take the page accent (var(--bc)); section labels grey #8a97b3; the page is held to 880px (body.fr-book .fr-in) so the top card, facts and sections line up. R1's 680px inner text limit removed (text fills the box); Focus keeps its own 680px column. Podcasts: bkColFor_ returns #5b4a86 for every episode - list tiles, page tile, top bar, hero line and timeline are all Podcasts purple (no per-show colours). Books keep their cover colour (maroon fiction / teal non-fiction). No SQL.

**BP-R2b (12 Nov 2026) · Focus is per page, off by default.** Focus no longer carries over: every openReader() turns it off first (wrapper in the BP-R2 block), so each book or podcast opens in the normal view and Focus applies only to the page you tapped it on. The device memory (localStorage myday.bkFocus) is dropped and cleared. No SQL.

**BP-R1 + R2 (12 Nov 2026) · Book and podcast pages focused for reading.** R1 (always): section headings 1.45 → 1.08rem (phone 1rem), the I/II/III circle 28 → 22px, meta smaller; sections get more padding, text more line height (1.65–1.7) and a 680px line length. R2: a ◉ Focus button (#frFocus) in the page bar, books and podcasts only, hidden while editing. Focus (body.bk-focus) hides the top card, jump buttons and facts strip, shows just the title (#bkPage data-ft, podcast # stripped) and the sections as one 680px column - no boxes, no timeline dots, headings in small spaced capitals over a thin rule. (Was remembered on this device - see BP-R2b: now per page, off by default.) No SQL.

**BP-W1 (12 Nov 2026) · Book and podcast pages get their own section colour.** The numbered sections (.sec, reading) and the bracketed edit frames (.bkfr) were cream on both. Now book pages fade white → #edf2f9 (Bucket List blue, matching the Books cards) with border #dbe4f0; podcast pages fade white → #f1eef8 (soft lavender) with border #e2dcef. Scoped by body.fr-book:not(.fr-pod) / body.fr-pod. The edit frame's inner cream ring is dropped (box-shadow:none); the corner brackets stay. No watermark. No SQL.

**BK-6 · B1 + V3 (12 Nov 2026) · Books shelf cards: podcast height, Bucket List colour.** Desktop cover 72 × 108 (was 108 × 162) so a book card is the same height as a podcast card; cover text scaled down (title .66rem, 4 lines). Every card wears the Bucket List gradient - white fading to #edf2f9, grey hairline - on desktop and phone. New kind eyebrow above the title (.bb-k): FICTION / NON-FICTION / BOOK, in the book's colour (bkColFor_). Author line now grey; quote rule soft blue; tags white chips. Replaces BK-5's cover-colour glow. No SQL.

**PD-1 · A2 + B1 + C1 + D2 (11 Nov 2026) · Podcasts redesigned, with Snipd PDF import.**
- Shelf (renderPods_): episode cards like Books with a square show tile (colour fixed per show via bkCol_(show)); phone = compact rows with the show initial. Show chips (pdShow_) filter when there are 2+ shows. Quote line = ★ snip title → My take → first snip.
- Round + (D2): pdMenuOpen_ - From a highlights PDF / Type it myself. The foot door opens the same menu. Desktop: drag a PDF onto the Podcasts shelf (cover "Drop to import").
- Import (pdImport_/pdLines_/pdParse_): pdf.js 3.11.174 from cdnjs, loaded only on first import, reads the PDF in the browser. Tuned to Snipd's "Your snips for" email printed from Gmail: show / episode / guest / #no from the subject + the line after "Take 1min…", date from "25 October 2026", then KIND line / title / points (wrapped lines joined, split at sentence ends, hyphen breaks kept). Review window: edit show/episode/guest/#; each snip Keep / Takeaway / Skip, ☆ = top line; a repeated title starts as Skip. Same episode already on the shelf → "Add the N new" or a separate page. Scan / non-Snipd PDF → clear message.
- Storage (no SQL): title = episode + " #no"; type = show; category = guest; source_url = Listen link; learned_on = snip date; a snip is one Highlights line "[Insight] Title — point • point" (pdSnip_/pdSnipStr_), readable in .md export and print. Takeaway = "Title: points" in Takeaways.
- Page (C1): podcasts wear the book page (isBk_; fr-book + fr-pod). pdHead_ (square tile, "with Guest · ▶ Listen", ★ snip as hero), pdFacts_ (Show / Guest / Episode), pdHlSec_ (snip cards: kind, title, points). Edit: pdRenderEdit_ (Show with datalist, Guest, Link; "＋ Add a snip"; "⇪ Add more from a PDF" adds only snips not already on the page or in takeaways); pdItemOpen_ (kind pills, title, points one per line, ★).
- Add by hand (pdAddOpen_): show pills from shows used before or a new one, episode required, guest, ep #, link, tags; "Fill this from a PDF instead".

**BK-5 · S3 (11 Nov 2026) · Books shelf cards lighter + clean quote line.** Desktop .bb cards are white with a faint wash of the book's cover colour behind the cover (--bw = bkColFor_, 6% fading to white by 45%) and a soft grey border, replacing the cream gradient + gold border. Phone rows unchanged (already white). The quote line now comes from bkShelfLine_: ★ highlight, else My take (essence), else first highlight, else the start of the note - page refs stripped, wrapped in “ ”, cut at a word near 220 chars. Fixes the old run-together line ("Highlights★ …Notes1. …"). No SQL.

**BP-L2 (11 Nov 2026) · Long note folded on the reading page too.** A book with only a long note (no Highlights / Takeaways / Lived it) used to show the note open on the page. Now it shows the same bar - The long note · N WORDS · ▾ OPEN - at the end of #bkPage, and #frBody stays hidden (body class bk-rdfold) until you tap it; ▴ FOLD closes it. Refolds on every open/re-render. Skipped for document books (frHasDoc) and empty notes. No SQL.

**BP-L · L1 (11 Nov 2026) · The long note folded in edit mode.** When you tap Edit on a book, The long note card starts folded as one bar - The long note · N WORDS · ▾ OPEN (EMPTY · ▾ WRITE when blank). Tap it (or Enter/Space) to open the toolbar and editor, which also puts the cursor in it; ▴ FOLD folds it again. It stays open while you add highlights etc. in the same edit (bkLnOpen_ survives bkRenderEdit_ re-renders) and refolds each time Edit is switched on. Body class bk-lnfold, scoped to fr-book.fr-editing. Reading-mode Notes fold (BP-N) kept. No SQL.

**BP-N · N2 (11 Nov 2026) · Book page Notes folded by default.** In reading mode the Notes section (#bkS_nt) starts folded: just the bar - III Notes · N WORDS · ▾ SHOW. Tap the bar (or Enter/Space) to open, ▴ HIDE to fold. The NOTES jump button opens it before scrolling. Starts folded every time (not remembered). A book with only a note (no sections) shows it open as before; edit mode's "The long note" is unchanged. No SQL.

**BP-T · R (11 Nov 2026) · Book page buttons in the top bar, like My Circle.** On a book page, Delete / Edit / ★ move from beside the heading into the reader's top bar, right side (#frBarBtns, after the save note); History is not shown on book pages (versions are still recorded); Delete only appears while editing. On a phone the buttons are icons only and the save note hides. Other Library pages are unchanged - the openReader wrapper moves the three buttons into the bar for books and back into .fr-headbtns (in their old order, History still there) for everything else. No SQL.

**BP-C2 (11 Nov 2026) · Books the My Circle way: Add a book window, bracketed sections, The long note; kind sets the cover.** (1) + New book / + on the Books shelf opens "Add a book" (like Add someone): Title, Author, Kind (required - Non-fiction / Fiction; Save stays off until title and kind are set), Tag (with your existing book tags as one-tap chips), Came from. Save creates it and opens the page in Edit. (2) Kind is stored as a tag 'Non-fiction' / 'Fiction' (bkKind_; an older 'Non-Fiction'-style tag counts, so existing books tagged that way are non-fiction with no data change); kind tags are hidden from the plate and shelf chips (still in the tag filter). Cover colour follows the kind - teal #1f4e5f non-fiction, maroon #7a2e2e fiction; books with no kind keep the title-picked colour. The E1 colour dots and the user_prefs book_covers are gone (unused). (3) READ removed everywhere (window, eyebrow, facts); the eyebrow shows the kind. Facts strip: Author · Kind · Came from (in Edit: Author and Came from as underlined inputs, Kind as two pills). (4) Edit: Highlights / My takeaways / Lived it are cream boxes with corner brackets (.bkfr, My Circle's look) ending in a dashed "＋ Add a highlight / Add a takeaway / Add something I changed" (.bkadd); it - or tapping a line - opens a small window (#bkItemOv): the line (several lines add several), Page + "★ Make this the top line" for highlights, Done / Trying for Lived it, Delete when editing. The always-open add boxes of E1 are gone. The full editor is "The long note", a white card (.bklong + #frToolbar + #frBodyInp) with its own placeholder. Behind it still one note (bkEd_ / bkCompose_ as in E1). No SQL.

**BP-E1 (11 Nov 2026) · Writing a book page in place.** Found: in Edit a book fell back to the plain title + a form, and on a new book the note box was an empty, unmarked space with nothing saying where highlights go. Now Edit keeps the plate: title, author and MY TAKE are typed in place (dashed = editable; title saves on Done, author / take on leaving the field), tags have × and "+ tag", eight colour dots under the cover pick its colour (saved in user_prefs.prefs.book_covers, used on the shelf too; default stays the title-picked colour), READ (month) and CAME FROM sit in the facts strip. Then I Highlights, II My takeaways, III Lived it each list their items as editable lines with ×, plus "+ add …" (Enter adds and stays for the next; a pasted block of lines becomes one item per line); ☆ on a highlight makes it the top line (one at a time); Lived it lines have a ✓ DONE / ◷ TRYING switch. IV Notes is the full editor (#frBodyInp) for anything else. The old AUTHOR/TAGS form panel and the plain title are hidden on books. Behind it is still ONE note: on Edit the note is split (bkEditSplit_ → bkEd_ model + the rest in the editor); every save / history / version snapshot uses frNoteHtml_() which writes it back as <h3>Highlights</h3> <p>… / <h3>Takeaways</h3><ul> / <h3>Lived it</h3> <p>✓ … / <h3>Notes</h3> + the rest (bkCompose_); on Done (and before opening another page) the note is whole again. A note without sections round-trips unchanged and isn't re-saved. Trap: bold/colour inside a highlight, takeaway or Lived it line is kept as plain text once edited here. The book page no longer sticks to the top (.fr-sticky static), like the Learning Diary. No SQL.

**BP-H1 (11 Nov 2026) · A book's own page, the My Circle way.** Reading a book (body.fr-book, not editing) shows #bkPage instead of the plain heading: a plate like the person page - coloured top rule and underline in the book's cover colour (bkCol_), eyebrow MY LIBRARY · BOOKS · READ <month>, big title, tag chips, author, and the cover tilted in the corner where the ring stamp sits; the hero line (the ★ highlight, else the first) between ✦ marks with "IN <AUTHOR>'S WORDS · P. n"; MY TAKE IN ONE LINE (essence). Then section buttons with counts (jump), a facts strip of only what's filled (Author · Read · Came from), and numbered sections: I Highlights (numbered on a thread, page ref split off "— p. 34"), II My takeaways (in my words), III Lived it (✓ DONE / ◷ TRYING / NOTED cards - Rahul's name for "Put to use"), IV Notes (whatever isn't under those headings). The sections come from the note itself (bkParse_, display only): an H3 heading (the editor's H button) named Highlights / Takeaways / Lived it (also accepts Quotes, Lessons, Put to use, Applied, What I changed…) starts a section; each paragraph line or list item is one item. A note without those headings shows the plate + facts and the note as before. Edit panel adds READ (month → learned_on), CAME FROM (category), MY TAKE (essence) and a hint line; each saves at once. The wisdom "passage" box is hidden on books and its commit skips books (it would have overwritten MY TAKE on Done). openReader / setFrEditing are wrapped to re-draw the page. Trap: older book notes have no headings until you add them. No SQL.

**BK-4 (11 Nov 2026) · Books: C2 cards on desktop, K2 rows on a phone; author + tags can be edited again.** Found: a book page had no way to set tags (the tag chips only showed old tags) or change the author (r.type). Now, in Edit on a book page, a panel under the title (#bkPanel, body.fr-book.fr-editing) holds AUTHOR (saves on change / Enter) and TAGS (chips with ×, an add box - Enter, comma-split, duplicates dropped - and up to 12 of your other book tags as one-tap suggestions); every change saves at once. Shelf (renderBooks_): one list, ★ first then newest; no status, no years (Rahul: every book here is already read - the section is for highlights and learning). Desktop: a cream card (.bb) - a cloth cover in a colour fixed by the title (BK_PAL via bkCol_; title, gold line, author on it), title, author, the note's first ~260 characters as a gold-ruled italic quote, tags. Phone (≤640px): the same element becomes a white row - a 56px cover showing the title's first letter (bkIni_, skips The/A/An), title, author, two lines of the note, tags. Page Edit mode shows a pen on each card that opens the book straight in Edit. Trap: tall desktop cards - about three books per screen. No SQL (type and tags are existing columns).

**LK-I · A1 (11 Nov 2026) · Audiobooks' symbol is drawn: a book with headphones.** The 🎧 emoji greyed out and blurred on the plum tile (and differs per phone), so Audiobooks now uses a drawn white-line symbol (LK_ICON_AUDIOBOOK, inline SVG, stroke = currentColor): an open book under a headphone band with two ear cups. It shows on the row tiles (22px), the AUDIOBOOKS group heading, the kind chip and the KIND picker (1.05em, in the kind colour; white on a picked chip). Only Audiobooks changed - Music ♪, Podcasts 🎙, E-books 📖 and Other 🔗 are still emoji (offered to redraw all five in the same style; not taken yet). No SQL.

**LK-B4a (11 Nov 2026) · Now Playing boxes in My Mantras' soft inks.** Each link box (.lk-row) loses the white card + 4px left edge and takes the My Why card language: a wash of its kind's SOFT ink from the top-left fading to white by 62%, and a 1.5px outline of the same ink (40%), no shadow (a faint one on hover). Soft inks (LK_KINDS[k].kb, from M_SHADES): Music sage #5f938c, Podcasts plum #96789e, Audiobooks rose #c0707e, E-books gold #a8935f, Other sky #7086a8. Everything else keeps the FULL kind colour (--kc): group headings, icon tiles, PLAY / LISTEN / READ pills, kind chips (Rahul's call: soft boxes, strong headings and icons - B4a over B4). Trap: the outline and the icon beside it are related but not the same hue. No SQL.

**LK-C · P1 + LK-T2 · V1 (11 Nov 2026) · My Library: Links is now "Now Playing"; each section chip has its own colour; kinds above tags.** (1) Rename: the first shelf's chip reads **Now Playing** (was "Links") and SECTIONS['all-time'].lbl is 'Now Playing' (was 'My Favourite Links'); the key stays 'all-time', no data moves. (2) Like My Why's section bar, every Library chip wears its own colour - My Why's own tints: Now Playing teal #1f6a63, Books gold #8a6f2f, Podcasts lavender #5b4a86, मराठी rose #98455a, Movies/Live marker orange #b4541f, Music olive #63682f, Wisdom Library blue #2f5187, Learning Diary slate #4A5878, My Lenses charcoal #2b3242 - soft tint (--t-bg) at rest, solid with white label when on. This replaces LR-3's single Library blue on every chip. On Now Playing the "All" kind chip and the + take its teal. (3) V1: on Now Playing the big kind chips move above the tag row (render() moves .lk-kinds out of #rowsWrap to just before #tagsRow, clearing the last one first); the small tags sit under them, right-aligned; then "N LINKS +". Other shelves' tag rows unchanged. Trap: Now Playing's teal is close to the Music kind's teal - only the Music chip's icon carries it, so mild. No SQL.

**LK-S2 (11 Nov 2026) · Links: one kind choice + tags, in Keep a link and in edit (fixes the broken add).** Found: Keep a link saved type '' and nothing anywhere could set a type or tags, so every new link fell into "Other links" and the tag chips could never be fed (a gap older than LK-A). Now type and kind are ONE thing: both the Keep a link form and the ✎ inline edit (page Edit mode) show five chips - Music · Podcast · Audiobook · E-book · Other - and the chip tapped is saved as the type ('Music' / 'Podcast' / 'Audiobook' / 'E-book'; Other saves ''). Pasting a link pre-picks the chip ("✓ picked from the link - tap to change"): Spotify show/episode, Apple Podcasts → Podcast; Audible, Storytel, Kuku FM, Pocket FM → Audiobook; Kindle, Google Books, .pdf/.epub → E-book; Spotify, YouTube Music, JioSaavn, Gaana, Wynk, Apple Music, SoundCloud → Music; once you tap a chip, the link stops changing it. Keep a link opened from a kind filter starts on that kind. Optional tags line (comma-separated, duplicates dropped) in both forms. Old free-typed types keep working; editing pre-selects their chip and saving writes the clean word. The kind word on each card is gone (the group heading says it). The Music shelf's edit is untouched. Code: LK_SAVE, lkGuess_, lkPickerHtml_, lkWirePicker_, lkTags_, the isLk branch in _rowInlineEdit, the all-time branch in _openShelfDoor / _doorCreate. No SQL (type and tags are existing bookmarks columns).

**LK-A (11 Nov 2026) · My Library › Links: shelves by kind.** The Links shelf (key 'all-time', unchanged) now groups links under Music · Podcasts · Audiobooks · E-books (and "Other links" for anything else), two across on desktop, one on a phone. A row of kind chips with counts sits above (All · ♪ Music · 🎙 Podcasts · 🎧 Audiobooks · 📖 E-books) - tap one to show just that group; it works together with the tag chips and search. The kind is read from the type already typed on each link (music/song/playlist/album → Music; podcast/episode → Podcasts; audiobook → Audiobooks; e-book/kindle/book/pdf → E-books), so nothing to re-enter; each kind has ONE fixed colour (teal, purple, plum, red; navy for other) instead of the old colour-per-type-word. Each row: kind icon tile, title (2 lines max), kind word, the app name instead of the web address (Spotify, YouTube Music, Audible, Storytel, Kindle, JioSaavn, …; unknown sites show the address), up to 2 tags (hidden on a phone), ★ for favourites (they sit first in their group), and a ▶ PLAY / ▶ LISTEN / READ / OPEN pill. Tap anywhere opens the link; in page Edit mode the pen opens the same inline title/link editor as before, spanning the full width. Name of the shelf unchanged ("Links" / My Favourite Links) - On Rotation was suggested, not yet picked. Code: lkKindOf_, lkAppOf_, LK_KINDS, LK_ORDER, lkKind_ and the LK-A block in render_ (favourites.html); CSS .lk-*. No SQL.

**LD-P · A (11 Nov 2026) · Your own paragraph breaks in a learning heading.** In Edit on a Learning Diary page, Enter inside the heading starts a new paragraph (a small line under it says ENTER = NEW PARAGRAPH · TAP DONE TO SAVE); Done saves. Other Library pages keep Enter = finish the heading. The breaks are saved in the title as a newline (bookmarks.title, no schema change). Reading: your breaks win - each becomes a centred paragraph; a heading with no breaks of yours keeps LD-H2's automatic split (two sentences per paragraph over ~260 characters). Everywhere else (hub flashcards, diary list, today's three, search) the newline shows as a space, so it reads as one line as before; Download .md / Copy put the heading on one line; Print/PDF keeps the breaks. Saving keeps the breaks but tidies spaces and drops empty lines. Code: ldHeadText_ (reads the heading with its breaks - a typed newline, <br> or a new block all count), ldHeadFmt_, the Enter handler in the edit toggle, _frTitleCommit(raw, keepBreaks). No SQL.

**LD-H2 · B (11 Nov 2026) · A learning page's heading is R3's quote card, full width and centred.** On a Learning Diary page the head (eyebrow, heading, date/category pills, source line) sits in one full-width cream card (the hub's R3 quote card: cream wash, #efe6d2 border) with a gold “ centred at the top; everything centred like a page title; Delete / History / Edit / ★ move above the card, on the right (full row on a phone). The heading goes to weight 500 and balances its lines. Long headings: up to ~110 characters normal size, 110-260 medium (ln-m), over 260 reading size (ln-l); over 260 characters with 3+ sentences it shows as paragraphs of two sentences each (B, kept centred - Rahul's pick over a headline-plus-left-paragraphs C). Display only: the saved title stays one line; Edit turns it back into one plain line, sizes as you type, and the paragraphs come back on Done. A long heading with no full stops can't be split and stays one block. Code: ldHeadSize_ / ldHeadFmt_ in favourites.html (called from openReader, the edit toggle, and _frTitleCommit); CSS under body.fr-learning. Other Library pages unchanged. No SQL.

**LD-M1 (11 Nov 2026) · Learning Diary: today's three is the hub's hand of flashcards.** The diary's head now uses the same C1 design as the hub (HT-M1): three cards fanned, navy backs with a thin gold line, "Do you remember…" and the first three words (rest blurred); tap the front card to turn it into the cream quote card; ✓ I KNEW IT (was ✓ RECALLED; same count) ticks it, then after 650ms the next unmarked card is dealt forward; tap a side card to bring it forward; "N OF 3" in the header; Shuffle resets. Tapping the line on the turned card opens it in the Library reader (before, any tap on a card opened it - now it takes a turn first, on purpose). Code: ldTodaysHtml_ / ldTodaysWire_, ldFront_, ldOpen_ in favourites.html; CSS .ldh / .ldc (own names, so nothing clashes with the hub's .rhc); the old .ld-three / .ld-tr rules are gone. No SQL.

**HT-M1 (11 Nov 2026) · Hub "Today's three" is a hand of flashcards (C1).** Three cards fanned; backs are hub navy with a thin gold inner line, "Do you remember…", first three words, rest blurred. Tap the front card to turn it into the cream quote card (gold “ mark, line links to the diary, clamped to 5 lines). ✓ I KNEW IT marks it, shows it ticked, then after 650ms deals the next unrecalled card forward. Tap a side card to bring it forward. Header shows "N OF 3"; Shuffle resets front/turned state. Code: `paintRecall`, `recallFront_`, `recallOpen_` in index.html; CSS `.rhand` / `.rhc` (.p0/.p1/.p2, .fa back, .fb face, .done).

**AUD-2 (10 Nov 2026) · Old style rules removed; the checklist questions in My Why's export.** 1. 401 CSS rules in My Why's own styles that styled classes no longer used anywhere (old designs replaced over Oct–Nov: the earlier My Mind doors, timeline, knot rows, check layer and pickers; the hanging decision tags and old decision cards; the old Explore rows; the old person-page grid; mantra numbers, kind labels and filters; the old roadmap buttons, among others) are gone - about 42 KB lighter. A rule was removed only when none of its classes appears anywhere in why.html outside the styles, nor in attachments.js / stickies.js / note-editor.js / recall.js, nor could be built by joining text in code (e.g. 'c' + i); classes of the album, sticky-board and editor kits were left alone. The sealed Inner Life page was not touched. Checked by screenshots of 28 states on desktop and phone (every room, Edit, musings, knot page, closing window, person, decision, dream, place, roadmap, task) before and after: identical apart from the pulsing "you are here" rings, which differ between any two runs; all 18 check files pass. A first pass wrongly caught .mm2-hc.c0 (built as 'c' + i), seen in the screenshots and fixed before shipping. 2. My Why's own Export now adds decision-checklists.json: both question sets (your checklist and the ten questions). No SQL.

**AUD-1 (10 Nov 2026) · Full audit of My Why after the Inner Life merge.** Checked: no duplicate ids or functions in My Why or in the sealed Inner Life page; every element the code looks for exists; both pages' shared search (XS) blocks are identical; every room (9 My Why + 5 Inner Life) opens with no errors and no sideways scroll on desktop and phone; Inner Life ↔ My Why chips and Back work; all 18 check files pass. Fixed:
1. **The complete backup missed My Mind.** note-editor.js EXPORT_TABLES (the hub's "complete backup"), audit.html and restore.html never listed why_mind or why_place_visits, so My Mind's loops and the Explore List visits were not in the backup and could not be restored. Both added to all three (restore order: visits after places, mind after decisions); note-editor.js is now ?v=20261110a in why.html (both halves), index.html and favourites.html. restore.html labels updated (mantras & musings; Inner Life entries and whiteboard notes now read as My Why).
2. **My Why's own export lost which line is a musing.** mantras.json now carries id, kind, favourite and sort_order.
3. **A search hit on a musing opened on the Mantras side** of the switch (MT-D2). xsOpenWhy_ now sets the switch to the hit's side first (h_mantras checks both ways).
4. **A class clash from CL-M2:** the closing window's .mm-shint restyle also turned the desk's small "the one field the index asks for" hint into a blue box; now scoped to #mmSettleModal.
5. **The Inner Life workshop copy was stale** (_inner_life_source.html still had linen): re-extracted. Rule: after any edit inside the sealed block, run `python3 _build_iw_embed.py extract`; never `embed` from an old copy.
Noted, not changed: ~30 old CSS rules for classes no longer used (harmless); the search code is duplicated in both halves on purpose (must be kept identical); why_decision_points (your checklist questions) is in the complete backup but not in My Why's own zip. Upload: why.html, note-editor.js, index.html, favourites.html, audit.html, restore.html.

**H-MT (10 Nov 2026) · A check file for My Mantras & Musings.** New h_mantras.js (Playwright, 28 checks) re-tests the room after any change: the switch (Mantras by default, counts, remembered side), no fold, two-column mantras (one on a phone, no sideways scroll), each tile's own ink with rose first and the six-colour cycle, quote mark / bar / source, weight 500 on both lines, highlights and bold, the hidden pillar dots, one add row that follows the switch; musings with leaf, bar, own ink, an even border, upright 500 line, the whole page (incl. Inner Life bodies), no year, the thread dot; and Edit - folded cards, two columns kept, the wide handle and place number, a real mouse drag (6th mantra onto the 2nd tile lands 2nd) and the saved sort_order. The "config.js missing" / "IW_EMBED" page errors it logs are the stub page's, as in the other harnesses. With it, all 12 check files pass.

**DC-FIX (10 Nov 2026) · h_dcclean no longer goes stale.** Four checks in h_dcclean.js (the late leaf, the pending line, the late pill, the pending pill) failed only because their two test decisions had fixed dates (due 1 Sep, decide by 15 Dec) and the expected "9 WEEKS LATE" / "39 DAYS LEFT" drifted with the calendar. The test now sets those two dates relative to today (63 days ago, 39 days ahead), so the same wording is expected on any day. No app change; all 22 checks pass.

**TP-DB0 step E (10 Nov 2026) · The trip day-book backup is dropped.** iw_trip_daybook_backup (the locked copy kept by delete_trip_daybooks.sql on 7 Nov) was dropped by Rahul in the Supabase SQL editor (drop_daybook_backup.sql), and the check confirmed GONE. Step D (restore) is no longer possible; the old day books are gone for good.

**BK-B2 + C1 (10 Nov 2026) · My Bucket List: a tally line, and each lived dream's year.** C1: one slim white line opens the bucket list (.bp-tally, built in dcBucketHtml_ before the first group): the count at each stage - Lived, On the way, Making up my mind, Someday, Let go - each number in its stage's colour (green, violet, amber, blue, warm grey), labels in small mono capitals; hidden when there are no dreams. This brings back a count that BP-L1b (6 Nov) had removed; Rahul's call. B2: a lived dream's card carries its year (happened_on, else decided_on) as a large faint number behind the card (.bp-yr, 8% green, behind the words and stamp); on a phone it sits smaller at the top, beside LIVED <month>. Let go cards don't show it. No SQL.

**MT-C1 (10 Nov 2026) · Rose replaces linen.** The first of the six shades was a linen brown (#b08a76) that read muddy on the light wash; it is now a soft rose (#c0707e, w2 #fdfafb, bd #f1e1e4) in M_SHADES (mantras and musings in My Mantras & Musings) and in its mirror MUS_SHADES (the musings room in Inner Life). The cycle is now rose, sage, sky, gold, plum, teal. (Indigo, C3, was tried first the same evening and swapped for rose.) No SQL.

**MT-E2a + W500 (10 Nov 2026) · Easy moving in Edit; lighter lines.** In Edit every card folds to its line (meaning, source, note, bar, quote mark and leaf hide): mantras **keep their two columns** - order reads left to right, row by row - and musings become a short list on the thread. Each card gets a wide handle strip on the left (the grip, 34px, full height, touch-action none), its place number (.mt-pos), then pen and x on one line at the right. Dragging lifts the card (tilted, shadow, dashed outline in its own ink) and the others shift live; mtCardAt_(x, y, box) is now grid-aware (in the two-column grid a card is "before" the pointer when the pointer is above its row, or on its row and left of its middle; lists still go by height), and a card only moves within its own side's box. Both lines are **weight 500**: the mantra line (was 600) and the musing line (was italic 400, now upright 500). Checked with a real mouse drag (mantra 6 → 2nd; musing 4 → 2nd) and screenshots. No SQL.

**MT-S4a (10 Nov 2026) · Musings in their own colours, with a leaf.** Each musing now takes its own ink from the same six M_SHADES accents, in the order shown (--mti): the mantras' wash from the top-left corner (about 12%, fading to white), a clear **1.5px border in its colour** (about 45%), a short bar above the line (.mt-bar), its dot on the thread in that colour, and a faint **leaf** in the top-right corner (.mt-leaf, an inline SVG) where mantras have the quote mark. The violet left edge (B1) is gone. The whole page still shows, highlights as set. On a phone the leaf is smaller. No SQL.

**MT-I2b + MT-B1 + no fold (10 Nov 2026) · Each mantra its own; each musing in full.** Mantras (I2b): every tile has its own ink, taken in the order written from the six M_SHADES accents (linen, sage, sky, gold, plum, teal; --mti): a short bar above the line (.mt-bar), a large faint quote mark in the top-right corner (.mt-qm), the source in that ink, and a wash of it from the top-left corner (about 12%) fading to white by the middle, with a matching border. The line is lighter: weight 600 at 1.25rem (was 700 at 1.3rem). Musings (B1): white cards with a 4px grey-violet left edge, still on the thread; each shows **the whole page** - the line as its heading, then the full note with paragraphs, lists, bold, quotes, highlights and images (Inner Life musings now render their body with NoteEditor.sanitize; no two-line clamp), the box growing to fit. **No fold on either side**: everything shows by default ("N MORE" is gone). Trap: a reorder changes a mantra's ink, since the ink follows position. No SQL.

**MT-T1 (10 Nov 2026) · Mantras two across; musings on a thread.** Mantras: two tiles per row (.mt-tiles, one on a phone), the line at 1.3rem, the meaning at 0.95rem; the side folds after 8 (was 9). Musings: one grey-violet thread down the left (.mt-jl, a left rule) with a dot per musing (.mt-jr::before); each musing is its own white card, the line in italic (mantras stay bold upright), up to two lines of its note; no year or source shown, and your own drag order is kept. The musing side's heading count, "more" and add rows take the violet (#mantraList.mt-u). No SQL.

**MT-D2 (10 Nov 2026) · My Mantras & Musings: one switch, tiles and a journal.** The room (#mantraList, renderMantras) sits on the common My Why background with a **Mantras · Musings switch** (.mt-seg; olive when on Mantras, grey-violet on Musings; data-mmf "m"/"u", remembered in localStorage "mt_side", default Mantras); one side shows at a time, so musings are one tap away. A small heading row: "My Mantras · 10 · LINES I LIVE BY" / "My Musings · 9 · THINGS I'VE NOTICED" (.mt-hh). **Mantras** are white tiles, three across (one on a phone), olive top edge (.mt-tile): the line bold, the meaning in italic, the source in small caps. **Musings** are one white journal card (.mt-jl, rows .mt-jr): the line, two lines of its note (.mm-clamp), the year (or source) at the right, a gold ★ when starred; Inner Life musings still open in Inner Life. The editor's highlights, bold and coloured words show as written (mtRich / NoteEditor.sanitize, unchanged). Each side folds - 9 tiles, 6 musings - with "N MORE ▾" (.mt-more, mmMore_); Edit unfolds it (toggleEdit now re-renders the room) and puts tiles in one column for drag-reorder. The drag now moves a card within its own side's box. The numbers (01, 02…) and the kind label are gone; the filter's "All" is gone; one dashed add row ("+ a mantra… / + a musing… Enter saves it", the kind follows the switch); the "+ New mantra" box is hidden for good (#mantraAdd stays in the DOM as the old drag anchor). The pillar dots and "Tap a why for its roadmap" are hidden on this room (showSection). Checked by screenshot (both sides, desktop, phone, Edit). No SQL.

**CL-M2 fix (10 Nov 2026) · A class name clash.** The closing window's button class .mm-sbtn was already the desk card's button row, so the row under every desk question turned into a navy bar. The window now uses .mm-setbtn, and its headings use .mm-seth (.mm-sh was the desk answer's own class). The desk row is back to white. No SQL.

**CL-M2 + CL-T2 (10 Nov 2026) · Closing a loop: three quiet screens, and the ring closes.** M2, the closing window (#mmSettleModal), is now three plain white screens with dots on top (.mm-sdots). Screen 1 asks "How did it end?" (the knot's line beneath) with the endings as **rubber stamps** in two columns (.mm-ostamp), each in the ink it carries in Closed loops (MM_OUT_INK, green when it has none) and faint until tapped; its meaning (MM_OUT_MEAN) is the hover title; the Plan / Decision hint shows beneath (.mm-shint). Screen 2 asks "What actually happened?" ("One line is enough.", #fMmLine now a textarea) with "What helped · optional" as small pills (.mm-hpill, green when picked, "+ add"). Screen 3 asks "Next time, tell yourself…" (#fMmLesson, a textarea) with "Closed today, 10 Nov · change" and the green **Close this loop** button (#mmSettleSave). On screens 2 and 3 the stamp you pressed sits tilted in the top corner (#mmSetPicked, #mmSetPicked3); tapping it goes back to screen 1 with the ending still chosen. New: #mmSetStep3, #mmSetNext2, #mmSetBack3. The old row list, the ticked help rows, the notebook boxes and the serif headings (.mm-orow, .mm-hrow, .mm-shand, .mm-sh3, .mm-spicked) are gone. T2, a closed knot's heading: the ring is full and green with a tick and "CLOSED" (no stamp, #mmStamp stays hidden); the footer has the ending as a chip in its ink (#mmOut, the label alone), "5 weeks · closed 2 Apr 2026" (opened date on hover) and a quiet "↺ reopen" (#mmReopenLink → mmReopen_). Under it, the record is one white strip of three (.mm-rec): What happened · What helped (gold pills) · Next time (in hand); one column on a phone. The gold "What helped" note in the heading and the foot's helped chips are hidden. The foot line reads "✓ Closed · <ending> · <date>"; "Settled without the desk" → "Closed without the desk". h_mind, h_audit and h_folds updated. No SQL.

**KH-R1 + R2 (10 Nov 2026) · The ring shows its count; no Close in the top bar.** R1: on the knot page only, the ring carries "2/6" in its middle (.mm-kringw b): desk stops written out of the desk's stops (both desks if there's a second door). Rahul's call, over AU-E's "no counts" rule; Open loops keeps the ring without a number. Not shown when living with it (∞) or settled. R2: "✓ Close this loop" is gone from the top bar (#mmCloseTop removed with its CSS and listener); closing stays at the foot of the page. h_mind and h_audit updated. No SQL.

**KH-H1a (10 Nov 2026) · The knot page heading, like the form's card.** The heading (#mmPage .pp-pghead) now reads: the door tag(s) (.mm-ktag, a second door in its own colour, the pillar as small text) → ✓ "Right now I <MM_SAY>" (#mmPageRn, "and I…" for a second door) → P3's dashed thread (.mm-kthr) → your line (#mmPageT, 1.75rem / 2.125rem short). At the right, the loop's ring (mmRing_, no count, per AU-E) with FIRING, or ∞ + QUIET when living with it; a settled knot shows the SETTLED stamp there instead. Under a dashed rule, one footer strip: left, the NEXT chip in navy with the date folded in (#mmNext; WAS DUE in rose when past; graphite "sitting with it" on Loss), the KNOW BY chip, or on a settled knot "How it ended · <outcome>" (#mmOut, MM_OUT_INK); right, the age (#mmPageM, opened date on hover; "opened … · settled N days later" when settled), "◐ living with it" / "back to open" as quiet links (#mmJourney), and "been here before ›" (#mmBeen), which unfolds the echo + last lessons in place (#mmEcho .shut, mmBeenOpen_, reset on each open). "✓ Close this loop" sits in the top bar (#mmCloseTop → openMmSettle_), hidden when settled or living with it. Gone: the rubber stamp on open knots, the letter seal (#mmSeal), the gold NEXT BY band (#mmBand), the 88px bar (.mm-sig), the pill journey row, the two meta lines. The progress dashes (#mmProg) moved from the heading to the top of the body. h_mind, h_audit and h_time updated; h_audit's stale checks from before MM-C3 / F2 (the record's "living with it" shelf, the Settled fold, the one-screen K1 form) were replaced or removed, so it now runs to ALL PASS. No SQL.

**MM cleanup (9 Nov 2026) · Work example, no AUM, pop-up code gone.** (5) Anxiety's examples now follow a work worry, "the client review on the 20th", in place of the health scare: the line box, the default example, and the six desk questions. (6) Insecurity's AUM examples are gone, replaced by a school friend who "seems further ahead in everything" (both sides, to a friend, and the line: "His race, not mine."). (7) The door pop-up is removed entirely: its markup (#mmDoorModal), doorPanel, mmOpenDoor_ / mmCloseDoor_, their history and Escape handlers, and the .mm-dpop styles. Sentences open the form (D1). No SQL.

**D1 (9 Nov 2026) · A sentence always opens the form.** Tapping a sentence in the room no longer opens the door pop-up. It goes straight to step 1 of the form with that door ticked. If a chosen door already has a loop open, a soft "ALREADY OPEN HERE · <title> · OPEN IT ›" line appears under the sentences (#mmKAlready, up to three); Open it closes the form and opens that loop's page. Nothing about closed loops is shown on the tap. The pop-up code (mmOpenDoor_, doorPanel) is kept but no longer reached from the room. No SQL.

**P3 + E2 (9 Nov 2026) · A breath, and Delete beside Save.** P3: on step 2, a dashed thread drops from your tick and ends in a small dot just above the question band (.mm2-kthread), giving a moment's space before you answer. E2: when changing a knot, the footer is ‹ Back alone on the left, then **Delete** (a red outline button) and **Save** on the right. Delete still asks before it removes anything. No SQL.

**N1 (9 Nov 2026) · Dark question band, the door's name, no market examples.** The question band on step 2 is back to a solid fill in the door's colour, keeping W4's softer words and "A name or a word is enough.". With one door chosen, its name (ANXIETY, CHALLENGE…) shows as a dark tag at the top of the card (.mm2-kdoor); with two doors there's no tag. Every market example in My Mind is replaced with a health scare (the scan on Friday): the Anxiety line-box example, the default example, and the first worked example on each of Anxiety's six desk questions. Test fixtures still use "Market down 5%" as sample data; that's not shown in the app. No SQL.

**W4 (9 Nov 2026) · Softer questions on a lighter band.** Each door's question on step 2 is reworded to sound like a friend asking (MM_ASK): "What's the worry, in your own words?", "What brought this feeling on?", "What's on your plate right now?", "Which two things are pulling at you?", "What seems to be in the way?", "What are you working towards?", "Who is it with, and what's it about?", "Who or what are you missing?", "How would you describe it, roughly?". A quiet second line under each says "A name or a word is enough.". The header band is now a soft tint of the door's colour with the words in that colour, instead of a solid block, so Loss and Not sure no longer read as black. No SQL.

**Q3 (9 Nov 2026) · The question is the box's header.** On step 2, the door's question ("What made you feel not enough?") is no longer a small caps label. It's a filled band in the door's colour with a "?" disc, joined to the top of the white line box, so the question and your answer read as one piece. CSS only. No SQL.

**C1 (9 Nov 2026) · Step 2 card reads as the whole sentence.** The card's first line is now a tick (a circle in the door's colour with a white ✓, the same mark as step 1) and the full sentence: "Right now I *am stuck behind something*", with "Right now I" in quiet ink and your words in the door's colour. A second door continues underneath with a smaller tick in its own colour: "and I *keep fearing something bad will happen*" · DROP. No SQL.

**T1 + S2 (9 Nov 2026) · The tick, and a calmer step 2.** T1: a chosen sentence on step 1 is filled in with a white ✓ where its dot was (.mm2-tk), and the second one adds a small 2. Coming from the room via "+ Open a new loop here", the door is already ticked. S2: step 2 drops the title, the italic line, the step label and "one line is enough"; the progress bar already says step 2. One soft card in the main door's colour (#mmKCard) holds your sentence (CHANGE), a second one beneath ("and … · DROP"), the door's question and the line in a white box. "+ Step · + Pillar · + Both" share one row below it (+ Both only while one door is chosen; it goes back to step 1). No SQL.

**MM-F2 + H2 + G2 (9 Nov 2026) · "Something's on my mind" in two steps.** The form (#mmKnotModal) is now two steps, with a progress bar and a × to close at the top. **Step 1, "Right now I…":** the room's own sentences (MM_SAY) in the two halves, with "feel off and can't say why" in the fog panel. Tapped sentences fill with their colour and carry 1 and 2 (a third tap swaps the 2; the main door stays). The H2 tray beside **Next ›** shows what Next will carry, plus a dashed "＋ second, if it's both" slot; Next is grey until one is chosen. From a door pop-up's "+ Open a new loop here", step 1 opens with that door already chosen. **Step 2:** the chosen sentences as chips (CHANGE goes back to step 1, DROP removes the second, "＋ It's both" goes back), then one big serif line headed by the main door's own question (MM_ASK) with its example (MM_EG); then "+ A next step / + A pillar", ‹ Back and **Open the loop**. Editing a knot's head opens on step 2. The help line stays on both steps. **G2 fog:** "can't tell which" sits in a misty panel with "That's a door too. You can name it later.", in the room and in the form (mmFogHtml_). The knot saves exactly as before. No SQL.

**MM-C3 (9 Nov 2026) · My Mind, new look: "Right now I…", Open loops, Closed loops.** The nine door cards became nine sentences under "Right now I…" (MM_SAY), in two soft halves: "inside me" (lavender) and "out in the world" (sage), with "feel off and can't say why" (Not sure) beneath. Each sentence is still its door: data-mmdoor, the same pop-up, and a count badge, or ∞ for living with it. They sit with Open loops on one panel (.mm2-room) over a faint neuron web (.mm2-net). Open now → **Open loops** (#mmLoops, mmLoopCard_): a ring per knot that fills with the knot's own path (the answered desk stops, the same dashes as the knot page, never a count), its leading tip glowing; "FEARING · FIRING" (MM_ING); the step as a chip (rose when missing or past due); age pill (rose after a week with no step); living-with-it knots are "quiet" (∞, dimmed). The P4 proof moves below, under "You've been here before": dots for this year's settled knots by door (12 then +N); the never-happened bar from 3 anxieties; what helps with counts and a bar, under the green "✦ WHAT HELPS YOU MOST" label. Settled → **Closed loops** on the same panel and web: white rows with door orbs and outcome stamps (MM_OUT_INK); this year open, earlier years fold to one line (mmYrOpen_). The door pop-up is titled in your own words ("I keep fearing…"), shows "N FIRING · N CLOSED", and lists its knots as loops. Two boxes appear once the door has closed loops: "At this door, before" (an outcome bar) and "Last time you told yourself" (mmLessons_). The button is the house blue pill. The knot page, desk, check, settle and help line are unchanged. Tests h_mind, h_audit, h_folds, h_time and h_dilemma are updated. No SQL.

**CL-M1b + CL-D1 (8 Nov 2026) · Moments and How to deal get the form.** M1: Important moments show as the timeline in both reading and Edit, with no input boxes and no ×. Tapping a moment, or "＋ Add a moment" (Edit only), opens the shared form (#pnOv, mode 'mom'): what happened, and when (day, month, year; only the year is needed). `y` is saved as 'YYYY', 'YYYY-MM' or 'YYYY-MM-DD' (moIso_ and moShow_ now read 'YYYY-MM' too). Nothing is added until Save, so empty rows can't happen. Moments are re-sorted newest first on save, and each gets an `id` when first drawn. D1: the green DO and red DON'T boxes now show in Edit too. Tap a line to open the form (mode 'deal': Do or Don't in one tap, a few words, an optional Why saved as `why` and shown as a tooltip, Delete); a ＋ at the foot of each box adds a line (Edit only), and Enter saves. The Works / Avoid input rows are gone. Timeline lines use :first/last/only-of-type, so the add row no longer stretches the line. No SQL.

**CL-T3 (8 Nov 2026) · One way to add in the three houses.** The "＋ Add" button in the headings of Direct advice, My indirect learning and Important moments is gone, in reading and in Edit. Each list ends with a dashed row instead, shown in Edit only: "＋ Add their words", "＋ Add a lesson" and the new "＋ Add a moment" (it adds a moment row the same way as before). No SQL.

**CL-T2 (8 Nov 2026) · No blank moment while reading.** Tapping ＋ Add in Important moments makes an empty row, and if you left it empty it used to show while reading as "set date" with a ✦ orb. Now a moment with no words never shows while reading and does not count toward the section's number, and Done removes any blank moment from the saved data. No SQL.

**CL-T1 (8 Nov 2026) · My Circle page: people, who-they-are entry, Edit-only add buttons, heading symbols.** (1) Their people rows: name first, relation pill after. (2) The person form takes a full date of birth (day, month select, year); only the year is required, and `b` is saved as 'YYYY', 'YYYY-MM' or 'YYYY-MM-DD'. Old year-only entries are untouched. The age counts whether the birthday has passed (pplAge_), and a 🎂 "turns N on 14 Mar" note shows when the birthday is within 30 days (pplBdaySoon_). The "Or age" box is gone. (3) Traits / Behaviours / Biases: chip rows in both reading and Edit. Tap a chip to open the shared form (#pnOv, mode 'who': kind chips, a few words, where I saw it, when, Delete); a ＋ chip on each row adds one (Edit only); Enter saves. The old three-column input table is gone. DO / DON'T are unchanged. (4) ＋ Add on Direct advice, My indirect learning and Important moments shows in Edit only, all three alike (filled). Tapping a quote or lesson still opens its form while reading. (5) Each pop-up heading carries its button's symbol: 🧭, 👪, the Priorities squares, 💬; "Recent conversation" is renamed "Conversations". No SQL.

**CL-E1 (8 Nov 2026) · Direct advice & My indirect learning: a small form, not a table.** "＋ Add" in each house header now shows in reading mode too, and opens a form (#pnOv, styled like Their people). Tap any quote or lesson, in reading or Edit, to open the same form filled in. Advice: their words, About (one tap on a topic used before, or "+ new"), month + year (defaults to today), "✦ Make this their line" (one pin per person), Delete. Learning: the lesson, what happened (optional, saved as `seen`), month + year, Delete. A dashed "＋ Add their words" / "＋ Add a lesson" row ends each list. The old inline add lines and edit rows are gone from these two houses; the numbered orbs now show in Edit too. Data shapes unchanged. No SQL.

**THEIR PEOPLE: YOUR OWN ORDER (CL-O1)** (8 Nov 2026, why.html + h_persona.js, no SQL). In Edit, each person row in the Their people box gets small ▲▼ buttons (.pp-mv, data-pplmv="id:±1"; the first ▲ and last ▼ of a group are disabled); a tap swaps them within their group (Family or Others) and renumbers that whole group (x.o = 10, 20, 30…, saved in the same page JSON); the tap never opens the form. Sorting: the default order (Family: partner, children, parents, siblings; Others: A-Z) is applied, then anyone with an o is placed by it (people without one follow). Reading shows no arrows. With no pins, the button's three first names follow the same order. h_persona: arrows on every row, ▲ moves Sunita above Anaya without opening the form, order saved and kept after Done. h_persona, h_circle, h_whyme pass.

**PERSON PAGE: THEIR PEOPLE REDESIGNED - FAMILY / OTHERS + A FORM (CL-PPL, L2 + R1)** (8 Nov 2026, why.html + h_persona.js, no SQL; pData.people unchanged: n, r, b, note, pin, past, pastOn). The Their people pop-up shows two groups, each headed by a filled chip - FAMILY · n (terracotta) and OTHERS · n (blue). Family = a relation matching PPL_FAMW (husband/wife/partner/spouse, son/daughter/child, mother/father/parent, brother/sister, in-law, grand-, cousin, uncle, aunt, nephew, niece, and Marathi/Hindi words: chacha, mama, kaka, mausi, atya, bua, vahini, bhabhi, dada, nana, aaji, ajoba...), ordered partner, children, parents, siblings, rest; Others by name. Each person is a white row: initial in the relation's colour, the relation as a soft pill BEFORE the name, pin mark, age (from the born year), their line, IN MY CIRCLE link when a same-name page exists, chevron. In memory stays one quiet line (relation first), each name tappable. Entry is no longer a table, in reading or Edit: "+ Add someone" (row at the end, or the box's Add) and a tap on any person open a small form (#pplOv, above the pop-up): name, relation as one tap on a chip (Husband, Wife, Son, Daughter, Mother, Father, Brother, Sister, Friend, Colleague) or "+ other" with a typed word, born year OR age (either fills the other; age is saved as the year), one line, "📌 Show on the button", "✦ In memory" (+ year), Delete (confirm) when changing, Cancel / Save (Enter saves, Esc or a tap outside cancels). Chip relations are saved lower-case and shown capitalised. The old Edit table (.tp-ed) and the add line are gone from this box. h_persona's Their people and pin checks rewritten for the form. Checked: desktop, phone, the form adding and changing; h_persona, h_circle, h_whyme, h_stay pass.

**PERSON PAGE: WHO THEY ARE & HOW TO DEAL IN ONE BOX (CL-W1 + C3 + T3, read fix)** (8 Nov 2026, why.html + h_persona.js, no SQL; data unchanged - pData.who and pData.deal stay separate). The How to deal panel and button are gone (#pBtnDeal kept hidden for old code); the Who they are box (pop-up) is now "Who they are & how to deal" with, in order: #pWhoRd my read (now ALWAYS shown at the top while reading - it used to be hidden there because the heading shows it, which looked like a bug once the box became a pop-up over the heading; in Edit it is the one-line input as before), #pDeal (moved into the box) and #pWho. Reading mode: C3 - Works / Avoid as a green "✓ DO" box and a red "✗ DON'T" box side by side (stacked on phone); T3 - Traits, Behaviours, Biases as one row each, name on the left in its colour, notes as soft chips (seen detail small inside; up to 8 then "+ n more"); empty groups and boxes say "nothing yet". Edit mode keeps the old Works/Avoid rows and three-column groups with their add lines. The button reads "Who they are & how to deal" with the three group dots and ✓n ✗n; the box count covers both halves. Adding a deal note opens this box. h_persona updated (deal opens inside the Who box; count on the merged button; T3 rows). Checked: reading (desktop, phone), Edit, an empty person; h_persona, h_circle, h_whyme, h_stay pass.

**PERSON PAGE: THE FIVE BOXES OPEN AS A POP-UP (CL-M1)** (8 Nov 2026, why.html + h_persona.js, no SQL). Who they are, Their people, Priorities, Conversations and How to deal (.p-pan) now open as a centred pop-up (fixed, max 640px wide, 80vh with its own scroll, 18px radius, deep shadow) over a dim (#pPanBg) instead of inside the page; the page behind no longer moves. The top bar (Back, History, Edit) stays above the dim and usable. Close: the box's CLOSE, its own button again, a tap on the dim, Esc, or the phone's Back - opening pushes one history step ({ppan:1}) and pPanClose_() steps back; closePerson closes it too. Anything typed in an add line but not yet added is committed before the pop-up closes (pCommitPending_), so a tap outside never loses words. Opening a person from Their people opens their page as before. h_persona: buttons are pressed through el(..).click() and a tap outside is a click on the dim (the box now covers the page behind, as intended). Tested: open, dim tap, Back, Esc, CLOSE; screenshots desktop and phone; h_persona, h_circle, h_whyme, h_mind, h_stay pass.

**PERSON PAGE: THEIR LINE AS A CENTRED MOTTO (CL-S4)** (8 Nov 2026, why.html only, no SQL). Replaces CL-Q1's quote marks: the pinned line (#pQuote .p-hq) is centred between two fading ring-colour hairlines (60% wide, 80% on phone), still bold upright serif in the ring colour but smaller (1.35rem, 1.15rem on phone, was 1.7 / 1.3), with a small pale star on each side instead of quote marks; the IN THEIR WORDS label sits centred under it. Checked by screenshot; h_persona, h_circle pass.

**PERSON PAGE: LEARNING ON A LINE + MOMENTS AS A TIMELINE (CL-L1 + CL-M1 + P1)** (8 Nov 2026, why.html only, no SQL). Indirect learning's count is just the number now. Reading mode only (body:not(.p-editing)): L1 - #pLrn uses the same numbered shaded orbs on a fading ring-colour line as Direct advice, each lesson's month (.k) under it (flex column-reverse); M1 - #pMoments is a timeline: date (right-aligned, 120px) · a small star orb on a 2px ring-colour line (::before / ::after, the line trimmed at the first and last moment, none for a single one) · the moment; P1 on phones (<=640px): the line and orbs down the left edge, the date above the moment at full width. Edit mode keeps the plain rows (date picker, remove ×, add line). Checked by screenshot (desktop, phone, Edit); h_persona, h_circle, h_whyme, h_stay pass.

**PERSON PAGE: THEIR LINE'S QUOTE MARKS + ADVICE ON A LINE (CL-Q1 + CL-L2)** (8 Nov 2026, why.html only, no SQL). Q1: the pinned line's opening mark no longer sits on its own row above it (that left a gap); both marks now sit right against the words, text-sized, in a pale ring shade (q::before / q::after). L2: in reading mode, Direct advice sits on a line like My Why Pillars - numbered shaded orbs (1, 2, 3 = order on the page, oldest first, pinned last) joined by a 3px line in the ring colour that fades downward; no line when there is only one; Edit mode keeps its plain rows. Indirect learning and Important moments now show only their count (the "from them, about me" and "that made us" notes are gone). Checked by screenshot (reading and Edit); h_persona, h_circle, h_whyme pass.

**PERSON PAGE: THEIR LINE (CL-A1) + KUNDLI HOUSES (CL-K1)** (8 Nov 2026, why.html + h_persona.js, no SQL). A1: the pinned advice (#pQuote .p-hq) is the person's line - moved above "My read of them" (flex order 3), upright, bold serif 1.7rem (1.3rem on phone) in the ring colour, with a large pale opening quote mark and no closing mark; its label now reads IN THEIR WORDS · ON <about> · <date>. "My read of them" stays italic (Rahul's voice). K1: Direct advice, Indirect learning and Important moments (#psAdv, #psLrn, #psMom) read like houses in a kundli - a cream (#fffdf8) panel with a fine double border (#d9c9a3 + inset outline) and ring-colour corner marks (eight gradient layers), a terracotta numbered seal I / II / III before the title (replacing the small dash), the count with what the house holds ("3 QUOTES · THEIR WORDS TO ME", "· FROM THEM, ABOUT ME", "· THAT MADE US"), and items on dotted dividers; advice is upright everywhere now. Titles unchanged. Facts and the long note keep the R3 white cards. h_persona's H1 now checks the new rule (advice upright; the pinned line upright, bold and larger) instead of "styled exactly alike". Checked by screenshot (desktop, phone, Edit with the add lines); h_persona, h_circle, h_whyme, h_stay, h_audit pass.

**PERSON PAGE EASIER TO READ (CL-R3)** (8 Nov 2026, why.html only, no SQL). Measured before: labels 9-10px light grey, section buttons 10px, note 12.5px. Now (all scoped #personWin): labels 11-12px in #5d6880, section buttons 13px with more padding, the note 16px, my read 21px, advice quotes 21px, learning/facts 19.5px, moments 18px, section titles 28px, all in darker inks (#1f2a44 / #16213a). The key facts row and every section (.ps: advice, learning, moments, long note, and the panels' sections) sit on white cards (border #dfe5ee, a 3px ring-colour line on top, 14px radius, soft shadow) on the ring-wash page. Moments: a read-only .mo-tr line that wraps is shown when reading; the one-line .mo-t input only in Edit (it used to cut long moments off on a phone); typing updates the read line too. Checked by screenshot (desktop, phone, Edit); h_circle, h_persona, h_whyme, h_stay pass.

**PERSON PAGE: STAMP NAME ONLY + PAGE IN THE RING'S WASH (CL-X1 + CL-G2)** (8 Nov 2026, why.html only, no SQL). The ring stamp #pStamp now shows only the ring's name (the range and the "SINCE <year>" line are gone). #personWin's background is the ring wash mixed 55% with #fbfcfe (half strength), so the whole page follows the ring colour while the white top bar, section buttons and plate top stay crisp. Checked by screenshot (Close desktop, Confidants phone); h_circle and h_persona pass.

**MY CIRCLE PERSON PAGE AS A PLATE (CL-P2)** (8 Nov 2026, why.html only, no SQL). The person page heading (.phero) is now a plate like Decisions / Trips: a 4px rule in the ring colour on top (--p-acc), a white-to-ring-wash card with a soft ring-colour border, the eyebrow "MY CIRCLE · <ring> (<range>) · <rhythm>" in the ring colour (the rhythm turns red when overdue, from the existing pRhythm .over test), the name in the bold serif at 2.7rem (2rem on phone), an 88x6 colour bar, the note line, "My read of them" as the quote under a dashed rule, the pinned advice under it with a ring-colour edge, then the photo (PH-ALL), all in that order (flex order on .pb). A rubber ring stamp #pStamp sits top right (CLOSE / CONFIDANTS / ACTIVE CIRCLE / NEAR COMMUNITY / OUTER COMMUNITY / WIDER WORLD + range + "SINCE <year>" when a 4-digit year appears in the "How we met" fact); on phone it sits centred above the eyebrow. The ring and rhythm pills (#pBand, #pRhythm) and the round letter avatar (#pAvatar) are hidden (kept in the DOM for the code that paints them). The five section buttons (.p-btns) moved out of the plate, just under it; their clicks are delegated on #personWin so nothing else changed. The facts row and every section below are unchanged. Checked by screenshot: Close with photo (desktop, phone), Confidants overdue with no photo, Active Circle on phone, Edit mode (Mark as rising, Edit details, the add-photo box); h_circle, h_persona, h_whyme, h_stay, h_audit pass.

**MY CIRCLE CARD BORDERS (CL-B1)** (8 Nov 2026, why.html only, no SQL). .crow's edge is now a 1.5px border in a soft shade of its ring's colour (--cacc mixed 40% with white), replacing CL-K1's faint grey edge; the white-fading card from CL-K1 stays. Checked by screenshot; h_circle passes.

**MY CIRCLE CARDS IN THE HOUSE STYLE (CL-K1)** (8 Nov 2026, why.html only, no SQL). .crow is now a white card fading to a faint touch of its ring's colour at the bottom (linear-gradient 180deg: #fff to 45%, then --cw2 mixed 70% with white), with the light-grey #e3e8f0 border and a softer shadow, like My Bucket List and My Explore List. The ring colours stay in the avatar, the small ring label on each card, the ring header, its bar and the seats. Person page, Rising strip, tag chips and Edit mode unchanged. Checked by screenshot (desktop and phone); h_circle passes.

**MY CIRCLE: SEATS ON CONFIDANTS AND ACTIVE CIRCLE (CL-U4)** (8 Nov 2026, why.html only, no SQL). Today's cards are unchanged. My Confidants (10) and My Active Circle (15) show one dot per seat (.cl-seats; filled = taken; over the limit adds a red +N) instead of the thin bar. Close keeps its bar (Rahul's choice); Near and Outer Community keep the bar; The Wider World stays bare. Off while a tag filter is on (the header then counts filtered people). Phone: the seats drop to their own line under the ring name (.bhead.seated). The letter folds (CL-F2 / U3) were built the same day and then cancelled by Rahul before upload; this build starts again from the pre-fold file, so no fold code remains. Tested with 117 sample people: no folds, seats 10/2 and 15/2, Close bar intact, desktop and phone; circle harnesses pass.

**CLEAN ADDRESSES EVERYWHERE IN MY WHY (IW-S5: A1 + R1)** (8 Nov 2026, why.html only, no SQL; the sealed Inner Life copy re-made). A1: Inner Life rooms show why.html?sec=diary | timeline | trips | writings | wip (SEC_OF / VIEW_OF in the host) instead of ?iw=%3Fview%3D...; an open entry never puts its id in the address (it shows its room). The frame's render() calls parent.iwHere_(activeView), which rewrites the pushed entry's address and state as you switch rooms inside. iwOpen_ now shows and pushes BEFORE asking the frame, so the room can write the address. Landing on ?sec=<inner room> or an old ?iw= link opens it (state {iw, land:1}); leaving a landed Inner Life no longer steps Back out of the app (it replaces instead). The five Inner Life chips (in My Why and in the frame) now link to the clean address, and both click routers take it. R1: showSection() writes why.html?sec=<room> with replaceState (never push, so Back is unchanged) once window.__iwReady is set by the host (after the landing was read) and never while Inner Life is open. Two knock-ons fixed: ?sec=x&open=id reads open BEFORE showSection rewrites the address; the ?sec=priority morning-band scroll is now one-shot on the landing (window.__whyLand), not on every later visit to My Priority. Tested with the frame live: My Why rooms write their address with no new Back step; Diary -> trips inside -> Back returns to the room before with its address; an entry opened by search shows ?sec=diary only; landing on ?sec=trips / ?sec=timeline / an old ?iw= link opens the right room, and leaving it stays in the app; ?sec=decisions&open=d3 still opens that decision; and the IW-1, IW-2, IW-S4 and autosave runs again.

**INNER LIFE'S SEARCH INTO MY WHY IS INSTANT (IW-S4)** (8 Nov 2026, why.html only, no SQL; the sealed Inner Life copy unchanged). iwLeave_ now reads the whole why.html?query: ?sec=<room> clicks My Why's chip as before; ?sec=<room>&open=<id> (a search result from inside Inner Life) calls xsOpenWhy_(sec, id, true), the same opener the ?open landing uses; ?rm=<id> (a pillar's roadmap) calls openRoadmap(id). Anything else still loads as a page. The pending action after Back is now a function (pendChip -> act). Tested with the frame live: a frame link to why.html?sec=decisions&open=d3 opens that decision with no reload, a frame link to why.html?rm=w1 opens that roadmap with no reload, and the IW-1 / IW-2 runs again. Closes item 1 of IW-AUDIT's known differences.

**AUDIT OF THE INNER LIFE MOVE (IW-AUDIT)** (8 Nov 2026, no file changes). Data: no table, column or row was touched by IW-1..IW-S3, so nothing was lost. Code: the diff from the last standalone introspection.html (pre IW-1) to the sealed copy is only the IW changes: the location reads/writes routed through iwQ_/iwGoto_/iwReload_, the new-address links, the iwGo_ + link router, and the app-lock step-aside. No feature code was removed. Live checks with the frame (Playwright, stubbed Supabase): diary page edit autosaves to iw_entries ("Saved"); leaving to a My Why room 150 ms after typing still saves (the hidden frame keeps its timer) and coming back closes the page; a new trip by the pop-up inserts; download links are not swallowed by the router; the hub link and a frame search result into a My Why page are handed to My Why; My Why's lock button covers the frame and the frame has none; print is the frame's own. Known differences (not losses): (1) a frame search result that opens a My Why item (why.html?sec=x&open=id) or a pillar roadmap (?rm=) reloads My Why instead of switching instantly (a later tidy-up can route them); (2) the browser tab reads "My Why" in Inner Life; (3) Inner Life warms up on every My Why visit (an extra iw_entries + wip_notes read); (4) typing then leaving the app within ~0.7 s can drop those last keystrokes - the same as before the move. Precautions given to Rahul: confirm the live why.html is the IW-S1 version (tap My Diary: the address shows ?iw=), hard refresh on EVERY device (an old cached why.html would point at the deleted introspection.html), attach why.html for any future Inner Life change, keep the GitHub history.

**introspection.html DELETED (IW-S3)** (8 Nov 2026): Rahul chose to delete the forwarder now rather than wait a month; the 8 Dec reminder was cancelled. Old bookmarks or home-screen icons to introspection.html now show "page not found" - open My Why instead. Inner Life's only source is the sealed #iwSrc block in why.html (_build_iw_embed.py extract / embed).

**index.html NO LONGER NAMES introspection.html (IW-S2)** (8 Nov 2026, index.html only, no SQL): removed ROOMS.introspection and the dead #cardIntro href line (the card went in M3). Nothing in the app names the old file now. introspection.html was then deleted the same day (IW-S3).

**NOTHING IN THE APP POINTS AT introspection.html ANY MORE (IW-S1)** (8 Nov 2026, why.html only, no SQL). Every Inner Life link now carries the new address why.html?iw=<what> (?iw=%3Fview%3D<room> or ?iw= + encoded '?open=<id>'): My Why's five Inner Life chips, My Why search results into Inner Life, the musing fallback in My Mantras & Musings, and inside the frame its own chips and its search results. My Why's capture listener and the frame's link listener both take the new address (and still the old one), so a tap stays instant. Long-press "open in new tab" or a tap while the page is still loading now goes straight to why.html?iw=..., which opens the same place. Left on purpose: index.html's ROOMS.introspection (unused since M3: it only fed the removed #cardIntro) and introspection.html itself, kept as the forwarder for old bookmarks and home-screen icons. Rahul's plan: keep it about a month, then delete it from GitHub once his old bookmarks are gone. Tested: the IW-1 and IW-2 runs with the new links (all five chips, open a page by the new address, Back, musing close), and a frame chip that keeps the frame in place.

**INNER LIFE MOVES INTO MY WHY, ROUND 3 OF 3: introspection.html BECOMES A FORWARDER (IW-3)** (8 Nov 2026, why.html + introspection.html, no SQL). introspection.html is now a tiny page that sends old links and bookmarks into My Why: ?open=<id> -> why.html?iw=?open=<id>; ?view=diary|experience|trip|writing|wip -> why.html?iw=?view=<room>; ?view=introspection -> why.html?sec=mantra; anything else -> the Diary. location.replace, so Back never bounces. THE SOURCE OF INNER LIFE NOW LIVES ONLY INSIDE why.html (the sealed #iwSrc block; its comment in why.html says so). _build_iw_embed.py (workshop tool, never uploaded): "extract" writes _inner_life_source.html out of why.html (do this first in any new session), edit that file, then "embed" puts it back (it checks the round trip is exact). h_diary.js now reads _inner_life_source.html. The embedded copy still holds its standalone-mode code paths (IW_EMBED false); they are never used now and are harmless. Tested: the forwarder's six URL cases, a landing on why.html?iw=?open=<id> (right room, page open), and the IW-2 door checks. Harnesses as before (h_dcclean.js's 4 date checks fail the same on the old file). The move is complete.

**INNER LIFE MOVES INTO MY WHY, ROUND 2 OF 3: EVERY DOOR (IW-2)** (8 Nov 2026, why.html only, no SQL; introspection.html unchanged since IW-1, the copy inside why.html re-made and identical). IW_ROUTED is now all five Inner Life rooms (diary, experience, trip, writing, wip), and routed() also takes any ?open=<id>, so these open inside My Why with no reload: the five chips, My Why search results that point into Inner Life (their <a href="introspection.html?..."> is caught by the capture listener), and a musing's full note from My Mantras & Musings (the mo click calls iwOpen_('?open=<id>'), with a fallback to the old link if the host is missing). Closing a musing's page goes back to My Mantras & Musings by its chip, as before. index.html, daily.html and the other pages never link to introspection.html any more (the Home row went in M3), so nothing else needed changing. Tested in Playwright with the frame live: each of the five chips opens inside and Back closes it, a search-style ?open= link opens the right room and page and closing the page stays in the room, a musing opens and its close lands on My Mantras & Musings, and the IW-1 checks again. Harnesses as IW-1 (h_dcclean.js's 4 date checks still fail the same on the old file). NEXT: round 3 turns introspection.html into a forwarder (old bookmarks and links -> why.html?iw=...), once Rahul has lived with round 2.

**INNER LIFE MOVES INTO MY WHY, ROUND 1 OF 3: THE SEALED ROOM + MY WRITINGS (IW-1, K2)** (8 Nov 2026, why.html + introspection.html, no SQL). Also settled on 8 Nov: N1 (the New dream button stays teal, the My Bucket List chip's colour, same rule as My Decisions' blue); 284 old mock files and the scratch _visc.html cleared from the folder (roadmap-*.html kept); delete_trip_daybooks.sql run by Rahul. HOW (and why this way): introspection.html is NOT pasted into why.html's code. 142 class names (.card, .pill, .modal, .hidden...), 30 element ids (app, toast, authOverlay, m3nav...), 9 function names (el, toast, boot, openModal...) and 4 top-level variables (supa, userId...) are shared, and both use body classes, so a straight merge would break rooms in both directions. Instead why.html carries a COPY of introspection.html in a sealed block, <script type="text/plain" id="iwSrc"> (escaped: every "<" of <script, </script and <!-- is written "<@", undone at run time), and runs it in its own frame (#iwHost > iframe srcdoc, same origin, so the sign-in, PIN, localStorage and Supabase session are shared; its own Supabase client is the same as having two tabs open, which the library already coordinates). Nothing can collide. The frame is warmed up quietly 2.5 s after My Why loads, so a tap opens it at once. why.html side: iwOpen_(qs) shows it (html.iw-on locks My Why's scroll) and pushes ?iw=<qs> so the phone's Back closes it and a refresh reopens it; iwLeave_(url) takes a link from inside: why.html?sec=<room> clicks My Why's own chip with no reload, anything else loads as before; a capture listener routes introspection.html links whose view is in IW_ROUTED. ROUND 1: IW_ROUTED = ['writing'] - only the My Writings chip opens in here; Diary, Life Timeline, Trips, the WIP desk, search results, the Home row, the musing links from My Mantras & Musings and old ?open= links still load introspection.html. (Once inside, the other Inner Life chips switch rooms inside the frame - it is one engine.) introspection.html side, all guarded by window.IW_EMBED (set only by the frame), so the standalone page is unchanged: iwQ_() replaces location.search, iwGoto_() replaces every location.href/replace, iwReload_() for sign-out, window.iwGo_(qs) switches room/opens a page, a click listener hands leaving links to My Why, the app-lock IIFE steps aside (My Why's lock, z-index above the frame, covers it), and activity inside pings My Why's auto-lock (a 'scroll' event at most every 5 s) so it never locks while you write. MAINTENANCE RULE: introspection.html stays the source. After ANY change to it, run _build_iw_embed.py (workshop tool, not uploaded) to refresh the copy inside why.html, and upload BOTH files. Harnesses now skip text/plain scripts. Tested in Playwright with the frame live: preload, the Writings chip, open and close a page, leave to Dreams by its chip, Back from Writings, the Diary chip inside the frame, a refresh on ?iw=, the auto-lock ping, desktop and phone. All harnesses pass except h_dcclean.js's 4 date checks, which fail the same on the pre-build file (date drift in the test, not this build). NEXT: round 2 routes every Inner Life door (the other chips, search, Home, musing links, ?open=); round 3 turns introspection.html into a tiny forwarder to why.html?iw=...

**MY TRIPS: THE KEPT DAY BOOKS ARE DELETED (TP-DB0)** (7 Nov 2026, delete_trip_daybooks.sql, no app change): the day book left the trip page earlier today; its data still sat in iw_entries.days. The SQL lists what goes (STEP A), copies every day book into iw_trip_daybook_backup (RLS on, no policies: invisible to the app) and sets days = null on trip rows, all in one transaction (STEP B), checks 0 left (STEP C), and keeps a commented restore (STEP D) and a commented drop of the copy for later (STEP E). Nothing else on a trip is touched. The app already handles days = null (tripBook_ starts an empty book). Side effect: a trip with no story now shows "Nothing written yet", which it hid before only because it had a day book. The day-book code (tripRenderDays_ and the rest) is still in introspection.html, unused; it can go in a later tidy-up.

**A PHOTO IN EVERY HEADING + A QUIET WRITTEN LINE (PH-ALL: B + P2 + W1)** (7 Nov 2026, why.html + introspection.html, no SQL, attachments.js unchanged): the trip / lived-dream heading photo (the album's cover photo, the same frame with CHANGE · FILL/FIT · SIZE · CAPTION · REMOVE in Edit, tap to centre in Edit, full screen otherwise) now sits in the heading of Life Timeline chapters, My Diary and My Writings pages (introspection.html, tpPaintCover_ called from the experience and diary/writing branches of openReader; room 'iw'), every My Bucket List stage and every My Decision (why.html: a fixed slot #dcHSlot plus the add box #dcHPh under .dc-sig in .dc-hl; dmPlacePoster_ uses the lived slot #dmCvSlot when it exists (#dcWin.dm-livedslot then hides #dcHPh), otherwise #dcHSlot; dcPaintFlow_ now ends with dmPlacePoster_; an existing decision photo moves up from below the plate on its own; the old empty frame "+ ADD THE PICTURE" is hidden in the heading), and My Circle person pages (#pCover after #pRead, pPaintCover_ / pCoverSet_ / pPaintFit_, room 'circle'). B: with no photo, the "Add a photo from it" box shows ONLY in Edit (.tp-cover.tp-empty, #dcWin.dc-editing.dm-nocover .dm-ph, .p-cover.p-empty); this also changes trips and lived dreams, which showed the box always. A photo once added shows in both modes. P2: on a person page the same photo also fills the round avatar (.pav.has-pic via --pav-img; the letter shows again when the photo is removed); the empty box there reads "Add a photo of you two". W1: Inner Life pages show "Written D · edited D" as a tiny faint mono line while reading (.rd-wq); the date box (the re-dating control) and the edited line show only in Edit (.rd-wed) - so re-dating a diary entry now needs Edit first. Phone: tpWiden_() stretches the photo across the plate once it sits below the right-hand stamp (not on the diary, whose stamp is on the left); guarded for no matchMedia. Remove now asks "Remove the picture from this page?". Harnesses all pass (h_diary.js caught a slip in the build); rendered at 1100 and 390 for chapter, diary, writing, Someday / On the way / Lived dreams, a decision and a person, in reading and Edit.

**39 days left** · 1 of 2 answered". Decided: "Decided 12 Oct · took my time". Past decisions: stamp + stars + the line looking back only (no "Looking back" label, no decided line).
- X1: a decided decision has no DECIDED stamp; it wears a calendar leaf (dcLeaf_): month band, the day big, and a foot "● 4 MONTHS TO GO" (violet) or "● 9 WEEKS LATE" (amber #B0721A). No date: "TO HAPPEN BY / ? / NO DATE YET".
- Countdown words (dcSpan_/dcLeft_): days under 31, weeks under 70 days, months under two years, then years. dcFmtS_ gives "12 Oct" (year only when not this year).
- The small line is written in sentence case and shown in capitals on desktop by CSS (text-transform), plain on phone.
- Y1 (phone): no chevrons, plain small grey line, stamp/leaf beside the title and a touch smaller (stamp 76px, leaf 78px).
- M1 (phone, decision pages only, not dreams): no D seal, no date band, no head stars; small stamp in the top-right corner; the date is one pill under the title (#dcCd with class m1): "DECIDE BY … · 39 DAYS LEFT", "● BY … · IN 4 MONTHS", amber "WAS DUE … · 9 WEEKS LATE". A thinking-it-through page's top line keeps only "1 / 2 ANSWERED" (.m1x hides the stage). Desktop page unchanged. Star caption wraps under the stars on phone.
- Harness: h_dcclean.js.

## DC-V1 · One flow, one set of words for decisions (6 Nov 2026)
- A decision's page walks the dream flow's pattern in its own words (dcPaintFlow_): Thinking it through → Decided → It happened; exit Walked away. Step line with YOU ARE HERE / IN PROGRESS and the ripple, one question card, tiny ways back, all without Edit. Colours as before: gold, amethyst, sea glass, rose.
- Thinking it through: "Have you decided?" → "Yes, I've decided" (How did you decide? I took my time / I went with my gut - required; Decided on; To happen by, optional). Tiny: Walk away from it (confirm).
- Decided: "Did it happen?" → "✦ It happened" (the date form; the page stays open to rate). Slipped date: "It was due …" + Pick a new date. Tiny: Change my mind — back to thinking it through · Walk away from it.
- It happened: stars (rate in place, DC_RATE_CAP; 1 = "wrong call, and I know it") and the line on the plate; tiny Change the line · Undo. Walked away: "Walking away is also a decision.", a line about why, tiny Bring it back.
- Walked away has one meaning: walked away from the question. The stamp loses "DIDN'T WORK OUT"; a decision that went badly is It happened with low stars. "How did you decide?" no longer offers Cancelled (Edit details keeps "I walked away" for corrections).
- Words everywhere: eyebrows (THINKING IT THROUGH · n / N ANSWERED; DECIDED <date> · TOOK MY TIME; IT HAPPENED <date>; WALKED AWAY <date>), stamps (THINKING IT THROUGH, DECIDED <date>, ✦ IT HAPPENED <date>, WALKED AWAY), list, exports (dcSummary_), Edit details, prompts and toasts. dcVerdictLong_ now returns Took my time / Went with my gut / Walked away. "Verdict", "sealed", "living it", "finalized" are gone from what you read.
- Saved data unchanged; no SQL. The old "How was it decided?" box (#dcDecideModal) stays in the file, unused.
- Trap: decisions marked walked away to mean "it failed" now read as walked away from the question; move them to It happened with a low rating if that was the meaning.

## DA · My Decisions audit fixes (6 Nov 2026)
1-2. Copy / Download .md / Print use dcSummary_: "Pending · decide by …", "Work in progress · Finalized with care · … · to happen by …", "Walked away · …", "Finalized with … · happened …" (+ stars, + the line).
3-4. Edit details on a work-in-progress decision shows Finalized on and How (no Happened, no Cancelled); the date label follows the stage (Decide by / To happen by / Target date (was)).
5. The "new points joined your checklist" banner shows only on a pending decision.
6. Remove prompt for an in-progress decision: "It is decided and in progress; its answers and story go with it."
9. Eyebrows drop "DECISION ·" (dreams keep their own).
11. "It happened…" opens a small date form (#dcHapModal) instead of a browser prompt.
12. A lived decision rates in place (stars under the stamp, no Edit) and asks for its line in place when there is none.
13. One Edit per page (the bottom toolbar's Edit hidden everywhere).
- Harness: h_decfix.js. Still to mock: one flow and one vocabulary for decisions (items 7, 8, 10, 14).

## BP-T1 · One button forward; the ways back are tiny (6 Nov 2026)
- Making up my mind: one button "Yes, I'm doing it"; tiny links "Not now — back to someday" · "Let it go". Line: "Say yes and pick when it will happen."
- On the way: "✦ It happened!" (plus "Pick a new month" when it slipped); tiny links "Change of plan — back to making up my mind" · "Let it go". Someday is unchanged.
- The question array carries the tiny links as q[3], drawn in .dm-undo like Undo on a lived dream.
- Trap: Let it go is hard to find on purpose; tiny links are small to tap on a phone.

## BP-L1b · "The lineup" heading removed (6 Nov 2026)
- The bucket list opens straight on its first group label (ON THE WAY · n …); no "The lineup" heading and no total count. Group labels keep their counts; Lived and Let go keep their headings.
- Trap: Lived now reads as the only heading on the page.

## BP-A + D · A photo prompt on lived dreams; a nudge when a dream slips (6 Nov 2026)
- A: a lived dream with no photo shows a dashed tile on the plate, "Add a photo from it", opening the photo picker (MyAlbum.pickCover) without Edit. Shown only once the cover has loaded and there is none (#dcWin.dm-nocover).
- D: an On the way dream whose to-happen-by month is before this month (dmLate_) has an amber pill WAS DUE <Month Year> in the list and on its page, and its page asks "It was due <Month Year>. Did it happen, or does it need a new date?" with "✦ It happened!", "Pick a new month" (a month form, saves target_on) and Let it go.
- Held: B (Lived by year), C (tally).
- Trap: the photo tile shows on every old lived dream without a picture; amber is close to the Making up my mind colour.

## BP-AU · Bucket list audit: decision words out (6 Nov 2026)
1. Dream page bar reads MY BUCKET LIST (#dcBarRoom).
2. The "new points have joined your checklist" banner never shows on a dream.
3. Remove button: "Remove this dream".
4. Remove prompt: "Remove "…"? Its story, photo and notes go with it — forever."
5. Copy / Download .md: dmSummary_ - "On the way · to happen by January 2027 · decided August 2026 · took my time", "Lived …", "Let go …"; the line looking back as a quote; no checklist.
6. Print / PDF: the same summary; no checklist heading.
7. New dream form: subtitle "something you want to live, one day"; no questions/preparation choice (dreams are made with no checklist, qset prep); stamp preview A DREAM · SOMEDAY in sky blue; month picker (saved as the 1st); toast "Added — someday".
8. Stars under the stamp in Edit: toast "Rated".
9. A lived dream with no lived date reads LIVED <decided month> (list and page), never "DECIDED · NOT YET LIVED".
10. On the way page stamp shows the to-happen month (road when undated), matching the list.
11. One Edit on a dream page: the bottom toolbar's Edit is hidden (#dcWin.dm-page).
12. An old checklist on a dream shows only in Edit.
- Held for later: a photo prompt on lived dreams, years on Lived cards, room counts, a "was due" nudge.
- Trap: dreams made with questions before today keep them, visible only in Edit.

## BP-G2p · A let-go dream's page, on the plate (6 Nov 2026)
- The white "You let this one go." box is gone. Under the dashed line on the stone-grey plate: "Walking away is also a choice." in italics, an optional line about why (rating_note, the same field as a lived dream's line), then tiny grey links: "Add a line about why" / "Change the line", "Bring it back as a dream".
- Bringing it back clears that line, so it never turns into a line looking back.
- Trap: a tiny "Bring it back" is easy to miss - on purpose, for something you chose to leave.

## BP-N1 · Looking back sits on the heading, no box, no heading (6 Nov 2026)
- On a lived dream the rating is no longer a white card: under a faint dashed line on the plate (.dm-lb) come the stars with their caption, the line in italics, then tiny grey links: "Change the line" / "Add a line looking back", then "Undo — it hasn't happened yet". No heading.
- A star tap now saves at once (same star clears). The line opens an input with Save / Cancel. Stars under the stamp still show once rated.
- Trap: with no heading, the caption ("tap a star") is the only hint of what the stars are for.

## BP-R2 · Rate a lived dream in its card; tiny Undo; ✎ icon (6 Nov 2026)
- A lived dream's question card now asks "How was it?": five big stars (tap again to clear) with a dream caption (DM_RATE_CAP: I wish I hadn't … One of the best things I've done) and "A line looking back", then Save - no Edit mode. Once rated it shows the stars (a tap re-rates at once) and the line in italics with "change". Saves satisfaction and rating_note.
- The stars also show under the stamp, only once rated (#dcHeadStars, read-only look, dream caption). The old epigraph line under the name is hidden on dreams; the "NOT YET LIVED" pill too (the eyebrow says it).
- "Undo — it hasn't happened yet" is tiny pale mono capitals at the card's bottom right, darker on hover.
- "Edit name & dates" is now a round ✎ icon (title + aria-label keep the words).
- Trap: a tiny Undo and a lone ✎ are easy to miss; a stray star tap re-rates.

## BP-Q1 · "Edit name & dates" opens as a pop-up (6 Nov 2026)
- The dream's edit form now opens in a centred pop-up (#dmEditModal, the app's modal-overlay) instead of under the question card: "Edit this dream", the stage underneath, only that stage's fields, Save / Cancel; a tap outside closes it. Built by dmEditHtml_; its buttons share dmClick_ with the flow. Top line in the dream's stage colour.
- Trap: the pop-up hides the step line while editing (fine for names and dates).

## BP-E1 · A dream edits its name and dates beside its name (6 Nov 2026)
- A "✎ Edit name & dates" button (#dmPen) sits beside a dream's name, always, no Edit mode. It opens "Edit this dream" under the question card (dmSheet_ 'edit') with only this stage's fields: Someday → planned for; Making up my mind → decide by; On the way → to happen by, decided in, how I decided; Lived → lived in, decided in, how I decided; Let go → let go in. Months save as the 1st; an empty name saves nothing.
- The decisions box ("Edit details — name, dates, verdict" / "Edit this decision") no longer shows on dream pages (.dm-off). The top Edit stays for the story and the photo. My Decisions unchanged.
- Fix: "I took my time" now saves made = 'thoughtful' (the value My Decisions uses); dmHow_ reads both 'thoughtful' and the earlier 'care'.
- Trap: a pen beside every dream's name adds a little to a heading that was just cleaned up.

## BP-O2 + A4 + E2 · The lineup in groups; decided dreams first and alive (6 Nov 2026)
- O2: The lineup shows three groups under quiet labels in their stage's colour (.bp-sub): ON THE WAY · n, then MAKING UP MY MIND · n, then SOMEDAY · n. Inside each, soonest date first, undated last. Empty groups show no label; the count beside The lineup is the total.
- A4: a decided dream's pill carries a small white dot that blinks gently (bpLive, 1.4s; still under reduce-motion).
- E2: in the list, an On the way card's top line is just ON THE WAY and its stamp shows the month it should happen (the road symbol when undated); the pill says TO HAPPEN BY … or NO DATE YET. The decided date stays on the dream's own page.
- Trap: a soon decide-by now sits second, below decided dreams a year away (on purpose); the list no longer shows how long ago a dream was decided.

## BP-G2 + P1 · Let go gets its own section; one colour per stage (6 Nov 2026)
- G2: "Lived" holds only dreams that came true; dreams let go sit in their own small "Let go" section at the very bottom (.bp-gone, cards at 85% opacity, grey heading), shown only when there is one.
- P1 "dawn to harvest": Someday sky blue #3D6A99, Making up my mind amber #B0721A, On the way violet #5b4a86 (unchanged), Lived green #2E7A4E, Let go stone grey #7A6F68 - on the cards (.bp-card), the dream page plate (.dc-plate.bp), its stamp, pill and step line (INK in dcDreamMarks_). My Decisions keeps its own colours.
- Trap: five colours on one list; the light card papers and a grey Let go keep it calm. The amber sits close to the gold used elsewhere (mantra stars, the yellow pillar).

## BP-F2 · A dream's flow: Someday → Making up my mind → On the way → Lived (6 Nov 2026)
- On a dream's page the old three-part strip (A DREAM AHEAD · NEEDS DECIDING · I HAVE DECIDED…, two parts Edit-only) is replaced by dmPaintFlow_: a step line and one question card. Decisions keep their own strip and form.
- Step line: passed steps filled with a tick; the current one is a bigger filled circle with a soft ring, its name bold, a tag (YOU ARE HERE; IN PROGRESS on On the way) and a ripple every 2s (B1; still under reduce-motion). Lived wears a flag (S1), grey until reached, lit with no tag once lived.
- Question card per stage, all without Edit: Someday → "Start making up my mind" (form: decide-by month, optional) / "Yes, I'm doing it"; Making up my mind → Yes / "Not now — back to someday" / Let it go; On the way → "✦ It happened!" (form: month) / "Change of plan" / Let it go; Lived → Undo; Let go → "Bring it back as a dream". Let it go asks once.
- "Yes, I'm doing it" form: I took my time / I went with my gut (optional; made care/quick/null) + when it will happen (month, optional). decided_on = today. Months save as the 1st (YYYY-MM-01). No more "verdict" words on dreams.
- Words: NEEDS DECIDING → MAKING UP MY MIND (stamp MAKING UP / month / MY MIND); the someday stamp says SOMEDAY; ON THE WAY eyebrows show TOOK MY TIME / WITH MY GUT instead of "Finalized with…"; the "· 0 / 0 PREPARED" tail is gone when a dream has no questions; the gold date band is hidden on dream plates (the pill carries the date).
- Saves to the same fields as before (status, pending, made, decided_on, target_on, happened_on). Harness: h_dreamflow.js.
- Trap: one date field (target_on) holds planned-for, decide-by and to-happen-by in turn, so each stage's form replaces it. Firefox desktop has no month picker; it shows a text box and wants 2027-05.

## BP-L1 · Bucket list: "Still dreaming" becomes "The lineup" (6 Nov 2026)
- The first section heading reads The lineup; the count and "Lived" below are unchanged.
- Trap: undated dreams sit last, as if last in line.

## BP-W1 · Bucket list: a decided dream is ON THE WAY (6 Nov 2026)
- A dream that is decided but not yet lived (status wip) no longer says "LIVING IT" (the My Decisions word). Card: ON THE WAY · DECIDED <Month Year>, stamp ON THE / <Mon 'YY> / WAY; the dream's page: ON THE WAY · <verdict> · DECIDED <Month Year>. Colour and the TO HAPPEN BY pill unchanged.
- My Decisions keeps LIVING IT, on purpose: the two rooms use different words for the same stage.

## PL-I1 + K3 · Index shows status only; the pillar page goes quiet (6 Nov 2026)
- I1: the "N in focus" count is gone from the index footer; just the status dot and its words. (pFocusN_ stays in the file, unused.)
- K3: on the pillar page, colour lives only in the heading block (top line, plate, orb, pill, arrow, status). Current focus, the long game and Park sit on plain #f3f5f9 panels with no borders, top lines or piles; headings dark #182233; badges grey; long-game circles grey. Current focus circles keep the pillar's colour. Scoped with #roadmapWin, so it supersedes the M1/S1 colour rules there without deleting them.
- Trap: below the heading every pillar page now looks the same, and the coloured pile (S1) no longer shows; the badge count is the only sign of what waits inside a closed box.

## PL-Z1 · Pillars index about 30% bigger (6 Nov 2026)
- Orb 64 → 84px (P-code 1.6rem), spine line 3px; Heading pill 0.92rem; answer 1.55rem; footer 0.92rem; rows 24-26px apart. Phone: orb 64px, answer 1.22rem, and the "N in focus" count always takes its own line.
- Trap: about four pillars fit on a laptop screen now instead of five, so the lower priorities need a scroll.

## PL-Y2 + PC-A · Pillars index in the page's voice, and codes become P1, P2… (6 Nov 2026)
- Y2: the spine and orbs stay; each pillar now shows its Heading as a filled pill in its colour (+ the side word), the In a line as the answer after a → in the pillar's colour, and one quiet footer: status dot + words, and "N in focus" from the roadmap. The map icon is gone: the whole row opens the pillar (not while editing).
- A: a pillar's code is its priority, pCode_(p) = 'P' + its place in the list, worked out on every draw and never stored. Shown on the index orbs, the pillar page orb (#rmSeal), exports, print and file names. The old typed letters stay in the code column untouched (also exported as code, beside a new priority field), so this can be undone.
- The Edit form's Code box is now read-only (#mCodeRo) with a one-line hint; a new pillar shows the next P-number and saves code ''. Validation now asks for a heading or an in-a-line.
- movePillar rewrites sort_order 0..n-1 to every row that differs, so ties or gaps from older moves heal; loadPillars breaks sort_order ties by id. Harness: h_pcode.js.
- Trap: the code is rank, not name. Moving a pillar changes its number and (as before) its colour, so a note that says "P2" can point at a different pillar later.

## PL-B2 · Trail entry page: the story as a journal page (6 Nov 2026)
- A saved story now sits on a page in the pillar's pale colour (--pgpaper, light at 16%) with a 5px coloured edge on the left, faint ruled lines in the pillar's colour that ride the text's own 32px lines, and a drop cap in the pillar's colour.
- The lone EDIT button became a soft "✎ Edit story" pill at the page's top right (same id, ppWriteEdit), so it no longer looks like the heading's ✎ (which edits the entry).
- New: links to the newer and older trail entries under the story (ppNav_, data-ppnav), trail entries only, also under "Write the story" when there is no story yet.
- Trap: the rules assume plain paragraphs; headings, lists or photos inside a story break the rhythm and the text drifts off the lines.

## PL-J2 · Trail entry page: the heading (6 Nov 2026)
- The page an entry opens (#ppPage) now has a white card under a 4px line in the pillar's deep colour; the back button says "← The trail" (or "← Back" for an item still in a list); the pill shows only the pillar's name, filled like the pillar page; the title is 1.9rem serif with no highlighter.
- A round ink stamp sits on the right (#ppPageSt): ✓ DONE + month for done entries, · NOTED for notes, and for open items FOCUS (☀), LONG GAME (→) or PARKED (dashed grey), a little fainter. Phone: 60px, no month.
- Scoped to #ppPage, so the mantra page (#mmPage, same classes) is untouched.
- Trap: the stamp's month is the end month; a range still shows in full on the date line below the title.

## PL-Q1 · Pillar page: a quiet trail, right under the boxes (6 Nov 2026)
- The trail now sits about 20px under the piles, with no rule line above it (T1).
- Its heading is tiny grey mono capitals ("THE TRAIL"), no underline, a faint line, the count and a small grey Show (Q1): the trail is a back room, not a section.
- No entries: the whole trail section hides (.pr-arch.tr-none, set in renderPpLedger). The first completed item brings it back.
- Trap: text this small and grey is easy to stop noticing, and a new pillar no longer says where completed items go.

## PL-S1 · Pillar page: lighter focus, coloured pile (6 Nov 2026)
- Current focus fill halved: --pp-lite = pillar light at 13% (was --pp-tint at 26%, which other parts still use).
- The pile edges behind a closed long-game box are now the pillar's own colour, fading down (45% / 28% / 16% mixed with white, via color-mix); Park's stay grey on its pale ground.
- Trap: with the lighter focus, the pile and badge carry more of the signal. color-mix needs a 2023+ browser; on older ones the edges simply do not draw.

## PL-K2 · Pillar page: focus on top, the other two as stacks (6 Nov 2026)
- Supersedes the side-by-side layout of PL-M1 (colours, serif headings and the folded trail stay).
- Current focus spans the full width and is always open. For the long game and Park sit beneath it in two columns (stacked on phone), closed: heading, a count badge in the pillar's colour (grey for Park) and Open ▾.
- A closed box shows one paper edge behind it per item, up to three (classes l2/l3), so you can see how much waits without any words.
- Tap the heading or Open to unfold (ppFoldOpen_, this visit only; reset in openRoadmap, kept across re-renders so ticking an item does not snap it shut). Edit mode shows both boxes open, with pens and arrows.
- Trap: long-term goals seen less often can drift; the badge and the pile are the reminder.

## PL-M1 · Pillar page: the three lists as boxes, The trail folded (6 Nov 2026)
- Current focus, For the long game and Park now sit side by side as three cards (stacked on phone), like the Priority matrix. Focus is wider (1.25fr), wears the pillar's tint and a deep-colour top line; the long game is white under a pillar-colour line; Park is grey and dashed.
- Headings are serif in the pillar's ink with a small count; no more gold tags. An empty list's box still vanishes, so the grid becomes 2 or 1 columns (classes n1/n2/n3 on #ppStanding; Focus marked .pp-nowsec).
- The trail opens closed every time (ppTrailOpen_(false) in openRoadmap); the heading keeps the count and a Show/Hide pill in the pillar's colour. Tapping the heading also toggles it.
- Trail lines are plain: no highlighter behind them, ✓ in the pillar's colour.
- Trap: a hidden trail is easy to forget; the count on the closed heading is the reminder. It does not remember being open.

## PL-G1 · Pillar page: the answer arrow nudges (6 Nov 2026)
- The → before In a line glides 6px right and back every 2.4s, forever (CSS keyframes rmNudge, no GIF).
- Stays still when the device is set to reduce motion.
- Trap: constant motion pulls the eye off the words; G4 (nudge three times then stop) was the calmer alternative if it ever feels busy.

## PL-A4 · Pillar page: In a line as the answer (6 Nov 2026)
- The In a line on the pillar page is now upright bold serif 1.45rem (1.1rem phone), dark #0A1325, with a → arrow in the pillar's colour before it: the filled Heading is the why, this line is the answer.
- No word added to the Heading (the "WHY ·" idea was dropped).
- Phone orb stamp 50px → 60px (text padding 66 → 76px). Desktop orb unchanged (84px).
- Trap: the bigger the phone stamp, the less room for text; 60px was chosen over 68px for that reason.

## 1. What the app is

A personal life-tracking app for one person, used daily, intended to outlive every
framework fashionable at the time of writing.

**The rooms:**

| Room | File | Holds |
|---|---|---|
| Hub | `index.html` | the way in |
| My Day | `daily.html` | the daily log, spending, almanac |
| My Why | `why.html` | pillars & journey pages, circle, priority, mantras, bucket list, explore list |
| My Wealth | `wealth.html` | investments, snapshots, the Before-I-spend chamber |
| My Library | `favourites.html` | seven sections — music, podcasts, books, wisdom & more |
| My Inner Life | `introspection.html` | private entries |
| Restore | `restore.html` | reading a backup back in |

Plus `note-editor.js` (shared by every room), `hub.webmanifest` + `icon-180.png`
(what makes the hub installable on a phone), the `sql/` folder (every migration,
the schema's own history), and `DESIGN.md` — this file.

**Dead-code purge, Aug 2026.** A three-part audit (unreferenced functions,
CSS classes unused outside comments, dangling id refs) removed ~95KB / 10.8%
of daily.html: six superseded Trends faces, the old chart system, the classic
Today progress ring (a guarded zombie — its markup left long ago, the
renderer no-opped on every save), five orphaned helpers, and ~330 CSS rules
of removed features (hotel list, week grid, outflow-breakdown variants,
total-card era, and the dead functions' own private styles — CSS cascades:
removing a function kills the classes only it rendered). Plus slugify
(favourites), _grab (note-editor), ic-fav/shade-fav (hub). Rules learned:
comments must not vote in liveness detection (a stale comment kept
.today-progress "alive"); dynamically-created ids (exp-footer-redemption)
defeat dangling-id scans — grep for `.id =` before declaring one dead; and a
class family sharing a prefix is not one feature (outflow-bd-tape was dead,
outflow-bd-card is load-bearing). When a feature is retired, its functions,
calls, markup, AND CSS leave the same day — half-removed features become
zombies that every future audit must re-litigate.

**The month's envelopes** (POS-2, Aug 2026): My Day's Month view gained
a budget ledger seated between the stat tiles and the heatmap - POS-2
after three mock rounds and a full-scroll rehearsal. Seven envelopes
under one mapping contract, recorded verbatim in the engine's comment:
p1 food+dmart; p2 recurring home+subscriptions; p3 uber+travel; p4
entertainment + otherLog Books & Magazines/Salon/Ironing; p5 shopping;
official = recurring office + recurring named 'chatgpt' (a name
exception layered on top of recurringGroupForName, which stays untouched
for every other organ) + otherLog AI Usage/Software/Printing &
Stationery; misc = taxes + hotelStay + remaining otherLog. Excluded by
contract: GST both directions, credit card (tracking-only), investments.
Bars warn amber at 75 percent, red past the line; rows tap open to show
every source with its origin tag - the trust mechanism. Budgets live in
day_budgets (ym, section, amount, unique per user-month-section), set in
a modal with copy-last-month; loaded at boot beside user prefs. The
table joined backup, audit, and restore in the same commit; cache
version bumped on the four pages that load note-editor.js.

**IL-2 REDESIGN (introspection.html + migrate_inner_v2.sql)** (Aug
2026): My Inner Life remade as four rooms, each with its own furniture
and its own door; the one crowded New modal retired from creation
(kept only for meta-edit). ROOM 1 Musings & Learnings: dense serif
INDEX, timeless (no dates anywhere), Enter quick-add input (no popup),
pencil marker on lines carrying a note, TODAY'S REMINDER surfacing one
line per day (dayN % count - deterministic, no storage). ROOM 2 Life
Timeline: chapter SPINE in the Why-pillars grammar studied from
source - rainbow coin (RB_HUES 7-arc wrapping, roman numeral in the
coin's own ink), YEARS ON THEIR OWN ROW (mono amber), huge serif name,
italic stands-line (essence), AGE pill computed from birth year
(localStorage myday_birth_year, set/change link); the vertical is
DELIBERATELY KIN NOT TWIN to the whys' golden thread: a dashed green
RULED line with a tick at every coin and rounded end-stops - an
instrument that measures. Chapters sort by years_from (new int columns
years_from/years_to via migrate_inner_v2.sql; single year = one label,
open chapter = 'YYYY-'). Door: name + years + optional italic ->
quickInsert -> straight into the editor. ROOM 3 Diary: plain stream -
gratitude is NO LONGER A KIND; chips are the user's own vocabulary
stored in the existing tags column (chipHtml hashes a hue per name;
'gratitude' wears a heart). Tonight's page = find-or-create today's
diary entry (title = the long date phrase) and open the editor. Chip
lens filters the stream; ON THIS DAY resurfaces the same MM-DD from
earlier years. The reader page wears the chips (add via prompt,
tap-to-remove with confirm). Pre-migration gratitude rows read as
diary via displayKind and wear a virtual gratitude chip - byte-safe
until the SQL runs. ROOM 4 My Writings (ES-2): shelf cards with serif
title, italic lead (essence), #tags (tap = search), live word count +
~min at 230wpm + last-touched; door = title prompt -> editor. Legacy
kinds essay/post/thread/note JOIN the room via displayKind (S1: keys
untouched). Reader eyebrows speak per room: MUSING & LEARNING (no
date) / LIFE CHAPTER + years + age / MY DIARY + day / MY WRITING +
length; the chapter's lead line speaks in Caveat hand.
migrate_inner_v2.sql: ALTER years columns + UPDATE gratitude->diary
appending "gratitude" into the text-JSON tags (idempotent, plain
ASCII, verification SELECT at the end).

**DP-2: the date picker works everywhere** (26 Aug 2026): 'unable
to change date on any page' - ROOT CAUSE: .rd-datepick was an
off-screen input (position:fixed; left:-9999px) and the tap door
called showPicker(); Chrome/Safari THROW showPicker on invisible
inputs, and iOS ignores click() on them - so no platform opened the
picker. FIX: the input now lives INSIDE the rd-wr span, absolutely
covering the date text at opacity 0 - a native tap target that
works on every platform; value prefilled at render; the change
handler became a delegate on readerDates (input re-created per
render); showPicker retired to zero refs. Harness: input inside
span, prefilled, change -> created_at update, zero errors (the
harness's 'retitled false' is an env artifact - jsdom's en-US
datePhrase_ differs from the fixture's en-GB-style title; the
retitle guard compares datePhrase_(oldYmd) in the SAME env at
runtime, so real devices retitle correctly). LESSON: hidden-input
date pickers must OVERLAY their trigger, never sit off-screen.

**TH-1: the heading edits in place** (27 Aug 2026): 'unable to
update page heading' - ROOT CAUSE: openModal (the card-era editor
that renamed entries) survives with ZERO callers; DX-3's card
retirement removed its last caller, silently orphaning title editing
- a retirement-law breach caught late (retire to zero refs INCLUDING
the capability, not just the code). FIX: the reader's Edit mode now
makes the H1 itself editable (contenteditable=true via attribute -
Firefox rejects plaintext-only; commit reads textContent so pasted
formatting flattens; Enter blurs); Done commits via _rdTitleCommit
(trimmed, empty keeps old name, unchanged skips the write), updates
the row cache, toasts, and repaints through openReader(id, true) so
chapter sweeps return. RECURSION GUARD: openReader resets edit
state on every open, so setRdEditing(false) commits ONLY when
wasEditing (first harness run recursed to stack overflow; caught,
guarded, re-proven). Harness: Edit -> type -> Done sends
{title:'New Heading'}, zero errors. openModal remains orphaned -
flagged for retirement or reuse next session.

**BK-4: one Arrange, at the foot** (26 Aug 2026): the header
Arrange retired to zero refs (markup, wiring, css); the end-actions
foot button before Edit is the only trigger. Section-leave disarm
kept.

**Q4 = PARK** (23 Sep 2026): the fourth quadrant is 'Park - not as of now' (was 'Delete - not important & not urgent'): Rahul rarely deletes; those tasks are on hold for a later matrix. Stored key stays q4; PRI_Q verb/sub, the task dialog's option, and the print follow. Closing a parked task no longer presumes 'cancelled' - the window opens on 'done' like any other.

**MY WHY PILLARS: A BIGGER ORB ON DESKTOP (C1)** (6 Nov 2026, why.html, no SQL): the left orb stamp on a pillar's page grows from 68px to 84px on desktop (letter 1.75rem), the words start 112px in; the phone stays 50px.

**MY WHY PILLARS: SMALLER HEADING BLOCK, THE ORB ON THE LEFT (L3, PL-L3)** (6 Nov 2026, why.html, no SQL): on a pillar's page the filled Heading block steps down to 0.95rem (0.82rem phone, 5px 13px); the orb stamp moves from the right to the LEFT, before the Heading and the In a line, as on the index: 68px (50px phone), still tilted -8° with its dashed ring, vertically centred; the words start 96px in (66px phone) and run to the right edge.

**MY WHY PILLARS: THE SWAP - THE FILLED HEADING IS THE PAGE'S MAIN HEADING (W1, PL-W1)** (5 Nov 2026, why.html, no SQL): a pillar's page now follows the index's order. The pillar's Heading (form field "Heading", mNum) stays in its filled block in the pillar's colour (white capitals, yellow pillar's block one step darker) and is now the main heading: 1.3rem mono, 8px 18px, 12px corners (1rem phone). The In a line ("In a line", mLabel) is the subheading under it: italic serif 1.2rem #28324B (1.02rem phone), like the index's italic line. A side word (WORK) stays as a small outlined tag beside the block. The top bar now reads "My Why · <Heading>" (else the In a line). Status pill and orb stamp unchanged. Supersedes F1's size.

**MY WHY PILLARS: THE HEADING PILL'S LETTERS BIGGER (F1)** (5 Nov 2026, why.html, no SQL): on a pillar's page the filled pill holds the pillar's Heading (the form's "Heading" field, mNum - not a number, as the PL-H2 note wrongly called it; the In a line is the big text under it). Its letters grow from 0.68rem to 0.85rem (0.78rem phone), padding 5px 14px; fill, capitals and colour unchanged.

**MY WHY PILLARS: THE YELLOW PILLAR'S NUMBER PILL ONE STEP DARKER (Y3, PL-Y3)** (5 Nov 2026, why.html, no SQL): white text was faint on the yellow (#D3AC2C), so on the yellow pillar's page only its number pill uses #B8921F (--rm-pill); its top line, paper and orb keep the yellow. Every other colour's pill uses its own deep shade as before.

**MY WHY PILLARS: "PILLAR 02" AS A FILLED PILL ABOVE THE NAME (H2, PL-H2)** (5 Nov 2026, why.html, no SQL): on a pillar's roadmap page the eyebrow "PILLAR 02 · LONG-TERM ROADMAP" is gone; #rmEyebrow now holds a filled pill with the pillar's number exactly as typed, no "Pillar" prefix (e.g. "02"; the letter if no number) (.pl-n: mono capitals, white on the pillar's deep colour) and, when the pillar has a side word, a small outlined tag (.pl-brk, e.g. WORK). The pillar's name stays the big heading under it; status pill and orb stamp unchanged. With no number, letter or side word the eyebrow hides.

**MY WHY PILLARS: THE ROADMAP PAGE HEADING AS A PLATE (A, PL-A)** (5 Nov 2026, why.html, no SQL): the pillars INDEX is unchanged on purpose (coin row, spine of orbs, big number, italic name, status pill). Each pillar's roadmap page now opens on a plate in that pillar's own colour (.rm-hero): a 3px top line and the eyebrow in its deep shade (--rm-deep = hue.deep), its light tint as paper (--rm-paper = hue.lt at 22%), the eyebrow PILLAR 02 · LONG-TERM ROADMAP (the number, else the letter), the pillar's NAME as the big heading (2rem serif bold, upright; 1.45rem phone), the status pill under it, and the orb as a tilted stamp on the right (96px, 68px phone, -8°, dashed inner ring). The old big number with its swipe and the colour bar under it step aside on the page (hidden, still in the markup). "The trail" is now a gold section heading (.dcl-dv.rm-trdv) with its count on the right, instead of the filled button. The coin row that jumps between pillars, Back, History, Edit, the picture poster, the written roadmap, Journeys and Copy / Download / Print are unchanged. Trap noted: index and page now look different (italic name under a number vs the name as the heading); the orb and its colour tie them.

**MY PRIORITY: A BIGGER SUN STAMP ON DESKTOP (S1)** (5 Nov 2026, why.html, no SQL): Today's gold sun stamp (.pr-tsun) grows from 74px to 92px on desktop (count 1.45rem, TODAY 0.5rem); the phone still hides it (M2).

**MY PRIORITY: TODAY'S PICKS WITHOUT THE WHITE BOX, AND THE PHONE FIX (M2, PR-M2)** (5 Nov 2026, why.html, no SQL): inside Today's lavender card a pick no longer sits in a white box (.pr-tcard .pr-td: no background, 7px 0 padding); two or more picks are split by a faint dashed lavender line (#d9d0ea). Phone bug fixed: the stamp kept its own column, so a long title wrapped one word per line. On a phone (≤640px) the card is a plain block, the sun stamp hides (the heading already says N OF M DONE), the title takes the full width and the Q chip and Nth MORNING wrap onto a line under it (indented 36px to sit under the title). Desktop keeps the stamp. Trap noted: a done pick now differs from an open one only by its tick and strike-through.

**MY PRIORITY: THE TWO LOWER HEADINGS WEAR THEIR ORIGINAL WORDS (PR-HT)** (5 Nov 2026, why.html, no SQL): the new heading layout stays (words, a thin line running right, the count at the end, no rule above), but "What I closed" is the filled purple label again (.lb.pill: sans 0.8125rem/600, white on #5b4a86, 9px corners) and "Where the years went" the plain dark serif title again (.lb.plain: serif 0.9375rem/600 #28324B, no gold underline). Today's to-do keeps the gold heading. Checked: closed rows still show each task's tag above its name.

**MY PRIORITY: THE HOUSE-STYLE PASS (P1 · T2 · v2 · H2, PR-T2)** (5 Nov 2026, why.html, no SQL): look only; tasks, the ☀ pick, closing, year folds, tag filter and balance bars work as before. (1) Gold section headings (.dcl-dv.pr-dv) replace the purple button-style "What I closed" pill and the plain "Where the years went" line, and head Today: "Today's to-do" with "N OF M DONE · CLEARS AT MIDNIGHT" (or TOO MANY?) on the right, wrapping on a phone. The four boxes have NO heading (their pills name them) - the URGENT / NOT URGENT and IMPORTANT / NOT IMPORTANT axes stay as they were. (2) Today is a card (.pr-tcard) on My Priority's soft lavender (#fff → #e9e4f2, edge #d9d0ea) with a 4px purple #5b4a86 top line, a ☀ THU 5 NOV eyebrow, its picks as white rows with serif titles, and a round gold sun stamp (.pr-tsun: done/picked + TODAY; 74px, 58px phone). Four or more picks still turn it rust (#9a4a2e top line, edge and stamp). (3) The four boxes are exactly as before (own fill, Q label, filled pill, faint count). (4) Today's pick inside its box has NO fill any more: its title (.pr-tkn, now its own span after the tag) gets the gold underline (2.5px #d9b84a) and its ☀ glows gold (#c89b1a + soft shadow). (5) What I closed rows are unchanged (tag, name, note, outcome word, Q chip, ☀ A MORNING PICK, close date); the archive and balance lose their top rules (the headings divide now). All scoped to #secPriority, so the person page's reuse of .pr-arch is untouched. Trap noted: an underlined title can read as a link; every task title already opens the task, so it promises nothing false.

**AFTER THE MERGE: LOOSE ENDS 2–5 IN ONE GO (LE-2 … LE-5)** (5 Nov 2026, why.html + introspection.html + delete_moved_musings.sql). Item 1 (physically moving Inner Life's rooms into why.html) is left for last on purpose. Item 6 (the house-style pass on Priority, Pillars, Mantras & Musings, Mind, Circle) waits for mocks, room by room.
LE-2 · THE OLD MUSINGS ROOM IS RETIRED: introspection.html?view=introspection (without ?open) now goes to why.html?sec=mantra (IL_MUSING_HOME); the hidden seg tab does the same. A musing still living in iw_entries (written before the move or by an old link) still opens on its own page by ?open=<id>, and its Back returns to My Mantras & Musings. renderMusings and its code stay (nothing deleted).
LE-3 · delete_moved_musings.sql (NOT RUN; run in a few weeks once sure): step A counts the 17 'moved_mantra' rows and checks each still has its copy in why_mantras; step B deletes only those with a copy, in one transaction; then 0 should be left. After it, undo_musings_to_mantras.sql can no longer bring them back (a note now heads that file).
LE-4 · STARS ON MANTRAS & MUSINGS: a starred line shows a gold ★ under its MANTRA / MUSING word in the list (.m-num .m-star) — the 5 musings starred in Inner Life kept theirs (why_mantras.favourite). The mantra page gains a ☆/★ button in its bar (#mtStar, mtToggleStar_; shown only when why_mantras has the column; optimistic, rolls back on a failed save).
LE-5 · ONE SEARCH ACROSS ALL OF MY WHY: both files carry the same XS block. It reads every table of both halves (why_priority, why_pillars, why_mantras, why_mind, why_decisions, why_circle, why_places, iw_entries minus 'moved_mantra', wip_notes on the board) once, cached 30s, and matches the search in titles, notes, meanings, sources, bodies, essences, places and tags. why.html: a new search bar under the room menu ("Search all of My Why…", #xsInput, the Inner Life bar's look); typing hides the rooms and lists matches in two groups (Why I live · How I think · People & places / Trips · Whiteboard · What I lived), each with its room's name in its room's ink; Esc or clearing brings the room back. A My Why result opens in place (xsOpenWhy_: priority edit sheet, mantra page, knot page, decision or dream page, person page, place page; a pillar opens its roadmap); an Inner Life result is a link (introspection.html?open=<id>, or ?view=wip for a board note). introspection.html: its search (placeholder now "Search all of My Why…") keeps its own results first and adds "ELSEWHERE IN MY WHY · N" below; a board note result opens the Whiteboard. New deep link why.html?sec=<room>&open=<id> waits for the room to load, then opens the record. Search KK gains Trip. PRINT: the My Why export's my-why.html book now also carries My Whiteboard, My Trips, My Diary, My Life Timeline, My Writings (and any musing still in Inner Life), so Export → open my-why.html → print is the one paper copy of everything; per-room print buttons are unchanged. Trap noted: a search reads the other half fresh from the database, so the first search after opening a page takes a moment; results after that come from the 30-second cache, so a line you just added may take up to 30 seconds to show in search.

**MY DIARY AND MY WRITINGS: PAGE HEADINGS WEAR THE INDEX STAMP (H2, PG-H2)** (5 Nov 2026, introspection.html, no SQL): a diary or writing page now opens on the same plate as Trip and Timeline pages (.rd-sticky.plate: 3px top line, the room's paper, no shadow). My Diary: ink blue-grey #4A5878 on #f3f5f9, its square day stamp (.dy-ds.dy-pst: day, weekday, MON YYYY; 76x84, 58x64 phone) on the LEFT, as in the index row (.pl-left: padding-left 120px / 84px phone). My Writings: plum #6D4E66 on #f5eff3, the round reading stamp (.wr-pst: READ ~6 min · 1,400 WORDS, or JUST begun; 104px, 72px phone) on the right (.pl-wr). Both eyebrows are now bare (MY DIARY / MY WRITING): the day and the length moved onto the stamps; the WRITTEN date, EDITED date, chips, essence and body are unchanged. Trap fixed in passing: the old .rd-mark b rule (white text) hid stamp numbers, so both stamps reset b to inherit. Trap noted: on most diary pages the title is the date and so is the stamp; renaming a page reads best. h_diary.js checks both plates.

**MY DIARY: MONTH HEADINGS AND DAY STAMPS, IN INK BLUE-GREY (D1 + C1, DY-D1)** (5 Nov 2026, introspection.html + why.html, no SQL): the diary's colour moves from brown #6B5B45 to ink blue-grey #4A5878 (paper #f3f5f9, chip bg #e4e8f0) in the menu chip (.m3-diary, both files), the seg tab, the reader accent and the search kicker; the tag-chip palette keeps its brown hue. renderDiary now draws: Tonight's card (.dy-tn: TONIGHT · THU 5 NOV eyebrow, the serif "Tonight's page…", round WRITE button, 4px top line), On This Day moved up under it (one line per past year), the chip lens, then a gold-underlined heading per month (.dy-dv: November 2026 · N PAGES), newest first by created_at (favourites no longer jump to the top in the diary). Each page is one row (.dy-row): a square day stamp (.dy-ds: day number + weekday, dashed inner line) and the FIRST LINE written (dyLine_: up to ~140 chars), because the title is the date for most pages; a renamed title (not starting with a weekday name) is shown instead, and an empty page says "Nothing written yet" in grey italic. Star and chips stay. Trap noted: the auto-title test is "starts with a weekday name", so a page you deliberately title "Sunday thoughts" shows its first line, not that title.

**MY WRITINGS: CARDS WITH A READING STAMP (W1, WR-W1)** (5 Nov 2026, introspection.html, no SQL): the shelf is two gold-headed sections, Favourites (starred) and On the desk (the rest), each last-touched first (updated_at, else created_at), hidden when empty, with a count (N WRITINGS). Each writing is a card on plum paper (.wr-c, #6D4E66): LAST TOUCHED 20 OCT eyebrow, the title at 1.3rem with the star, the essence in italics, the #tags (still tap to search), and a round tilted stamp (.wr-seal, 86px / 68px phone): READ ~6 min · 1,400 WORDS, or JUST begun for an empty writing. "+ BEGIN A WRITING" stays at the foot. New harness h_diary.js covers both rooms.

**MY EXPLORE LIST: EACH PLACE'S PAGE HEADING WEARS ITS CARD (P2, PX-P2)** (5 Nov 2026, why.html, no SQL): the plain coloured head on a place's page (pill eyebrow, name + round map button, grey meta, four white number boxes) is replaced by the place's index card made big (#plPlate, .px-c.px-plate): the kind's paper and a 4px top line in the kind ink, the eyebrow with the kind icon (KIND · stay type · city, the city always shown), the name at 2rem, the fave in Caveat, the note alone in grey (the status word left the line: the stamp says it), the LAST MON YYYY pill (#plPagePill, hidden until there is a visit) and MAP (#plPageMap, grey for a search fallback), then ONE number line in the kind ink (#plVitals): stays → N STAYS · N NIGHTS · ₹X A NIGHT LAST TIME · FIRST MON YYYY · N LINES; others → N VISITS · FIRST … · N LINES; nothing yet → NOT BEEN YET. Each bit stays on one line (nowrap). The stamp (#plPageSeal) is the same as the index, from the new shared pxSeal_(p, S, when); 104px desktop, 72px phone. Back and Edit above the card and the visit ledger below are unchanged. Dead .plp-vitals / .plp-vit / .plp-fave / .plp-map CSS removed. h_stay.js checks the plate, the pill, the stamp and the number line.

**MY EXPLORE LIST: GROUPED BY KIND INSIDE WANT TO TRY AND KEEPERS (K1, PX-K1)** (5 Nov 2026, why.html, no SQL): inside Want to try and Keepers, places now sit together by kind in PL_KINDS order (Restaurants, Pubs & bars, Stays, Sights, Events; an unknown kind counts as a restaurant), each group under a small mono label in the kind's ink (.px-kh: kind icon + RESTAURANTS · 2, the count in grey). Inside a group the card's eyebrow drops the kind and keeps only stay type and city (card(p, grouped)); within a group the old order holds (created first). Been there stays one plain list and its cards keep the kind in the eyebrow. Kinds with no places get no label. Trap noted: a kind with one place still gets a label, so with a city chip on you can see nearly one label per card; that is why the label is the quietest of the three mocked (K2 pill and K3 shelf were the louder ones). h_stay.js checks the labels and both eyebrows.

**MY EXPLORE LIST: A PASSPORT OF PLACES, COLOURED BY KIND (E2, PX)** (4 Nov 2026, why.html, no SQL): renderPlaces now draws the Bucket List passport instead of the old .prow rows. Three V1 dividers (.dcl-dv.px-dv) by status in this order: Want to try, Keepers, Been there ("N PLACES"); inside each, the old order (created first). Each place is a card (.px-c) on its KIND's paper from PL_KIND_HUES (restaurant teal, pub amber, stay plum, sight cobalt, event rose; --a = acc, --w = c2), so a place keeps its colour for life; status is told by the section and the stamp, not the colour. The card: kind icon + KIND · stay type · city eyebrow (city hidden when a city chip is on), the name in the big serif, the fave in Caveat with ★ (keepers), the note, then a row: LAST MON YYYY pill (been/keeper with a date), + Went today (keepers, edit mode only, unchanged rule) and a MAP link (data-pmap, grey when the link is a search fallback). The round stamp (.px-seal, -12°, dashed ring): TO TRY with the kind icon; a keeper's VISITS/STAYS with N× and the year (or N NIGHTS for a stay); BEEN with the month and year. Edit × sits top-right. City chips, count line, place pages and the visit ledger are unchanged. h_stay.js updated to the new markup. Trap noted: kind colour means a keeper and a to-try look alike in colour; the section heading and the stamp carry the status.

**MY BUCKET LIST: EACH DREAM'S PAGE HEADING WEARS ITS CARD (BP-2)** (4 Nov 2026, why.html, no SQL): on a dream's page dcPaintPlate_ now ends by dressing the plate as its Bucket List card (.dc-plate.bp + state: ahead teal, ask rust, wip amethyst, lived sea glass, canx rose): the state's paper and top line, the card's eyebrow (PLANNED FOR FEB 2027 / SOMEDAY / DECIDE BY … / LIVING IT · verdict · SINCE … / LIVED … · verdict / LET GO …) plus the answered count on open dreams, the countdown pill under the name (#dcCd), and the round passport stamp in place of the rubber stamp (dcDreamMarks_, the same words and symbols as the list: road ahead, planted flag). The ✦ wax seal hides on dream pages; the date band stays on a desktop and hides on a phone. Journey steps take the state's ink. Decision pages are untouched.

**MY BUCKET LIST: STAMP SYMBOLS (S2 + D2)** (4 Nov 2026, why.html, no SQL): the ✦ leaves the passport stamps. An undated dream ahead (and a dream being lived with no start date) carries the road ahead in the middle of its stamp (BP_ROAD, inline SVG); a lived dream reads "⚑ LIVED" with a planted flag (BP_FLAG) and the flag alone when its month is unknown. Drawn icons, so they look the same on every phone.

**MY BUCKET LIST: A PASSPORT OF DREAMS (B1, BP-1)** (4 Nov 2026, why.html, no SQL): the hanging tags and rail are gone from My Bucket List; renderDecisions now draws dcBucketHtml_() for dreams (dcl-on for both rooms, so the trail shelf hides). Two V1 dividers: Still dreaming (every open dream: being lived, needs deciding, ahead; nearest target first, undated last) and Lived ("N DREAMS COME TRUE"; the trail, newest first). Each dream is a card (.bp-card) on its state's paper with a round passport stamp (.bp-seal, tilted -12°, dashed inner ring) carrying its month: A DREAM AHEAD teal #2F6F6A with the planned month (✦ when undated) and a countdown pill (IN 3 MONTHS / IN 2 WEEKS / NO DATE YET) under "PLANNED FOR FEB 2027" or "SOMEDAY"; NEEDS DECIDING rust #9a4a2e (DECIDE BY date · N DAYS LEFT / WAS DUE); LIVING IT amethyst #5b4a86 (SINCE month · TO HAPPEN BY month); ✦ LIVED sea glass #1F6E78 (the month lived, the stars, the looking-back line in Caveat); a dream walked away reads LET GO in rose #a8323f. Phone: stamps 68px. Search, + New dream, Edit × and each dream's page unchanged; My Decisions untouched.

**MY LIFE TIMELINE: DECADE HEADINGS (H2)** (4 Nov 2026, introspection.html, no SQL): the small "● THE 1990S" mark becomes a real heading (.tl-dech): "The 1990s" in 1.25rem bold serif in the decade's Q2 colour, underlined 3px in the same colour, a hairline to the edge (35%), and the count at the end ("2 CHAPTERS"), the Past decisions divider dressed in the decade's ink. Undated chapters: "No years yet". .tl-dec CSS stays unused.

**MY LIFE TIMELINE: Q2 COLOURS · GOLD AGE PILL · POSTAGE STAMPS WITH THE YEARS** (4 Nov 2026, introspection.html, no SQL): replaces PT's palette and the rubber stamps. chDecShade_ now cycles four inks by decade, no moss and no red: 1990s ocean #2F6B8A, 2000s amethyst #5b4a86, 2010s bronze #9a7b3a, 2020s sky #3a6fb0. Every chapter (index and page) carries a postage stamp like My Trips (chPost_: the number of years large, YEARS, and the years in bold Caveat, "2006–2014" or "2015–now"); the chapter you are living has a gold stamp and keeps its gold outline. CHAPTER CLOSED / NOW · LIVING IT rubber stamps and the years pill are gone. The age is a gold-filled pill under the name for every chapter, whatever its decade (.ch-age #f3d585 / #5c4510). Index eyebrow: "1992 – 2005 · 13 YEARS". Page eyebrow: CHAPTER III alone; tap the stamp to edit the period, tap the age pill (or 'age?') to set the birth year. Phone: the stamp stays (66×68 on cards, 72×76 on the page).

**MY LIFE TIMELINE: ONE COLOUR PER DECADE (PT) · THE YEARS UNDER THE STAMP** (4 Nov 2026, introspection.html, no SQL): chapters no longer cycle five manuscript inks by position; chDecShade_(r) gives each chapter the colour of the decade it began in, from My Trips' postcard inks: 1990s teal #2b8a80, 2000s moss #4f7a3e, 2010s indigo #2f5f93, 2020s terracotta #b0582f, then ochre #8a6f2f, aubergine #6D4E66, and round again; no years = slate #7686a3. Used on the index cards, the chapter page plate and the print. The index marks each decade once (.tl-dec "● THE 2000S" in its ink, "● NO YEARS YET" for undated). The chapter you are living keeps a gold outline (.tl-card.live, #b07d1f) and the gold NOW · LIVING IT stamp, whatever its decade. On a chapter's page the years leave the eyebrow (which now reads CHAPTER III + the age pill) and sit under the stamp as a gold-filled pill (.rdm-yp, #f3d585 / #5c4510: "2006 – 2014", "2015 – NOW"); the pill is the tap target for editing the period (was the eyebrow's years). TL_SHADES / chShade stay for nothing but history.

**CHAPTER AND TRIP PAGES: THE DECISION PLATE, LINE FOR LINE (P1)** (4 Nov 2026, introspection.html, no SQL): .rd-sticky.plate now copies .dc-plate's measures: full width (margin 0 -18px; phone 0 -10px), padding 14px 18px 16px (stamp room kept on the right), a 3px top line in the chapter's or trip's ink, a 1px hairline in the same ink at 25%, square top corners and 14px bottom corners, its soft paper (ink at 5% → 15%), no shadow. The name is the decision page's size (2.125rem bold, -0.02em; phone 1.75rem), and the chapter's highlight band behind the name (.swp sweep) and the colour bar under it (.reader-sig) are off on plated pages. Stamps unchanged: a chapter's rubber stamp (CHAPTER CLOSED / NOW · LIVING IT), a trip's postage stamp.

**MY LIFE TIMELINE: PURE L1b (TL-3)** (4 Nov 2026, introspection.html, no SQL): Rahul sent the L1b mock and asked for exactly that, replacing the S3 slim rows and decade groups built an hour earlier. The summary line stays; every chapter is a full card (.tl-card), oldest first (chapterSort): CHAPTER + numeral, eyebrow (age if the birth year is set, else the years) · N YEARS (· ONGOING), the name, the Caveat line, the share-of-life bar, and a stamp: CHAPTER CLOSED in the chapter's ink, or NOW · LIVING IT in gold with a 2px gold outline on the card (.tl-card.live). A chapter with no years shows NO YEARS YET, no bar, no stamp. The phone hides the stamp. The .tl-sl / decade CSS remains unused (the trips still use .tl-dv dividers).

**MY TRIPS AS POSTCARDS (T1) · MY LIFE TIMELINE AS CHAPTERS (L1 + L1b + S3) · PLATE HEADINGS (PH-2)** (4 Nov 2026, introspection.html, no SQL): TRIPS: newest first (tripSort reversed), under V1-style year dividers ("2026 ——— 1 TRIP"); trips with no dates gather at the end under "No date". Each trip is a postcard (.tpc) on its own soft colour from TRIP_PAL (teal, moss, indigo, terracotta, ochre, aubergine), fixed by its place in your whole trip history (oldest = first colour), replacing the one sea for all: dates · days small, the name large, places in spaced capitals, the line in Caveat, the age pill, and a tilted postage stamp (.tpc-post: days, DAYS, 'Jun ’24'). The pins and the year rail are gone. TIMELINE: the diamonds row and the spine are gone. One summary line ("N chapters ——— 1992 – NOW · 34 YEARS", from the birth year if set, else the first chapter). The chapter(s) you are living (years_from, no years_to) are full cards (.tl-card: CHAPTER + roman numeral, eyebrow years · age · N YEARS · ONGOING, name, Caveat line, a thin bar for its share of your life so far, and a gold NOW · LIVING IT stamp, ilStampSvg_). Every closed chapter is a slim row (.tl-sl: numeral, name, years, share bar), grouped under decade dividers ("The 2000s"), newest first; chapters with no years under "No years yet". Roman numerals still count from the oldest chapter (romanNum now reaches C). PAGES: a trip's and a chapter's page head (.rd-sticky.plate) is a plate like a decision page: its soft paper (--pw = its colour at 12%), the eyebrow in its ink, and a mark top-right instead of the old pin/diamond on the left: the trip's postage stamp, or a chapter stamp (NOW · LIVING IT gold, CHAPTER CLOSED in the chapter's ink). The chapter eyebrow now reads CHAPTER IV (was LIFE CHAPTER). Phone: stamps shrink, the plate keeps 86px clear on the right, slim rows drop the share bar.

**MY WHITEBOARD: STRAIGHT ON MY WHY'S PAGE · MARKER ORANGE (WB-1, A + orange)** (4 Nov 2026, introspection.html + why.html, no SQL): the whiteboard's cream box (.wip: gradient #faf4e8→#f2ead7, border, padding) and its "Work in progress / Ideas, outlines & half-thoughts" heading (.wip-head) are gone; the pinned notes and + new note lie on My Why's background like every other room. Its M3 nav chip (.m3-wip, both files) changes from gold-brown (#f0e6d2 / #9a7b3a, which shared My Why Pillars' and the pending decisions' family) to marker orange (#fbe3d3 / #b4541f), a hue no other room uses.

**MY DECISIONS: NO TOP LINES · SHORTER SMALL PRINT (Y)** (4 Nov 2026, why.html, no SQL): no entry has a coloured top line any more (all .dcl-row: a 1px hairline, 14px radius; the paper colour carries the state). The eyebrow keeps only what the stamp doesn't say in full: pending "n OF m ANSWERED"; in progress "FINALIZED WITH CARE · date"; lived "LIVED date" (or NOT YET LIVED); walked away "WALKED AWAY · date". "DECISION · ON THE DESK", "WORK IN PROGRESS ·" and "DECISION · THE TRAIL ·" are gone from the index (each decision's own page keeps its full eyebrow).

**MY DECISIONS: READABLE ON THE PHONE (MB)** (4 Nov 2026, why.html, ≤640px only; desktop untouched): the phone ledger was ~8–9px type squeezed beside the stamp. Now each entry is a block: the words take the whole card (eyebrow 11px, name 1.3rem, meta 12px, quote 1.02rem) and the stamp (92×54, tilted -6°) with its stars (0.95rem) and LOOKING BACK sit in a row beneath. Dividers 1.1rem with a 10px count; the search box fills the row beside + New decision (no wrap). In Edit, the × sits top-right of the card. Each card is ~60px taller (accepted).

**MY DECISIONS: STRAIGHT ON MY WHY'S PAGE (B1) · ONGOING DECISIONS MOVE (G1)** (4 Nov 2026, why.html, no SQL): B1: #secDecisions loses its grey-blue panel (background, border, radius) and takes the rooms' own padding (0 38px 30px; phone 0 20px 26px), and the ledger card (.dcl-book) is no longer a box, so the coloured entries lie directly on My Why's background like Why Pillars and My Mind. My Bucket List shares the panel, so its rail now sits on the page too. G1: each ongoing decision (pending, in progress) loses its 3px coloured top line (a plain hairline, all corners rounded) and is wrapped in .dcl-og with three chevrons before the box (.dcl-ind) that light up in turn (dclChev 1.4s, 0.2s apart), gold for pending, amethyst in progress; still at 0.6 opacity under prefers-reduced-motion. Past decisions keep their top rules.

**MY DECISIONS: GOLD PENDING, AMETHYST IN PROGRESS (O3) · BLUE BAND OFF** (4 Nov 2026, why.html, no SQL): the 5px blue band along the top of the ledger is gone (the book keeps its hairline and wash). Four states, four papers: DECISION PENDING gold (rule #b07d1f, wash #fdf8ec→#fbf1d9, stamp gold-brown #9a6a12), WORK IN PROGRESS amethyst (rule/stamp #5b4a86, wash #f6f4fa→#ebe6f3, My Priority's family), LIVED sea glass (L2), WALKED AWAY rose (R1). Index rows (.dcl-row default / .wip) and each decision's page alike: dcPaintPlate_ gives decisions the new .dc-plate.gold / .dc-plate.ame (wax seal and journey steps in the same inks; the ame plate's 'decided' step #3b2f5c), dcStampFor_ inks the two stamps, and the New form's DECISION PENDING preview turns gold. DREAMS ARE UNTOUCHED: a dream pending keeps rust, a dream in progress keeps sea glass and its blue stamp (the dream check sits in every branch). A late pending decision keeps its rust WAS DUE line.

**MY DECISIONS: NO TITLE, NO FIRST DIVIDER (A) · WALKED AWAY IN ROSE (R1)** (4 Nov 2026, why.html, no SQL): the ledger loses its title block ("My Decisions" + tagline) and the "Ongoing decisions" divider, like every other room (the lit chip names the room); the open and in-progress decisions simply come first, and "Past decisions" is the one divider. Search and + New decision share one row (.dc-toolrow, right-aligned), and the book's top padding shrinks, saving ~180px. No count (Rahul chose A over a count on the search row). R1: walked-away decisions are soft rose: index row rule #a8323f and wash #fcf6f6→#f3e5e5, the WALKED AWAY · DIDN'T WORK OUT stamp in rose (dcStampWalked_), and on their page a new .dc-plate.rose (same wash, rose top rule), rose wax seal and a rose WALKED AWAY step in the journey (.dc-jseg.on.canx). The title stays dark ink.

**MY DECISIONS: LIVED IN SEA GLASS (L2) · NEW TAGLINE · THE NEW FORM BELONGS TO ITS ROOM (M2)** (4 Nov 2026, why.html, no SQL): L2: a lived decision wears Work in progress's sea glass on the index (.dcl-row.lived: rule #1F6E78, wash #eef6f7→#e2eff1) and on its own page (dcPaintPlate_: plate 'wash' for lived as for wip, 'moss' retired, ink and wax-seal colours = the wip set); only the stamp tells them apart: WORK IN PROGRESS stays blue #2B4C9B, ✦ LIVED is now sea-glass teal #1F6E78 (dcStampFor_'s lived default). The trap, accepted: the page's star "weather" (deep moss 5 … ember 1) is off (wx = null; the W table kept), so a 1-star and a 5-star page share one paper; the stars under the stamp carry the verdict. Tagline under the title: "The big calls of my life, and how they turned out." M2: the New form no longer asks "Dream or decision?" (the field #dcFKindFld stays in the markup, hidden; the room presets dcFKindPick). In My Decisions it reads "A new decision" with a 5px blue band, the blue wash, the title gold-underlined, a DECISION PENDING stamp preview top-right and an "Open the decision" button in blue; in My Bucket List "A new dream" with a teal band and wash, an A DREAM AHEAD preview, the questions / preparation choice, and "Add the dream" in teal (dcFKindPaint_).

**MY DECISIONS: NO NUMBERS · STARS UNDER THE STAMP · WALKED AWAY, DIDN'T WORK OUT (N1, LD-3)** (4 Nov 2026, why.html, no SQL): the ledger drops its No. column (the name takes the full width; the dividers' counts keep the tally). The looking-back stars and a small LOOKING BACK caption now sit under the stamp in a marks column (.dcl-mk) on every past decision that has a rating, walked-away ones included; they left the meta line. Rahul: walked-away (made 'cancelled') decisions are the ones that failed, usually one star, so the stamp says both truths: dcStampWalked_() draws WALKED AWAY large and DIDN'T WORK OUT under a hairline, in clay #8a6a64 instead of ash, used by dcStampFor_ for the index and the decision page alike. Their eyebrow reads DECISION · THE TRAIL · WALKED AWAY · date (the page's eyebrow too, was CANCELLED) and the meta reads DIDN'T WORK OUT. Opinion given and agreed: not "Failed decision" alone, which would shame the choice to stop. Data unchanged (made stays 'cancelled'). Phone: grid 1fr 72px, stamp and stars stacked on the right.

**MY DECISIONS: ENTRIES AS THEIR PAGE'S HEADING (E2) · TWO DIVIDERS (V1)** (4 Nov 2026, why.html, no SQL): each ledger entry (dcLedgerHtml_) is now a small copy of its decision page's heading: the plate's top rule and paper in the state's ink (on the desk rust #9a4a2e on white; being lived sea glass #1F6E78 on #eef6f7→#e2eff1; lived moss #2f6146 on #f5faf6→#e9f2eb; cancelled ash #8a8580 on #fafafa), the page's eyebrow (DECISION · ON THE DESK · n / m ANSWERED; WORK IN PROGRESS · verdict · date; DECISION · THE TRAIL · LIVED date / CANCELLED), the name in bold serif 1.375rem, a meta line, the looking-back line, and the page's own rubber stamp (dcStampFor_: DECISION PENDING, WORK IN PROGRESS, ✦ LIVED date, WALKED AWAY). No wax seal (Rahul: the decision room is special enough). The LD-1 round wax seals are gone. Sections renamed "Ongoing decisions" (on the desk, then being lived) and "Past decisions" (the trail), as V1 dividers: the name small, bold serif, a 3px gold underline, a hairline to the right edge, the count at the end. Numbers and B2 paper unchanged. Phone: the stamp sits in the entry's top-right corner (66×38), the eyebrow keeps clear of it, the name takes the full width.

**MY DECISIONS: THE INDEX AS A LEDGER (D1 + Fix C + B2, LD-1)** (3 Nov 2026, why.html, no SQL): the My Decisions index (dcFilter_ 'decision') is no longer hanging tags and a trail; renderDecisions draws one ledger (dcLedgerHtml_) into #dcDeskList and hides the trail shelf (#secDecisions.dcl-on). The paper (B2): the chip's blue as a 5px top band (#2f5187), a wash #e9f0fa fading to white, hairline #d6e1f1. Heading "My Decisions" / "The ledger of the choices that shaped me." ON THE TABLE: open decisions (nearest decide-by first) with a dashed OPEN seal and "DECIDE BY … · N DAYS LEFT · n OF m POINTS WALKED" (rust when past due), then the ones being lived with their verdict seal and "FINALIZED WITH CARE · date · LIVING IT · N DAYS". SEALED: newest first, with the verdict, the date, LIVED / NOT YET LIVED, the looking-back stars and the looking-back line in italics. Every decision carries a number, No.01 the first you ever opened (created_at order; dreams not counted). The wax seal tells the verdict truthfully: CARE or GUT in rust, a slate \u2715 for cancelled (the mock's YES/NO was illustrative; decisions record how they were finalized, not yes/no). Fix C on the phone (≤640px): the number stacks, a tiny NO. over a blue 07, in its own column with a hairline rule. Desktop: "No.07" in one line. Search, New decision, Edit (× on each row) and opening a decision are unchanged. My Bucket List keeps its hanging tags.

**MY BUCKET LIST AND MY DECISIONS: TWO ROOMS, ONE TABLE (BL-1)** (3 Nov 2026, why.html + introspection.html, no SQL): My Dreams & Decisions (MW-C, Sep 2026) splits back into two rooms, but over the SAME why_decisions table (kind 'dream' | 'decision'); nothing moves, bucket_items stays retired and its sleeping code untouched. New section key 'dreams' (never the old 'bucket', which now redirects to it) borrows the decisions panel: showSection locks dcFilter_ to 'dream' or 'decision' (default 'decision'), and dcRoomPaint_() sets the add button ("New dream" in teal #2f6f63 / "New decision" in rust), the New dialog's kind, the search placeholder, the page bar title, and hides the import door in the Bucket List. The ALL / DREAMS / DECISIONS chips are gone; search stays per room. A dream that needs deciding (pending) lives ONLY in My Bucket List, keeping its rust DREAM · DECISION PENDING stamp (Rahul's choice); My Decisions shows decisions only. Empty lines speak per room ("no dream ahead yet — what do you want to live?" / "no dreams lived yet"). Section print prints the room you are in; the full My Why export heads the shared list "My Bucket List & My Decisions". Nav (M3, both files): My Decisions stays in HOW I THINK; My Bucket List (a flag, mint #dcefe9 / teal) joins PEOPLE & PLACES after My Explore List. ?sec=dreams deep-links. 14 rooms now. My Mind's "became a decision" still opens My Decisions.

**MY MANTRAS & MUSINGS: MUSINGS MOVE INTO THE MANTRA TABLE (R3)** (3 Nov 2026, why.html + introspection.html + three SQL files): so a musing edits in place on the mantra page instead of opening Inner Life. SQL, in order: check_musings_move.sql (read-only: musings to move, with pictures in the note, starred, album photos, tagged, mantras now); migrate_musings_to_mantras.sql (one transaction, safe to rerun; adds why_mantras.kind (default 'mantra'), moved_from, moved_kind, favourite, and text_html/meaning_html if absent; COPIES each musing (title → text and escaped text_html, body → meaning_html with a tag-stripped meaning, sort_order, created_at, star) as kind 'musing'; re-points its album photos (attachments room 'iw' → 'mantra', entry_id → the copy's id); marks the old iw_entries row kind 'moved_mantra' instead of deleting it); undo_musings_to_mantras.sql (puts kinds and photos back and deletes the copies; edits made after the move are lost by the undo). App: why.html detects the column (mmHasKind, from a mantra row or a one-row probe) and then reads musings from why_mantras (kind 'musing', editable like any mantra, '— YYYY' when no source) as well as any musing still in iw_entries (written in Inner Life later; opens there as before). New quick-add lines go to why_mantras with their kind once the column exists. Order is unchanged by the move: both musing sources share Inner Life's rule (set positions, blank newest-first), and the shared scale applies once mixed. The My Mantras & Musings print now follows the one list with a MANTRA/MUSING tag. introspection.html hides 'moved_mantra' rows everywhere (loadRows), so nothing shows twice. Tags and essence on a musing are not carried (the check counts tagged rows first); the star is carried into why_mantras.favourite but not shown. RAN 3 Nov 2026: check = 17 musings, 0 with pictures, 5 starred, 0 album photos, 0 tagged, 9 mantras; move = 17 moved, 17 old rows kept hidden. The room now holds 26 lines (9 mantras + 17 musings).

**MY MANTRAS & MUSINGS: ONE LIST (S2b · step R1+R2)** (3 Nov 2026, why.html + introspection.html, no SQL): My Mantra and My Musings & Learnings are one room in My Why, "My Mantras & Musings" (Rahul's name; the tab, and the M3 nav chip in both files; the Musings chip left the nav). One numbered list (renderMantras over mmAll_()): mantras from why_mantras, musings read from iw_entries (any kind displayKind would call 'introspection': not diary, gratitude, chapter, trip or writing). The kind sits under the number in the card's own shade (.m-kind, MANTRA / MUSING). Filter chips All · Mantras · Musings; a filter keeps each line's place number (04 stays 04) and hides the drag grips. ORDER: until the first drag, mantras come first in their order, then musings in Inner Life's order (set positions, blank newest-first). The first drag writes ONE shared scale (10, 20, 30…) to both tables and sets user_prefs.mm_mix_order, after which the kinds mix freely; Inner Life's own musings room keeps the same relative order because it reads the same sort_order. QUICK-ADD at the foot: a MANTRA / MUSING switch (musing by default) and "write a line… Enter saves it"; the new line lands at the top of its kind (top of the whole list once mixed): mantras into why_mantras (text, text_html), musings into iw_entries (kind 'introspection', the shape quickInsert uses). A mantra card opens the mantra page as before; a musing card opens its full page in Inner Life (introspection.html?open=<id>, new: read once after the first load, switches to the musing's room and opens the reader), so its note, pictures and star keep their editor. Unchanged: both tables, Inner Life search, the musings room itself (still reachable at ?view=introspection), print and export (the My Why print still lists mantras only, Inner Life's still lists musings). Still to do (R3, optional): copying musings into why_mantras so a musing edits in place; needs SQL and an attachments check first.

**MY WHY + MY INNER LIFE AS ONE PAGE OF THIRTEEN ROOMS (M3, replaces M2)** (3 Nov 2026, why.html + introspection.html + index.html, no SQL): Rahul built M2 (two wings, one switch) and then chose M3 within the hour; M2's switch (.wing2) is gone from both pages. M3: both pages show the same grouped room nav (#m3nav) under the same hero ("The long road, marked and lived" / My Why / "Why I live, how I think, and what I lived."). WHY I LIVE: Priority, Why Pillars, Mantra, Musings & Learnings. HOW I THINK: Mind, Dreams & Decisions, Whiteboard. PEOPLE & PLACES: Circle, Explore List, Trips. WHAT I LIVED: Diary, Life Timeline, Writings. Each chip keeps its room's own colours. On a desktop the group name sits left of its chips; on a phone it sits above them. HOW IT WORKS (honest): still two files. A chip for a room in the same file clicks the old tab row (#whySeg / #seg, now display:none but untouched), so every room's logic, edit mode and deep link is unchanged, and a MutationObserver mirrors its .on state. A chip for the other file is a plain link: why.html?sec=<room> (already supported) or introspection.html?view=<room> (new: read once before the first render). So crossing between a Why room and an Inner Life room is a page load of about a second; staying inside one file is instant. Tables, print, export, backup and restore untouched. Home: one My Why row, its dot half gold, half plum, "What it's all for, and what I lived", carrying both pulses (pulseWhy, then pulseInner's LAST WROTE); #cardIntro is gone and its href line guarded. NEXT (only if wanted): physically moving Inner Life's rooms into why.html removes the reload but grows why.html to ~1 MB; do it one room per round, Whiteboard first.

**MY DAY · MONTH: BUDGETS CAN BE SET IN AN EMPTY MONTH · SAVE HARDENED** (3 Nov 2026, daily.html, no SQL): the Month Budget room drew nothing for a month with no entries yet (renderMonthBudget returned early on !entries.length), so on the 1st of a month, or for a month ahead, there was no "Set budgets" button at all. The card now always draws, with spent ₹0 and the full budget left. saveBudgets_: every row now carries user_id: userId, like every other table the page writes (the upsert's conflict key is user_id,ym,section); emptying a box now removes that month's budget for the section instead of silently keeping the old figure; and a failed save shows Supabase's own message ("Could not save budgets: …") instead of a bare alert, so the next failure names its cause.

**MY DAY · ENTRIES: THE "+7 MORE" FOLD AS ITS OWN SECTION IN INK (CA1)** (1 Nov 2026, daily.html, no SQL): the fold of seven fields (Shopping, Entertainment, Hotel stay, Travel booking, Taxes, Card bill, GST) wore the same soft navy as the input boxes above it, so it read as one more field and was easy to miss. It now gets its own heading, "P5–P7 · Lifestyle, Hotel, Taxes" (.subhead.daily.exp-more-head, the same heading and rule as P2/P4), and when CLOSED the box is solid navy ink (var(--accent)) with a soft shadow: "7 fields folded", the seven field names in soft white beneath, and an OPEN ▾ pill. When OPEN it calms to the soft navy state ("7 fields open", CLOSE ▴). On the phone (≤480px) the +7 count pill hides (the words already say 7) and the heading tightens its letter-spacing so it stays on one line. The fold still re-closes on every visit, and past-day summaries still hide it. Mocks deleted.

**MY DAY · TRENDS: ALMANAC INVESTMENT NOW MATCHES THE CALENDAR YEAR** (1 Nov 2026, daily.html, no SQL): the All-Time Almanac's Investment total for a year (_almYearSummary 'invest') skipped any month where redemptions beat new money: that month counted as 0 instead of its negative net, so a year with a big redemption read higher than the Calendar Year cash-flow card, which adds every day's regular + top-up + direct equity + global − redemption. The year total is now the plain sum of every month's net (_almNetInvest), the same arithmetic, so the two agree. The month bars are unchanged: a net-negative month still shows as an empty slot, since a bar can't go below the line. The ★ peak year follows the corrected totals.

**MY MIND: OPEN NOW AND SETTLED ON THEIR OWN ROWS (S1) · NOTHING OPEN AS ONE BAND (P1) · SETTLED WITHOUT CIRCLES (D1 · T1)** (31 Oct 2026, why.html, no SQL): S1: the two record boxes no longer sit side by side on a desktop; each takes the full width, Open now above Settled (.mm-recs is one column everywhere), so long knot titles stay on one line. P1: when no knot is open, Open now shrinks to its heading row alone, with "NOTHING OPEN" on the right in the same small grey capitals as the Settled count (.mm-ob.none, .mm-obh). On the phone it is the exact twin of the folded Settled box (same padding, heading margin 0 on both), and the words never wrap. The old "Nothing open." line is gone. A knot you are living with still shows under the band. D1 + T1: settled knots lost their circles and the line joining them. A hairline now separates items, and each title gets a short 22px stroke in its door's colour beneath it instead of a full underline, so a long record never looks like a page of links. Nothing else in the rows changed (date · door, ending chip, days, delete). Possible later: fold the record after the latest five once it passes a dozen (T3). Mocks deleted. h_mind.js +1 check.

**MY MIND: OPEN NOW AND SETTLED IN THEIR OWN COLOURS (C3) · WHAT HELPS YOU MOST IN INK (W2)** (31 Oct 2026, why.html, CSS only): C3: the two record boxes stay almost white, with a 5px top band and the faintest tint of the same colour: gold #d9b84a for Open now (.mm-ob: still in your hands, the colour of the next-step chips) and green #2f6146 for Settled (.mm-tl.mm-sb: the settle button's colour). Their edges take a light gold or green line. W2: the "What helps you most" tile was gold, which repeated the new gold band just below it, so it is now white like the other two tiles, with its chips outlined in ink (#mmAid .mm-at.help, raised specificity because an older rule sets the gold). Nothing inside the boxes changed. All harnesses pass.

**MY MIND: "FOR THE RECORD" AS A NOTEBOOK PAGE (R2)** (31 Oct 2026, why.html, no SQL): Settle's step 2 kept its layout and B3 headings, but three parts were hard to read or didn't invite input. The hints under the headings (.mm-sh3s) are now readable: italic, dark ink #3a445c, 15px, with a gold margin bar on the left like a note. What helped is two columns of tick rows (.mm-hrow: a gold left bar, a round tick that fills gold when picked, "+ add your own" dashed), the same feel as the doors and the endings. The two writing boxes are notebook paper, as in My Lenses' "Where I used it": pale sage #f3f6ef, a red margin line, a faint ruled line, the placeholder and your words in the handwriting font, so the box says "write here" without an instruction. Saving is unchanged. h_audit.js 72 checks.

**MY MIND: NO GATE (G2) · HELPING ONLY WHERE IT MATTERS (H3 · Q3)** (31 Oct 2026, why.html, no SQL): G2: the check's gate card is gone; it cost a tap every time. After the desk the path lands on the first check, which carries the gate's gentle words as one soft line above the question: "A quick check on how I'm seeing this · four short questions · skip it on a hard night" ("skip it" goes to the next step; the line shows on the first card only). "end the check" stays on every card. The cursor waits on the first unanswered check until the check has been left once (desk.ck_gate is set whenever you move from a check to any other stop), so coming back half-done opens the next unanswered check, and after that the optional checks never hold the path up. On the phone rail one "The check · optional" row stands for the checks (tap opens the first unanswered); the desktop map lists the checks under "The check"; the progress line still counts the whole check as one dash; the record keeps its one check card. Back from the next step now goes to the last check. H3 + Q3: the card that held both "What is helping, so far?" and the Settle button is split by the kind of knot. An OPEN knot's foot is one green bar, "When it's over, settle it. You'll say how it ended and what helped." + ✓ Settle this knot. What helped is asked once, in Settle's step 2. A knot you are LIVING WITH may never end, so it keeps the chips under "What helps on the hard days?" ("Tap what helps; it builds up over time.") and settling becomes a quiet line, "If it ever feels over, settle it." Chips tapped earlier on open knots stay saved and still fill Settle's step 2. h_mind.js, h_whyme.js, h_dilemma.js and h_audit.js were updated (h_audit.js 70 checks).

**MY MIND: THE FIVE OTHER DOORS IN PLAIN WORDS (CW)** (31 Oct 2026, why.html, no SQL): the last of the plain-words pass. Rahul reviewed the remaining wording, agreed six checks needed it and then reworked three Values checks too. Changed in MM_CKW: Overload Values (OVa) "Am I busy with what matters most to me, or with other people's priorities?" (What matters most / the rest can wait · Other people's priorities / what matters is waiting). Challenge Ego (CE1) "Am I doing this for me, or to prove something to others?" (For me / I'd do it even if nobody saw · To prove something / I want to be seen doing it); its Ego signs are removed (they were about arguments; MM_CK_NOSIGNS.cha). Challenge Values (CHb) "Is this my goal, or someone else's?" (My goal · Someone else's / I'm doing it because others expect it). Conflict Avoiding (CA1) "Is there a talk I keep putting off?" (No, I'll have it / or it isn't the right or safe time yet · Yes, I keep putting it off / it would help, and I'm avoiding it). Conflict Values (CV2) "Would I be proud of how I'm handling this?" (Yes, proud of it / fair to both of us · Not really / I'm trying to come out on top). Loss Ego (LE1) "Am I hiding how much this hurts?" (Not hiding it / or keeping it private, by choice · Hiding it / I need help but won't ask). Not sure Avoiding (NA3) "Is there something I don't want to look at?" (Nothing like that · Yes, there is / I know what it is). Not sure Values (NSa) "Am I living the way I want to, lately?" (Mostly, yes / just a hard stretch · Not really / this isn't how I want to live). The gate hints follow each. Overload, Challenge, Conflict and Not sure's Values no longer name the pillar (by choice); Anxiety, Insecurity and Dilemma still do, and Loss never did. Unchanged: every other check on these doors. Old answers keep their saved words. Mocks deleted. h_whyme.js updated; h_audit.js 65 checks.

**MY MIND: SETTLING IN TWO STEPS (T3 · B3)** (31 Oct 2026, why.html, no SQL): the settle pop-up was one long form of bare capitals (RESOLVED, FADED…), the knot's title in grey capitals, and a full date box. Now there are two steps. STEP 1 "How did it end?": the knot's line in italic, then each of this door's endings as a row with its plain meaning (MM_OUT_MEAN: Faded · it stopped mattering; Accepted · I've made peace with it; It happened — I coped · it came true, and I got through…) and a round tick that fills green. The Became a plan / Became a decision explanations show under the list when picked. Cancel / Next →; Next with nothing chosen says "Pick how it ended first." in place. STEP 2 "For the record": the chosen ending as a green chip (tap to go back and change), then three B3 headings, each an upright serif heading with a rule beneath and a one-line hint: What helped (Anything that eased it, even a little.: soft serif chips, gold when on, + add), In a line, for the record (What actually happened.: written in the handwriting font), What I'd tell myself next time (It comes back the next time you open a knot at this door.). The date is one line, "SETTLED TODAY · 31 OCT 2026 · CHANGE", which opens the date box. ← Back / ✓ Settle (green, the settled colour). Saving is unchanged. h_folds.js clicks Next before Settle; h_audit.js 62 checks.

**FIX: MESSAGES HIDDEN BEHIND POP-UPS; "OPEN THE KNOT" SEEMED DEAD** (31 Oct 2026, why.html): Rahul tapped Open the knot with the line empty and nothing seemed to happen. The button did answer ("Say it in a line first"), but the toast sat at z-index 400, under the modal overlay at 900, so it was invisible, and the same was true for every toast raised from inside any pop-up in the app. The fix has two parts. (1) .toast is now z-index 1000, above every pop-up. (2) The knot form says what is missing where it is missing (mmKNeed_): a rust italic line under the box ("Say it in a line first — a few words is enough.") or under the doors ("Which is it? Pick the one closest."), a brief rust ring on the field, the box focused; the line clears as soon as you type or pick a door. A safety net was also added: if opening the form ever throws on a device, the form still opens and the reason shows on screen (openMmKnot_ wraps mmOpenKnotForm_). h_audit.js 56 checks.

**MY MIND: "SAVED" IN THE SAME POP-UP (X2)** (31 Oct 2026, why.html, no SQL): opening a new knot used to close the form and open a second pop-up on top ("Saved. It's written down. · Stop here / Start the desk"). Now the form's own pop-up turns into the saved view in place: #mmKnotModal holds #mmKForm (the form) and #mmKSaved (a green tick, "Saved. It's written down.", your line in italic, "You can stop here. The desk will wait for morning.", Stop here / Start the desk →). Stop here closes it ("Kept. Sleep on it"); Start the desk opens the knot's page. Every new opening of the form resets it to the form view. #mmSavedModal is gone. Editing an existing knot still saves straight away with a toast. h_mind.js and h_audit.js updated (h_audit.js 54 checks).

**MY MIND: "SOMETHING'S ON MY MIND", ONE CLEAN PAGE (K1)** (31 Oct 2026, why.html, no SQL): the sixty-second door asked for six things at once (nine tinted cards, a line, a pillar, a next step, a date) when only the line and the door are needed. Now: the title, an italic sub "Sixty seconds. The rest can wait for morning.", then "Say it in a line" FIRST (you know what is wrong before you know which door it is), then "Which is it? · a second if it's both" with the doors as the same slim rows as the My Mind page: Feeling | Facing in two columns under their serif headings, each row the door's own sentence with a left colour bar and a round tick that fills in the door's colour when chosen (.mm-prow, .mm-ptk), and Not sure as one dashed row across the foot. On a narrow phone (≤520px) the columns stack. The next step (with its date and the Loss / Dilemma quick chips) and the pillar fold behind "+ A next step" and "+ A pillar" (mmKFold_). Editing a knot that already has a step or a pillar opens those folds. Then Cancel / Open the knot, and the quiet safety line at the very foot. Still allowed: two doors, editing through the same form, delete behind the pencil, and "Saved. Stop here / Start the desk" after. The modal is wider (580px) for the two columns. No autofocus on a new knot (the phone keyboard would cover the doors). Mocks deleted. h_mind.js and h_audit.js updated (h_audit.js 53 checks).

**MY MIND: BIGGER DOOR ROWS, THE DOOR AS A POP-UP (S2 · P1 · F3)** (31 Oct 2026, why.html, no SQL): S2: the door rows a size up: the name 12px mono (was 9.5px), the question 17.5px (was 14px), the count 28px (was 20px), the row padding 13px 16px, the column questions 1.3rem. On a phone the names are 11px and the counts 22px, still names and counts only. P1: tapping a door no longer opens a panel under the columns. It opens a pop-up over the dimmed page (#mmDoorModal → #mmDoorPop, the app's modal-overlay), and the door's row stays lit while it is open. F3: the pop-up's heading is filled with the door's colour (a gentle shade from --a into the corner), with the name as a small white tag, the question in larger white italic, and "n OPEN · n SETTLED" beneath. Below: every open knot at the door (no "+n more" cap now that it scrolls), + Open a knot here, and n settled at this door. Close with ×, a tap on the dimmed page, Escape, or the phone's Back (opening pushes one history step; popstate closes it; closing by ×/tap/Escape steps back). Tapping a knot, + Open a knot here, or the settled link closes the pop-up first; the settled link also unfolds Settled on a phone. Mocks deleted. h_mind.js updated (114 checks).

**MY MIND: THE INDEX REDESIGNED (M4 · N4)** (30 Oct 2026, why.html, no SQL): on a wide screen the nine doors were nine tall tinted cards, one per row, ahead of everything else. Now (M4) the two family questions are real side-by-side columns: "What am I feeling?" (inside me: Anxiety, Insecurity, Overload, Dilemma) and "What am I facing?" (out in the world: Obstacle, Challenge, Conflict, Loss), each door a slim white row with a left colour bar, its name in mono, its question in italic (one line, clipped on desktop; hidden on a phone, where only the name and the count show), and the open count (grey at 0). Not sure runs across the foot as one dashed row, "can't tell which? something's off…". Tapping a door lights its row and opens its knots in a full-width panel beneath the columns (.mm-dpanel; a half column was too narrow on a phone), with + Open a knot here and the settled-at-this-door link as before. Order: count line + button, the doors, the evidence tiles (moved below the doors), the monthly and one-year cards, the record, the quiet line. THE RECORD (N4) is two boxes side by side on desktop, stacked on a phone: "Open now" is a slim table, one row per knot, with a colour bar (split in two colours for a two-door knot), the title, the next step and its date ("by 3 Nov", rust "was due 28 Oct" once passed; "no step yet" in rust italic; "sitting with it" in graphite for Loss), the know-by tag, and how long it has been open on the right. The door and pillar names show on hover. Living with it are the last rows, with a dotted bar and "◐ LIVING WITH IT · SINCE SEP 26". "Settled" keeps the timeline with its stamps. On a phone it folds to one line, "Settled · 4 settled · 2 never happened ›", until tapped (mmSetOpen_). Not sorted by urgency: a late step only turns rust (Rahul's choice; sorting was offered). Mocks deleted. h_mind.js, h_time.js and h_audit.js were updated (h_audit.js 48 checks); all harnesses pass.

**MY MIND: OBSTACLE AND DILEMMA IN PLAIN WORDS (OW A2 · V3 · DW Ea · R2 · Aa · Va)** (30 Oct 2026, why.html, no SQL): the same plain-words pass as Anxiety. OBSTACLE: Ego, Reality and Why me stay as they were. Avoiding (A2) "Am I waiting instead of asking for help?" (I've asked / or I'm waiting for a good reason · I'm just waiting / I haven't asked yet). Values (V3) "Would I be happy if people saw how I got past this?" (Yes, nothing to hide / an honest way through · Not really / it's a shortcut I'd regret). V3 does not name the pillar, by choice. Gate hints: "asking for help", "nothing to hide". DILEMMA, blended from Rahul's mix: Ego (Ea, from E1 + E3) "If nobody ever knew, would this still be my choice?" (Still mine · Maybe not / I'm trying to please someone). Reality (R2) "Am I sure about the downsides, or just imagining them?" (Sure about them · Imagining them / I assumed the worst). Avoiding (Aa, from A1 + A3) "Am I waiting because both feel hard, hoping it will decide itself?" (No, I'll decide · Yes, just waiting / letting time choose for me). Values (Va, from V1 + V2 + V3) "In five years, which choice will fit {pillar}, even with what I give up?" (I can see which / and I'm ready to give up the other · I want both / hoping to lose nothing). Gate hints: "my choice, or theirs", "downsides: real or imagined", "waiting for it to decide itself", "five years from now". Old answers keep their saved words. Mocks deleted. h_audit.js: 47 checks.

**MY MIND: ANXIETY IN PLAIN WORDS (W2 · E4 · I1)** (30 Oct 2026, why.html, no SQL): every Anxiety check said "fear", which read heavier than ordinary worry and made the four checks blur together. The new MM_CKW.anx wording: Ego (E4) "Am I more worried about people's opinion than the thing itself?" (The thing itself / not what people think · People's opinion / that's the bigger part of it). Reality (W2) "Am I sure this will happen, or am I guessing?" (I've checked the facts · I'm guessing the worst). Avoiding (W2) "Am I avoiding a useful step because it feels uncomfortable?" (Facing it · Avoiding it / to escape the uneasy feeling). Values (W2) "Is the way I'm reacting true to {pillar}?" (True to it / uneasy, and still choosing well · Worry is deciding / this isn't the real me). Insecurity Reality (I1) "Is this a fact about me, or a feeling about me?" (A fact, fairly seen · A feeling, not a fact). The gate hint for Anxiety Reality now reads "facts, or guessing". "Not sure" is unchanged. Old answers keep the words they were given (the bug-3 snapshot); only new answers use these. Mocks deleted. h_audit.js: 45 checks.

**MY MIND: THE CHECK, ONE GATE THEN ONE CARD EACH (F2)** (30 Oct 2026, why.html, no SQL): AU-E had put every check in one shared box, which Rahul found crowded: four questions with different jobs read like a form. Now the check starts with a GATE stop (check:gate): "A quick check on how I'm seeing this?", each check on one line with a short hint in the door's terms (MM_CK_HINT plus MM_CK_HINT_DOOR, display only; e.g. Anxiety Ego "how others see me", Loss Why me "time to grieve, no deadline"), then **Start the check →** or **not now**. Coming back, the gate shows the answers already given, in the handwriting font, and the button reads **Continue →**, which opens the first unanswered check; tapping any line opens that check. Each check is then its OWN stop (check:<key>) and card: the eyebrow "THE CHECK · 2 OF 4 · REALITY", a flow line of every check of this knot (mmCkFlow_, filled when answered, ringed when open, each node tappable), the door's own question and three answers (S2 v3, unchanged), the door tabs on a two-door knot (O2 + T3, unchanged), and the signs only where they fit; they never pick the answer. Buttons: ← Back · Next → (the last check reads "Done · next step →") · end the check. Leaving the gate marks desk.ck_gate, so the path's cursor never waits on an optional check again (mmCursor_ skips check cards; the gate stands for them). Back from the next step returns to the gate. The gate and its checks are ONE dash in the progress line, so an Anxiety knot still shows 8 dashes. On the phone rail only the open check card shows; the gate row stands for the rest. The desktop map lists "Start · optional" with each check indented under it. The record keeps one check card, a row per check, in the saved words. Mocks deleted. Tests: h_mind.js, h_whyme.js, h_dilemma.js and h_audit.js updated (h_audit.js 43 checks); all harnesses pass.

**MY MIND: THE AUDIT PASS (3 bugs + AU-A to AU-I)** (30 Oct 2026, why.html, no SQL): after an independent audit, Rahul picked everything except search/filters and the 0–10 intensity tap. BUGS: (1) Reopen cleared the ending while the toast said it was kept; now outcome, date, line, lesson and what helped move into desk.endings[] first, shown as "EARLIER ENDING" on the knot, in print and in the export (mmReopen_, mmEndingsHtml_). (2) The plan hint and the Decisions rating placeholder showed a literal \u2014 in static HTML; now &mdash;. (3) Old answers were re-shown in today's wording and signs were kept by list position. Now each answer saves a snapshot <key>_w = {v, q as asked, w, s, d door, on} (mmCkSnap_) and signs are kept as text <key>_st (mmSignTexts_); the record shows the snapshot (mmCkShown_, mmCkAsked_). On load, mmFreeze_ freezes any answer held only by key or index into today's words, once, without touching updated_at. Trap: those old answers now read in 30 Oct 2026 wording forever. A: one quiet, permanent line at the foot of the index and the door: Tele-MANAS 14416 (free, 24×7) · Emergency 112 · "+ add my person" (name and number in user_prefs.mm_person, tap to call). Numbers checked 30 Oct 2026 against government sources. No pop-ups, no detection. The Anxiety Facts row adds "if a doctor or another professional should check it, that is a fact worth getting". B: a new Anxiety ending, "It happened — I coped" (happened, green stamp .coped); the tile adds "n came true — and you coped"; the echo reads "came true, and I coped". C: Settle asks "What I'd tell myself next time" (desk.lesson, prefilled from the Insecurity desk's "The line"); the echo shows "LAST TIME YOU TOLD YOURSELF" with your last two lessons at the same door (mmLessons_), and the record shows NEXT TIME under the ending. D: Ego signs show only on Conflict, Challenge, Obstacle and Dilemma (MM_CK_NOSIGNS); signs no longer pick the answer ("only to help you see; the answer stays yours"). Why me is dropped from Overload; any check a door no longer asks still shows when it was already answered (mmCks_). E: the checks are ONE optional stop "The check · optional" (id check:all, kind checks); each question is a row that opens in place, and the first unanswered one opens by itself (mmCkOpen_). Anxiety's path is 8 stops instead of 11. There are no "n / 11 written" or "n OF m" counts; the dashes stay. The monthly and one-year cards moved below the doors. A new knot asks "Saved. Stop here / Start the desk →" (#mmSavedModal) and no longer raises the keyboard over the doors. F: every desk example comes in three (work, health, family), and a knot always gets the same one (mmEx_ hashes its id); the dated ones (Q2, SEBI, GST) are gone. G: "◐ Living with it" (desk.carry = {on}, status unchanged, so no SQL) on Loss, Obstacle, Overload, Conflict and Not sure only, not on Anxiety, Insecurity, Challenge or Dilemma, where waiting can hide avoidance. It is never in the monthly card and has no "usually settles in" line. It gets its own LIVING WITH IT shelf in the record, its own stamp and a count-line entry, plus Back to open and Settle. Settling clears it. Not built: the optional yearly anniversary look-back. H: a My Mind chapter in the export's my-why.html with every knot in full (mmKnotDoc_: questions as asked, answers, check words, signs, ending, lesson, helped, earlier endings); "Print this knot" at the page foot; ids in pillars.json and circle.json; mind.json adds id, door/pillar/who/decision/outcome names; the read-me names mind.json. I: a ninth door, Not sure ("Something's off and I can't name it", stone #5c5a4e, mm-G, its own shelf "Can't tell which?"). Its desk asks what's happening, what I feel and what I need (keys g_what, g_feel, g_need), then a three-question check (Reality, Avoiding, Values, in its own words) and the next step. Also: mmUsual_ counts either door, like the echo. Not done (J): search/filters on the record, the intensity tap, merging "walk"/"a walk" tags, hiding the pillar chips on the My Mind tab. Tests: new h_audit.js (40 checks). h_mind.js (108), h_whyme.js and h_dilemma.js were updated to the one-stop check; all harnesses pass.

**MY MIND: TWO DESKS, BOTH NAMED (M2)** (30 Oct 2026, why.html, no SQL): On a two-door knot the first desk said only "The desk" and the second "Challenge · the second door". Now each desk is headed with its door's own coloured pill plus "desk", e.g. [INSECURITY] desk and [CHALLENGE] desk (mmSecHtml_, .mm-dpill), in the map, the record and the progress caption. The open card's eyebrow reads "CHALLENGE DESK · THE GOAL". The two desks carry equal weight, with no "first/second". A one-door knot keeps "The desk". The second desk's stops, map dots, buttons and progress dashes now take the second door's own colour instead of the first door's (mmSty_ sets --pgs / --pgt from MM_HUE, which is now shared with the page head). h_mind.js: +1 check.

**MY MIND: TWO-DOOR CHECKS - LOSS LEADS, DOOR TABS (O2 + T3)** (30 Oct 2026, why.html, no SQL): S2's "first door's words" made a two-door knot's questions depend on tap order, and could give grief the harsher words when Loss was the second door. Now O2: when Loss is one of the doors, its words lead every check it asks; otherwise the first door leads (mmCkDoors_ / mmCkDoor_ / mmCkRow_). T3: when both doors ask a check, a short line of door tabs sits above the question, "ASKED AS [LOSS] [ANXIETY]", in the doors' own colours with the speaking door filled (.mm-asw). Tapping the other tab switches the question and the calm and caught cards to that door's words (mmCkTab_, reset on every open). The answer is one answer whichever tab is showing: the tab changes words only. No tabs when just one door asks the check (e.g. Avoiding on Anxiety + Loss). The record and the row's name follow the leading door. Chosen over O3 (both questions stacked on the card), to keep a first-time reader on one question. h_whyme.js: 23 checks.

**MY MIND: EACH DOOR ASKS THE CHECK IN ITS OWN WORDS (S2 v3, frozen)** (30 Oct 2026, why.html, no SQL): The same check sentence on every door read unnaturally; Reality's caught card "I was filling gaps with fear" was an anxiety sentence on a Loss knot. Now each door has its own question and its own calm and caught cards for each check it asks (MM_CKW, 36 rows across 8 doors). The words were drafted, reviewed twice by another LLM and frozen in v3, so further changes come from real knots, not more theory. Shared on purpose: "Not sure" (the third answer on every check), the "Help me look" signs (behaviours that read the same anywhere, and keep Phase 3 patterns comparable), and the stored answer clear / unsure / caught, so every old knot reads in its door's new words. {pillar} becomes "the <name> pillar", or "what matters to me". A two-door knot uses its first door's words, falling back to the second door's for a check only the second door has (mmCkRow_ / mmCkDoor_). Per-door exceptions: on Loss the Why me row is named "Gentle with myself" ("Am I giving myself time to grieve, without a deadline?"), its Not sure reads "I can't tell yet", and it shows no signs, since the why-me signs would undo the gentle question (MM_CK_LBL / MM_CK_UNSURE / MM_CK_NOSIGNS). Loss Values never names a pillar. Checks also moved: Avoiding joins Anxiety ("Am I avoiding a safe, useful step just to escape this fear?"), so an Anxiety knot is 11 stops. On Conflict, Why me is replaced by My part (k:'part', after Reality): "What am I responsible for here, and what am I not?", with no signs. Caught cards name the behaviour ("Trying to impress others", "Stuck on my way") rather than "Caught it in me". Declined from the reviews: Control checks (the Anxiety desk's "Mine · not mine" and Overload's Keep/Drop/Delegate/Defer ask it), an Uncertainty door (the Anxiety desk's "The unknown"), and a third answer (it exists). h_whyme.js: 18 checks. h_mind.js: Anxiety counts now 11.

**MY MIND: THE DILEMMA DOOR (DL1) AND THE ONE-YEAR LOOK-BACK (DL2)** (29 Oct 2026, why.html, no SQL): This reverses Phase 2A's "Dilemma handed to My Dreams & Decisions", on Rahul's distinction: a decision is planned calmly, a dilemma is the stress of being torn. Stress belongs in My Mind; the plan is handed over through the ending "Became a decision".

DL1, the door: door 'dil', "Dilemma · torn between two things that matter", picked as "I'm torn between two things that both matter". It is the fourth door on WHAT AM I FEELING? (anx, ins, over, dil), so both shelves now have four and nothing spans. Deep teal .mm-D #2f6b70 on #eef6f6. The desk has five rows: The choice · A third way (false either/or) · What each costs (two boxes, lose_a / lose_b) · One-way or two-way · The loss I can live with. Values is not a desk row: the Values check asks it against the pillar. Checks: Ego, Reality, Avoiding, Values ('dil' joins Avoiding's doors; Why me is not asked, since being torn between two goods isn't self-pity). That makes 10 stops. Quick chips on the next step and in the picker: Decide by … (two weeks) · Sleep on it for a week · Talk it through with one person. They share mmQuickFor_ / mmQuickFill_ with Loss's chips. Endings: Chose one · Found a third way · Became a decision · Faded (MM_OUTS chose / third).

DL2, the look-back: 365+ days after a dilemma settles (door or second door), the index shows one card above the monthly "waited" card, oldest first. "A year ago you were torn: <the choice>. <settled line>." It asks two separate one-tap questions, "Was it a good choice, with what I knew then?" (Yes · Mixed · No) and "How did it turn out?" (Well · Mixed · Badly), so a good choice that met bad luck is never filed as a bad choice. Answers are kept on the knot as desk.look {choice, turn, on}; one answer keeps the card for the other. "Not now" sets look.skip to the month. The settled knot's ending shows "A YEAR ON · GOOD CHOICE: Yes · TURNED OUT: Badly".

DL3 (patterns: what you tend to choose, how choices aged; lens suggestions) waits for Phase 3. h_dilemma.js: 12 checks. h_mind.js: door counts updated (eight doors, two shelves of four).

**MY MIND: THE AVOIDING CHECK (AV2) · CONFLICT'S "MY LINE"** (28 Oct 2026, why.html): Two additions came from another LLM's review; its Reality, Values, Control and Responsibility were already covered.

(1) AV2: a fifth check, "Avoiding", asks "Am I putting off something important because it's uncomfortable?". It sits before Values, on Obstacle, Challenge, Conflict, Overload and Insecurity; not on Loss, where sitting with it is honest, nor on Anxiety. Answers: "Facing it · or resting on purpose — not hiding" (rest is never counted as avoidance) / "Not sure · I may be stalling" / "Caught myself avoiding · busy with easier things". Signs: waiting for a "right time" that never comes · doing the easier things first, again · telling myself it will sort itself out · dreading one call or conversation · none of these. They work like Ego's and are stored as avoid / avoid_signs / avoid_none / avoid_by in desk.check.

(2) Boundary, simplified (S2 + a third box): Conflict's "Flexible · fixed" row becomes "My line", asking "Where is my line?", with three boxes: I can give on · I won't give on · If it's crossed, I will. The first two keep the keys nego / not, so old answers stay in their boxes; the third box (key cross) is optional. No new stop. A one-tap "My line" check (S1) was declined: it would have made Conflict 12 stops and half-repeated this row.

A Conflict knot is now 11 stops, a Challenge knot gains one. No SQL. h_whyme.js: 13 checks. h_mind.js: two counts updated (a Challenge + Anxiety knot is 15 stops; a settled Challenge knot shows 4 check rows).

**MY MIND: THE WHY ME CHECK (N1 · D1)** (28 Oct 2026, why.html): A fourth row in The check, the self-pity check, comes after another LLM's review. It is named for the loop, not the person: "Why me", asking "Am I stuck in 'why me', or seeing what I can do?". It sits between Reality and Values (MM_CHECK k:'pity'). D1: it appears only on doors where "why me" happens (doors: loss, ins, obs, over, conf), including through a second door; Anxiety and Challenge keep three checks. Answers, with keys clear / unsure / caught as the other checks: "Not stuck · it hurts, and I can see what I can do" / "Not sure · I may be circling it" / "Caught a why-me loop · I keep going round the unfairness". On a Loss knot the calm card reads "Grieving, not stuck · this needs time, and that's fine" (mmCkCard_), so the check never pushes a grieving person to act. "Help me look" has three signs (asking why me without learning anything new · sure it's more unfair to me than to anyone · not seeing the choices or help I do have) plus None of these. As with Ego, a sign nudges the answer to caught and none nudges it to clear, never a lock. Rest and grief are deliberately not signs. Signs are now per check: data-mmsign="<key>:<i>", stored as <key>_signs / <key>_none / <key>_by (Ego keeps its keys; old ego data reads unchanged). It is stored in desk.check, so no SQL. Declined from the review: its 9 categories, its "Layer 3", and "Self-pity" as the visible name (being "caught" in it reads as a verdict). h_whyme.js: 9 checks; h_mind.js sign selectors updated.

**MY CIRCLE PERSONA: THE LONG NOTE FOLDED (N1)** (28 Oct 2026, why.html): While reading, the long note starts folded every time a person is opened. Only its heading shows, "The long note · 86 words ▸". Tapping the heading (#pNoteHead, role=button, Enter/Space too) opens it, and tapping again folds it (pNoteOpen, pNoteFold_). The note body, its album and its dates hide while folded. Edit always opens it so you can write, with no arrow shown. Done returns to reading folded. An empty note stays hidden as before. N2, a faint first line, was declined: it would show the page's most private sentence to anyone glancing. h_persona.js: 53 checks.

**MY CIRCLE PERSONA: PIN WHO SHOWS ON THEIR PEOPLE (P2)** (28 Oct 2026, why.html): In Edit, each living person in Their people has a 📌 (data-pplpin, faint when off). Pinned people's first names go on the button, followed by a quiet grey "+N" for the rest ("Nikhil · Anaya +5"). With no pins, the button shows the first three names, then +N. The box still lists everyone in your order, with no pin marks while reading. People in memory can't be pinned (pParse drops a pin on a past person). There is no limit, but two or three fit. The button stays on one line on a phone (nowrap; names cut with … at min(230px, 100vw − 230px)). h_persona.js: 48 checks.

**MY CIRCLE PERSONA: THEIR PEOPLE AS A BUTTON (B3)** (28 Oct 2026, why.html): Their people left the page body and became the second button in the hero row (#pBtnTp, data-pan="tp"), after Who they are. Instead of a count, the button carries their first names ("Nikhil · Anaya · Meera", cut off with … when long), or "none yet". It opens a soft olive box (#pPanTp, .pan-tp #f6f7f3, ink #4a5a3c), one box at a time like the others, holding the same L1 list (age, line, in memory, IN MY CIRCLE →). In Edit, the box holds the edit rows and an Add button, which is hidden while reading. Their people left the "not written yet" footnote, since the button is always there. h_persona.js: 45 checks.

**MY CIRCLE PERSONA: THEIR PEOPLE (L1) · FAMILY BOX DROPPED** (28 Oct 2026, why.html): A new section, "Their people", sits right after Key facts. It holds the people close to this person, stored in the page JSON as people[{id, n name, r relation, b birth year, note one line, past, pastOn}]; no SQL. Reading view (L1): one quiet row per person: name in Newsreader, relation in small mono capitals, age on the right, their line below. Age is computed from the birth year each time, so it stays true for 30 years. "In memory" (past) never deletes: those people gather into one pale line at the bottom, "IN MEMORY · Ramesh Deshmukh, father (2021)". If someone else in My Circle has exactly the same name (case-insensitive), the row shows "IN MY CIRCLE →", which saves and opens that page. Edit: each person is a row of fields (name · relation · born · one line · in memory + year · ×), and an add line ("add someone close to them…" with relation, born and one-line fields). As with the rest of the page, nothing is editable in reading mode. Key facts' "Family" box is dropped; old Family text shows only in Edit, labelled "FAMILY · MOVE INTO THEIR PEOPLE", until emptied, and exports keep it. The facts grid sizes to its boxes (--kfn). Their people is in .md, print and the full export, and those now list advice newest first with the pinned quote last, matching the page. "Their people" joins the "not written yet" footnote. h_persona.js: 44 checks.

**MY CIRCLE PERSONA: ADVICE QUOTES IN THE HEADING QUOTE'S STYLE (H1)** (28 Oct 2026, why.html): Every Direct advice quote is now set exactly like the pinned quote under the name: Newsreader italic, 1.14rem, regular (400), line-height 1.45, the same ink. This replaces W2's medium weight from earlier the same day, so one quote style runs across the page. The order (newest first, pinned last), the light date lines and the .p-pinned fix stay. h_persona.js checks that the computed style matches the hero quote's.

**MY CIRCLE PERSONA: DIRECT ADVICE ORDER AND WEIGHT (W2)** (28 Oct 2026, why.html): Direct advice now lists newest first with the pinned quote last, since it has already been read under the name. Quotes are set in Newsreader medium (500); their date lines stay light (400). The user asked for bold, and W2 (medium) was chosen over faux bold, since true bold isn't loaded. The Newsreader font link now loads true italic (ital 400/500) instead of a slanted copy. Fixed: the pinned quote's class "pin" collided with the page container .pin (padding 0 30px 34px, max-width), which skewed its spacing after C removed the old override. It is now .p-pinned. h_persona.js: 37 checks.

**MY CIRCLE PERSONA: PINNED ADVICE WITHOUT A WASH (C)** (28 Oct 2026, why.html): In Direct advice the pinned quote lost its grey-green background, left stroke and bold "PINNED". It looks like every other quote, sits first, and shares the same thin rule. The pin shows only as "· PINNED" at the end of its date line, in the same plain grey mono as the date (.pt weight 400, colour inherited). If the quote has no "about" or date, it reads just "PINNED". The hero quote under the name is unchanged. h_persona.js: 36 checks.

**MY CIRCLE PERSONA: "NOT WRITTEN YET" AS A FOOTNOTE** (28 Oct 2026, why.html): The whisper line (#pEmpty) moved from between the sections to the very end of the page: after the long note, just above Copy / Download / Print, aligned right (.p-empty padding 22px 0 8px, text-align right). Same tiny pale mono capitals, nothing to tap, hidden in Edit. Trap, accepted: on a long page it is seen only at the bottom. h_persona.js: 35 checks.

**MY CIRCLE PERSONA: READING MODE, ONE EDIT (E2)** (28 Oct 2026, why.html): When not editing, a person's page reads like an article. Hidden (CSS on body:not(.p-editing)): every add line (.pad), every "+ Add" (.psa), Add in the Priorities and Who they are boxes, Record in Conversations, the × on each conversation, the Priorities "tap to edit" hint, and "Mark as rising" / "Edit details" under the name. Priorities task circles and the ledger don't react to taps (the ledger now guards too), and key facts are plain text with no Edit of their own (editingFacts = Edit only). The page's one Edit brings all of it back at once, and Done returns to reading. The four buttons, Copy, Download and Print stay, since they only open things to read. The "Not written yet" chips are gone. In their place, E2 is one whisper line: tiny pale mono capitals (0.5rem, #b4b6ae), "NOT WRITTEN YET · KEY FACTS · …", nothing to tap, hidden in Edit. An empty long note is hidden in reading mode. Trap, accepted: logging a quick conversation now takes Edit, then Record, then Done. h_persona.js: 34 checks.

**MY CIRCLE PERSONA: WHO THEY ARE AS A BUTTON (C) · LEARNING RENAMED (R2)** (28 Oct 2026, why.html): "Who they are" is no longer a section on the page. It is the first button in the hero row (#pBtnWho, data-pan="who"), ahead of Priorities, Conversations and How to deal. It shows three small squares in the trait/behaviour/bias colours with their counts, or "none yet". It opens a soft lilac box (#pPanWho, .pan-who #f7f6fa, ink #4f4570) holding the traits, behaviours and biases, one box at a time like the others (pPan includes 'who'). The one-line read stays on the page under the pinned advice (#pRead, "MY READ OF THEM", Newsreader italic, *word* highlight), so the page still says who someone is at a glance. While you edit the read inside the box, the hero copy steps aside. With no read yet, its add line sits at the top of the box. Any trait/behaviour/bias add opens the box first (pFocusAdd_). "Who they are" left the "Not written yet" chips, since the button is always there. R2: "Indirect learning" is now "My indirect learning" with "and introspection" as a quiet italic second line. The empty-line hint is "something you learned from them, or about yourself…", the chip reads "My indirect learning & introspection", and .md, print and export headings are renamed to match. h_persona.js: 30 checks.

**FIX: MY CIRCLE PERSONA LINES LOST WITHOUT ENTER** (28 Oct 2026, why.html): On a person's page, the add lines (traits, behaviours, biases, direct advice, indirect learning, how to deal, the one-line read) kept text only on Enter. Text typed and then left by tapping Done, Back, elsewhere, or by leaving the app was dropped. Key facts were fine because they save as you type. Now any add line you leave with words in it is kept (pCommitPending_): on leaving the line (focusout), on Edit/Done, on Back (closePerson), and on the page-hide flush. The leave-site guard also counts unsent add-line text as unsaved. Enter still works as before and keeps the cursor on the next line. h_persona.js: +4 checks (Done, a tap elsewhere, Back).

**MY LENSES, THE LENS PAGE: ALWAYS OPEN · THE NOTEBOOK AT THE BACK (P3 · B1 · S1 · G3)** (28 Oct 2026, favourites.html): Three changes to the lens page. (1) No fold: the idea, example, trap and related are always open, drafts too. Order: the questions, the idea, an example, the trap, related, then the notebook last. (2) P3: "Where I used it" is a notebook sheet at the end of the lens: pale sage paper #f3f6ef (G3), border #dfe6d6, rules #dde4d3, a red margin line #eab4aa, three punched holes, the heading in Caveat. Everything you write there is in your hand, in the My Mind pen: Caveat, blue-black #22336b with a faint bleed. That covers the saved entries (where = 1.375rem, what it showed = 1.1875rem in #3d4f86) and the add line as you type. The add line's month is a small mono label ("OCT 2026", dashed underline); tapping it opens the month picker, so the browser's own month box never shows. Printed parts stay in Fraunces, so your words and the book's never blur. (3) B1 · S1: one pill under the status line, with a notebook icon, "Where I used it", the count (hidden at 0) and an arrow. Tapping it glides the page to the sheet, which glows once (lnGoNotebook_). The draft note now says the first line goes in Where I used it, "at the end". Caveat 600 was added to the font link. h_lenses.js: 22 checks.

**MY LIBRARY, MY LENSES L1: A SHELF OF MENTAL MODELS (I1 · G1 · D2)** (28 Oct 2026, favourites.html + migrate_lenses.sql): A new My Library section, "My Lenses", built to be used for 30 years. Each lens is one bookmarks row (section 'lenses'): title = name, essence = its one line, category = family, note = the idea, plus one new column `lens jsonb` = { qs[], ex, trap, rel[], status, uses[{id,on,what,showed,from}], ord, seed|own }. Run migrate_lenses.sql once BEFORE uploading. Shelf (I1): five family shelves (Thinking 10 · Decisions 7 · Biases 8 · Systems 7 · Life 6), one row per lens (name, its line, a status tag), with All / Mine / Draft chips. An empty shelf offers "Add the 38 starter lenses" (the 38 reviewed drafts are embedded in the page as LN_SEED, inserted in one go). "Write a lens of my own" sits under the shelves. Lens page (G1, use-first): name, line, the status ladder (Draft → Learning → Using → Mine), then The questions, then Where I used it (T1 line: Enter saves, focus stays). While a lens is a draft, the idea, example, trap and related are folded behind one line, so a draft reads as something to try, not something to study. The first "used it" line moves a draft to Learning. Edit turns every part into a field; the ladder is tapped to move. The hint "move it up in Edit" is hidden once a lens is Mine. Copy, .md and Print are on every lens, and Print Library and Export carry lenses in full. Later, not built: L2 a "Today's lens" line on My Day (R2), L3 "try a lens" from a My Mind knot, its uses shown without the knot title (U-B), L4 patterns. Tests: h_lenses.js (20 checks).

**MY MIND, PHASE 2C: WEEKS, NOT DAYS (W2) · THE MONTHLY CARD (N3)** (27 Oct 2026, why.html, no SQL): W2: time reads in the units a person thinks in (mmAge_): days to 13, weeks to 69 days, then months - on the record rows ('open 5 weeks'), the journey chip ('OPEN · 5 WEEKS') and the meta line; the exact date stays in 'opened 19 Sept 2026'; settled rows keep 'after N days'. On the knot page only (#mmWeeks, grey italic, under the echo): 'With you for 5 weeks. Your anxieties usually settle in about 3 weeks. Not a deadline — just where this one stands.' - 'usual' is the middle (median) of your own settled knots at that door (mmUsual_), shown only once three have settled there and this one is past it (and 14+ days old). Never on the index or the hub. N3: knots that have waited a month (mmWaiting_) = open 30+ days AND (no next step, OR the step's date passed over a week ago); a Loss knot sitting with it counts only once its sit-until date is a week past. When any exist, the room opens with one card above the evidence (#mmNudge, ONCE A MONTH, cream/gold, no red, no count badge): 'Two knots have waited a month or more.' + each title with its age and why (NO STEP / STEP WAS DUE 1 OCT), up to five. LOOK AT THEM opens the oldest at its next-step box; NOT THIS MONTH hides it until the 1st of next month on every device (user_prefs.prefs.mm_nudge_until, merged like pri_tags). Nothing reaches My Day - the room's first rule holds. Harness: h_time.js (11).

**MY MIND, PHASE 2C: THE TWO FOLDS (U1 · D2)** (27 Oct 2026, why.html, no SQL): U1 THE UNKNOWN: the Anxiety desk gains a 3rd stop, 'The unknown' (MM_DESK.anx k:'unknown', knowBy:true): 'What don't I know yet — and when will I know it?' + an 'I'll know by' date (desk.know_by; anx_know_by when Anxiety is the second door). The date is the knot's CHECK-BACK, never the next step's: a dashed blue KNOW BY ticket (#mmKnow, .mm-band.know) under the gold NEXT BY; 'know by 14 Nov' on the record row (.mm-kbr). On the day it turns solid ('Today'; after it 'KNOW BY · PASSED') and the head asks '27 OCT IS HERE · Do you know now? <the unknown>' with WRITE WHAT I FOUND / MOVE THE DATE (#mmKnowDue); from that day the stop shows a 'What I found out' box (desk.found). Writing it closes the check-back (mmKnow_ = an unknown with a date and nothing found, on an open knot). Nothing reaches My Day. Stop ids are index-based, so an anxiety knot's saved cursor (desk._at) may sit one stop early once - harmless. D2 BECAME A DECISION: a new ending on every door except Loss (its desk says 'what I will not rush'). Settling writes a why_decisions row (kind decision, status open, qset both, the full checklist) whose STORY (note_html) starts with the desk as it stood that day: FROM MY MIND · door · settled date, then each answered desk stop (the unknown with its know-by date and what was found), and the next step - a copy, not a live link. The link lives on the knot (desk.decision_id); the decision page finds its knot from that and shows '◆ FROM MY MIND · ANXIETY · 27 OCT 2026 ›' under the title (#dcFromMind, opens the knot); the knot's ending box and its settled record row carry '→ open in Decisions' (rust #9a4b33, .mm-out.decision). Reopen and settle as a decision again: the same decision is reused. Harness: h_folds.js (20); h_mind.js counts updated for the 10-stop anxiety path (104 PASS).

**MY CIRCLE: PERSON PAGE BECOMES A PERSONA FILE (L1/W3 · Q-A/H1 · S1+S2 · D1 · V1 · T1 · A1)** (27 Oct 2026, why.html): Order: name + work tag → band / rhythm / Rising pills → pinned advice under the name (H1) → three buttons → Key facts → Who they are → Direct advice → Indirect learning → Important moments → the long note. BUTTONS: Priorities (Q1–Q4 matrix + ledger), Conversations (the list; its blue chip carries LAST · N DAYS AGO and turns rust past 1.5× the rhythm, so the old Last spoke column is gone from the heading), How to deal (✓ Works / ✗ Avoid). Each opens a tinted box in its own colour (rose / blue / sage), one at a time; the open button takes the same tint. WHO THEY ARE (W3): an optional one-line read (*word* = soft highlight), then Traits #4a6b5a / Behaviours #4f6690 / Biases #9a6a55 as large serif words on a 2px rule in their colour; each note may carry 'seen' (what happened) and a month. Columns show 5, then '+ N more'. DIRECT ADVICE: every quote alike; the pinned one (one at a time) gets a faint sage wash + a small PINNED and also shows under the name. LOOK (V1): section titles are Newsreader serif with a 22px sage stroke; no pills, fills or shadows on headings; no highlighter behind the name (a 44px bar in the band colour instead). TYPING (T1): every list ends with a '+ add…' line: type, Enter, the next empty line is ready; 'seen', 'about', month and pin are optional chips. Adding works in read mode; changing or deleting an entry needs Edit (where each entry becomes inputs with ×). Priorities Add, Record and moments still need Edit, as before. EMPTY (A1): an empty Key facts / Who they are / Direct advice / Indirect learning / Important moments takes no space; they gather in one 'Not written yet' line of chips, and a tap opens that section with the cursor ready. Edit shows every section. DATA: all inside why_circle.page JSON (read, facts{bday,family,work,met}, who[{k,t,seen,on}], advice[{t,about,on,pin}], learn[{t,seen,on}], deal[{k,t}]); pParse now keeps unknown keys, so nothing a newer version adds is dropped. No SQL. OUTPUTS: .md, person print and print-all carry Key facts, Who they are (read + groups), Direct advice (pinned first), Indirect learning, How to deal; Biases print (PRINT-SAFE not chosen). Harness: h_persona.js (20).

**MY CIRCLE: SIX-BAND LADDER + RISING FLAG (P1 · RS-3 · RC-A)** (26 Oct 2026, why.html + index.html + migrate_circle_p1_rising.sql): Ladder is now six bands — Close 1–5 [close] · My Confidants 6–15 [sympathy] · My Active Circle 16–30 [affinity, kept] · My Near Community 31–75 [near, NEW, plum #6d5474 — swapped 27 Oct] · My Outer Community 76–150 [outer, NEW, steel blue #456b7e — swapped 27 Oct] · The Wider World 150+ [wider]. Key `network` is retired: SQL moves those rows to `outer`, and loadCircle bridges any stray `network` row to `outer` on read. Near starts empty — promote by hand (honest direction, no guessing). Caps: Active 15, Near 45, Outer 75. RISING is a flag, not a band: column `rising_since date`. Shows as (1) a strip at the top of My Circle, oldest first, 'rising since Mon YYYY · N mo', band pill, one-tap '→ next band?' (closest band says 'already closest'); (2) a ⬆ RISING chip on the row — A–Z order untouched; (3) person-page toggle 'Mark as rising' / '⬆ Rising since … · unmark'; (4) '(rising since …)' in print and .md, and the column in the zip. RS-3: My Day shows '⬆ N RISING · ANY MOVES?' knock in the first 7 days of each month when anyone is rising (so the flag can't rot). RC-A: any band move clears the flag (savePerson and the strip move both null rising_since). Deploy order: SQL first, then why.html + index.html. Harness: h_circle.js (14).

**MY MIND: ONE PEN — BLUE-BLACK FOUNTAIN INK (I3)** (26 Oct 2026, why.html): everything you write on a knot — the boxes while it is open, every answer in the record, the check answers (`.mm-ckv`, which used to switch to green for caught / gold for not sure), the next step (including "sit with it"), and "what helped" under the stamp (`.mm-hnw`) — is one ink, Parker Quink-style blue-black #22336b, with a 0.4px same-colour text-shadow as a faint bleed so the strokes sit in the paper. The words still carry the meaning the colours used to. The app's printed words keep their type; Dreams & Decisions' answer boxes are unchanged.

**MY MIND: READABLE SMALL TEXT (T2)** (26 Oct 2026, why.html): a line-by-line pass found every hard-to-read bit had one cause — labels at 8–9px in pale grey mono caps. Rule now: nothing you read below 11px; reading text no paler than #5A6478 (pale #8B97AC / #aab3c2 only for things you needn't read, e.g. "DAYS" under a number, "left unwritten"). T2 dress: the labels become serif italic words on their own line — the settled split cards (`mmSummary_` split → `.mm-shr` rows, label `.mm-sh` 0.875rem #3a445c over the hand answer), the check card's named signs (`.mm-cks`, own line under the answer), the open card's split box labels (`.mm-sgrid .mm-h` 0.9375rem ink), "skip for now" (serif italic underlined link). Also raised: unwritten map stops and later stops → #5A6478 (done → ink); card hints `.mm-sq` and the helping card's why-line → #5A6478; journey row 0.625rem; meta, progress, NEXT line, timeline "open n days / after n days", settled dates, the open door's next lines → 0.6875rem in #5A6478 / #7a5f22; check row labels 0.6875rem; "Nothing open here" and "n settled ›" darker. CSS + one summary template. Harness 104 PASS.

**MY MIND: A DOOR OPENS IN PLACE (X1)** (26 Oct 2026, why.html): a door tap used to filter the record far below (and, hidden, caused the "lists don't load" scare). Now each door is a `.mm-door` wrapper with a header button (`.mm-dh`, `data-mmdoor`, a ⌄/⌃ chevron by the count); tapping opens that door in place (`.open`: white body, a 2px ring in the door colour, a shadow) listing its open knots newest first (`.mm-dk`, `data-mmknot` → the knot's page): dot, title, next step / "no next step yet" / "sitting with it", days, ›; up to five, then "+ n more in the record ›". The foot carries **+ Open a knot here** (`data-mmaddat` → the sixty-second door with this door pre-chosen) and "n settled at this door ›" (scrolls to the record). An empty door says "Nothing open here." One door open at a time (`mmDoor`); tap again to close; Back from a knot returns with it still open. The record below is never filtered now — the filter bar from earlier today retires (`#mmOpenCnt` stays empty). Harness 104 PASS.

**MY MIND: THE FAMILY HEADINGS UNDERLINED** (26 Oct 2026, why.html): on the index, "What am I feeling?" / "What am I facing?" (`#mmDoors .mm-shelf-h .mm-sq`) carry a 2px ink underline under the words only; the knot door's picker headings are unchanged. CSS only.

**MY MIND: THE EVIDENCE AS THREE TILES (A1) · SOFTER DOOR WORDS (P3)** (26 Oct 2026, why.html): the first-aid card was cream-and-gold (a warning's colours) with tiny gold labels, "0 of 1 anxiety never happened" reading like a lost score, and the helpers stranded far right. Now `#mmAid` is three tiles: settled this year; anxieties that never happened as n/total — shown only once three anxieties are settled, until then "n/3 anxieties settled · Settle three and this shows how many never came true." (a 0-of-1 on a bad night reads as proof the fear was right; flip `evA.n >= 3` to change); what helps you most as gold chips on a pale-gold tile. Phones: two tiles then the helpers full width. Door words (`.mm-door .mm-t`): a size larger (0.6562rem, 5×11 padding) on a softened fill — the door colour 82% into white (the mock's 72% left white text at 2.8:1 on Obstacle and 3.0:1 on Conflict; 82% keeps them ≥3.3:1, the rest ≥4.4:1). Harness 101 PASS.

**MY MIND: THE KNOTS ARE THE RECORD (L3) · THE DOOR FILTER MADE VISIBLE · A LOAD GUARD** (26 Oct 2026, why.html): open knots used the same tinted rounded cards as the doors, so they read as an eighth door; the settled list was a faint line. Now `#mmList` is one white sheet, "The record" (`.mm-tl`), a timeline: open knots lead the line with a filled dot in the door colour (`.mm-tdot`, one dot only — the door name beside it is plain coloured text), title in serif, the next step (or "no next step yet" in rust, "sitting with it" for Loss) and "· open n days"; then "SETTLED · n" and settled knots with hollow rings, "date · DOOR", the title, the outcome as a small rotated stamp (`.mm-out`, Never happened in stamp blue) and "after n days / the same day". No "still open" label. Rows keep `.mm-knot` / `.mm-sett` and `data-mmknot`; the Working/Open chip is gone. **Bug found and fixed:** "the lists sometimes don't load" was the door filter — any tap on a door card filtered both lists to that door, and an empty door left only "Nothing open at this door." with the settled list gone and just a thin ring to say why. Now a chosen door shows a bar above the record (`#mmOpenCnt.mm-flt`: "Showing LOSS only · n open, n settled" or "nothing open at this door, none settled yet", with **Show all ×** `data-mmall`), and the chosen card's ring is 3px. **Load guard:** a failed `loadMind` sets `mmLoadErr_`; with nothing loaded yet the record shows "Couldn't load your knots — tap to try again" instead of the empty-state text; with an earlier copy it keeps it and says "Couldn't refresh…" above (`data-mmretry` → `loadMind`). Harness 101 PASS (stub can fail `why_mind` via `w.__failMind`).

**MY MIND: THE DOORS IN ONE COLUMN (R1)** (26 Oct 2026, why.html): the index's seven door cards run row by row under their two family headings (`.mm-doors` one column, 12px gap); each card is roomier — 20px × 24px padding, 16px radius, the question at 1.125rem with 10px above it, the count at 2rem. Phones ≤420px: 16px × 18px, question 1rem, count 1.625rem. The knot door's picker (`.mm-pick`) keeps its two columns. CSS only.

**MY MIND: ONE STAMP INK** (26 Oct 2026, why.html): the settled stamp (✓ SETTLED + date) is now stamp-pad blue #2B4C9B too, like the open stamp — one rubber, one pad, on every knot. Green stays on the settled band, the journey's SETTLED segment and the foot line; open vs settled is told by the band (door tint vs moss) and the stamp's words.

**MY MIND: THE OPEN PLATE ON A BAND, THE OPEN STAMP IN BLUE (L2)** (26 Oct 2026, why.html): an open knot's head floated on the page grey with only its coloured rule, while a settled knot sat on the moss band. Now the open `.pp-pghead` is a band too — the lightest wash of the door's colour (`color-mix` of `--pgs`, 1.5% → 4% into white), a 1px edge at 12%, the 3px rule on top, rounded at the foot — and the open stamp (KNOT OPEN / WORKING ON IT) is stamp-pad blue #2B4C9B on every door (Dreams & Decisions' WORK IN PROGRESS ink); the door colour stays on the rule, eyebrow, bar, journey and seal. Settled keeps the moss band and the green ✓ stamp, so an open Challenge knot (green-tinted, blue stamp) is told from a settled one at a glance.

**MY MIND: THE HEAD ON A PHONE READS IN ORDER (P3)** (25 Oct 2026, why.html): the marks column had `order:-1` on phones (the decision page's rule), so a stamp, a seal and the gold note came before the knot's name. Now, ≤560px, `.pp-pghead` is a two-column grid and `.mm-pgrid / .mm-pb / .mm-marks` are `display:contents`: eyebrow and title in column 1 with the door's seal small (46px) beside them; then the journey, meta, NEXT, progress, echo, the ending; and the stamp row last after a dashed rule — the stamp with what helped beside it on a settled knot, or with the NEXT BY band on an open one. Desktop unchanged. CSS only.

**MY MIND: THE TICK, WHAT HELPED IN TWO PLACES, AND THE HELPING CARD (✓ · W1 · H3 · F2)** (25 Oct 2026, why.html): (1) Settled wears the foot line's ✓-in-a-circle everywhere: the stamp (`mmStampSvg_(…, tick)` draws a filled circle + tick, words shifted right) and the journey's SETTLED segment (`.mm-tk`, after REOPENED n× when reopened); the ✦ stays on Dreams & Decisions, where it means lived. (2) H3: what helped leaves the head's ending and sits as a small pale-gold note in hand directly under the settled stamp (`#mmHelpedHead`, `.mm-hnote`). (3) W1: at the foot of a settled knot, under "✓ Settled · outcome · date" + Reopen (`#mmFootSetRow`), what helped as filled gold chips (`#mmFootHelped`, `.mm-fchip`). (4) NEXT line hidden once settled (the step lives in the Then card; it returns on reopen). (5) F2: on an open knot the faint "Helped so far" row becomes a white card, "What is helping, so far?" with a why-line ("Tap any that are. They're kept on the knot when it settles."), serif chips (tapped ones gold, exactly as they will look settled), and Settle as a solid green pill with its ✓ in the card's corner (`.mm-hpanel`). One `#mmSettleBtn` is moved between the card corner and the settled row by `renderMmPage_`. Settle-door chips (`#mmSettleHelped`) unchanged. Harness 96 PASS.

**MY MIND: THE DESK IN PLAIN QUESTIONS (Q1)** (25 Oct 2026, why.html): the desk points were labels and jargon ("The comparison, named", "competence step", "the need under the position") with one generic hint, so you had to guess what to write. All 31 points across the seven doors are rewritten in `MM_DESK`: `ask` — a real question in the first person (the open card's headline via `mmHeadline_`); `why` — one line on why it is asked or how to answer (the card's hint); `ex` — a small, ordinary example shown as a grey Caveat placeholder (gone on the first letter, never saved); split rows carry `[key, plain label, example]` (Worst case · Most likely · Best case; In my hands · Not in my hands; What says yes · What says no; I can give on · I can't give on); `q` is now a short name ("The fear", "Mine · not mine", "Both sides") used on the map, the eyebrow ("THE DESK · BOTH SIDES · 2 OF 9") and the record. Keys unchanged, so every answer stays where it was. Harness 95 PASS.

**MY MIND: THE CHECK, SIMPLIFIED (E1) AND KEPT IN THE RECORD (R2)** (25 Oct 2026, why.html): the check card asked three things at once (headline, three code-word taps, five checkboxes) and the five pointed two ways (three "am I doing the bad thing", two "can I do the good thing"), so a tick meant opposite things. Now one question, one kind of answer: three answer cards per check (`.mm-verd`, keys stay clear/unsure/caught, words per check in `MM_CHECK_V` — Ego "Seeing it straight / Not sure / Caught it in me", Reality "These are the facts / Not sure / Caught a story", Values "It honours what matters / Not sure / Caught myself drifting"). Hint: Ego "Tap what is true. None is an answer too.", others "Tap what is true." Ego carries "Help me look": five one-direction signs (`MM_EGO_SIGNS` [card sentence, record short form]) + "None of these" (`data-mmsign`, `mmTapSign_`), stored as `check.ego_signs` [indexes] / `check.ego_none`. A sign nudges Ego to caught, "none" to clear, with `check.ego_by='signs'` and a grey line under the cards; a tap on an answer card is the user's and drops `_by`; untapping the last nudge takes its answer back. On a conflict knot sign 0 is dropped (the headline already asks it). The old `ego_q` ticks are not read and are deleted on the next sign tap. In the record the three checks fold into ONE card under "The check" (`.mm-ckcard`, rows `.mm-ckrow` — a new name, the 2A `.mm-crow` rule still exists further down): label, the answer in hand (green caught, gold unsure, blue clear; `.mm-ckv`), the named signs in mono (`mmCkSigns_`), "left unchecked" pale; each row taps to its stop. Removed the checkbox change handler. Harness 94 PASS.

**MY MIND: THE MAP'S SECTION HEADINGS MATCH THE RECORD'S** (24 Oct 2026, why.html): on an open knot the map's "The desk / The check / Then" were 8px grey caps; now `.mm-map .mm-mh` is the G1 heading - serif 1rem 600 ink with a rule - the same as the settled record's. CSS only.

**MY MIND: THE TOP BAR IS THE DECISION PAGE'S** (24 Oct 2026, why.html): the knot page's ← My Mind / ✎ Knot row becomes `.dc-pgbar` — sticky, a pill "← Back" (`.dc-back`), the mono breadcrumb "My Mind", and the pencil "Knot" button (`.eb.dc-topedit`) at the right; same ids (`#mmPageBack`, `#mmPageHead`). The bar bleeds to the page edges above the plate.

**MY MIND: THE KNOT PAGE WEARS THE DREAMS & DECISIONS CHASSIS (K1)** (24 Oct 2026, why.html): studied the decision page and carried its idiom across. The head is the PLATE: 3px rule on top in the door's colour, mono eyebrow (`.mm-eye`, `#mmPageWhy`: "Anxiety · Wealth · 6 / 9 written" / "… · Settled · Accepted"), the title at 2.125rem (3rem when ≤40 chars, `.short`), a signature bar (`.mm-sig`), the JOURNEY row (`#mmJourney`: ● OPEN|WORKING · n DAYS lit + ✓ SETTLE… tap → settle door; settled: ● OPENED date · [REOPENED n×] · ✦ SETTLED · date in green). The MARKS at the right (`.mm-marks`): the app's rubber stamp (`mmStampSvg_`, the decision page's SVG — KNOT OPEN / WORKING ON IT in the door ink, ✦ SETTLED + date in green), the door's SEAL (`#mmSeal`, letter from the door's cls, radial gradient of the door hue), the gold NEXT BY band (`#mmBand`, red PAST THE DATE when late; tap → the next-step stop). Settled: the plate turns moss (D&D's lived wash), the record line + what helped sit under it as the epigraph (`#mmEnd`). Your words in your hand: textareas, text inputs and done-row answers in Caveat 1.25rem / 1.35, pen-ink #1f3d7a, ruled lines on the hand's leading. The record (`mm-page-read`) is a grid of CARDS two across (one on a phone): numbered serif question (`.mm-n` in the door hue, purple for the check), answer in hand, unwritten ones dashed and pale; section names span the grid. Page ground is D&D's cool gradient; wrap 1000px. Removed the square CSS stamp, the hrow pill, the aligned ledger. Harness 91 PASS.

**MY MIND: ONE INK FOR THE POINTERS, THE STAMP MID-HEAD (P1 M3)** (24 Oct 2026, why.html): done-stop pointers, their dots and underlines are ink #28324B on every door (was the door colour; the check's purple went too) — the only colour left on a record is the pill and the stamp. The stamp is now dark-blue ink #1d2d4d, 96px, double rule, −8°, 88% opacity with a radial mask for a faint unevenness, absolutely placed mid-height at the right of the head (`.pp-pghead` relative; settled head gets right padding so the title and ending wrap short of it). The float and its clearfix are gone. CSS only.

**MY MIND: LEDGER SECTION HEADINGS (G1)** (24 Oct 2026, why.html): the record's section names (The desk · <door> · the second door · The check · Then) were 8px grey caps under bold red pointers. Now `.mm-lsec` is the index's shelf heading — serif 1rem 600 in ink with a rule beneath; the first row under a heading drops its own dashed top rule. CSS only.

**MY MIND: THE ALIGNED LEDGER + THE SQUARE STAMP (A1 Q1)** (24 Oct 2026, why.html): the record's map and answer column could never sit level (two lists of different lengths and heights), so the record is now ONE list: in `mm-page-read` the map hides and every stop is a ledger row — `.mm-sc` a 220px | 1fr grid, the pointer with a dot drawn by `.mm-st:before` (filled in the door colour, hollow and pale for unwritten, purple for the check), the answer beside it; section names (`.mm-lsec`) between groups; unwritten stops in place as a pale italic "left unwritten" (`.mm-sa.un[data-mmgo]`, tap to write); on a phone the row stacks (`#mmPage.mm-page-read` specificity needed to beat the wide rule). The foot "left unwritten" line and `#mmLeft` are gone. The stamp (`#mmStamp`) is a 92px square rubber stamp — double rule, rotated −8°, outcome + date — floated top-right of the head so the title and ending wrap beside it; the head clears it with `::after`. Harness 89 PASS.

**MY MIND: THE RECORD'S BOOKENDS (H3)** (24 Oct 2026, why.html): three small changes to the settled record. (1) "What helped" in the head is now serif words in ink with a small gold mono label before them (`.mm-ehelp span`). (2) The "n stops left unwritten — A · B …" line leaves the column and sits in the foot, after the rule and above the settled row (`#mmLeft`, its own click delegate). (3) The settled line in the foot is green serif 600 with a filled tick (`.mm-fset i`), beside the dashed Reopen pill. `.mm-foot` now wraps `#mmLeft` + `.mm-frow`. Harness 89 PASS.

**MY MIND: A SETTLED KNOT IS A RECORD (S1 + U1)** (24 Oct 2026, why.html): the settled page was the open page with the card taken away — full-width grey ledger, the ending fourteen stops down, "6 OF 14 ANSWERED" as a score, unwritten stops silently missing. Rule: *an open knot is a path; a settled knot is a record.* Now: the ending in the head (`#mmEnd`: green rotated stamp with the outcome, "HOW IT ENDED · date", the settled line as a serif pull-quote in quotes or "no line for the record", "WHAT HELPED · a · b"); meta reads "opened X · settled N days later / the same day"; no dashes on settled (`.mm-page-settled .mm-prog` hidden); the reading view (`mm-page-read`, settled or all-done) keeps the map and renders **written stops only**, the rest as one italic line "n stops left unwritten — A · B · C. Tap one to write it." (`.mm-left button[data-mmgo]`); footer swaps the helped chips for "SETTLED · outcome · date" (`#mmFootSet`) + Reopen; on a phone the record is a plain list (rail and dots hidden). Removed `#mmSettledBox`/`.mm-settled-box`. **U1 pointer**: done-stop labels 10px (was 8.5) mono bold door colour with a 1.5px underline under the words only (`.mm-stop.done .mm-st span`; check stops in #4a4470); answers 16px ink. Harness h_mind.js 89 PASS.

**MY MIND: THE QUIET ROOM (D1)** (24 Oct 2026, why.html): the knot page redrawn for a bad night. Faults in the old page: the next step sat at the top in red (a reproach as the first read), a large pale head, a mono-caps map, a thin clinical card, one flat grey. Now: cream ground `#fbfbf8`; the head a quiet band (pill + meta on one row, title serif 600, bottom rule `#ece9df`); **the next step is the LAST stop of the path** and, once written, shows in the head as one gold-underlined mono line (`.mm-nextline`, `#mmNext`), empty → nothing at all (the red nag stays on the index row only; a Loss knot without a step says "sitting with it" in graphite); progress as one dash per stop (`#mmProg`, done in the door colour at 40%, now full); the echo one plain sentence; the map in serif with 10px dots; the open stop a white card (`.mm-eye` eyebrow "THE DESK · 1 OF 9", `.mm-bigq` the question as a 1.5rem full-stop headline via `mmHeadline_`/`mmCheckQ_`, italic hint, ruled-paper textarea 150px, round Next); helped + Settle in a footer line (`.mm-foot`, Settle an outline pill); Delete behind ✎ Knot (`#mmKnotDel`, shown only when editing). Removed: `#mmNext` block, `#mmPageDel`, `.mm-qa/.mm-split` rules, the "required field" hint on later stops. Fixes alongside: `.mm-st` inherited the index pill's padding; ego prompts on a phone now wrap (prompt in a `<span>`, the pair label drops to its own line). Harness h_mind.js 86 PASS.

**MY MIND: A SETTLED KNOT SHOWS ITS WHOLE PATH** (24 Oct 2026, why.html): on a wide screen the reading view showed only folded (answered) stops - a knot settled with nothing written showed an empty page under '0 OF 9 ANSWERED'. Now the reading view lists every stop, folded or as a grey name, with 'Settled. Tap any stop to read or write it.'; the head's next-step block reads 'settled without a step' instead of the red nag. Harness +3.

**MY MIND: THE KNOT PAGE IS A PATH (F3 C3)** (24 Oct 2026, why.html, no SQL): the desk was a wall - seven (fourteen with a second door) boxes reading 'not written yet' with the Check as a second wall beneath - wrong for the mindset of someone opening a knot. Now the page is a PATH of STOPS: mmStops_(k) lists the first door's desk rows, the second door's rows as their own section, the Check as THREE stops (Ego with its five prompts open, Reality, Values - C3), and The next step last. mmAnswered_ decides a stop's state; mmCursor_ = desk._at if set else the first unanswered; mmOpen_ pins the open stop on first render (null = auto, false = the reading view) so a tap that answers the open stop never slides the page forward. ONE DOM, TWO LAYOUTS: wide (>=720px, F3) shows a MAP on the left (#mmMap - sections THE DESK / <door> · THE SECOND DOOR / THE CHECK / THEN, dots done-now-later, any stop tappable) and only the open stop's card on the right; phones (<720px) hide the map and show every stop down one line (dots on a rail; done stops folded to title + answer, later stops as grey names). A progress bar in the head reads 'n OF m - THE DESK | THE CHECK · EGO | THEN'. The open stop card: title, a one-line hint, the boxes for that stop only (line; split 2/3; loads list with verbs and the add box; Who select + name; check tri-buttons + prompts; next step + date + Loss's quiet chips), then Back / Next / skip for now. Next and Back SAVE the open stop (mmCollect_: data-mmf fields → desk keys, who, next_step/next_by with status derived) and move desk._at; the last stop's Next is 'Done ✓' and drops into the READING VIEW - every stop folded, the map gone, '9 OF 9 ANSWERED'; tap any folded stop to reopen it. Settled knots open in the reading view. The head's next-step block now jumps to the next-step stop. No 'not written yet' anywhere; the old ✎ Desk pencil, #mmDesk, #mmCheck, mm-editing and the three desk-save helpers are gone (mmSetCheck_ stays, used by the check stops; mmSaveLoadsNow_ saves a verb tap in place). Export, print and the evidence bank read the same desk JSON (plus desk._at). Harness h_mind.js (82 checks); rendered at 1000 (map + Ego stop, reading view) and 390 (the rail).

**MY MIND: COLOUR WITHOUT FATIGUE (K2 O1)** (23 Oct 2026, why.html): seven doors had seven hues with three cool greys and two browns among them, and each card painted three things (pill, italic question, count) on its own wash - fatigue. The study of My Priority gave the rule: hues a full step apart, colour in ONE place per card. The seven are re-tuned to Priority's set: anxiety library blue #2f5187, insecurity Q1 red-rose #9c3f4a, overload PLUM #6a4c93 (O1 - slate was Loss's grey one shade lighter), obstacle Q3 amber #a06a2c, challenge Q2 green #2E6640, conflict terracotta #b5533a, loss near-black graphite #3a3f4b. On a door card the pill is the one coloured thing; the question goes to ink; the count keeps the hue at 90% in serif; the wash is Priority's faintness with a 20% hairline (--b = hue + 33). --ad now equals --a (one colour per door, used by pill, count, row bar, page head, settled dot, pinned ego bar). K1 (two family hues) and K3 (white cards) were mocked and declined.

**MY MIND, PHASE 2B: OVERLOAD, CONFLICT, THE SHELVES SPEAK (W1 P1 E2 S1)** (23 Oct 2026, why.html, no SQL): the last two doors. OVERLOAD (door 'over', slate .mm-V, spans the feeling shelf): desk = a LOAD LIST (desk.loads = [{t, v}], one line per load added in Edit, Enter adds, capped at twelve with a line saying why) with a verb per line KEEP / DROP / DELEGATE / DEFER (MM_LOAD_VERBS, the Priority matrix's own; default KEEP so an unfinished list never drops by accident; non-KEEP lines strike through; a sum line beneath), then 'what I will stop doing' and 'the one thing for tomorrow'; a verb tap saves at once and carries any words typed in the desk's boxes with it (mmDeskFromPage_), so Edit never loses text. Settle -> Became a plan on an Overload knot inserts one why_priority row per DELEGATE (Q3) and DEFER (Q4) line, 'from My Mind - <title>' as the note, instead of the single Q2 task. CONFLICT (door 'conf', rust .mm-F, beside Loss): desk = WHO (desk.who = {id} from My Circle via a select in Edit, or {name} typed - P1; shown as a chip with the initial and the band), what they want fairly, the need under the position, negotiable | not (split), the conversation and when; the Check's EGO row is pinned (.mm-pin, rust inset bar - a bare .pin class collided with the room's existing .pin and padded the row, hence the prefix) and reworded 'Am I trying to be right, or to understand?'. E2: endings per door (MM_OUTS_BY_DOOR; a second door's endings join; a knot's own outcome always stays) - TALKED IT THROUGH and DREW A LINE join the list for conflicts; anxiety never sees them. S1: the shelf headings are the question itself - serif 1.0625rem ink 'What am I feeling?' / 'What am I facing?' with 'n open' beside, on a hairline; the picker's shelves the same a size down. Harness h_mind.js (79 checks); rendered at 700 (index at seven, overload desk, conflict desk).

**MY MIND, PHASE 2A: THE LOSS DOOR AND THE CHECK (A1 X1 C1)** (23 Oct 2026, why.html, no SQL): Rahul's second note proposed nine doors in three families plus an ego check. The test applied: a door earns its place only if it needs its own desk and its own endings - so seven doors (not nine), Uncertainty folded into the anxiety desk (2C), Dilemma handed to My Dreams & Decisions (2C), Ego a LAYER not a door. 2A ships: (1) THE LOSS DOOR (door 'loss', graphite .mm-L #4a5260): desk lost / remains / recovery in a year / what I will not rush / who I will tell; endings RECOVERED and REBUILT join the five; the one door where sitting is a step - with Loss picked the sixty-second door shows three quiet chips (Sit with it until… fills the step and a date 30 days out; Tell one person; No step yet, and that's fine), a Loss knot with no step says 'sitting with it' in graphite on the row and the page instead of the red nag (MM_SIT). (2) X1: the doors on TWO FAMILY SHELVES - WHAT AM I FEELING? (anx, ins) and WHAT AM I FACING? (obs, cha, loss) - MM_FAMILIES drives the index and the picker; an odd shelf's last door spans the row (.wide), so Overload and Conflict (2B) slot in without anything re-learned. (3) THE CHECK (#mmCheck, under the desk on every knot): three rows Ego / Reality / Values, each one tap - clear | not sure | caught myself (C1); 'caught' is teal, a win; Ego's five prompts from the note unfold under its row as checkboxes (desk.check.ego_q); Values reads the knot's pillar into its question; stored in desk.check, nothing required, nothing on the index. The echo adds 'You caught yourself n times here' (mmEvidence_.caught = settled knots with any 'caught'). Harness h_mind.js (66 checks); rendered at 700 (index, door, page with the check open).

**MY MIND: THE DOORS, LOUDER (D1)** (23 Oct 2026, why.html): an hour after the underline, Rahul chose the pill. On the 2x2 and in the picker the door word is a solid pill in the door's darker shade (--ad, white mono caps); the QUESTION grows to serif italic 0.9375rem in that shade (0.8125rem under 420px - it no longer hides on a phone, it is the thing to read). D2 (Priority's grammar, the question as the filled block) and D2+underline were mocked side by side and declined. The underline rule is gone.

**MY MIND: THE DOOR WORDS UNDERLINED, THE DOOR'S LABELS BOLD** (23 Oct 2026, why.html): ANXIETY / INSECURITY / OBSTACLE / CHALLENGE on the 2x2 and in the sixty-second picker carry a 2px rule beneath the word in the door's own darker shade (--ad: #2f4478 / #7c3a48 / #7a5222 / #2c4a46); on the picker the word is display:table so the rule shrink-wraps it and the sentence still drops to its own line. Field labels in the knot door and the settle door (#mmKnotModal / #mmSettleModal .fld label) go bold, ink #5A6478 - the other rooms' doors keep their lighter labels.

**EXPLORE: ADD BUTTON WEARS THE CHIP'S TEAL** (22 Oct 2026, why.html): .pl-addbtn was a leftover library blue #2c5f96 from the bucket-list days; it now matches the My Explore List chip, ocean teal #1f6a63.

**MY MIND'S CHIP GOES GRAPHITE (M1)** (22 Oct 2026, why.html): the tab's dusk violet #4a4470 was the Priority amethyst #5b4a86's twin in the bar. Now graphite ink #2b3242 on cool grey paper #e2e5ea - the one chip with no hue, the room behind the others. Clay and forest were mocked and declined (warm side already bronze+rose; green seats already olive+teal). Only the chip; the four door hues inside the room are the doors'.

**MY MIND - FOUR DOORS, ONE DESK, ONE TRAIL (MM, phase 1: I1 F1 P1)** (22 Oct 2026, why.html + migrate_mind.sql): a new tab in My Why (data-sec mind, dusk violet) for anxiety, insecurity, obstacles and challenges - Rahul's note is the spine: anxiety and insecurity live inside you, obstacles and challenges in the world, so the four words are DOORS, not tags. A KNOT (why_mind: door, door2, title, pillar_id, status open|working|settled, opened_on, next_step, next_by, desk jsonb, helped jsonb, outcome, settled_on, settled_line, reopened) opens at one door (a second allowed; the picker keeps the last two), is worked at that door's DESK (MM_DESK: anxiety fear/fact/worst-likely-best/control-don't/instead; insecurity compare/for-against/friend/step/keep; obstacle barrier/routes/help/route; challenge goal/skill/steps/first; a second door's desk renders beneath the first with prefixed keys), and must end in one NEXT STEP - the only required field; status is derived: a step = Working, none = Open (red 'no next step yet' on the row and the page). INDEX (I1): count line, the FIRST-AID line (F1, only once something is settled: '1 of 3 anxieties never happened', 'n settled this year', 'what helps you most' = top three helped tags among settled knots), the four doors as a 2x2 with open counts (tap filters, tap again clears), open knots newest first (door bar, pillar, next step + by, days open, status, x in Edit), then a quiet SETTLED shelf (title, ending chip, month). KNOT PAGE (#mmPage, pp-page chassis in the door's hue): '✎ Knot' edits title/door/pillar/next (the same sixty-second door), '✎ Desk' turns each answer into a textarea and '✓ Done' saves (empty answers are removed from the JSON); the ECHO ('You have been here before. n knots settled at this door - 1 never happened, 1 faded. What helped: ...') draws from mmEvidence_(door) whenever that door has history - phase 2's idea, trivially cheap once the counts exist; the next step is pinned under the head (tap to change); what-helped chips (MM_HELP_SEED + every word ever used; '+ add' prompts); SETTLE door: five endings (never | resolved | faded | accepted | plan), helped chips, a line for the record, the date - an ending is required; 'Became a plan' also inserts a Q2 task in why_priority with the next step as its note; a settled knot shows its ending box and 'Reopen this knot' (reopened +1, the first ending is kept in the trail's memory only as the count - the outcome is cleared). THE EVIDENCE BANK COUNTS ENDINGS, NEVER OPENINGS. Export: mind.json; print: Open then Settled. Nothing from this room reaches the hub or the Verdict. Delete: a confirm; the knot leaves the record entirely. Classes are mm-namespaced (a first pass with bare .t/.q/.a collided with the room's existing .eb pill). Not done (phase 3): patterns, the Verdict's feelings beside knots, the 30-day nag, the quiet 'weeks, not days' line. Harness h_mind.js (47 checks); rendered in Chromium at 700 and 390 (index, page, door).

**SIGHT GOES COBALT (H1)** (20 Oct 2026, why.html): an hour after C3 shipped Rahul saw restaurant teal #3f6560 and sight blue #41599a reading as one cool family on their washes. Sight is now cobalt #2b6fc4 (wash #eef4fc); nothing else moves. H3 (also brightening amber and rose) was mocked and dropped as a difference too small to earn an option.

**EXPLORE LIST: COLOUR BY KIND, CHIPS THAT SCROLL (PL-KINDHUE, C3 K2)** (20 Oct 2026, why.html): ROOT CAUSE - a city's colour came from its ALPHABETICAL POSITION in a ring of seven (plHue(city) over plCities()), so the eighth city repeated a hue and, worse, adding any city shifted every city after it. Now colour belongs to the KIND: PL_KIND_HUES restaurant teal #3f6560, pub amber #9c6b2e, stay plum #77518a, sight blue #41599a, event rose #9c4f5e - five hues the eye learns and that never run out; plHue(place) replaces plHue(city) in the one place rows, chips and the place page head all read from. PL_CITY_HUES is gone. CHIPS (K2): neutral (PL_NEUTRAL), the chosen one ink #1d2d4d, ordered All then cities BY COUNT then name, on ONE line that scrolls sideways (.pl-chips nowrap + overflow-x, a 28px mask fade at the right edge says there is more); the selected chip scrolls into view. No SQL, no data change; the morning after, Pune rows stop sharing a wash - the city is still in the eyebrow and the chip. Harness h_stay.js +6 checks; rendered at 390 with twelve cities.

**EXPLORE LIST: A PLACE IS A PAGE, A VISIT IS A LINE (PL-STAY, L1 S1 F1)** (20 Oct 2026, why.html + migrate_places_visits.sql): the count from PL-FAVE is retired two days after it shipped, as warned - a count cannot become dates. NEW TABLE why_place_visits (id, user_id, place_id TEXT = String(why_places.id), on_date, until_date, line, good, who, per_night, note, created_at; RLS own-rows). why_places gains stay_type and visits_before (the typed count, RENAMED from visits - 'earlier visits, undated'); last_on stays as a fallback only. The migration carries every last_on in as one real visit line ('carried in from the old last-went date') and takes one off visits_before in the same CTE, so totals do not move; idempotent. NUMBERS ARE COUNTED, NEVER TYPED: plStats_(p) = { times: visits_before + lines, last: newest dated line (else last_on), first, nights: sum over stays (a stay with no 'to' counts one night), perNight: newest line's }. KIND: 'stay' joins PL_KINDS (bed icon) with a flavour PL_STAY_TYPES hotel/airbnb/homestay/hostel/friends chosen by chips in the door (#fStayChips, shown only for Stay; tap again to clear); eyebrow 'STAY - HOMESTAY - COORG'. ROW: tap -> the place PAGE (#plPage, the pp-page chassis, head washed in the city's hue): back, '✎ Edit' (opens the old door), kind chip, name + map pin, meta 'Keeper - first went Oct 2023 - note', ★ fave, four vitals (stay: Stays / Nights / Last / Per night, last; others: Times / Last / First / Lines), then the LEDGER - newest first, a gold line per year, each visit '22-27 DEC 2025' over '5 NIGHTS - ₹4,200' in the margin, the line in serif ('tap to write a line' when empty), note, ★ good and 'with' chips; 'EARLIER - n undated' for the carried count; '+ Add a visit'; a quiet DELETE THIS PLACE. A chevron on every row says it opens. The Keeper count block now reads '3 stays' over '11 NIGHTS - LAST DEC 2025' for a stay, 'n×' otherwise. VISIT DOOR (#plVisitModal): When (From + To for stays), In a line, ★ what was good, who with, per night (stays), note; a new visit prefills today; 'To' before 'From' refused; tap a ledger line to edit/delete it. '+ WENT TODAY' on a Keeper row now writes a visit line dated today. PLACE DOOR: 'Last went' stays but a date typed there becomes a visit line if none stands on that day (so a new Been place gets its first line in one go); 'Earlier visits, undated' stepper for Been/Keeper. DELETE GUARD: a place with lines asks you to type its name (prompt); its lines are deleted with it. Export: explore-visits.json joins explore-list.json; the room book lists each place's visits; the print shows counts, nights and last. Not done: folding old years after ten (page just grows). Harness h_stay.js (41 checks); rendered in Chromium at 600 and 390.

**EXPLORE LIST: THE AVATAR OPENS THE MAP (PL-MAP, M3 P1b)** (18 Oct 2026, why.html + migrate_places_map.sql): every place row's round avatar is now a button (button.p-av, kind icon unchanged) with a small pin badge on its corner (.p-pin): NAVY when a map link was pasted, GREY (.auto) when the app will search. Tap the avatar -> the map opens in a new tab (window.open _blank noopener); the tap is stopped so the edit door does not open; tap anywhere else on the row -> edit as before. plMapUrl_(p): a pasted http(s) map_url wins, otherwise https://www.google.com/maps/search/?api=1&query=<name, city> - so all existing places have a map today. DOOR: 'Map link (optional)' under Note, with a hint saying what an empty field does; a link not starting with http(s):// is refused at save with a toast (and ignored at render if it somehow got in). Export JSON carries map_url; the room book prints a 'map' link; the print page shows nothing (a link on paper is noise). SQL: one nullable column, add-if-not-exists. Harness h_fave.js extended (+9 checks); rendered at 390.

**EXPLORE LIST: A KEEPER IS A FAVOURITE (PL-FAVE, E1 R1)** (18 Oct 2026, why.html + migrate_places_fave.sql): no fourth status and no second list - a place marked Keeper ('worth returning to') IS the favourite, and gains two facts: fave (what's good there) and visits (a count); last-went is the existing last_on. INDEX (E1): the list keeps its order and its chips; a Keeper row swaps the note-line date for a COUNT BLOCK (R1) before the gold pill - '7x' at 1.0625rem over 'LAST AUG 2026' - and shows '★ the cheese omelette' in serif italic (.p-fave) above the note; a Keeper with no count yet shows a grey '—x'. Not yet / Been rows are untouched (date still rides the note line). ONE TAP: in Edit a dashed '+ WENT TODAY' (.p-went, body.editing only) on each Keeper does visits+1, last_on=istToday() in one update and toasts '8x - Vohuman Cafe'; a null count becomes 1. DOOR: two gold fields (#fFave, a −/+ stepper #fVisits, min 0) appear only when 'Where it stands' is Keeper (plToggleDate_ now hides/shows all three wraps); a non-Keeper save writes fave/visits null. Phone (<=640px): the pill and the cross stay top-right, the count block and the door take a second line under the name. Export JSON, the room book and the print carry fave and visits for Keepers. SQL: two nullable columns, add-if-not-exists. Harness h_fave.js (19 checks); rendered in Chromium at 600 and 390, editing on.

**GLOBAL INVESTMENT EVERYWHERE** (6 Oct 2026, wealth.html): the ETF kind's clothes change from 'UCITS ETFs' to 'Global Investment' in both places that dress it - KINDS.etf.lbl (section head, add/edit dialog sub, print H2, markdown H2) and the crown legend - matching the climb's legend and My Day's category name. KEYS ARE LAW: kind 'etf', the --etfc token, the .etf row class and the JSON export keys ucits_etfs_usd / ucits_etfs_inr are untouched, so old exports and any reader of them still line up. 'ETF name' stays as the field label - the holdings in it are still ETFs with units.

**HOW IT GREW - THE CLIMB (G1 + A1)** (3 Oct 2026, wealth.html): the history card's thin 86px ink line becomes a 160px CLIMB: three stacked bands in the crown bar's kind colours (mutual funds #8d9858, Global Investment #bd9153, direct equity #b1725f), the ink line on top, a dashed rule and year tag at every January, the total on the card at 1.75rem (.hist-v) with a green '+INR since Feb 25' delta beside it (.hist-d; amber with a true minus if the record ever fell), a legend reading Mutual funds - Global Investment - Direct equity (Rahul's names; the crown legend and section heads still say 'UCITS ETFs' - not touched), and A1: a gold flag at every round milestone CROSSED, with pills beneath ('INR 20L - Jul 25'). Milestone step = the smallest of 10L/25L/50L/1Cr/2.5Cr/5Cr/10Cr that keeps the flags to eight or fewer (histMilestones_); what the record already stood at in its first month is the opening, never a flag; labels via histLakh_ (INR 25L, INR 1Cr, INR 2.5Cr). DATA: totalsByMonth() now returns {m, mf, etf, eq, v} and CARRIES THE LAST TOTAL FORWARD month by month between the first and last snapshot months, so a quiet quarter reads as flat points, not a gap (before: silent months were simply absent and the x-axis lied about time); the last point is still today's card figure by kind. The SVG's viewBox takes the card's real width (flags and year tags never stretch); a resize redraws. Still 'money put in', never market value - said in the mock, not on the card. No SQL. Harness h_grew.js: carry-forward, deleted holding ignored, last point = grandTotal, milestones and pills, legend names, three bands, flags; rendered in Chromium at 560 and 390.

**PP-PARK: THE PASSBOOK'S THIRD PLACE** (2 Oct 2026, why.html): a why's roadmap passbook (never a four-box matrix since Aug 2026) gains a third standing list, PARK - 'not as of now' - under the two it had, so a parked target is no longer buried in the trail as a 'Parked: ...' note. Data: rmData.pp gains park: [] and parkLbl (JSON in why_pillars.roadmap, no SQL); pages saved before read as empty PARK. Starter names move to Rahul's: PP_NOW_LBL 'Current focus', PP_TO_LBL 'For the long game', PP_PARK_LBL 'Park · not as of now'; ppFrom_ relabels ONCE the earlier starters only ('Now' -> Current focus; 'Lineups' / 'Long game' -> For the long game) - a name he typed himself stays. Dress: .pp-lbl.pp-park is grey (#6b7589) on white with a 1px DASHED border, the section's circles dashed grey, its lines grey (.pp-parksec); the first two places keep their gold (PP-INK2). Empty, PARK vanishes like the others. Doors: ppChips_ offers four places (Current focus / For the long game / Park / The trail), the Add Journey select has a park option (labels follow renames), the pencil renames PARK, ppList_/ppLbl_/ppFindEntry_ know 'park', so move / reorder / complete-into-trail all work; the item page's meta reads 'parked · not as of now'. Paper: markdown, the roadmap print (h2.park dashed grey) and the room export all carry the third place. The old 'Parked:' trail notes from the Aug migration stay as notes - moving them would rewrite the trail. Harness h_park.js: legacy labels relabelled, typed names kept, four chips, toward -> park -> current focus -> trail, rename, add-to-park, md/print, empty block vanishes.

**MUSINGS BOX: NO YEAR** (1 Oct 2026): the year line (.mus-yr) was removed minutes after B1+B3 shipped - the room is timeless, nothing dated in the box. CSS rule left in place, unused.

**MUSINGS IN THE MANTRA BOX (B1+B3)** (1 Oct 2026, introspection.html): each learning is now the mantra card - .mus-ln is a white box washed to one of six near-white shades cycling by POSITION (MUS_SHADES = why.html's M_SHADES: linen, sage, sky, gold, plum, teal; the shade belongs to the slot, so a moved line re-tints), 1px border of the shade, soft shadow, the numeral in the shade's accent (gold when starred), the line in serif, the note's first two lines under a hairline (.mus-note, -webkit-line-clamp:2) like a mantra's meaning, and the year written (.mus-yr, created_at) where the mantra's source goes. The NOTE tag retired - the note is visible. The quick-add is the dashed card the mantras use. Class names unchanged, so ORDER, the arrows, drag-by-numeral, N-a top insert and h_mus.js all carry over untouched (harness updated for note/year). Rendered at 720px to check.

**WHAT I CLOSED - PHONE ROW WRAPS** (1 Oct 2026, why.html): on a phone the archive row's right column (quadrant chip - '☀ A MORNING PICK' - date) was flex-shrink:0 and squeezed the title to a sliver. Under 640px .pr-ou wraps: the title (tag, name, note) takes the first line at full width; .pr-od becomes a full-width second line (outcome word left, chips right, wrapping if needed) indented 38px past the status circle. Desktop untouched. Rendered at 390px to check.

**SIDEBAR TIDY (S1)** (30 Sep 2026, daily.html): four small things in the navy column, nothing relearned. --rs-accent goes gold #f4c430 (was orange #e8853a, the only orange on the page; gold is the reflection link's warm). Nav icons say the span so the phone's icon-only rail can tell them apart: Today ti-sun, Week ti-calendar-week, Month ti-layout-grid, Calendar Year ti-calendar, Financial Year ti-receipt-rupee (Trends/Search/Export unchanged). The collapse toggle (#rsCollapseBtn) sits absolutely in the head's top-right corner at 60% opacity instead of mid-block beside the date; the brand block takes the full width. 'Day 273 of 365 - 75%' becomes 'Day 273 of 365' over a thin gold bar (.rs-side-bar > i, width = pct), hidden on the collapsed rail and the phone rail; openReflectionModal() still parses 'Day n' from the day line. The hub's H1 column idea was offered and declined - Rahul likes the full-width cards. Harness h_side.js.

**REDEMPTION IN AMBER, NET FOOTERS, A TRUE MINUS** (30 Sep 2026, daily.html): Investment Redemption wore the invested moss, and the past-day ledger's footer ignored it (gross), as did the PDF day page's block head and vitals strip - while Week/Month/Year/Trends all net it. Now: the row is amber (#BA7517) with a 'credited back' chip (.eps-tag.redeem) and a true minus; the ledger footer reads 'Net invested' whenever a redemption exists, moss and unsigned when money went in on balance, amber with a minus when more came back, with '₹35,000 in - ₹40,000 back' whispered beneath (.eps-foot-sub); the live form footer (already net) gets the same minus/colour and its IN/OUT note becomes the amber chip; the PDF block head says NET INVESTED with the net (amber when negative), the redemption row prints amber with a minus, and the vitals INVESTED figure nets. THE SIGN: fmtINR() is untouched (100+ callers, never sees a negative). One new signedINR(n): round, then '\u2212 ' + fmtINR(-r) when negative, fmtINR(Math.abs(r)) otherwise - the abs kills the '-0' that toLocaleString prints for a net rounding to zero from below; the PDF's local money() gets the same treatment (moneyS). Audit found the live footer ALREADY printed '₹-5,000' on a heavy-redemption day - fixed by the same line. Harness h_redeem.js: signedINR edge cases, ledger on heavy/partial/none/redemption-only days, live footer, PDF head+vitals+row, and 'no rupee-first minus' asserted on screen and paper.

**RECURRING REMINDERS OFF** (30 Sep 2026, daily.html): the reminder machinery - the DUE TODAY cards, the 'X looks monthly (seen n months) - remind you?' asks with Yes/No/It stopped, the 'n due today' tag and the bell sheet - is switched off behind one flag, REC_REMINDERS = false (renderRecDueStrip() hides the strip and tag and returns; the bell is removed on boot). Kept: the 'Usually paid - not yet' hint above the name box (refreshRecHint), now listing EVERY pending name (the cap of 5 existed only because the strip carried the rest), and the door's unpaid line. Answers already given live on in user_prefs and a 'no' still drops a name from the hint. Nothing deleted: flip the flag to bring it all back. Harness h_rec.js.

**ROADMAP HEADING - ONE HUE, TWO SHADES (S2)** (30 Sep 2026, why.html): the swipe behind the roadmap heading was the pillar's solid at 30% alpha, which on cream turned olive-gold grey-beige next to the full-strength bar - two colours by accident. Now both come from the pillar's RAINBOW ramp: swipe = lt at 60%, bar (#rmSig) = deep. The plate's rule/eyebrow (--rm-sol/--rm-ink on #rmInner) are unchanged.

**MY WHY INDEX: THE NUMBER IS A HEADING (H1 D1 W1)** (30 Sep 2026, why.html): the pillar field once meant for a figure ('150') now holds the why as a phrase, so the index prints it at a medium serif (.snum 1.625rem/600, was 2.875rem) and the one-liner under it steps to 1.0625rem italic; the roadmap plate's .rm-num goes 3rem -> 1.875rem (phone 1.5rem). The edit box: CODE in an 88px box beside HEADING on one row (.row2.code-head), 'Stands for' is now 'In a line' (placeholder 'this why, in one line'); the markdown export label follows. LABELS ARE CLOTHES, KEYS ARE LAW: the columns stay num and label; every reader of p.num (print, export, hub, reflection) is untouched. Not done: a digits-only rule to keep a real number large - Rahul said none is a number.

**MUSINGS: REMINDER PLATE REMOVED** (29 Sep 2026, introspection.html): Rahul dropped the daily reminder from the Musings room an hour after M3 shipped - the room is the ledger alone (numerals, ORDER, quick-add unchanged). The .mus-plate CSS stays for the day it is wanted back; renderMusings() no longer draws it.

**MUSINGS IN THE MANTRAS' TYPE (M3 - P2 O-b N-a)** (29 Sep 2026, introspection.html): the My Musings & Learnings index redrawn in the mantras' Fraunces but the room's navy, and never a numbered pastel card. A dusk PLATE (.mus-plate: #f6f8fb->#e9eef5, navy left rule, faint \u2767) carries today's reminder - the line at position (day-number mod n), captioned 'NN OF n', STARRED / HAS A NOTE / TAP TO OPEN; the old cream .todays box retires. The LEDGER (.mus-lg): bold serif numerals (.mus-no, gold when starred; the starred line also heavier), the line at 1.25rem, a NOTE tag where a note exists; the quick-add is the dashed first line and shows the numeral it will take (01) while you type. YOUR ORDER: iw_entries.sort_order (migrate_iw_sort.sql), blank rows sort newest-first, so nothing moves until you move it; viewRows() no longer bubbles favourites first in this room (musSorted_). ORDER pill (.mus-eb .pill, shown from two lines) reveals up/down arrows on every line (ends dimmed) and drag-by-numeral (pointer capture, elementFromPoint); one step = musMove_(), the first move writes positions for the whole index (musPersist_, one update per changed row); DONE or leaving the room ends ordering; tapping words does nothing while ordering. N-a: a new line inserts with sort_order = min in use - 1 (or none, when nothing has been moved yet) so it lands at the top as 01 with a brief wash (.mus-ln.new). Search results, the reader, star, note, print and export untouched. Harness h_mus.js: numerals newest-first, starred/NOTE dress, ORDER/arrows/DONE, the first move writes 1,2,3, typing shows 01, insert at sort_order 0 lands as 01, leaving the room ends ordering.

**TAG RENAME FIX** (28 Sep 2026, why.html): ROOT CAUSE - priManageTags_() listed only the SAVED word list (priTags, user_prefs.prefs.pri_tags), while the pills and the row draw priAllTags_() = saved list + any tag already on a task. When the saved list was empty or behind (the earlier prefs read/write failures), the manager said 'No tags yet' or could not offer the word, so a tag could not be renamed. Now the manager works over priAllTags_(): a rename updates why_priority for every task wearing the word, puts the new word into the saved list (replacing the old entry or adding one), and repairs the open dialog's pick. Second door: the task dialogs' tag box now ends with a dashed '\u270E tags' pill (next to '+ tag') that opens the same manager, so renaming is reachable where you are. The row's '\u270E TAGS' door over What I closed stays. Harness h_tag.js: saved list empty + a task wearing Work -> rename to Office updates the table, the saved list and the rendered tasks.

**FY PDF (X2 D-a)** (28 Sep 2026, daily.html): the Export card's Annual PDF grew a CALENDAR | FINANCIAL switch (.pdf-kind, pdfKind 'cal'|'fy'); the list shows '2026 - n entries' or 'FY 2026-27 - n entries' (an FY is named by the April that starts it; Jan-Mar rows belong to last year's), and the button reads 'Generate FY PDF'. ONE ORCHESTRATOR: generateAnnualPdf(kind, cursor) (the old one-argument call still means a calendar year) builds the window with yearWindow_() and every page reads it - entries by W.inWindow, byMonth keyed by POSITION in W.months (April = 0 in an FY), cover title W.title with W.sub (the two dates) beneath, 'FY 2026-27 in review', 'Where FY 2026-27 went', month dividers 'APRIL 2026 - Q1 OF FY 2026-27' (calendar year and index taken from the window), per-month outflow pages by the month's own year, the summary grid tags JAN '27 / FEB '27 / MAR '27 and, because its 4x3 grid IS the quarters in an FY, a Q1-Q4 totals strip beneath it; day-page footer D-a 'Day n / 365 - FY - My Day - FY 2026-27' counted from 1 April (calendar volumes unchanged: 'Day n / 365 - My Day - 2026'); file 'My Day - FY 2026-27.pdf'. Harness h_fypdf.js runs both volumes through a fake jsPDF from the same rows and asserts titles, window membership (Jan 2026 out of the FY, Feb 2027 in), grid tags, quarter strip, footers, file names, and that the calendar volume is unchanged.

**ANNUAL PDF + EXPORT AUDIT - SIX FIXES** (28 Sep 2026, daily.html): audited every entry field against the annual PDF day page, month divider and year summary before the FY PDF. (1) The ten category notes (food, groceries, transport, shopping, hotel, travel, entertainment, taxes, credit-card, GST) never printed - the PDF row() now takes opts.note and prints it in muted Times italic beneath its row. (2) GST Payment (amount + note) printed nowhere and was absent from the CSV - now a muted 'not in total' row beside Credit Card Bill, and CSV columns 'GST Payment','GST Payment Note' after the credit-card pair. (3) DATA BUG: readEntryFromForm() always wrote Number(slider.value), so any save on an UNRATED day stored overall_satisfaction '0.5' - the hub read it as '5.0/10 quiet day', the PDF vitals as 'DAY 50%', and month/year averages drifted toward 50. Now blank while the slider is untouched. History: check_satisfaction_default.sql counts and lists the suspect rows (exactly 0.5, no feeling, no introspection); repair_satisfaction_default.sql blanks them - Rahul runs the check first, decides, exports, then repairs. (4) 'Nothing logged for this day' printed whenever the day had no MONEY; now only when entryHasContent() is false. (5) The away-night streak on the date band walked back with toISOString() (UTC) - now shiftDate(), local. (6) FOUND WHILE TESTING: CSV_HEADERS was three columns shorter than CSV_FIELD_ORDER (Direct Equity, Global Investment, Night City were added to the rows but never the header), so every CSV since IV-1 mislabelled columns 4 onward; headers fixed and buildCsv() now shouts (console + toast) if the two lists ever drift again. Harness h_pdf.js drives pdfDrawDailyEntry() with a fake jsPDF doc and asserts notes, GST, the nothing-logged rule, the blank-when-unrated save, CSV header/row alignment.

**FINANCIAL YEAR (F1 T1 Q-a)** (28 Sep 2026, daily.html): a second year page, April to March, beside the old one, which is now called Calendar Year. Sidebar: 'Calendar Year' (calendar-stats icon) + 'Financial Year' (receipt-rupee icon, so the phone strip tells them apart); hero 'Financial Year - April to March, the tax year'. Title 'FY 2026-27' with '1 APR 2026 - 31 MAR 2027' whispered beneath (.year-title small); THIS FY button; the current FY is fyCurrentStart() = this year if the month is April or later, else last year, and the > arrow is disabled there. ONE RENDERER: renderYear() and renderFy() both call renderYearWindow(kind); yearWindow_(kind, cursor) describes the twelve months (months[], start, end, title, sub, scope 'this year'/'this FY', totalWord 'YTD total'/'FY total', pfx 'year'/'fy', inWindow(iso), isCurrent, prev()). Audit fixes that shipped with it: (1) entries picked by window range, not by the year prefix; (2) monthly bars bucket by POSITION in the window, axis letters and the this-month highlight follow it; Q-a adds .fy-q quarter totals (Q1 Apr-Jun ... Q4 Jan-Mar) and the .mb-col.fy-turn dashed edge tagged with the year that turns; (3) every id inside the cards carries the window prefix (fyOutflowBreakdown, fy-other-breakdown, fy-rg-*) so the two pages never draw into each other - a plain copy would have drawn the FY outflow card into the calendar page; (4) _priorYearTotal() accepts a window and compares with the PREVIOUS WINDOW of the same kind (FY 2026-27 vs FY 2025-26), label = that window's title; (5) arrows/THIS FY on their own fyCursor; (6) titles, empty state, 'this FY', 'FY total'; (7) SUBVIEWS is the one list of Calendar sub-views, used by showSubviewOnly_()/renderSubview_() from the sidebar switch, both jump handlers and the (hidden) subtab bar. Left as found: jump-to-year links open the Calendar Year (they mean one), the accordion open/closed memory is shared between the two pages, the annual PDF stays calendar-only. Harness h_fy.js: both pages with the same fake rows, FY total vs YTD total, April-first axis, quarter sums, turn tag, both outflow boxes drawn, prior-FY comparison, arrow/THIS FY/empty state, calendar cursor untouched.

**VERDICT WEARS EVENING (V3)** (26 Sep 2026, daily.html): the Day's Verdict leaves rose for a dusk palette - ground #EEF1F7, edge #CFD8E6, accent #3E5A85 (slate-blue) on .section.s-verdict, the hub button gradient/icon, the SEGMENT_COLORS ring slot, the reflect chip, the lock chrome's editing state, the feelings pills (chosen = slate fill; extras = white with a blue hairline), the tray, the introspection block and the PDF heading C_VERDICT [62,90,133]. Count chips, lock badge and 'yesterday' went grey. Why: the section had six things in one rose hue fighting the score's green; every other Today section keeps a fixed colour, so the Verdict keeps one too (V4 'weather', where the panel takes the score's colour, was rejected - a bad night should not end on a red panel). The score's moss/amber/ember readout and slider are untouched: they are the only place colour carries meaning here. Rose (#A04A60) remains the 'tough' bucket colour and the Recurring plum is unrelated.

**FEELINGS IN THE VERDICT (S1-A2E)** (26 Sep 2026, daily.html): the Day's Verdict now carries feelings. Six everyday words with emoji (Calm, Happy, Grateful, Tired, Stressed, Sad) sit ABOVE Overall Satisfaction; 'Anything more?' sits below it with a dashed '+ another feeling' door that opens a grouped tray of 27 more (PLEASANT 10 / MIXED 5 / UNPLEASANT 12 - our own grouping, no research label; count = the length of the list). The tray does NOT fade its unchosen chips (26 Sep 2026): the main row already shows only the chosen, so the tray stays a plain full-colour list. Data: `entries.emotions` text = JSON array string of words, same shape as recurring_log/other_log (migrate_emotions.sql); parseEmotions(entry) is the one reader; entryHasContent counts it; s-verdict is 'full' with a score AND a feeling. The hub preview appends up to four emoji (+n); CSV gains a last column 'Feelings' (pipe-joined); the day-ledger PDF prints 'Feelings' as words (Helvetica has no emoji). THE LOCK: the verdict locks once WRITTEN (any feeling or a touched slider) on any day, not only past days - locked = no crosses, no doors, slider disabled, .emo-locked on the section; EDIT (existing #verdictEditBtn, top right) unlocks the six, the extras and the %; DONE or leaving the day re-locks. A fresh day is open with no button; the FIRST tap (pill or slider) starts an editing session so the second feeling never needs EDIT - this deviates from the mock's 'lock arrives at the first pick', on purpose. A past day asks 'Change a past day's verdict?' once. Folded rows: while editing, a six row with a choice shows chosen pills (with x) + '+ feeling' door (emoSixOpen brings the rest back, chosen first); locked with no extras hides the 'Anything more?' row entirely; locked with no feeling reads NO FEELING NOTED. State lives in emoState/emoTrayOpen/emoSixOpen; renderEntry resets them; refreshVerdictLockState() is the single painter (calls emoRender). Trap accepted: fixing a wrong feeling is two taps (EDIT, x).

**HEALTH MOVED + CHIP** (25 Sep 2026): Health & Mind now sits AFTER Food, BEFORE Night Stay (section block, roman numerals i-vi, hub button, TODAY_SECTIONS and the hub focus order all moved) - its three answers are evening facts. The 'none today' chip steps aside (.gone) once a real number is in; it stays lit as the confirmation of an explicit 0.

**TAKEAWAY SHOWS** (25 Sep 2026): ROOT CAUSE - refreshReadingTintState() was closure-scoped, so renderEntry's `typeof` guard silently skipped it on every load: the takeaway stayed hidden until a toggle was tapped. Now exposed on window; and the line is visible whenever Reading = Yes OR the field already holds text (re-run from renderHMTriad after every paint).

**HEALTH & MIND - THE TRIAD (A+ with G1)** (25 Sep 2026, daily.html):
the three collapsed pulse rows are replaced by three dials always
open (.hm-triad / .hm-dial): WALK (0-120 min) and HEART POINTS
(0-100) are conic rings you DRAG (angle -> value; arrow keys too)
or tap the number to type (prompt); BRAIN FOOD keeps the YES / NO
toggle and the takeaway line inside its dial. 'None today' is a
real answer: a .hm-dzero chip writes an explicit 0 (walk/heart);
NO for brain. Blank ('') is 'not yet' - the dial wears a dashed
ember frame with '?' / NOT YET. The old slider composites sleep
unchanged in .hm-legacy (display:none) so #f_walk / #f_heart and
every save/load/chart path are untouched; _hmSet() writes the
hidden input + fires input/change, and calls the old composite
painters. A past day asks once (confirm) before its dials move.
THE WEEK (#hmWeek): a 3x7 grid of circles beneath, each row in its
activity colour (moss / rose / amber): on, lo (< 30 min / < 25 pts),
no (explicit 0 / No: outlined), ask (today blank: rose ring), grey
(never answered); today's column haloed amber; reads allEntries
for past days and the live form for today. G1 - LOUD, NOT LOCKED:
#hmBadge in the section head ('n OF 3 MISSING' ember / '3 OF 3
ANSWERED' moss / grey on past days) and the hub tile's preview
reads 'n of 3 missing - ...' in ember on today. No migration.
Harness: fresh today 3 missing, drag -> 30, type -> 55, YES ->
3 of 3, none-today -> 0 'Rest day', week states, autosave payload.

**TAGS SELF-HEALING** (25 Sep 2026): the tag pills (both dialogs) and the archive's tag row are drawn from priAllTags_() = the saved list in user_prefs PLUS every tag already on any task - so the words never go missing even if the prefs read fails. Prefs read/write no longer rely on maybeSingle / upsert(onConflict user_id) (fails on a project without a unique key on user_id): read with limit(1), write as update-if-exists else insert. The task dialog re-reads the list once if it is empty.

**PRIORITY TAGS** (23 Sep 2026): one word per task saying what it
is about, from a list Rahul makes himself (no defaults).
- Data: why_priority.tag text (migrate_tag.sql - PENDING); the
  word list in user_prefs.prefs.pri_tags (shared across devices).
- Dialog: an 'About (optional)' row of pills under the task -
  tap to choose, tap again to clear, '+ tag' prompts a word and
  adds it to the list on the spot. Same dialog from any old task.
- Rows (A, 23 Sep): the tag is an EYEBROW ABOVE THE TITLE - deep-ink
  mono caps, wide tracking, in the earlier WHITE OUTLINE BOX (display:table so it holds its own line; S2: 0.5625rem / 9px caps, 0.12em tracking - one size for phone and desktop) - so it is the first
  thing read; the same block in the matrix, Today's band (not struck
  when the line is done) and What I closed. Untagged shows nothing.
- Archive: a tag row (ALL - n, each word - n) narrows What I
  closed - every chip in it, and the pills in both dialogs, wear the
  same S2 box (ink on white; the chosen one filled ink); '✎ TAGS' renames (flows to every task wearing the word)
  or removes (asks; leaves tasks untagged). Words seen only on
  closed tasks still appear in the row.
- A CLOSED task is tagged from What I closed: tapping its row opens the close dialog, which now carries the same About pills (#fPriCloseTags); Save keeps the tag with the outcome.
- Export carries tag; print shows [tag] after the title.
Harness: row from closed tasks, + tag with empty list, save,
matrix mark, filter, rename.

**EXPORT GAP CLOSED** (22 Sep 2026): found while cutting the bucket - the (c) export zip had never carried My Dreams & Decisions. It now writes dreams-and-decisions.json (title, kind, status, pending, qset, answers, dates, verdict, stars, story) and the READ-ME names it.

**BUCKET DROPPED** (22 Sep 2026): bucket_items is retired for good - why.html no longer loads it on arrival, the export no longer writes bucket-list.json (the dreams count in my-why.html comes from why_decisions kind='dream'), restore.html no longer lists the table. drop_bucket_items.sql drops it (PENDING - run once, after an export). The bucket code still sleeps in why.html, never called.

**TODAY'S TO-DO (T1a + T3 + ASK)** (22 Sep 2026): each morning
Rahul picks tasks from the priority matrix for today.
- Data: why_priority.today_on (date, IST calendar day) + mornings
  (int). 'In Today' = today_on == istToday(). Midnight needs no
  job - the date stops matching. Closing NEVER clears today_on
  (What I closed shows a gold '☀ TODAY' / '☀ A MORNING PICK'
  chip where today_on == closed_on). migrate_today.sql - PENDING.
- istToday()/istNowHm(): Intl Asia/Kolkata (the rest of the app
  still uses UTC dates - known, separate fix later).
- The band (#priToday, drawn inside renderPriority so every
  redraw redraws it): gold; 'TUE 22 SEP - n OF m DONE - CLEARS
  AT MIDNIGHT'; rust + 'TOO MANY?' at 4+ picks; empty state 'one
  to three, with care'. T1a: rows picked today stay whatever
  happened - a closed one is struck with 'CLOSED hh:mm'
  (closed_hm, in memory for the session). 'nTH MORNING' on
  rows picked 2+ mornings.
- The sun (.pr-sun) on every matrix task, always visible (not
  behind Edit); tap = pick (today_on=today, mornings+1),
  tap again = un-pick (today_on=null, mornings-1) - a same-day
  re-pick does not double count. Picked rows wear a gold wash.
- ASK: the band's tick opens the close window dressed for the
  morning - title '☀ Done today?', DONE pre-chosen, today's
  date, line optional, button '✓ Done', Remove disabled. The
  matrix circle keeps the full window as before.
- T3: the hub's My Why door shows a gold '☀ n FOR TODAY' link
  (open picks left; '- ALL DONE' at zero) -> why.html?sec=priority
  (new deep link; ?sec= accepts any section). A once-a-minute
  check redraws the room when the IST date turns.
- Export carries today_on + mornings; print lists today's picks
  first under '☀ Today's to-do'.
Harness: deep link, band, suns, pick/un-pick/re-pick counts,
ASK window fields, close keeps today_on, band struck line,
matrix drops the row, archive marks.

**HUB-F5** (20 Sep 2026): the year ring's second fact on the hub ('102 DAYS LEFT') is a filled chip in the ring's violet (#7a63c6), white mono caps with the number set large in sans 800.

**FIGURE-STEADY** (15 Sep 2026): three guards for every print/video in every editor - (1) the album's MutationObserver ignores any mutation whose target sits inside a figure[data-at] (a tool tap, a repaint, a caption change can never re-run the dresser - the loop that flickers); (2) the tools are unfocusable (tabindex -1) and swallow pointerdown / mousedown / touchstart, so a tap never moves the caret or, on a phone, the keyboard; (3) REMOVE resolves by id and sweeps every copy. prArm_(fig) applies (2).

**VIDEO-PRINT** (15 Sep 2026): the YouTube figure in every editor takes the print's discipline - in Edit it is a sealed block in the same white mat with NO <input> inside the editable (the caption input was the likely cause of the flicker and the lost delete: an input inside a contenteditable fights the caret), a poster still as a background span, tools that swallow mousedown (LINE via prompt, UP / DOWN, REMOVE with the sweep); reading plays the real player at 16:9 inside the mat with the hand-written line beneath. Harness: read/edit dress, no input, same still after typing, move, remove.

**DC-TOPEDIT** (15 Sep 2026): a dream's / decision's page bar gains an Edit door at the top right (#dcEditTop, the roadmap's .eb pencil button; gold-hot and 'Done' while editing) - a twin of the foot's toggle, wired through it.

**DC-BOTH** (14 Sep 2026): a new dream or decision takes ALL the questions (qset 'both' - the questions now, then the first ten under their pill); a dream's dialog still offers THE QUESTIONS (= both) or PREPARATION. No set to choose for a decision.

**DC-D1b** (14 Sep 2026): the 'Edit details - name, dates, verdict' door had slipped below the picture (the poster was inserted above it in H1) - it now lives inside the plate's words column, right under the meta, and in Edit the NAME itself is tappable (dotted underline) to open the same dialog.

**DC-Q1c (P1)** (14 Sep 2026): the new set is simply the checklist - no heading; on a page that also holds the first ten they begin under a small umber pill (.dc-shelf.first, the trail's idiom) spanning the grid row, then their umber-badged cards. One-set pages show no pill.

**DC-BOARD-EDIT** (14 Sep 2026): the thinking board on a dream's / decision's page mounts read-only and wakes with Edit (MyBoard.setReadOnly in setDcEditing) - PIN A NOTE, the note inputs and the x's show only while editing; notes still read in reading mode.

**DC-Q1b (B2)** (14 Sep 2026): the page's two shelf headings are .dc-qshelf (their own class - the earlier .dc-shelf collided with the trail's pill on the index and stretched it into a band), span the checklist grid's full row (grid-column 1/-1), and are SOLID bands with white type - ink-teal for THE QUESTIONS NOW, umber for THE FIRST TEN.

**DC-Q1: two shelves on the page** (14 Sep 2026): when a page holds both sets the checklist is drawn as two shelves with ruled headings and counts - 'THE QUESTIONS NOW' (ink-teal) then 'THE FIRST TEN' (umber, umber number badges); a page with one set shows just that set, no heading. Nothing re-stored - the ten are the fixed list; each textarea keeps its data-dcq index. And the New dialog no longer asks which set: a decision takes the questions now (qset 'new'); only a dream sees 'The list' - THE QUESTIONS or PREPARATION. BOTH / THE TEN buttons stay in the markup hidden (their counters are still painted). Index and trail untouched. Harness: shelves, counts, indices, one-set pages, dialog rows, a new decision's qset + questions.

**DC-HAND (H1 + D)** (14 Sep 2026): checklist answers are written in a HAND - Caveat (already loaded on the page), 1.25rem, blue-black pen ink (#1f3d7a), faint ruled lines drawn on the hand's line height (a repeating gradient on the textarea, content-box) - the same in reading and in Edit; the placeholder stays in the sans. Questions stay in the serif so the two voices never blur.

**DC-S1 + A1** (14 Sep 2026): on a lived page the rating leaves the foot - the STARS and their caption sit under the STAMP in the marks column (#dcHeadStars, tapped in Edit; a tap repaints the plate's weather), and the looking-back LINE sits under the name as the page's epigraph (#dcRateBox now .dc-epi: italic serif in reading, a dashed input in Edit). Hidden on cancelled and un-sealed pages. And A-1: every checklist answer box grows to its text (dcGrow_ on render, on input, and a frame later for fonts), resize:none, overflow hidden - long answers show in full.

**DC-WEATHER** (14 Sep 2026): the lived plate wears the row's WEATHER (T2): 5 deep moss, 4 soft moss, 3 ink-teal on white, 2 dusk rose, 1 ember - paper, edge, rule, eyebrow, bar, seal and stamp all take the weather's ink (--dc-paper / --dc-edge on the plate); unrated stays the default moss, cancelled ash. The plate painter is its own function (dcPaintPlate_) so a star tap repaints the head at once.

**DC-STAMPS (B)** (14 Sep 2026): every dream's / decision's page carries the box stamp, in its state's ink and words - DECISION PENDING rust (a decision, or a dream that needs deciding), A DREAM AHEAD teal, WORK IN PROGRESS stamp-pad blue, LIVED moss with the date, WALKED AWAY ash. dcStampSvg_(l1, l2, ink) + dcStampFor_(d, sealed, wip); repainted on every open.

**DC-META** (14 Sep 2026): the three old pills on a lived page (TARGET / FINALIZED WITH CARE - date / IT HAPPENED - date) retire - the journey row and the eyebrow say all of it; the only pill left is NOT YET LIVED for a legacy row sealed without a happened date.

**DC-O4** (14 Sep 2026): on a lived or cancelled page the target date is a reference, not a call - the gold chip stays hidden and the eyebrow ends '... - TARGET WAS 31 DEC 2026'.

**DC-R1 + B4-1 + R-a + S-b: the journey row, the wash, the stamp**
(14 Sep 2026): a dream's or decision's page carries its whole
journey on ONE ROW under the signature bar (#dcJourney): a dream
'A DREAM AHEAD -> NEEDS DECIDING -> I HAVE DECIDED... -> IT
HAPPENED', a decision the same without the first. Passed
segments grey; the one you stand in lit in the state's ink;
the next offered in ink and tappable (ahead/pending flip the
dream's flag in Edit; decide opens the verdict dialog; lived
asks the date). Once decided the lit segment reads 'DECIDED -
WITH CARE|WITH MY GUT - date' in the deepest sea (#124850).
Lived: '... LIVED - date' lit moss; cancelled: 'WALKED AWAY -
date' lit ash. The old foot buttons (I have decided / It
happened) are hidden - the row is the door; 'Back to pending'
moved into the Edit-details dialog (shown only while in
progress). B4-1 THE WASH: while in progress the whole plate
goes sea glass (the rail's paper), moss once lived. S-b THE
STAMP: a box rubber stamp in stamp-pad blue (#2B4C9B) - double
border, broken ink, WORK IN / PROGRESS, tilted -10deg, SVG so
it prints crisp - sits at the left of the marks column beside
the seal. The dream-state switch and the wip/verdict meta pills
retire (the row and stamp say it). Harness: all five states'
rows, tap-to-flip, decide -> wip, lived, cancelled.

**DC-SEAL** (14 Sep 2026): the seal wears the STATE's ink whatever its mark (D or the dream mark) - rust while an answer is owed (incl. a dream that needs deciding), sea glass in progress, moss lived, ash cancelled, teal only for a dream ahead; and the date chip is teal only for PLANNED FOR - a dream that needs deciding shows DECIDE BY in gold like a decision. The whole plate wears one theme.

**DC-E1** (14 Sep 2026): a dream on the rail no longer echoes its state as a grey pill under the switch - the AHEAD / NEEDS DECIDING switch is the state. A decision keeps NOT YET FINALIZED (it has no switch); decided / lived pills unchanged.

**DC-T1: long titles on the plate** (14 Sep 2026): the plate is two columns - words left (eyebrow, name, bar, dream-state row, meta), marks right (.dc-plate-side: the seal, and beneath it the date as a compact chip - label above, short date beneath, right-aligned; still tappable, still red when late). The name sizes to its length: <= 40 chars keeps 3rem (.short), longer steps down to 2.125rem to hold in two lines. Phones: one column with the marks in a row above the words.

**PRINT-PICS - one rule for every page** (13 Sep 2026): a
picture prints wherever it is on screen, in the same white mat
(border rather than shadow - print engines drop shadows and
backgrounds by default; print-color-adjust:exact), the whole
photo shown, the hand-written line beneath. attachments.js:
printMat_(url, caption) (public as MyAlbum.printMat) dresses
every photo token in dressForPrint_ and the roadmap / decision
covers use it too. The likely cause of 'no pics in the PDF': the
pages fired window.print() 500ms after load, before the signed
pictures arrived - printReady_() now strips every page's own
early trigger and waits for document.images (8s cap) before
printing; openPrint routes any page with a token OR an <img>
through it, so every section's print behaves the same.
Harness: mat + line printed, early trigger gone, wait present on
token pages and cover-only pages.

**DC-H1: a dream's / decision's page wears the roadmap's plate**
(13 Sep 2026): #dcPlate - a 3px rule and signature bar in the
STATE's ink (rust pending / dream-needs-deciding, teal dream
ahead, sea glass in progress, moss lived, ash cancelled; set as
--dc-sol / --dc-ink on open), the eyebrow in the mock's words
('DECISION - ON THE DESK - n / N ANSWERED - THE TEN', 'DREAM -
AHEAD - n / N PREPARED', 'WORK IN PROGRESS - verdict - date',
'KIND - THE TRAIL - LIVED/CANCELLED date'), the name at 3rem
(the marker wash retired), and a SEAL at the right carrying the
KIND: a rust 'D' or a teal dream mark. Beneath the meta pills the
picture sits in the roadmap's mat (#dcPoster / #dcWindow): one
cover per item, room 'decision', with the same tools (change /
fill-fit / size / caption / remove, centre tap, viewer); its
fit/size/centre live on the cover's own row in a new
`cover_cfg` jsonb (migrate_cover_cfg.sql - PENDING; needs
migrate_cover.sql) via MyAlbum.setCoverCfg. Ask band shows in
Edit only. Print carries the picture. Harness: all five states'
ink/seal/eyebrow, poster + hand line + cfg.

**THE PRINT - a picture between two paragraphs, in every editor**
(13 Sep 2026): the album's in-text photo figure (figure[data-at])
is now dressed as a matted PRINT in every page that has the
editor - white mat, shadow, a hand-written line beneath (the
row's caption), full column width. Its settings ride the token:
data-fit (fill|fit), data-sz (m|l|xl), data-x/data-y (the
centre) - note-editor's sanitize keeps them; nothing else
changes in storage. Edit tools in the mat's corner: FILL/FIT,
SIZE, LINE (prompt), UP/DOWN (moves the print past the
neighbouring block), REMOVE; a tap on the picture in fill mode
sets the centre. Reading: a tap opens the viewer. Why the old
flicker and the lost delete are gone: the picture is a
background span, not an <img loading=lazy> (no reload flash on
repaint); every tool swallows mousedown so the caret never
jumps inside the contenteditable; a remove sweeps every copy of
the token across the watched roots before dispatching input.
The old width chip / drag handle / align / quiet veil retire
for photos (video figures unchanged). CSS injected once from
attachments.js so all pages match. Toolbar photo button reads
'Picture - a print lands at your cursor'. Harness: dress, tools,
line, no re-dress on typing, fit/size survive sanitize, move,
remove.

**RM-S4 'the plate and a poster' - the settled head** (13 Sep 2026): after V2/V3/V1/W1, Rahul chose heading and picture KEPT APART. The plate stands first exactly as before the picture arrived (rule in the pillar's colour, eyebrow, name 3rem, signature bar, stand, status, the gold seal top-right of the plate); beneath it the picture sits in a white MAT (16px sides, 44px foot) with a shadow, like a poster pinned to a wall, the caption rendered as a hand-written italic line in the mat's foot (the ::after caption on the picture retired). Sizes M 280 / L 360 / XL 480 (phones 200/240/320); FIT mode letterboxes on the mat's white. Empty pillars show the dashed ask band with no mat. All wall/mural rules retired to zero references.

**RM-W1 'the wall' (superseded)** (13 Sep 2026): the mural grows to a board - the picture breaks out to the page's edges (negative margins against .rm-inner / .rm-scroll padding; the empty ask stays inset), stands 520px (M 420 / XL 72vh; phones 420/340/64vh), the name is 4.5rem black-weight with a 7px gold bar and a 1.5rem stand, the shade light at the top so the photo keeps its sky. Seal, tools and caption move in to 22-30px from the edges. Everything else as V1.

**RM-V1 replaces V3** (13 Sep 2026): Rahul chose the MURAL - the whole head is the picture (L 360px; M 280 / XL 480; phones 220/280/360); name, signature bar (gold), stand and status ride a dark gradient at its foot in white; the gold seal sits top-right; the caption top-left; Edit tools top-left (the caption yields its corner), the centre hint bottom-right. FIT mode letterboxes on a dark ground (#0f172a) so the words still read. A pillar with no picture falls back to the plate under the dashed ask band, seal riding the join. #rmMural carries 'empty' in step with the window. Fill/fit, size and centre settings unchanged.

**RM-V3b: the picture's own settings** (13 Sep 2026): the postcard grew (L = 320px default; M 230 / XL 440; phones 180/240/320) and the picture can be ADJUSTED in Edit - FILL (cropped, centred where you tap the picture; a hint reads 'tap the picture to set where it centres') or FIT (the whole photo, letterboxed on a quiet ground), and a SIZE cycle M/L/XL. Settings live in the roadmap JSON as rmData.cover {fit,size,x,y} (rmParse carries them through - norm() strips unknown keys), saved with the roadmap; no migration.

**RM-V3 replaces V2** (13 Sep 2026): Rahul chose the POSTCARD - the picture runs WIDE across the top of the head (230px, rounded top corners; 170px on phones), the plate sits beneath under its rule, and the gold seal rides the join at the right (top:-38px). Edit tools sit in the picture's bottom-left, the caption bottom-right; the empty ask is a 150px dashed band. The cellar (cover / pickCover / removeCover / captionCover, is_cover flag) is unchanged from V2.

**RM-V2 (superseded by V3)** (13 Sep 2026): each pillar's
roadmap now opens with ONE PICTURE. The plate keeps its rule,
eyebrow, name, signature bar, stand and status at the left; at
the right sits a 240px rounded WINDOW holding the pillar's
picture, with the gold seal pinned to its top-left corner like a
wax stamp (phones: the window drops below the words at full
width, seal top-right). A pillar without a picture shows a
dashed '+ ADD THE PICTURE' window (live only in Edit). In Edit,
three tools under the picture: CHANGE / REMOVE / CAPTION; in
reading mode a tap opens it full-screen. Underneath: the cover
is an album row (room 'roadmap', entry = pillar id) flagged
`is_cover` (migrate_cover.sql - PENDING Rahul runs it once),
shrunk on upload like every photo, quiet, sort_order -1; the
body's album filters covers OUT so the picture never appears as
a figure. attachments.js gains MyAlbum.cover / pickCover /
removeCover / captionCover. Print carries the picture above the
matrix. Harness: empty window + ask, cover paints, body album
hides it, caption, remove.

**PP-TASK** (12 Sep 2026): '+ Add Journey' shows only while Edit is on (.pp-top display:none, body.rm-editing shows it). And a task in the matrix is a LINE, not a page - tapping one opens the edit modal (rename / move / delete), as My Priority does; the pilcrow mark is gone from matrix rows. Journeys in the trail below keep their pages (ppOpenPage still serves data-pplog).

**RM-M2b** (12 Sep 2026): the ruler is retired (removed markup, clothes and painter); and the phone head is fixed - a stale rule still set the hero to '56px 1fr' (the old seal-first order), and another hid the seal outright in the pinned head on <=640px, so the seal never showed on a phone. Now the plate keeps '1fr auto' at every width and the seal is visible on phones.

**RM-M2 'the plate'** (12 Sep 2026): each roadmap's masthead rebuilt - a 3px rule of the PILLAR'S OWN colour above the head, the eyebrow reading 'Pillar <code> - Long-term roadmap' in the pillar's ink, the name at 3rem, the gold seal moved to the RIGHT where it balances, and beneath it a RULER: 'SINCE <month>' - a bar filled to kept/(kept+live) in the pillar's solid - '<n> KEPT - <pct>%'. Hidden when there is nothing to measure; repainted on open and on every passbook change. Colour stays hairline-thin (no field), so six pillars give six mastheads from one rule and nothing tires. Also: the Current-focus chip now carries a 1px outline in the pillar's solid, matching the long-game chip.

**PP-INK2** (12 Sep 2026): the matrix's marker wash behind each line (--pp-sw) is set to transparent on the standing block only - the ledger below and the item page keep theirs; and the long-game chip takes the SAME gold fill as 'now', keeping only a hairline of the pillar's solid to part them.

**PP-INK (C1 + G2)** (12 Sep 2026): in a pillar's passbook the two headings no longer share the gold - 'now' keeps gold (the app's colour for what is live), the long game ('toward') wears .pp-far: white ground, the pillar's ink, a hairline of its solid. And the block's tinted ground (--pp-tint) is gone (G2) - the coloured left edge alone holds it, so the roadmap reads as one clean page.

**MW-C6 (D1)** (12 Sep 2026): the 'Edit details - name, dates, verdict' door moved ABOVE the thinking board, directly under the meta pills - it had been placed after the board, so a board with a few stickies pushed it below the fold and it read as missing. Still Edit-only.

**MW-C5 (K3)** (12 Sep 2026): on the trail the kind leaves the deck and becomes a quiet mono word BENEATH the title (teal for a dream, grey for a decision, ash on a cancelled row) - the dates keep the right of the row to themselves.

**MW-C4 (A1): a dream can owe an answer** (12 Sep 2026): kind and state are separate - a dream whose moment of choice has come gets `pending` = true (migrate_dream_pending.sql - PENDING Rahul runs it once) and hangs in the DECISION PENDING row beside the decisions, keeping mint paper but taking a rust 'DREAM - DECISION PENDING' stamp, a rust bar and a 'BY <date>' chip; its page's band reads DECIDE BY. On a dream's page (rail only) a small row chooses 'A DREAM AHEAD' / 'NEEDS DECIDING'; decisions never show it. Rail grouping is now living / owes-an-answer / dreaming. Harness: rows, chip, state row on a dream, flip moves the tag and the band, hidden on a decision.

**MW-C3 (R2)** (12 Sep 2026): the desk is three ROWS, each state on its own; ONE rail only, above the first row - the rows beneath hang from the air - work in progress, then decision pending, then dreams ahead; a group with nothing in it shows no rail at all (the stamps name the groups, so no headings). The single wrapping rail retires.

**MW-C2 (W-B)** (12 Sep 2026): the work-in-progress tag hangs DOUBLE WIDTH (418px) on desktop with a larger title - the one state you act on gets the room; pending and dreaming tags keep 200px; phones stack all three at full width as before. Also: a dream's date chip wears the same gold as a pending decision's (the teal override retired).

**MW-C: My Dreams & Decisions** (12 Sep 2026, release (c) of
three - the merge): the room is renamed 'My Dreams & Decisions'
(section key stays 'decisions' - labels are clothes, keys are
law) and holds two KINDS via a new column `kind` ('decision' |
'dream'; migrate_kind.sql - PENDING Rahul runs it once). The New
dialog opens with 'Dream or decision?'; choosing a dream changes
three words (prompt, date label 'Planned for', and a fourth
checklist PREPARATION = an empty free list). A dream's tag wears
mint paper + a teal DREAM AHEAD stamp + a PLANNED chip; a pending
decision keeps rose + rust; both become sea glass with the solid
stamp once decided (MW-A). Rail order: living, pending, dreaming
- nearest date first inside each. Trail rows wear a DREAM /
DECISION mark, and the trail now breaks by YEAR RAILS with a
count. Three chips (ALL / DREAMS / DECISIONS) and a SEARCH box
(title, answers, story, the looking-back line; debounced) sit
above the rail. The bucket tab is RETIRED - no tab, showSection
redirects 'bucket' to 'decisions', the panel is display:none -
but its markup and code SLEEP in place rather than being cut
out (a first attempt to excise 19 functions corrupted the file
and was rolled back to the (b) build; the sweep will be a
separate, quiet release once Rahul has re-entered his dreams).
index.html's dream pulse now reads kind='dream' from the merged
room; restore.html labels bucket_items '(retired)'. Harness: six
tabs + the new name, rail order and stamps, dream chip, year
rails, kind marks, filter, search, a new dream end to end,
bucket unreachable. REMINDER OUTSTANDING: delete bucket_items
once Rahul is happy.

**MW-B: the Explore List takes its own tab** (12 Sep 2026,
release (b) of three): 'My Explore List' leaves the Bucket
List's back room and becomes section 'explore' in the bar
(ocean teal #1f6a63, between bucket and decisions) with its own
panel #secExplore holding the whole places room unchanged (add,
chips, count, list). The room door (bk-door / bkDoorLabel /
showBkRoom / bkRoom) and its four CSS rules retire to zero
references; #bkRoomDreams stays as the bucket's only room.
Harness: seven tabs in order, explore panel shows its list and
button, bucket panel still renders its dreams, no door.

**MW-A: a decision becomes WORK IN PROGRESS** (12 Sep 2026,
release (a) of three; MW-3 + F1 + S1 locked, merged tab to be
named 'My Dreams & Decisions'): a decision now has THREE states -
'desk' (pending), 'wip' (finalized, being lived), 'trail' (it
happened, or cancelled). 'I have decided' with care/gut lands on
WIP unless a happened-on date was given (straight to the trail);
CANCELLED always goes straight to the trail - nothing left to
live. The page: the eyebrow says 'WORK IN PROGRESS - FINALIZED
WITH CARE - <date>', the band turns sea glass and reads 'TO
HAPPEN BY', the meta gains a sea WORK IN PROGRESS pill beside the
verdict, and two doors replace 'I have decided': '&#10022; It
happened' (asks the date, seals to the trail) and 'Back to
pending' (clears made + decided_on). The rail: wip tags LEAD
(then pending; nearest date first within each), wearing F1 sea
glass paper with the S1 SOLID stamp - filled means started,
outlined means waiting - plus a verdict line on the tag. The
door's pulse says 'N IN PROGRESS' before 'N DECISIONS PENDING';
section print gains a Work in progress group. No migration (the
status column already takes any string). Harness: rail order,
filled stamp, verdict line, decide -> wip, band + doors, it
happened -> trail, back to pending. Next: (b) Explore promoted,
then (c) the merge - and REMIND RAHUL to delete bucket_items
once (c) is settled.

**LD-18** (11 Sep 2026): the diary's strip IS the door's block now - white box, three ledger-grey cards in ONE row (stacked under 560px), each exactly the door's card (chip / heading / ago line + RECALLED pill); the row layout retired.

**LD-17 (K1)** (11 Sep 2026): the diary strip's 26px tick square retired for the door's own pill - '✓ RECALLED' at the foot beside the ago line, solid moss + 'TODAY' once marked; door and strip are now the same card.

**LD-16b** (11 Sep 2026): desktop cards are equal height in their row; the grid's auto rows had been stretching, leaving gaps between chip / heading / meta on the short cards. Now grid-template-rows auto 1fr auto - the heading row takes the slack, chip at the top, meta + tick at the foot.

**LD-16** (11 Sep 2026): the door's three cards read like the strip - the chip first on its own line, the heading beneath at full width, one quiet line 'ago - recalled', the tick beside it; the exact learned-on date left the card (it lives on the page) - distance and count are what recall wants. Same card on desktop (three in a row) and phone (stacked).

**LD-15** (11 Sep 2026): the diary's head strip uses ONE shape on every screen - the category chip on its own line, the whole heading beneath at full width, an 'ago - recalled' line, the tick at the right spanning the stack (the desktop's one-line row retired). The door's cards unchanged.

**LD-14 (P4): the diary's ink** (11 Sep 2026): the Learning Diary is a Library-blue shelf like its neighbours (theme, chips, month rails, rows, pills, import button, +) - the umber retired; TODAY'S THREE wear LEDGER GREY on the door and on the shelf's strip (#f5f5f2 paper, #e3e3dc rule, ink outline chips, grey meta) - 'fatigue is colour, not content': the most neutral paper, nothing to tire of over ten thousand mornings.

**LD-13b** (11 Sep 2026): today's three are kept in the ACCOUNT (user_prefs.prefs.recall_today via MyRecall.prefsStore) with the device as a cache, so phone and desktop show the same three; todays/shuffle are async; the diary resolves them once per load (ldThree_) and after mark/shuffle. The phone strip places category / heading / tick explicitly (the heading had been squeezed into the tick column). Harness: desktop door -> phone diary, same three, marked one shown done.

**LD-12 (E1) + LD-13 (R1): delete in Edit; the daily three**
(11 Sep 2026). E1: while the Library's Edit is on, each diary row's
pencil gives way to an ember x (confirm; photos swept; rows don't
open while editing). R1: recall.js - ONE LAW shared by the front
door and the diary: seeded by the date (same three all day, every
device), three DIFFERENT categories weighted by size, within a
category the learning least recently recalled (never-recalled
first, then fewest recalls, seeded tie-break), retired rows out;
today's picks kept on the device (localStorage myday_recall_today)
so marking one Recalled does not swap it out; Shuffle draws three
more excluding all shown today, wrapping to a fresh sweep. Proven
at 1000 rows over 400 days: all shown, zero repeats within 30
days, retired never shown. THE DOOR (index.html): 'TODAY'S THREE -
FROM THE LEARNING DIARY' between the knock line and the spine -
parchment cards (category, learned-on, heading linking to
favourites.html?open=<id>, ago + recalled line, RECALLED button ->
recall_count+1, recalled_on=today, card fades to moss); phones
stack compact rows; hidden until three categories exist. THE DIARY
HEAD: the same three as a compact strip above the chips (tick,
shuffle). THE PAGE: recall line ('recalled 4 times - last May 2027'
/ 'never recalled' / 'retired') + an Edit-only RETIRE / REJOIN
toggle (recall_off). favourites.html honours ?open=<id> (opens the
page after load). migrate_recall.sql: recall_count, recalled_on,
recall_off on bookmarks - PENDING Rahul runs it once. Harness: door
cards/cats/link/recall/shuffle; diary deep link, retire, head
three, E1 delete.

**LD-11 (U1) + LB-1 (B1)** (11 Sep 2026): the Learning Diary row
is two rows - date + whole heading (+ pencil) on the first, the
category chips on the second under the heading's left edge,
wrapping - the same layout on desktop and phone (three tags no
longer crush the heading). Every Library shelf gains a SHELF HEAD
above its list: the count in mono at the left ('84 LEARNINGS',
'14 BOOKS') and a round + at the right in the shelf's ink (umber
on the diary via body[data-sec], Library blue elsewhere); the +
is the foot door's twin - it opens the same door form and scrolls
it into view (on the wisdom shelf it takes the file, as the door
does). render() now sets body[data-sec] and paints the head after
render_(); the empty state paints it too. Harness: heads on
books/learning/podcasts, U1 chips on row two, + opens the door.

**LD-10** (10 Sep 2026): re-import matches a held learning by heading + date first, and by heading ALONE when its date was changed in the app (only if that heading is held once - a heading held twice still needs the date); the restore never touches learned_on, so a changed date stays.

**LD-9** (10 Sep 2026): markdown links '[text](url)' from Notion's .md become live links showing the text alone (bare urls become links too); pages already holding raw '[text](url)' are rebuilt from the .md on the next re-import (rawLinks -> TEXT TO RESTORE).

**LD-8** (10 Sep 2026): (1) the learning page's heading block is NOT sticky (body.fr-learning .fr-sticky static) - a whole Notion heading would freeze half the screen; (2) links addable in Edit: two pills in the learn row, Edit only - '+ LINK' / 'LINK - host' and, once a first exists, '+ ANOTHER LINK' / 'ALSO - host'; tap -> inline url input, change saves source_url / url, the source line repaints, clearing empties.

**LD-7** (10 Sep 2026): the Learning Diary row shows the heading alone, whole - no teaser line from the body.

**IN-4b: the real flicker** (10 Sep 2026): a video that is not yet placed in the body (a legacy row) lives in the host STRIP, and the body watcher re-hydrates on every keystroke - which rebuilt the strip (host.innerHTML) every keystroke: the thumbnail blinked whenever Edit was on. renderLegacy_ now signs its content (editing + ids/quiet/caption) and rebuilds only when the signature changes; unmount clears it. Harness: same strip node after ten keystrokes.

**IN-4: no live player while editing** (10 Sep 2026): a YouTube iframe inside a contenteditable repaints on every caret move (Chrome invalidates the editing host's layer), which read as flicker whenever Edit was on. attachments.js now dresses a video figure in EDIT mode as a still - the video's own poster (i.ytimg hqdefault) with a play mark (.mdf-still/.mdf-play, clothes in favourites/introspection/why) - and only READ mode carries the live iframe. Tools, caption, resize and align unchanged.

**LD-6: the heading whole** (10 Sep 2026): the title is Notion's heading exactly, never cut (it wraps on the row and the page); the body is what follows the heading (further lines) plus the .md page words. Re-import restores held rows whose title was a cut (160-char or 90-char ellipsis): full title, the heading's copies stripped from the body, the rest kept. Harness: both cuts restored, new long heading whole.

**LD-4b: M1 replaces M2** (10 Sep 2026): the second link now lives in the row's 'url' column (unused by notes shelves - no migration) and shows on the page's source line after the main one - two hosts, two taps; .md and print carry it as Also. Re-import settles rows already held: fills url, and lifts any earlier 'Also - url' paragraph out of the body onto the source line. Harness green.

**LD-5: the words in the title** (10 Sep 2026): most of Rahul's
learnings live entirely in Notion's title cell, and the first
import cut them at 160 chars. Now: the row's TITLE is a short cut
of the content (~90 chars at a word boundary, an ellipsis) and
the FULL text always lands in the body as paragraphs, ahead of
any .md page words and the Also line. Re-import restores rows
already held: dup matching accepts both the new short title and
the old 160-char one (trimmed - a trailing space had defeated
the match), and 'TEXT TO RESTORE' rewrites title + body in place
(page words and Also kept); the button reads 'Restore n' / 'Bring
n in + restore m'. Harness: short title, held row restored with
its full text, new long row whole.

**LD-4: the link (W1 + M2)** (10 Sep 2026): Notion's 'Link' (main)
and old-habit 'Source link' columns fold into ONE source_url: Link
wins, Source link promoted when alone, equal URLs fold (trailing
slash / case ignored), a DIFFERENT second link is kept as the
body's last line 'Also - <url>' (M2). The page shows the link on
its existing source line (W1; index rows unchanged). Rows already
imported without a link are filled in place on the next import
('LINK TO FILL' in the preview; the button says 'Bring n in +
fill m' / 'Fill m links') - no clearing needed. Harness: four
merge cases + one fill.

**LD-3** (10 Sep 2026): a third door on the Learning shelf - 'Clear the whole diary (n)' in ember: typed CLEAR confirmation, every learning's photos swept (MyAlbum.deleteAll), rows deleted in batches of 200 scoped to section='learning'; other shelves untouched. Harness green.

**LD-2: the page words + many categories** (10 Sep 2026): two
truths from Rahul's real export. (1) Notion's CSV holds only the
table; each page's WORDS live in the zip as '<title> <hash>.md'
inside a folder. The import now takes THE ZIP itself (JSZip,
already on the page): prefers the plain csv over its '_all' twin,
reads every .md, strips the '# Title' + 'Property: value' lines,
marries body to row by normalised title (exact, then prefix),
converts markdown lightly (headings, ul/ol, blockquote, bold/
italic, paragraphs) into the editor's tags; a bare .csv still
works (table only, the preview says so; the paragraph mark shows
which rows carry words). (2) Notion multi-select exports 'A, B':
category is now a LIST stored comma-joined - chips count each
category, the filter matches any, rows wear several small chips,
the page shows 'A - B' and its input takes comma-separated
values with a datalist. Isolated + zip end-to-end tests green
(pages found, preview counts, bodies as html, categories joined).

**LD-1: the Learning Diary (L1)** (10 Sep 2026): Rahul's Notion
table (Content details / Category / Learning date) becomes a new
Library shelf, section key 'learning' (label 'Learning Diary',
eyebrow 'Learning note', umber theme #7a5c2e), same bookmarks
table + reader + editor + print + photos as every notes shelf;
two columns via migrate_learning.sql: category text, learned_on
date - PENDING Rahul runs it once. INDEX (L1): category chips
with counts (tap = filter, ALL first), rows newest first grouped
by month (learned_on, creation as fallback): date - title + the
body's first words - category chip - pencil; the shelf door 'New
learning' dates the row today; a second dashed door 'Import from
Notion (.csv)'. PAGE: two pills under the title - LEARNED <date>
(tap -> inline date input, saves on change) and the category
(tap -> inline text with a datalist of the categories in use);
print's meta line carries both. IMPORT: quote-aware CSV (Notion's
export - multi-line content stays in quotes), header matched by
words (content/detail/learning..., category/tag/type, date/
learned), Notion dates 'September 8, 2026' + ISO + d Mon yyyy +
dd/mm/yyyy, first line -> title, lines -> paragraphs, DUPLICATES
(same title + date already held) previewed as ALREADY HERE and
skipped so re-exports never double; unreadable dates flagged,
rows still kept undated; 'Bring n in'. Harness: chips/months/rows/
doors, filter, page pills, category save, preview (3 read, 2 new,
1 dup, 2 warnings), insert 2 with paragraphs; teaser fixed (the
note's first line repeats the title).

**DC-C5: the cancelled row** (10 Sep 2026): ash paper (#f6f5f3 -> #eceae6), a DASHED ash rule (#8a8580), the title struck through in soft grey, a hollow ash tick, an ash pill - 'set down, not judged'; the old slate near-white retired.

**DC-D2 (D4 built then CANCELLED by Rahul the same hour)** (9 Sep 2026): the trail row keeps the decided pill and gains a second: moss 'LIVED <date>' when it happened, grey 'NOT YET LIVED' otherwise; never on a cancelled decision. The timeline (dcGap_/dcTimelineHtml_/.dc-tl) retired to zero refs.

**DC-D4 (retired)** (9 Sep 2026): under each trail row's title a tiny wire - OPENED (created_at; the Start Date on imports) - DECIDED (decided_on, with the deliberation gap: N D / N MO / N Y) - LIVED (happened_on, with '+gap'); the LIVED stop appears only when it happened; same-day gaps say nothing; on phones the wire breaks into stacked stops. The desk stays K1 (target only). Isolated test: gaps 4 MO / 3 MO / 3 Y / 9 D, three stops, two when unlived.

**DC-W (T2): the trail's weather** (9 Sep 2026): trail rows wear a pale tint by rating - r5/r4 moss paper + moss rule, r3 today's white, r2/r1 rose paper + ember rule; unrated and cancelled rows untouched; the desk's tags untouched.

**DC-E: sealed answers editable in Edit** (9 Sep 2026): trail pages kept their answers frozen (readonly) - right for the record, wrong for imported history that needs correcting. Now the sealed textareas carry data-sealed and unlock while the page is in Edit (setDcEditing), saving as an open page does (debounced + on blur); Done relocks them. Harness: readonly -> unlocked -> saved -> relocked.

**S1 fix** (9 Sep 2026): the S1 clothes had been anchored INSIDE the 640px phone media query, so on desktop the ledger span sat inline on the title's row (title crunched, stars beside the heading). Moved to top level after the media block; the ledger line wraps to its own row on every screen and its sentence wraps beneath the stars when long.

**DC-R2 -> S1, the ledger line** (9 Sep 2026, after R3 and R2 were both tried and turned down - 'should be subtle'): the first line is today's (title, THE TEN, date - the stars no longer ride the deck); a rated decision opens a dotted-hairline second line (.dc-vl): tiny grey LOOKING BACK, small muted stars, the sentence in quiet italic without quotes; unrated rows stay one line.

**DC-R: a line under the stars** (9 Sep 2026): sealed decisions
gain rating_note (text) beneath the satisfaction stars - read
mode shows it as an italic serif line, edit mode a dashed input
(save on change / Enter, cleared with empty); the rate box no
longer hides when unrated if a note exists; page print, section
print and the .md carry the line after the stars.
migrate_rating_note.sql - PENDING Rahul runs it once. Harness:
read line, save, repaint, print.

**DC-T5** (9 Sep 2026): the trail reads NEWEST FIRST - dcTrailSort_ by decided_on desc (creation as fallback and tie-break) at both trail sites (index + section print); the desk keeps its order.

**DC-T4: Edit mode on the index** (9 Sep 2026, a separate Tidy
button was built then RETIRED at Rahul's word - 'why one more
button'): the foot's existing Edit (body.editing) now drives it: every desk tag and trail row shows a small
ember x; tapping it removes with the page's exact wording and
sweep (shared dcDeleteRow_(d, fromPage) - album + board go with
it); in Tidy mode a row tap no longer opens the page. The page's
own Remove button is untouched. Harness: x hidden off / shown on,
row tap blocked, x deletes + repaints, desk tag carries x, toggle
returns.

**DC-T3: a past target is history** (9 Sep 2026): rows with no
clear status but a Target Date already behind us were landing on
the desk as pending. Rule: no status word + past target = sealed
as done on the target date (flagged 'PAST TARGET' in the preview,
byRule); a written 'Pending / Open / In progress' still keeps the
desk; every preview pill is a TAP-TO-FLIP between trail and desk
(dcImportRepaint_ redraws without re-parsing). Also fixed on the
way: header-row detection matched 'status'/'date' as substrings,
so a decision titled '...no status' was swallowed as a header -
header words now match the WHOLE cell. Isolated test: old target
+ no status -> sealed by rule; old target + 'Pending' -> desk;
future target -> desk; 'Done' -> sealed; all four rows kept.

**DC-T2: the import learns Rahul's real sheet** (9 Sep 2026):
Book1.xlsx showed the true layout - a TWO-ROW header (row 1: the
title 'One Life Checklist' merged over A:D + the ten questions in
E..N, some with line breaks inside the cell; row 2: Start Date /
Target Date / Current Status in B..D), the decision in column A,
no 'Decision' header. Rebuilt: (1) .xlsx / .csv UPLOAD door
(SheetJS from cdnjs fetched only when a file is chosen; first
sheet -> grid), paste kept; (2) dcTextGrid_ is quote-aware so a
line break inside a pasted cell never starts a row; (3)
dcParseGrid_ merges up to three header rows column-wise, maps
Start Date -> created_at, Target Date -> target_on, Current
Status -> Done/Yes/Completed = sealed (decided_on = target, else
start), Cancelled/Dropped/No = sealed cancelled, Pending/Open/
blank = stays OPEN on the desk (the import can restore pending
ones too), n/10 columns by number, column A = the name when
unnamed; preview says 'n to the trail, m to the desk', DONE / NO /
PENDING per row; button 'Bring n in'. Template .csv now mirrors
his header. Tested on the real workbook (openpyxl grid) + a pasted
TSV with a multi-line quoted header cell: 3 rows, sealed / open /
cancelled all right, q2 and q10 landed, dates read.

**DC-T: the Ten join the checklist; the old decisions join the
trail (A2 + I1)** (8 Sep 2026): Rahul's ten pre-app questions
live verbatim as DC_TEN_POINTS (his capitals, quotes and >>>);
the bank (why_decision_points) keeps TWO SETS via a 'qset' column
('new' | 'ten'; the editor shows two shelves, both editable,
saved together with sort_order 0.. / 100..); the New-decision
dialog gains a set row BOTH (default) / NEW SET / THE TEN with
counts, freezing the chosen questions as today; decisions gain
'qset' - the page eyebrow says THE TEN / BOTH and trail rows wear
a THE TEN pill. IMPORT (I1): a dashed door under the trail opens
a paste box; the header row is read (Decision / Date / n/10
question columns by number / Verdict / Outcome, any order, tab or
comma), dates read day-first in the common forms, a live preview
lists each decision (date, answered / 10, YES or NO) and flags
unreadable rows; SEAL inserts them as status 'trail' with
made (yes -> thoughtful, gut -> quick, no/cancelled -> cancelled),
decided_on, the ten {q, a} pairs, qset 'ten', outcome into
note_html. A template .csv downloads. migrate_decision_sets.sql
adds the two columns - PENDING Rahul runs it once. Harness: sets
load (2 + 10, first verbatim), trail pill, dialog counts, new
decision with the Ten (qset, 10 questions, eyebrow), import
preview (2 rows + 1 warning, answered counts), seal (dates, made,
answers, outcome), trail count. All green.

**IV-1: four ways in, one way out (F2 + S2)** (4 Sep 2026): My
Day's Investments gain Direct Equity (directEquity/direct_equity)
and Global Investment (globalInvest/global_invest) between Top-Up
and Redemption - same lavender family, same + calculator. Law:
NET = Regular + Top-Up + Equity + Global - Redemption, extended in
ONE asserted sweep across every site: FIELDS, CALC_FIELDS, the
column map, CSV order, the summary spec, the section field list,
the past-day receipt rows, the footer, the month rollup
(twice), the year loop (twice), the week/month/year component
sums and the cashflow callers (eleven formulas; a regex proves no
2-term formula survives). S2: the three-cell redemption strip
retires for one shared cfLedgerHtml_ - IN (four cells, summed)
over OUT (redeemed) then NET INVESTED (red when negative), shown
whenever the period invested OR redeemed (was: only on
redemption). F2: the day footer reads 'Net invested' with 'IN x -
OUT y' beneath on a redemption day, plain 'Invested' otherwise.
migrate_invest.sql adds the two text columns (old rows read 0) -
PENDING Rahul runs it once. Harness: ledger in/out/net/5 cells,
negative red, empty hides, invest-only shows; formula sweep.

**C2 + V1/ALL** (4 Sep 2026): the ring's caption '118 DAYS LEFT' is
ink (#182233) - the ring's second fact at the 68%'s weight (ember
C3 lasted an hour). My Why's section bar: every chip is FILLED AT
REST (its --t-bg paper, own ink, opacity 1) and SOLID WHEN CHOSEN
(--t-acc fill, white text); the decisions chip leaves petrol for
the Library blue (#d9e5f5 / #2f5187). The other five chips keep
their own colours under the new rule. The 'New decision' button
(.pl-addbtn.dc-rust) wears the same solid blue (#2f5187).

**HUB 2.3 (C3 + the review)** (4 Sep 2026): (the 1080px cap was
built then CANCELLED by Rahul - the door keeps the full width;) '118 DAYS LEFT' in ember #a8323f; the right-edge pulse was built then CANCELLED by Rahul - pulses
stay under the line at the left on every screen; pulses one shade lighter
(opacity .82) with bold numbers at full ink; rail dots 14px;
'1 DAYS' -> TOMORROW (0 -> TODAY); '118 remain' hidden on desktop
(the ring says it) and shown on phones (.rm span). Harness green.

**HUB 2.2 (S2 + D1)** (4 Sep 2026): the ring keeps only '68%' +
'OF 2026' inside; '118 DAYS LEFT' steps out beneath it in violet
(.rcap; hidden on phones where the day line already says
'remain'). The orphan numeral retires: the date is ONE heading
line the human way - 'Friday, 4 September' in violet serif with
the year in ink, TODAY as a mono eyebrow above; the card's grid
is 1fr / months / ring. Harness: line, count, ring inside/beneath,
no numeral, ask in card.

**HUB 2.1 (W1 + K3)** (4 Sep 2026): the ring becomes a whole 96px
SEAL in the card (ink '68%', 'OF 2026', '118 DAYS LEFT' in violet;
phones keep the corner placement with a bigger number); the
desktop's empty middle holds the TWELVE MONTH CELLS again (past
filled, the current part-filled by the day via --mf, caption
'2026 - MONTH BY MONTH'; hidden under 560px); ENTRY NOT YET
WRITTEN moved INSIDE the card under the gold call; the ALBUM COPY
DUE knock removed from under My Day (it lives in the keep row and
My Day's pill); Inner Life's pulse is ONE fact (last wrote) - the
last-trip read retired. Harness: K3 texts, 12 cells (8 on, 1
part), ask in card, knocks without album, one-fact pulse.

**HUB 2.0 (B2-N + Y1): the door that speaks** (4 Sep 2026, after
eight mocks): the four room cards and the navy My Day banner
retire (25+20 CSS rules + updateDailyStatus to zero refs). In
their place: (1) THE DAY CARD - white, no shadow: the numeral,
'September 2026 - Friday', 'Day 247 of 365 - 118 remain', one gold
call, and the Y1 RING in the top-right corner (conic hairline,
--yr custom property, '68% / OF THE YEAR' inside) - all from the
calendar alone; the call flips to moss 'WRITTEN AT 21:10 - OPEN'
when today's entries row exists (one date lookup). (2) THE KNOCK
LINE under it: ENTRY NOT YET WRITTEN (gold), ALBUM COPY DUE,
BACKED UP N D AGO, DECIDE BY <date> - <title> (nearest target
within 30 days) - each a link. (3) THE SPINE: a rail filled
violet to the year's percent, the rooms hanging as rows with a
colour dot, name, line, and a PULSE in the room's ink: Why =
decisions pending + nearest planned dream in days (or NO DREAM
PLANNED); Inner Life = LAST WROTE <weekday/date> + LAST TRIP
<title> - <month> (never a 'next' - trips are written after);
Wealth = LAST SNAPSHOT <mon> + <MONTH>'S DUE when none this
month; Library = books + wisdom counts + LAST KEPT; a last Keep
row links to #keep. Six small reads (counts / latest-one, never
bodies), cached in sessionStorage 10 min (paint cached, then
refresh). Head, foot, soul dots and the keep block unchanged.
Harness (single-scope): day fields + --yr, moss call, four pulses,
knocks, keep row, links, cache, legacy gone, no errors.

**DC-N: 'My Checklist' -> 'My Decisions'** (4 Sep 2026): the six labels (tab, page bar, section print h1 + h2 in the all-rooms print, page-print eyebrow, mode title) renamed in why.html; keys untouched (data-sec 'decisions', activeSec, tables). Move to My Inner Life HELD - Rahul may keep the room in My Why; DC-M stays a scheduled option, not a plan.

**DC-D (D1): the target date as a sign** (4 Sep 2026): on an OPEN
decision page a full-width gold band (#f4c430, the tag chip's
fill) sits under the sig bar - 'DECIDE BY - 30 September 2026'
in serif at heading weight (dcFmtLong_); red (#a8323f) with
'PAST THE TARGET' once the date has passed; hidden with no
target; the band IS the door to change the date (clicks through
to Edit details). The small gold TARGET pill now appears only on
sealed pages. Print's meta line reads 'decide by <date in
words>'. Name LOCKED N1 'My Decisions' - to rename with the move
(DC-M). Harness: band for open+target, red+late, hidden without
target and on sealed, band opens details, print in words.

**DC-H2 (S2)** (4 Sep 2026): every checklist page's title sweep is now the stamp's rust as a wash (#f0d9cc) and the sig bar the rust itself (#9a4a2e), pending and sealed alike - index and page in one tongue; the teal (#cfe2e8 / #23677a) retired to zero refs.

**DC-H2 (S2)** (4 Sep 2026): every checklist page's title sweep is now the stamp's rust as a wash (#f0d9cc) and the sig bar the rust itself (#9a4a2e), pending and sealed alike - index and page in one tongue.

**DC-H: pending decisions hang (H1 + 1)** (4 Sep 2026): the desk's
flat rows retire; open decisions hang from a wooden RAIL (.dc-rail)
as parchment TAGS (.dc-tag: string, hole, alternating +-1.3deg
tilt, hover levels) each stamped DECISION PENDING in rust at the
corner; beneath the name a rust progress bar 'n / total' and the
target date as a chip in today's exact fill (#f4c430 gold, dark
ink; #a8323f red once the date has passed; NO chip when unset).
Rahul: no days-left countdown anywhere. Phones (+1): one tag per
row. The trail keeps its rows; print/.md lists untouched. The old
.dc-target / .dc-pending clothes retired to zero refs. Harness:
rail + 3 tags + 3 stamps, progress 1/2 = 50%, gold chip, late chip
red, unset = no chip, trail kept, tap opens.

**DC-S1** (4 Sep 2026): Rahul - stickies should be the Whiteboard's size; .tb-st now 330px x 466px min, 20/22/30 padding, Caveat 1.5rem title, 0.84rem body (the 150px 'small' idea retired); the add tile stays a modest 120px.

**DC-S: the thinking board** (4 Sep 2026): the Whiteboard's
stickies as a shared kit - stickies.js (MyBoard: init / mount
{host, scope, title, readOnly} / setReadOnly / notesFor /
deleteScope / unmount), same five colours and tilt, SMALL (150px)
with a Caveat title and a body, '+ PIN A NOTE' (wide whisper when
empty), x to remove (confirm only if the note has words), fold
that remembers per scope (localStorage). Notes live in wip_notes
with ONE new column 'scope' (migrate_board.sql; null = the
Whiteboard, 'decision:ID' = a checklist page); the Whiteboard's
own read now filters is('scope', null) with a graceful fallback
until the migration runs. Mounted on every checklist page under
dcMeta (#dcBoard); a sealed (trail) decision's board is read-only
and hides when empty; decision delete takes its notes (orphan
law); page print carries 'Thinking board' before 'The checklist'.
Opinion given: My Checklist belongs in My Inner Life (thinking,
not identity) - transplant as its own round (DC-M) after this,
stickies included; data tables never move. Harness: board title
+ existing note, pin inserts scope + focuses, typing saves,
fold hides + remembers, print carries the board before the
checklist, remove deletes, sealed = read-only + hidden when
empty. PENDING Rahul: run migrate_board.sql once; upload
stickies.js.

**GD-1: the guardians (A, S1)** (3 Sep 2026): the free-plan
watchmen the strip's retirement had orphaned, now at the HOME
FOOT (index.html #keep) beside the words backup. (1) TWO GAUGES:
WORDS - measured at each words backup (JSON bytes of every table
but note_versions/attachments; the free plan hides the true DB
size) stored in prefs.words_bytes, label 'measured at your next
backup' until then; ALBUM - exact sum of attachments.bytes,
'~N photos left' at 300KB, amber >70% ember >90%. (1b) the
WHISPER: every kept photo's toast reads 'Photo kept - ALBUM -
12MB OF 1GB - ~3,300 LEFT'. (2) ALBUM ZIP (one zip, A): the old
Backup button is now 'Backup words'; 'Album zip' beside it
downloads every photo (storage.download, sequential, progress
'n / total' on the button) under room/entry/id.webp with
manifest.json + manifest.md tying each file to its token id,
caption, date, size; stamps prefs.last_album_copy; age line
'Album copied N days ago' / 'Album never copied'. (3) THE KNOCK:
daily.html grows a second sea pill under the words' backup pill
- 'album copy due' / 'album never copied' - shown only when
photos exist and prefs.last_album_copy is not this month; tap ->
index.html#keep. (4) THE SWEEP (S1, never silent): the words
backup hands its pack to NoteEditor.onExportPack; the hub scans
every table's text for data-at tokens, rows unreferenced =
ghosts -> prefs.album_sweep; the foot shows 'SWEEP - N ORPHAN
FILES (MB) NOT ON ANY PAGE - CLEAR THEM' and clears (files then
rows) only on tap + confirm. Also: 'attachments' joined
EXPORT_TABLES and restore.html's table list (captions/paths ride
the words backup; bytes ride the album zip). Harness (index,
single-scope eval): gauges + ages + button words, onExportPack
measures + finds ghost g1, sweep line + CLEAR removes both files
and the row, album zip downloads the live photo + stamps + age
'copied today'; daily knock isolated: hidden with no photos,
'never copied', hidden when copied this month, 'due' when old.

**IN-3: centre / left / right - the writing wraps** (3 Sep 2026):
Rahul asked for alignment; opinion given and taken: left/right
mean the TEXT WRAPS (float, magazine shape), never a cosmetic
shift with blank space. Token keeps data-al (l | r; absent =
centre) - sanitize keeps it ONLY with a data-w below 100 (a
full-width photo has nothing to align to; applyW_ drops data-al
when width returns to full). Edit tools: a moss CENTRE -> LEFT ->
RIGHT chip beside size, hidden at full width. Classes al-l /
al-r float the figure with 18px gutters; every editor's read +
edit roots clear floats after the last figure (::after clear);
phone mercy under 480px: floats fall back to centred blocks
(display only). Print floats the figure the same way. Harness:
chip cycles, FULL hides chip + drops data-al, 3/4 brings it
back, sanitize keeps data-w + data-al, saved body carries it,
read shows the float, print carries float:right + width:75%.

**IN-2: a photo's size lives in its token** (3 Sep 2026, R1+R2,
centred, snapping): the figure token may keep ONE more attribute,
data-w (whole percent 10..99; absent = full) - sanitize keeps it
and nothing else; no columns, no table, bytes stay 1600px. Edit
tools grow a sea size CHIP (cycles FULL -> 3/4 -> 1/2 -> 1/3) and
a round corner HANDLE (mouse + touch; a centred figure widens
both ways so width = 2 x distance from centre; release snaps to
25/33/50/66/75/100). Both call setW_ -> data-w + inline width +
'input' dispatched so the page saves. Read and print honour it
(print figure gets width:N% + margin auto); .md keeps its line.
Phone mercy: below 480px, 25/33 DISPLAY at 50% (CSS only, token
untouched, print honours the true size) - Rahul was told and may
drop it. Videos stay full width. Harness: read width applied,
chip reads 1/2, taps 33 then FULL (attr removed), drag to 520/600
snaps 75, sanitize keeps data-w="75" only, Done saves it, print
carries width:75%. All green.

**IN-1: the body is the album** (3 Sep 2026, Rahul's redesign):
the strip and its boxes retire; photos and videos live IN the
writing at the cursor as blog figures. LAW: the body stores only a
NAKED token <figure data-at="id"></figure> - never a URL (links
rot; tokens don't); bytes/caption/quiet stay in attachments +
private storage and are dressed fresh at render. note-editor.js:
FIGURE allowed; sanitize strips every dressed innard/attribute
but data-at (so signed URLs never reach the database); toolbar =
two doors, camera (act 'photos' -> 'myday-photo') and video
(ICONS.video, 'myday-video'); the old boxes/strip UI gone.
attachments.js v2: mount({host, room, entryId, watch:[readRoot,
editRoot]}) + MutationObserver on the watch roots = any repaint
re-dresses figures (zero per-page hydrate calls); dressFig_
(photo img + figcaption / YouTube nocookie iframe IN THE FLOW /
album dashed door), edit mode adds on-figure tools (caption
input, QUIET, x = row + files gone + 'input' dispatched so the
page saves); figures are contenteditable=false blocks (backspace
removes whole); read-mode tap: quiet reveals, photo opens the
viewer (photos only). Insert: grabRange_ captures the cursor on
the tap, insertFigure_ lands the figure as a block after the
cursor's paragraph (+ an empty <p> to keep writing), dispatches
'input'. Photo = ONE per tap. Legacy rows not referenced by any
token render in the old host strip until placed. FOUR PATHS:
NoteEditor.toMarkdown patched (tokens -> '[photo: caption]',
'[video: caption - url]', '[album...]' from the cache, so .md AND
zip carry them everywhere); NoteEditor.openPrint patched (window
opens ON the tap for pop-up rules, then the page arrives dressed:
signed <img> + caption, video/album as dashed lines with URL;
never a naked token). All nine editors (introspection reader,
library reader, why: bucket/roadmap/circle/mantra/decision/
journey) mount with their read+edit roots. THE Done race (found
by harness): introspection's Done repainted from readerEntry.body
BEFORE the debounced save -> a just-placed figure vanished from
view; readerEdit now saves first, then leaves edit mode.
Harness: read dress + caption, legacy strip only for unplaced,
edit tools + contenteditable=false, video lands after the
cursor's paragraph (P, FIG, P, FIG, P), player dressed, caption
saved, remove deletes both files + figure, sanitize keeps the
naked token and no iframe, Done-then-read shows the player, print
dressed (signed img, caption, VIDEO line, no token), md lines,
bucket + library dress + tools + no old boxes. All green.

**PH-1f: the boxes wait for the camera** (3 Sep 2026): Rahul -
ADD/LINK tiles crowded every editor by default. Now edit mode
shows only KEPT tiles (photos/links already on the page); the
dashed ADD + LINK boxes and the meter stay folded until the
toolbar camera is tapped (tap 1 summons the boxes + scrolls to
them, tap 2 opens the camera roll); Done folds them away again
(showAdd resets in setEditing(false)). Empty page + boxes
unsummoned = the strip takes no room at all. scrollIntoView
guarded for jsdom. Harness: photo tile shows in edit without
boxes, tap 1 summons, tap 2 opens roll, Done+Edit starts folded.

**PH-1e: the law fulfilled - every editor gets its album** (3 Sep
2026): Rahul's law restated ('wherever the editor stands') exposed
that why.html carries SEVEN editors, only bucket wired. Enumerated
every NoteEditor.mount in the app (introspection 1, favourites 1,
why 7; index/audit/daily/wealth mount none - no camera there).
Wired the six missing why.html contexts: ROADMAP (rm, room
'roadmap', per pillar id, host above rmToolbar), CIRCLE person (p,
room 'circle', host above pEssayRO), MANTRA (mt, room 'mantra',
host above mtMeanRO), DECISION (dc, room 'decision', host above
dcStoryBar), JOURNEY pillar-story pages (pp, room 'journey', host
above ppPageBody; writer open flips editing on). Each: mount at
open, setEditing in its toggle fn, orphan-law deleteAll at every
delete site (circle/mantra/decision/roadmap + all three
why_journeys shapes). Also PH-1 polish: .at-strip tiles cap at
110-150px on desktop (were quarter-screen giants), 3-across on
phones. Harness: all four openable contexts mount + show ADD in
edit, zero errors. Root cause of 'works only in library':
introspection.html + why.html on the SERVER were stale - only
favourites had been re-uploaded.

**PH-1d: the camera that answered with silence** (3 Sep 2026):
Rahul: camera button present, tap does nothing. Three silent
paths, all given voices: (1) attachments.js missing -> the camera
now says so in an alert instead of dispatching into the void; (2)
tapped in READ mode -> a guiding toast ('Tap Edit on the page
first'); (3) iOS refuses .click() on display:none file inputs ->
the picker input now hides off-screen (absolute, -9999px, opacity
0), never display:none. Harness: read-mode tap toasts, edit-mode
tap opens the picker, input carries the off-screen style.

**PH-1c: the old image tool retires; the camera takes its seat**
(3 Sep 2026): Rahul saw only the OLD 'Insert image by link'
(Pexels/Wikimedia) in the editor toolbar - two cameras is a
thirty-year confusion and the old one stored rot-prone hotlinks.
Retired to zero refs in note-editor.js: dialog markup, dlg img
fields, imgOk handler, openImg, resolveImageUrl, toolbar button,
ICONS.img. KEPT: rendering of existing inline images in old notes
+ the floating 'Remove image' button (dlg.imgDel serves old
content). In its seat: a camera button (ICONS.photo, act
'photos') that dispatches window event 'myday-photos';
attachments.js listens and opens the file picker of whichever
mounted strip is editing (scrolls to it if none). Harness:
isolated toolbar (photos btn present, img btn gone, dispatch
fires, img dialog gone, link dialog kept) + full introspection
journey (camera in #rdToolbar opens #rdAlbum's picker, no
errors). NOTE for Rahul's sighting: if attachments.js is missing
from the server the strip silently self-disables - upload it +
migrate_photos.sql, hard refresh / incognito for the PWA cache.

**PH-1b: the kit spreads - bucket + library** (1 Sep 2026): the
rollout is only mounting, never rebuilding - each file gains four
touches: the attachments.js script tag, a host div (.rd-album)
above the page body (#bkAlbum before bkWhyRO; #frAlbum before
frBody), MyAlbum.init at session, mount on page open + setEditing
in the edit toggle, deleteAll at every delete site (orphan law),
and the shared at-* CSS block copied into the head style. Rooms:
'bucket' (why.html dream pages), 'library' (favourites.html
readers, incl. doc pages via forcePage pencil). Harness both:
strip mounts with caption, edit tiles + add/link/meter appear, no
errors. REMAINING rooms for later rounds: trips day-level strips,
daily.html, wealth.html, circle, decisions pages; then backup-page
gauges + album zip + monthly reminder; print/md/zip media.

**PH-1a: the album kit lands in the Inner Life reader** (1 Sep
2026): attachments.js born - the editor's companion, built ONCE
(MyAlbum: init/mount/setEditing/unmount/deleteAll). Photos shrink
on the phone (canvas -> webp, 1600px keep + 320px thumb, ~200-300KB
pair), upload to private bucket 'myday-album' under
user/room/entry/, one attachments row each (kind photo | youtube |
album; caption, quiet, sort_order, bytes). Strip renders thumbs via
batch signed URLs (1h); read mode = tiles + viewer (swipe, YouTube
plays as nocookie iframe, quiet unblurs only here); edit mode =
tiles with move/remove/on-tile caption/QUIET + ADD (multi file) +
LINK (YouTube -> inline player, Google Photos -> album door chip;
anything else refused) + the whisper meter (sum of bytes, amber
70% ember 90%). The orphan law: both iw_entries delete sites call
MyAlbum.deleteAll (storage files first, rows after).
migrate_photos.sql: attachments table + RLS (own-rows only) +
bucket + storage policies keyed to auth.uid() folder - plain
ASCII, safe re-run. PENDING Rahul runs it once. Mounted in the
Inner Life reader (#rdAlbum between lead and day book) = five
rooms lit at once (Diary/Musings/Timeline/Trips/Writings).
Harness (stubbed storage): strip mounts, 3 tiles + quiet + yt +
album door, thumbs signed, viewer opens with caption '1 of 3',
third item is the yt iframe, edit shows 4 tiles + add/link/meter,
caption + quiet toggle saved, reorder writes all four sort_orders,
pasted yt link kept, remove deletes BOTH storage paths. All green.
NEXT (PH-1b+): day-level strips for trips, the other files
(why/favourites/daily/wealth/circle), backup-page gauges + album
zip + monthly reminder, print/md/zip carrying media.

**PH-0: photos/video - the standing principles (brainstorm, NOT
built)** (1 Sep 2026): direction discussed and mocked
(mock-photos-shape-v1.html), nothing locked. (1) MyDay is the ALBUM,
not the vault: curated compressed copies live in Supabase Storage
under the user's own auth; the heap and long videos stay in Google
Photos as an optional link attachment - a lost link is a lost
shortcut, never a lost memory. (2) Rahul's scope ruling: media
attaches ANYWHERE the note editor stands - every page in every
room (diary, musings, writings, whiteboard, timeline, trips,
bucket dreams, library notes, circle, decisions...), NOT a trips
feature. Architectural consequence: the photo strip must be built
ONCE as a NoteEditor-level companion (shared module, one
attachments table keyed user/room/entry/day_index) so every
present and FUTURE room gets it for free - never per-room strips.
(3) One quiet flag (blur until tap) for personal items; client-side
compression ~1600px webp; short clips uploaded, long video linked;
thumbnails client-made; export carries a media manifest +
download-all path. Phasing when locked: P1 photos everywhere +
viewer + quiet; P2 short clips; P3 links/paste.

**TR-6: the trip's company (C1)** (1 Sep 2026): one 'company'
column (business | solo | family | friends, names fixed for thirty
years) with four true inks - FAMILY moss #5F7355, FRIENDS
terracotta #A4553F, SOLO gold #B08A3E, BUSINESS slate #44546A - all
apart from the room's sea so the tag reads before the words. The
chip rides the index dates line (stands alone when dates are
blank), the page eyebrow (after age, before TOLD AS), the print
crest, the section-print row and the .md header; zip carries the
column. Choosing: the edit-mode meta row grows the four chips -
tap to choose (ring + full ink), tap the chosen one again to CLEAR
(null - a trip may carry no tag). migrate_trips.sql gains the
column (safe re-run whether or not the first run happened).
Harness: eyebrow chip, picker ring, switch saved, clear writes
null + chip leaves the eyebrow, print chip present.

**TR-5: no stones row, one sea** (1 Sep 2026): the trips index
drops the top row of stones (pins + year rail lead the way);
TRIP_SHADES retired for a single TRIP_SEA (#2F6B8A) on every pin,
the page mark/sweep and the print crest - numbers alone count the
journeys. Ordering stays by date: harness showed a Goa trip dated
Mar 2026 slotting between Dec 2025 and Jun 2026 (Rahul's 'add in
between' is answered by dates, not by hand - no Arrange in a
timeline room).

**TR-4: where + the italic line edit as inputs** (1 Sep 2026): the
where line's tap-to-prompt was unreachable on the page and the
italic line (essence) had NO edit path at all once a trip or
chapter existed (readerLead hid itself when empty). Now edit mode
shows a META ROW under the heading - a mono 'Where' input (trips)
and a serif-italic 'One italic line' input (trips AND chapters) -
saving on change/Enter; read mode shows the where line and the
lead as before. Harness: both inputs present, both saved, read
mode shows both; chapter page gets the italic input only.

**TR-3: the day book that actually holds** (1 Sep 2026): Rahul's
'unable to add, doesn't show, no button to finish' - THE FAULT: the
ledger edited a book object living in tripRenderDays_'s closure,
while Done re-parsed r.days (still the OLD book until the debounced
write returned) and SAVED THE OLD BOOK OVER THE NEW one, then
rendered it - entries vanished. Fix: tripSaveBook_ assigns r.days =
book synchronously (one LIVE book; Done and every repaint read it).
Also: the auto 'blank line' that re-rendered on the first keystroke
(focus loss on phones) retired - lines are explicit ('+ ADD A LINE'
per day, x to remove, nothing pruned under a typing hand), a new
day opens with one line ready, and a sea DONE button closes the
ledger from the bottom (readerEdit's twin). 'DATES NOT SET' retired
from the index (a blank stays blank); the door's button wears the
chapter door's clothes (mono, full width, the sea: CREATE -> OPENS
THE TRIP). Harness (the user's journey): door -> DAY 1 -> type title
/ line / cost with NO re-render -> add a line (focused) -> kind cycle
-> DONE -> read mode shows 2 lines, title, total 9,000 -> saved
book correct -> reopen still shows.

**TR-1 + TR-2: My Trips - a new room in My Inner Life** (1 Sep
2026): kind 'trip' in iw_entries, tab between My Life Timeline and
My Writings, the sea's ink (#2F6B8A, TRIP_SHADES five sea steps).
INDEX = the Timeline's grammar with a PIN mark (P1, arabic numbers -
roman gets long past forty trips), dates where years were
('14-24 JUN 2026 - 11 DAYS', tripDatesLabel handles same-month /
cross-month / cross-year / day trip), a mono where line, the italic
line, the gold age pill (tripAgeLabel from birth year); a YEAR RAIL
divides the spine; the stones row shows only up to forty trips.
Door: name, from-to date inputs (blank to = a day trip), where, sig
-> quickInsert -> page opens editing. PAGE = the chapter page's twin
full width: eyebrow TRIP + tappable dates pill (opens an INLINE
two-date row with Save - no chained prompts) + age pill + TOLD AS
pill (one tap cycles essay -> days -> both, saved as 'telling',
default 'both'); the pin mark + sweep + sig bar; the where line
tappable (one ask). DAY BOOK (TR-2, C: above the essay): one JSON
document per trip in 'days' {currency, days:[{title, lines:[{k,t,c}]}]};
five fixed kinds (sights/food/stay/travel/other) each in its ink;
day dates computed from trip_from; day totals + trip total add
themselves (en-IN grouping); read = cards; edit = ledger (kind chip
cycles on tap, text, cost, remove; a blank line always waits; days
add with one tap and take the next date; debounced save 700ms,
immediate on Done/add/remove). EMPTY BOOK in BOTH: no header, no
totals - only the quiet '+ DAY 1 - <date>' door (Rahul's question).
The essay hides when told as DAY BOOK; the book hides when ESSAY;
data always kept. FOUR PATHS: entry print (pin crest, TRIP - dates
- days - age, where, day-book tables page-break-safe, essay per
telling), section print ('My Trips', life order, dates/days/age/
where per row), .md (header, where, day book as tables with day
totals), zip (now carries years_from/to, trip_*, place, telling,
days - the zip had silently omitted the chapter years before: a
pre-existing gap closed). Search reaches the where line + day book
text. migrate_trips.sql adds the five columns (plain ASCII, safe
re-run) - PENDING Rahul runs it once. Harness (jsdom): tab, spine
(order, dates, days, where, age, year rail, pins), eyebrow, where,
pin mark, day book read (total 9,000; lines; door DAY 2), book above
essay, told-as cycle + surface classes, ledger + blank line +
cost -> saved (4 lines, total 9,500), where one-ask saved, empty
book door-only, print crest/age/table/where, md (isolated: header,
where, day-book table, day total), door insert. All green.

**BK-8: the making stands three lines tall; AHEAD keeps only its
date (T1 + D1)** (1 Sep 2026): the countdown clipped on phones. A
wip row is now a three-line block on EVERY screen - .l1 name, .l2
mark + countdown (flex-wrap), the existing .edge runway as line
three (padding-bottom 16px makes room) - in a faint teal wash
(#F1F7F6 / #D6E7E4, teal left rule). AHEAD's word retires from the
INDEX: an AHEAD dream shows its name and, if planned, the plain
date as a solid ember chip (bk-mark not_yet reused); no date, name
alone. .bk-when retired to zero refs. Dream page + print still say
AHEAD in full. Harness: wip l1/l2/runway + chips; ahead date chip
only / name only, no runway; the word AHEAD absent from the index.

**BK-7: AHEAD is a hope, IN THE MAKING is a clock (H2)**
(1 Sep 2026): the clock - countdown chip + runway hairline (.edge) -
belongs to wip alone. AHEAD sheds both and only WHISPERS its date:
ember mark + quiet grey mono '- 20 SEP 2026' (.bk-when, no chip);
no 'time left', no PASSED, ever (a hope is not late). Dream page:
AHEAD's PLANNED FOR shows the plain date, never the over state;
print: countdown only under In the making, Ahead prints 'planned
for <date>'. Harness: wip row chip+runway; ahead rows whisper/none,
no runway; ahead page plain + no over; print bands correct.

**BK-6: time-bound beside the name (W2 + B)** (1 Sep 2026): every
waiting row now carries its mark AND its plan's countdown inside the
title span - IN THE MAKING / AHEAD, then a gold chip 'N MONTHS LEFT -
date' (weeks under two months, days under two weeks, TODAY on the
day), rose 'PASSED - date' after; the corner plan chip and the deck
marks for waiting rows retired (DONE keeps stars + mark in the
deck). One voice across the four paths: bkLeftText_ feeds the index
chip, the dream page's PLANNED FOR value, and the section print
(bands renamed to the app's words: In the making / Ahead / Done).
The existing runway hairline under the row is untouched. Harness:
sitar '15 MONTHS LEFT', family book 'PASSED', Konkan '3 WEEKS LEFT',
done row deck-only; print bands + countdown present.

**BK-5: a plan may let go of its date** (1 Sep 2026): bkSaveDate
threw away every empty value (`if (!value) return`), so a PLANNED FOR
date could be set but never removed - and phone date pickers rarely
offer 'clear'. Now an emptied PLANNED FOR (or WRITTEN) saves as null
('no specific date'); DONE keeps its day required. A small ember
'x no date' button rides beside PLANNED FOR in edit mode, shown only
while a date exists; it empties the input and saves null. The index
plan chip and the runway bar both vanish with it. Harness: chip
present -> clear -> null written -> input empty -> button hides ->
chip gone.

**BK-4: one Arrange, in the family's clothes** (26 Aug 2026): the
header Arrange retired to zero refs (markup, css, wiring); the foot
button is the only door, standing before Edit in the end-actions
pill, wearing the family anatomy - a two-arrow up/down svg + mono
uppercase word (bkArrangeWord flips Arrange <-> Done), gold ink
while arranging. Section-leave disarm kept.

**BK-3: Arrange stands before Edit** (26 Aug 2026): a second
Arrange trigger joins the end-actions box, BEFORE the pencil Edit -
the thumb's own corner. Both Arrange buttons (index header + foot)
share one painter and one state (bk-arranging); the foot one shows
only on the bucket section, and LEAVING the section disarms
arranging (mirroring 'Edit belongs to the section you are in').

**BK-2: the mark hugs the name; Arrange lives on the index**
(26 Aug 2026): two faults Rahul caught on device. (1) AHEAD drifted
to the right corner - .stamp .st has flex:1, so a SIBLING mark rides
the far edge; the mark now lives INSIDE the title span, hugging the
name's last word (margin-left 9px, vertical-align 2px). (2) the
arrows never showed - p-editing only toggles from PAGES (bkEdit is
the dream page's edit; the index has no edit mode), so the gate
never opened. The index now has its own ARRANGE button beside the
count (bk-hd flex; Arrange <-> Done, gold when armed) toggling
body.bk-arranging, which gates the arrows + the plan-chip yield;
arranging survives repaints. Harness: mark inside title span,
Arrange->Done, nudge reorders + writes, arranging persists.

**BK-1 + S1: AHEAD in ember, the order of hopes (why.html)**
(26 Aug 2026): LOCKED B+F2 built - the waiting mark says AHEAD in
deep ember #7A2F38/#fff (the rose whisper retired), standing BESIDE
the dream's name (row: ring, name, mark; done and in-the-making keep
deck marks; the plan-suppression rule retired - mark and gold plan
date coexist). The dream page + ro say AHEAD too (four-output-paths;
'NOT YET LIVED/FINALIZED' in the Decisions room untouched - not
bucket voice). S1: within waiting ranks the user's sequence rules -
sort_order asc (unset sinks), then age; edit mode (p-editing) grows
quiet arrows per waiting row (bk-ud, corner plan chip yields while
editing); a nudge reorders the WAITING list and writes positions for
changed rows only. migrate_bucket_order.sql adds sort_order to
bucket_items (plain ASCII, safe re-run) - PENDING Rahul runs it once.
Harness: AHEAD x2, row order [ring, name, mark, arrows], nudge wrote
[b2:0, b1:1], list reordered, done row unmoved.

**TL-6: prints wear the app's own names; the diary keeps its dates**
(26 Aug 2026): section print h1s now match the tabs exactly -
My Diary / My Musings & Learnings / My Life Timeline / My Writings
(the 'Introspection - Writing Desk' fallback that mislabelled the
musings print retired; the 'Introspection -' prefix dropped
everywhere; whiteboard already printed as My Whiteboard). Diary
print rows carry each page's date in the meta line ('a diary lives
by its dates'). Isolated test: both h1s, date on row, zero
'Writing Desk'/prefix refs in output.

**TL-5: the printed timeline speaks its name, in life order**
(26 Aug 2026): section print heading 'Life Experiences' -> 'My Life
Timeline' (label only), and the timeline print now sorts by
chapterSort - from the first chapter of life onward, overriding
favFirst/newest ordering (print-only; the on-screen spine already
lived in life order). Isolated composition test: title renamed, old
name zero refs in output, School Years < College < Recent Chapter.

**TL-4: the print button was printing the WRONG THING**
(26 Aug 2026): the true fault behind 'print shows only Life Chapter
+ heading': the toolbar Print button ALWAYS called printIntro_ (the
section-view print) even with a chapter page open - and the section
rows carried no period/age. Fixes: (1) printBtn now routes an OPEN
page to exportEntryPrint (full chapter grammar with diamond, period,
age); the section view still prints via printIntro_. (2) The
section print's rows now carry period + age in the meta line
('Life Chapter - 2006-2014 - AGE 8-16'; isolated composition test on
the real fn source: all green). (3) SLOW print fixed: all three
print tails replace the fixed 400/500ms + remote-font wait with a
document.fonts.ready race capped at 900ms - prints fire as soon as
fonts land, never hang on the network. (Two jsdom boot-race false
alarms during verification were proven harness flakiness by the
isolated test - the wrong-test-vs-real-bug distinction held.)

**TL-3: one ask for the period; every output speaks it**
(26 Aug 2026): (1) 'only from can be edited' - phones swallow a
SECOND prompt() (dialog-spam suppression), so the end year never
took. The period now edits in ONE ask: '2006-2014' or '2006-' for
ongoing (regex takes -, en/em dash, 'to'; validated). NEW LAW:
never chain two prompts on one gesture - phones may suppress the
second. (2) Print verified by harness to carry BOTH the amber
period and the gold AGE pill once the data exists (2006-2014 +
AGE 8-16 found in composed print html) - the earlier 'missing' was
the missing data itself. The .md export now carries period + age
too (four-output-paths law honoured).

**TL-2: the period edits on the page; print speaks it**
(26 Aug 2026): (1) chapter pages could never edit their years after
creation. Now the eyebrow's period is TAPPABLE (rk-tap dotted
underline): 'set the years' when unset, '2006-2014' when set; tap ->
two prompts (from; to blank = ongoing; validated, end >= start) ->
_editChapterYears updates years_from/years_to, repaints the page and
re-renders the spine (chapterSort reorders). The age pill is
tappable too (change birth year), and when years exist but no birth
year, a quiet 'age?' pill offers it (the standing 'birth year never
set' pending item finally has a door on the page itself). Harness:
'set the years' -> commit {2006,2014} -> pill '2006-2014' -> 'age?'
-> birth 1998 -> 'AGE 8-16'. (2) PRINT already carried amber years +
gold age pill (TL-B) - they were EMPTY because his row had no years;
with (1) they fill; unset chapters now print 'years not set' so the
gap is visible on paper too.

**LR-8b: capture breathes between the lines** (26 Aug 2026):
two-line headings captured without a space ('The Artof Living') -
textContent glues <br>-broken and nested pieces together. _docCapture
now walks child nodes (textOf) putting a space between every text
piece and element, then collapses whitespace. Case battery:
br-split -> 'The Art of Living'; nested spans -> 'Deep Work';
newline+mixed -> 'Two Lines' + 'Bold Italic tail'; plain unchanged.

**LR-8: the wisdom door takes the file itself** (26 Aug 2026):
the wisdom shelf door no longer opens any page or asks any question -
its label is 'Upload a saved page (.html)' and tapping it summons
the file picker directly. On pick: read, isDoc-validate, _docCapture
fills title (first h1/h2/h3, falling back to <title>, falling back
to the filename) and the one-line summary (essence), INSERT, toast
'Kept - "<title>"', reload the index. No page opens before, during,
or after; the entry appears on the index already named and
summarised, and tapping it opens the full html (LR-7). Harness:
door label, picker summoned with no text field, auto title
'Meditations' + summary, no page opened - all green.

**LR-7: wisdom = the html itself + self-introducing uploads**
(26 Aug 2026): (1) tapping a wisdom entry opens the FULL saved html
straight away (openReader gains forcePage; wisdom doc rows route to
openDocReader unless forced) - nothing between the tap and the page;
the edit pencil opens the page tools (title/passage/upload/delete)
via forcePage. (2) _docCapture(html): DOMParser reads the page's
first h1/h2/h3 (falls back to <title>) as the TITLE and the first
meaningful text after the heading (falls back to first <p>) as the
one-line SUMMARY (essence, shown on the wisdom index cards which
already render essence); fills ONLY empty fields - your own words
are never overwritten; clipped 120/160 chars; toast 'Uploaded -
heading captured'. Harness: tap=doc-only, pencil=tools, capture
title 'The Daily Stoic' + summary line - all green.

**LR-6: wisdom shows its pages; the upload returns**
(26 Aug 2026): correction from Rahul - the earlier Wisdom Library
DISPLAYED the saved html as the page (not behind a door) and had an
upload. Both restored: doc rows render the saved page INLINE in an
iframe (sandbox allow-same-origin allow-popups, srcdoc - same
posture as the doc overlay) with a small 'Full screen' button
opening the old reader; the attachment-door design retired to zero
refs. UPLOAD: wisdom pages in edit mode show a dashed 'Upload the
saved page (.html)' door (frFile) - reads text, isDoc-validates,
confirms before replacing an existing page or written note, updates
note, repaints the page inline. saveFrCore_/setFrEditing doc guards
unchanged. Harness: inline frame + full-screen + upload-only-in-
edit-on-wisdom + upload commit + repaint all green.

**LR-5: the popup is DEAD; wisdom gets its pages back**
(26 Aug 2026): (1) FULL RETIREMENT - modal markup block, openModal,
closeModal, saveBookmark, deleteBookmark, shapeModalForSection,
renderTypeChips, pendingDoc/fFile upload, all binds and the Esc
handler: ZERO refs (window-cuts with content asserts; editingId
retired). New-page uploads are gone WITH it - flagged to Rahul.
(2) Pencils rehomed: notes pencil -> straight onto the page in edit
mode; links/music pencils -> _rowInlineEdit (row swaps to title +
link + SAVE + U+2298 delete in place; Esc restores). Delete now
lives on every page (frDel) and every row. (3) WISDOM PAGES
RESTORED: openReader no longer routes doc rows to the doc viewer -
every entry opens a PAGE; the passage (essence) stands above the
note as a serif quotation (editable in place, _frPassageCommit);
the old saved-page upload waits as a dashed 'Open the saved page'
attachment door; the doc body is guarded at open, save
(saveFrCore_ early-return), and close (setFrEditing rewrite skip -
found by harness when the attachment door vanished on open).
Harnesses: doc-row page + passage + door + commit + never-overwrite,
plain-wisdom editable body, inline row editor + row delete all green.

**LR-4: the door IS the form - no popup** (26 Aug 2026): studied
the Inner Life's add flows as asked - Musings' Enter door (one
field, straight in) and the diary's WRITE (a tap, then the page).
Ported both: tapping a shelf door now expands INLINE (no modal).
Notes shelves (books/podcasts/marathi/movies/wisdom): ONE field with
its own hint ('which book?', 'what did you watch?', Marathi
'shirshak...', wisdom 'whose words / where from?'), button reads
OPEN THE PAGE - Enter/tap creates the row and walks straight onto
the reader in edit mode to write. Links + Music: name + link inline,
ADD. Esc collapses back to the door. Minimal record (title, section,
url for links/music; everything else empty, enrichable later from
the page/modal). Harness: books door -> insert -> page open editing;
links door -> two fields -> url normalized. The old modal remains
for edit-pencil flows only.

**LR-3: one chip ink + a door per shelf** (26 Aug 2026): (1) CHIPS -
the seven-ink round retires; every chip wears the Links chip's exact
clothes: one rule (.fav-seg > span { --t-acc:#2f5187 }), sleeping =
blue names on the tray, chosen = solid Library blue + white (MC-3
kept). (2) DOORS - the toolbar's single 'New' RETIRED to zero refs
(markup, listener, CSS); each shelf's index now ENDS with its own
dashed door (SHELF_DOORS): Keep a link / Add a song / New book note /
New podcast note / (Marathi) navin nond / New watch note / Keep a
passage - _appendShelfDoor called from all four render branches +
the empty state (whose copy now says 'The door below adds your
first.'); each door opens the entry window already standing in its
shelf (openModal(null) presets fSection = activeSection, verified).
Harness: all seven doors carry their own words; wisdom door opens
the modal preset to wisdom. Search + Edit remain in the toolbar.

**LR-2: crest hero + one box wash + in-place headings**
(26 Aug 2026): (1) HERO - corrected to be IDENTICAL to My Why and
My Inner Life (LR-1's light hero was my invention; the true family
crest is the navy gradient): linear-gradient(155deg,#203a72,#0f1f42),
Caveat gold eyebrow 'The things worth coming back to', 2.5rem white
serif title, italic subline (kept: 'Music, podcasts, books & more -
kept for good.'), gold count badge, ghost hub-back. (2) ONE BOX
COLOUR - SEC_THEMES collapsed to a single LIB_THEME = the wisdom
blue (w1 #f2f6fd, w2 #dfe9f8, acc #2f5187), now the Library's own
signature wash on every shelf's index boxes; shelves tell apart by
MC-3 chip ink + eyebrow. (3) HEADINGS EDIT IN PLACE - frH1 goes
contenteditable in edit mode (dashed affordance + iOS text-select
insurance, Enter commits), Done commits bookmarks.title with
revert-on-failure; harness verified: title update + body save both
fire, h1 repaints. The LR-1 record below stands for the delete fix,
the rename (A), chips, and grounds.

**LR-1 + A: My Library joins the manuscript house (favourites.html)**
(26 Aug 2026): (1) HERO - the navy poster gradient RETIRED; light
paper hero in the house voice: eyebrow 'the shelves', serif title,
subline 'Music, podcasts, books & more - kept for good.', count
badge in gold-on-cream. (2) CHIPS - MC-3 (sleeping = ink text on
transparent tray, chosen = solid ink + white) with SEVEN shelf inks:
Links indigo #3E5C76, Music aubergine #6D4E66, Books moss #5F7355,
Podcasts ochre #B08A3E, Marathi madder #A4553F, Movies sepia
#6B5B45, Wisdom gold #8a6d1f (wisdom had NO tint rule before - one
added). (3) NAME A - 'All-Time' -> lbl 'My Favourite Links' (room
headings, modal select, print); the chip shows one word 'Links';
the 'all-time' KEY is law, unchanged. A comment-swallowed-comma
syntax slip was caught by node --check and healed (comment moved to
its own line). (4) ONE GROUND - the six per-section reader paper
tints retired; every open page sits on #fbfcfe like My Why/Inner
Life; sections speak through eyebrow ink. (5) DELETE LIVES ON THE
PAGE - frDel (ember trash) in the notes-reader bar: confirm ->
delete -> closeReader -> reload (harness-verified; first attempt
called a nonexistent closeNoteReader - the page's closer is
closeReader). The foot editToggle gained a discoverable TWIN at the
toolbar (editToggleTop, Edit<->Done, shared _libToggleEditing) so
row pencils + modal Delete are reachable for links/music rows.
Harness: all 7 shelf chips click clean, reader delete fires, edit
mode toggles. Data untouched: same bookmarks table, same keys.

**DP-3: heading edit verified + phone insurance** (26 Aug 2026):
'page heading unable to update' - a jsdom harness ran the REAL flow
(Edit -> contenteditable H1 -> type -> Done): update {title} sent,
h1 repainted, zero errors - the mechanism is SOUND. _rdTitleCommit
confirmed async (an earlier print truncated the 'async' keyword -
checked bytes before alarming). Added iOS insurance on .rd-h1-edit:
-webkit-user-select:text + tap-highlight + min-height + cursor:text
(WebKit contenteditable focus can fail without selectable text).
The flow, for the record: Edit -> the heading grows a dashed box ->
tap IT -> type -> Done (or Enter). Prime suspect remains a stale
deployment; awaiting confirmation on the fresh file.

**DP-2: the date control made phone-proof** (26 Aug 2026): 'unable
to change date on any page' - a jsdom harness proved the mechanism
sound on desktop (input renders, change commits created_at), so the
fault is mobile interaction: styled <input type=date> taps don't
reliably open the calendar on phones, and sub-16px fonts invite iOS
focus-zoom flakiness. Fix: a click inside readerDates calls
pick.showPicker() explicitly (guarded try - gesture rules vary);
BOTH 'change' and 'input' commit through one _rdDateCommit with a
_rdDateApplied once-guard (reset per openReader); phones get the
control at 1rem with a larger pad. Note: two rep() attempts died
safely on a guessed openReader signature (it is (id, keepNav)) -
count-asserts held, no partial writes.

**HB-2: the room door matches** (26 Aug 2026): introspection.html's
lib-subline restored to 'Reflections gathered, gratitude kept.' -
the 18-Aug-era line, now identical on the hub card and the room
hero. Transcript archaeology confirmed the 18-Aug room structure:
H1 'My Inner Life' with per-section headings 'Introspection - <view>'
(no eyebrow, no feature-list subline); the feature-list line was
IL-2's addition. Title and 'the inner rooms' eyebrow kept as-is
(offered to drop the eyebrow for full 18-Aug fidelity; Rahul's call).

**HB-1: the hub line restored** (26 Aug 2026): the Inner Life card's
desc returned to its 18 Aug original - 'Reflections gathered,
gratitude kept.' - found in the transcripts (born with the D4 'My
Inner Life' rename). The IL-2-era 'Learnings indexed, chapters kept,
pages written.' read like a feature list; the original has the
music, and 'gratitude kept' remains true - gratitude lives as chips
in the diary. LESSON: microcopy history lives in /mnt/transcripts;
check it before rewriting a line the user once loved.

**RB AUDIT (full)** (26 Aug 2026): requested proactive audit of the
whole recurring/reminder system before long-term reliance. METHOD:
(1) boot-order race analysis - loadUserPrefs RESETS _userPrefs, so
any pre-load write would be lost; verified loadAndStart AWAITS
loadUserPrefs before the first paint (renderEntry), and offline
fallback mirrors reminderBills via _writePrefsToLocalStorage - no
race exists. (2) 12-case behavioural sim on the REAL fn source:
day-31 clamping (Sep 30, Feb 28), lapse guard cycles (ask once ->
keep -> resume -> fresh ask on new stoppage), hide beats everything,
month-skip, paid-later clears earlier views, asks today-anchor-only.
One sim case initially failed and was proven a WRONG TEST, not a
bug: a blessed bill silent 6 months must lapse-ask, not nag - the
guard correctly intercepted; recorded as B2 (six silent months ->
ask, never a silent nag). (3) 21-anchor full regression battery
across RB-1..8 - ALL GREEN. Known intentional behaviours: keep:1
persists until the next stoppage; hide is permanent unless prefs
edited; skip is calendar-month scoped; asks never appear on past
days; the amber tag is today-only.

**RB-8: missed bills stay visible all month** (26 Aug 2026):
computeDueBills(anchorIso) - the engine anchors to any day (today by
default); asks (new/lapse) speak only when the anchor IS today.
The strip now lives on PAST days of the current month too: head
'STILL UNPAID - <day>' with note 'logs to this day', and BOTH log
paths (last-amount chip + typed) write to stripDate = the viewed
day via _adConfirm(dateIso,...) - one date, one truth per screen
preserved because the card SAYS where it writes. A bill paid later
in the month stops nagging on earlier views (paidThisMonth is
month-scoped). Future days + other months stay hidden; the amber
tag remains today-only. Sim: due@5 visible on the 12th, absent on
the 3rd, asks today-only, paid-on-20th clears the 12th's view.

**RB-7: one date, one truth per screen** (26 Aug 2026): logging a
missed payment from a past day landed on TODAY - the due strip's
LOG writes to isoToday() by design (it is today's furniture), but
the strip stayed visible while browsing history and misled the tap.
Fix: renderRecDueStrip hides strip + tag whenever currentDate !==
isoToday(), and the date-change flow (selectDate) now repaints the
strip so it leaves on navigation and returns on today. Past-day
logging flows through the room's own input, which already writes to
currentDate (verified). LAW REINFORCED: today-only furniture must
HIDE on other days, not merely behave differently.

**RB-6: fresh starts + removable names** (26 Aug 2026):
(1) Restarted bills no longer wear the old obituary: switching ON and
every yes path write note:'' (fresh start), and the sheet's meta
speaks the note only while ans !== 'yes' (display guard, belt +
braces). (2) A name can now LEAVE the sheet: off rows wear a small x
that sets {ans:'no', hide:1}; hidden names vanish from the sheet
list, the detection engine, the asks, the manual loop, the pending
amount, and the usually-paid hint - the answer for retired
duplicates like 'mngl gas' beside 'flat mngl gas'. History untouched;
reversible only by paying the bill again under that exact name (a
fresh 2-month pattern would still stay hidden - hide is permanent
until edited in prefs), which suits a dead duplicate.

**RB-5: the day rides the yes** (26 Aug 2026): tapping 'Yes, remind'
on any ask opens the day window in the same breath, prefilled with
the history guess (data-rb-dom); a number 1-31 saves as the picked
day, while CANCEL or empty keeps the history guess - the yes itself
is never lost either way.

**RB-4: three answers together + the sheet's stop symbol**
(26 Aug 2026): every ask card (new-pattern AND lapse) now stands all
three answers side by side - moss 'Yes, remind' / plain 'No, never' /
ember 'It stopped' - one glance, one tap; the yes handler unified
(keep doubles as plain yes; lapseFor/keep ride only when a lapse ym
exists), the separate data-rb-yes wiring retired to zero refs;
'It stopped' notes 'stopped YYYY-MM'. The reminder sheet: every row
ends with an ember circle-slash (U+2298) - one tap declares a bill
stopped from the popup itself (ans no + stoppage note), switch
flips off on repaint.

**RB-3: irregular days + deletable preset chips** (26 Aug 2026):
(1) 'Unable to save date in irregular recurring' - two faults: the
sheet's day label ignored a.day for irregular rows (showed
'irregular' even after picking - looked unsaved), and the engine's
hand-made loop required a.manual, so an irregular name + your day
fired nothing. Now: hand-made reminders fire for ans yes AND
(manual OR day set); irregular rows read 'irregular - set a day'
until picked, then 'day N'; history's casing/amount reused when any
payment exists. Sim: one-month Water Tanker + day 15 -> due@15/900.
(2) 'MNGL Gas' preset chip undeletable - preset chips are baked in
markup and 'edit chips' armed X only on .chip-custom. Now presets
wear the X in edit mode too; deleting HIDES via
_userPrefs.hiddenPresetChips[kind] (device-proof), applied at every
paint + boot. Duplicate garden entries ('mngl gas' vs 'flat mngl
gas') die by one X each.

**RB-2 post-ship** (26 Aug 2026): 'day picker not there' report -
a jsdom sheet harness ran the REAL openReminderSheet source: 2 rows,
2 day pills ('day 5 - from history' / 'day 28'), add row, switches
all render; bell markup + wiring verified in bytes. Code sound -
stale deployment/cache suspected; told Rahul the sheet lives behind
the bell by RECURRING. AND the cancelled-bill leak he sniffed out
was REAL: renderRecPending's 'to pay' total and refreshRecHint's
'usually paid - not yet' names both counted stopped bills; both now
skip rb ans 'no'. History keeps the record; the debt stops
pretending.

**RB-2: the day is his, not history's (daily.html)** (26 Aug 2026):
rb entries gain day (1-31) and manual {name, amt}. Engine: a
hand-picked day BEATS the history modal (pick = a.day || modal,
clamped to month length); manual bills fire with ZERO history (due
when dom >= day, last-logged amount once any exists, else the
approx), and graduate into detection once 2+ months are logged.
Sheet: every row wears a gold DAY PILL ('day 5 - from history' vs
'day 28' when hand-set; tap -> prompt 1-31, empty resets to the
history guess) + an add-by-hand row (name / day / approx amount via
evalExpr) so a brand-new bill needs no waiting. Fixture sim on the
real fn source: 28th-not-yet / 20th-due / manual-Rent-due all green.

**RB-1: reminders in the user's hand (daily.html)** (26 Aug 2026):
AD-1's guess-everything strip became an OWNED WHITELIST. Storage:
_userPrefs.reminderBills = { nameLower: {ans, at, note?, lapseFor?,
keep?} } and reminderMonthSkips = { ym: [names] } - both ride
user_prefs (Supabase, device-proof); the localStorage skip list folds
in once then retires. Engine (computeDueBills -> {due, asks}):
undecided detected patterns (>=2 months; irregulars never suggested)
ask ONCE as 'new' candidates (the day-one jury - stopped bills die at
first answer); ans 'no' = silence forever; ans 'yes' bills fire due
cards, EXCEPT the LAPSE GUARD: >=3 silent calendar months -> one
'lapse' ask per stoppage (lapseFor = lastYm marks asked; keep:1
resumes reminders despite silence; 'It stopped' -> ans no + note;
a resumed-then-lapsed bill earns one fresh ask because lastYm moves).
FACE: due cards gain a quiet ember 'stopped' beside skip-month
(one-tap retirement, noted 'stopped YYYY-MM'); asks are dashed
rd-ask strips with moss Yes / plain No; the strip head is a manage
tap; a bell by RECURRING opens the body-level rb sheet - every
detected name, one switch each, meta (~dom, last amount, notes).
Tag counts real dues only. Fixture sim ran the REAL fn source:
jury/lapse/keep/stopped paths all green.

**MC-3 + Write + hub order** (26 Aug 2026): the main chips wear
MC-3 - sleeping rooms are ink-coloured text on the transparent tray
(opacity .85), the chosen room goes SOLID INK with a white label
(background var(--t-acc), the DX inkwell; whiteboard keeps its gold
tint vars). Tonight's WRITE cleaned: mono caps -> sans 0.75rem 600
sentence-case 'Write'. index.html hub: My Inner Life card moved
BEFORE My Wealth (window-swap with content asserts per the new
window-cut law - both blocks verified to carry only their own card).

**TL_SHADES regression + NEW LAW** (26 Aug 2026): the Timeline tab
died after the DX round - jsdom harness caught it in one click:
ReferenceError TL_SHADES at renderTimeline. A window-cut in the DX
build silently swallowed the const (the cut asserted only distance,
not content). Restored beside chShade. NEW STANDING LAW - WINDOW-CUT
CONTENT ASSERTS: any find/slice removal must assert what the removed
window CONTAINS (e.g., no 'const ', 'function ', or 'let ' tokens
beyond the intended component), and the post-build battery must
RE-RUN the anchors of prior rounds (a later cut can un-ship an
earlier green check). The all-tabs click harness now exists
(harness2.js pattern: click every seg tab, assert zero errors).

**IL-2 round 7: the DX coherence stroke** (26 Aug 2026): MB - on
phones the reader bar DROPS the path title entirely (display:none,
back pinned left, actions right): the H1 sits one line below, so the
bar title is desktop-only wayfinding; truncating it was noise.
DX-1 ONE INKWELL: room accents re-derived from the manuscript inks -
Diary sepia #6B5B45, Musings indigo #3E5C76, Timeline moss #5F7355,
Writings aubergine #6D4E66 (Whiteboard gold) - across seg tints
(writing tint rule added; it had none), reader --r-acc, tonight's
WRITE, ix-more fleuron, chapter-ask button, shelf borders/wtag; the
chapter page eyebrow drinks ITS OWN chapter's ink (style.color = sh,
cleared for other kinds). DX-2 chips: CHIP_HUES retuned to the six
inks (aubergine/ochre/indigo/moss/madder/sepia soft triples); hash
untouched so every word keeps its colour forever. DX-3 search: rows
for finding - .sfind (ink kicker naming the room + serif title +
fav star); THE CARD ERA ENDED: cardHTML, its binds, and the CARDS css
block retired to zero refs (the shared edit-mode rule survives for
the whiteboard's .sticky.add; a healed cut - the binds removal left
a dangling '});' + addCard line, caught by node --check). DX-4:
Today's Reminder is an heirloom - cream #FDFCF7/#EAE4D2, gold-sepia
sans caption, the line in 1.125rem Fraunces italic opened by the
fleuron. DX-5: diary tab FIRST and the page now LANDS on the diary
(activeView default 'diary' - flagged completion of the mock's
'evenings open on the right room'). DX-6 (Year in the Inner Life
printable) remains a noted future ritual.

**IL-2 round 6: EY-2 / DR-1 / TS-1 + hero mark** (26 Aug 2026): the
page eyebrow leaves mono for the page sans (0.6875rem 600, 0.06em,
uppercase, accent) with QUIET SUFFIXES in .rk-quiet (sans 400
#a8b1c2, no uppercase): diary '· 27 Aug 2026' (weekday + commas
dropped), writing '· N words · ~M min'; the diary STREAM's row dates
(weekday short mono) are list furniture and stay. DR-1: the date-row
pill retired ('tap to change' gone); 'Written <date>' in the dates
line IS the control - .rd-wr dotted underline, delegated click on
readerDates, picker primed at paint, offscreen fixed input. TS-1:
TL_SHADES -> manuscript inks #3E5C76 indigo / #A4553F madder /
#5F7355 moss / #B08A3E ochre / #6D4E66 aubergine. Rider: the
chapter's diamond joins its page in the why-seal posture -
.rd-sticky.ch grid (52px mark column, all children col 2, mark rows
1-3), #rdMark painted with the chapter's ink + roman numeral, cleared
for every other kind; the PRINT header wears the same diamond via a
padded relative header (54px left, absolute rotated square) closed
after the h1.

**IL-2 round 5: mobile + page grammar** (25 Aug 2026): six fixes.
(1) Mobile reader bar: the title yields (min-width:0 + ellipsis) so
Back/star/Delete/Edit always fit; <=560px bar compacts (gap 7,
buttons 6x9 @ 0.719rem). LESSON: in a flex bar, text flex items need
min-width:0 or their min-content pushes buttons off small screens.
(2) The timeline vertical line + ticks retired same-day to zero refs
(markup emits + CSS; battery gotcha recorded: substring checks for
'tline' false-match 'outline' - grep the CLASSED form '.tline').
(3) .reader-inner max-width 680 -> 1000, matching why's .rm-inner.
(4) The rd-sticky heading freeze removed (position/top/z/bg dropped;
padding-bottom + divider kept). (5) Chapter page meta wears the index
grammar exactly: eyebrow 'LIFE CHAPTER' + .rk-years (mono 0.5938
amber #a5702f) + .rk-age gold pill (#8A5711/#FBF3E2/#E4D2AC).
(6) tdots strip breathes: margin 10px above / 20px below.

**IL-2 round 4: one ground + the true axis** (25 Aug 2026): every
Inner Life individual page now stands on the SAME paper as the My Why
individual pages - #fbfcfe (read from why.html's .rmw), set once on
.reader-overlay; the per-kind rules keep only their accent voices
(--r-acc), and the dead gratitude palette rule retired. The timeline
vertical rectified by geometry, not eye: diamond centre = 2px node
padding + 26px half-mark = 28px, so the 2px line sits at left:27
(stroke 27-29, centre 28), ticks left:21 width:14 (21-35, centre 28),
end-stop dots left:-2 (centre 28). The leftover greens from the
retired coin era (#B9CCB4 line, #9DB897 dots/ticks) replaced with
warm stone #C6C0B0 / #B3AC99 to sit with the heritage shades.

**IL-2 round 3: TL-B** (25 Aug 2026): five settlements in one stroke.
(1) The '+ a past day' door retired to zero refs (button, picker,
wiring, .tn-past clothes) - its power lives on in every page's DP-1
date row: write tonight, re-date the page. (2) 'Work in Progress' ->
'My Whiteboard' (seg label, whiteboard print h1 + title; 'wip' view
keys untouched, S1). (3) The age pill wears the house gold: #8A5711
on #FBF3E2 with #E4D2AC hairline. (4) TL-B: RB_HUES rainbow coins
RETIRED for TL_SHADES = terracotta #9C6B5A, brass #A98A4B, olive
#6E7F5A, slate-blue #5A7086, plum #7A5A74 (5-cycle via chShade);
marks are DIAMONDS (rotated rounded squares, white roman numeral,
absolute .diam behind a centred b) at index and in the tdots strip
(4px-radius rotated squares); the chapter page sweep ('4d' = 0.30)
and sig bar ride the same shade by chapterSort index. (5) Chapter
PRINT view now carries the full index grammar - amber LIFE CHAPTER
eyebrow with years, gold age pill, name sweep in the shade, sig bar -
built inline in exportEntryPrint for experience kind only; every
other kind prints plain as before.

**IL-2 round 2: fixes + MI-3/DP-1/RH-3** (25 Aug 2026): five fixes -
(1) Delete lives on every note page (rdDel in the reader bar wired to
readerEntry.id; the modal-era deleteEntry required editingId and had
become unreachable - LESSON: when a component retires, every capability
that lived ONLY inside it must be rehomed the same day). (2) Tonight's
WRITE verified sound by a jsdom harness that boots the real page with
a stubbed supabase and clicks the button (harness law: simulations
import the real structure); hardened anyway - failures now toast, and
today's page matches by LOCAL date (UTC slicing misfiled early-morning
IST pages under yesterday). (3) Writings wear the readerChips tag row.
(4) Age pill: whisper fill #5a70500d + hairline border. (5) Musings
quick-add seated at the END of the index. Then the three locks:
MI-3 - the fleuron (U+2767) is the note marker, icon only.
DP-1 - every page wears a date row (mono pill under the dates line)
that edits created_at via a hidden input+showPicker; dates written as
ymd+T12:00:00Z (midday UTC keeps the local day stable across
timezones); a diary page titled by its old date phrase is retitled to
the new phrase; the diary gains the '+ a past day' door (date FIRST,
then the page opens) for backfilling. Flagged deviation from the mock:
'undated until picked' is not real - created_at always exists (DB
stamps the row's birth), so the row shows the true date from birth.
RH-3 - the chapter page wears the roadmap hero's grammar in ITS OWN
COIN'S hue: title sweep = coin deep at 0.30 alpha ('4d'), 56%->96%
band with box-decoration-break:clone for wrapped lines; sig bar 88x6
r3 in the coin deep; hue index = position in chapterSort order, the
same index the spine uses. Non-chapters keep the plain serif title.
The screenshot's white-on-blue block was text SELECTION, not design -
decoded against the why source before matching.

**IL-2 migration ran** (25 Aug 2026): iw_entries now diary 3 /
experience 1 / introspection 9 - zero gratitude rows; the moved
entries wear the "gratitude" chip in jsonb tags. First attempt failed
with btrim(jsonb): the tags column is JSONB, not text-JSON as the app
serialization suggested. NEW STANDING LAW: column types are read from
the database's own error or schema, never assumed from app-side
serialization; migrations speak the column's native dialect
(jsonb_typeof guard, @> containment for idempotence, || append).

**CL-1 (introspection.html)** (Aug 2026): four cleanups. (1) The
hashtag filter row retired from every subsection - markup, renderTags,
activeTag state, wip toggle, and .tags-row/.tag CSS all to zero refs;
#tags survive on cards (.ctag) and inside search. (2) SEARCH CROSSES
THE WHOLE INNER LIFE: with text in the box, filteredRows searches all
rows regardless of tab (kind kickers identify each result's room);
cleared, the tab's view returns. (3) Note pages open in the Circle
page's grammar: the reader eyebrow became mono 0.5313rem / 0.18em
tracking / weight 600 in the section accent (var(--r-acc)), now
carrying KIND + DATE uppercase; the Fraunces 600 title stands beneath
as before. (4) The diary lens + composer heart shed the tiny tracked
mono for the page's own sans a step larger; count quieted to 'N this
year'; 'Gratitude only' -> 'Gratitude'.

**IN-7 + GD-1 + HD (introspection.html)** (Aug 2026): the Inner Life
renamed and remade. 'My Introspection' -> 'MY MUSINGS & LEARNINGS'
(IN-7, Rahul's word 'musings' + the word that dignifies incident-
lessons and feedback); 'My Life Experiences' -> 'MY LIFE TIMELINE'.
Kind KEYS untouched everywhere (S1: records never change for display
words) - only lbl clothes renamed. GD-1: the Gratitude tab retired
(five tabs -> four, dead seg CSS removed); the diary is the single
nightly door holding kind in (diary, gratitude), with the plum
gratitude palette/kicker distinguishing rows natively; a diary-only
lens (All / heart-Gratitude-only + 'N gratitudes this year' count);
and a one-tap heart in the composer that MIRRORS the Type select
(select stays the single source of truth; the chip only flips
diary<->gratitude, painted via change events + a MutationObserver on
the modal). Reversible forever: the old tab returns by one display
change with every entry intact. HD: each room opens with an eyebrow
(section name, section colour) + a serif roadmap heading - the four
title strings in VIEW_HEADINGS are PLACEHOLDERS awaiting Rahul's
roadmap note wording (his note lives in his DB; he must paste the
headings; swap is title-strings-only). Post-ship: Rahul dropped the
HD heading block entirely - viewHead markup, VIEW_HEADINGS,
renderViewHead, and clothes all retired same-day to zero refs; the
rooms open straight into their lens and stream.

**TG-1 post-ship** (Aug 2026): the pill was rendering centered - a
leftover rule from the retired Home button ('.home-banner.home
.home-banner-status { justify-content:center; width:100% }') was
still winning in the tagged state. Retired it plus the whole dead
home-banner-home-btn CSS family (refs audited to zero). Lesson filed
under the retirement law: when a component dies, grep its STATE
overrides too, not just its base class.

**TG-1 - the bare tag** (Aug 2026): the Property banner box retired;
only the tag remains, left-seated and floating free 5px under the
field, which keeps its full rounded shape in every state (the :has()
corner-squaring and its has-banner JS fallback retired to zero refs).
The PILL IS THE BUTTON: tap the kind pill to open the bare chip
chooser (same era machinery beneath); an untagged place idles as one
quiet dashed '+ tag this place' ghost - tap to choose, ignore for
travel. The Night Stay field column returns to the same visual weight
as every other field: one input, one small line of metadata.

**NT-A amendment - away means away from MY HOME only** (Aug 2026):
Rahul's rule for the counters: Month/Year/Trends 'nights away' count
every night not in your own bed - family home and sister's place ARE
away there (while the Today/PDF tags still name them in their own
colours; only true travel wears amber). _isAwayFromHome became
date-aware: (normValue, modalKey, dateIso), not-away only when
placeKindOn(value, date) === 'home' - era-correct, so a retired home's
old nights stay not-away and its post-retirement nights count away.
All seven call sites thread their date. isHomeAddress retired to zero
refs (its any-tag semantics lasted one prompt). Sim: family night
away; 2020 my-home not away; retired-home 2026 away; modal stay not
away.

**NT-A - places have kinds, tags have eras** (Aug 2026): the binary
home/away verdict grew into a fixed three-word vocabulary - MY HOME
(moss, silent on the day), FAMILY HOME (deep blue #1E5A8A), SISTER'S
PLACE (plum #6B3FA0) - with amber AWAY reserved for true travel.
Chosen NT-A (fixed trio) over NT-B (open shelf) after argued
trade-offs: fixed-small-meaning wins the thirty years (envelopes stay
seven, gold=room/navy=reveal); NT-A grows into NT-B by one amendment
if life adds a kind. DATA: tags are {value, kind, from?, to?} in the
same homeAddresses prefs key - pre-NT-A tags migrate BY INTERPRETATION
(kind missing = home, era open) with nothing rewritten. Every date is
judged by the tag ACTIVE ON THAT DATE (placeKindOn), which answers
'which was home in 2020' forever: old homes are RETIRED (era closed),
never deleted; same-day from-today tags may vanish as mistakes.
Meaning changes ask the era question - FROM TODAY (closes old era,
opens new: the 2030 move-into-family-home case) or ALWAYS WAS
(corrects in place). FACE: the Property banner = kind pill + change /
one-tap kind chips when untagged ('or leave as travel' - hotels never
asked twice) / era chooser; the Today tag and PDF band chip speak the
kind in its colour with SAME-KIND era-correct streaks; the manage
sheet lists kind pill + era ('since 2019', '2018-2028') + nights +
Retire, and adds by kind. Old addHomeAddress/removeHomeAddress retired
to zero refs; isHomeAddress survives ONLY as the records heuristic's
any-tag-any-era predicate (family/sister nights are not travel).
Colours measured: 6.27-6.39:1 on app paper and PDF band. Engine sim
from real source: legacy reads home; era split exact (yesterday
family, today home); retire preserves past; predicate spans eras.

**AD-1 - due-today confirmations, learned from the log** (Aug 2026):
recurring bills that auto-debit (or simply recur) now greet their day
with a confirmation instead of a typing task. ENGINE (computeDueBills,
pure history, zero setup, zero new schema): a bill is due when today's
DOM >= its usual logging day - the modal FIRST-logging DOM across 2+
past months, clamped to short months - and it isn't logged this month.
Unpaid past its day it LINGERS as 'due since the Nth' (dashed card)
until logged or skipped; logging any way, card or normal field, on any
day, dissolves it (the record keeps the truth of when money moved).
FACE: amber 'N due today' tag on the door (only such mornings); DUE
TODAY strip atop the room; each card = name + grp + skip-this-month +
LAST-AMOUNT CHIP (one tap = logged at that figure) + free amount input
(evalExpr maths) + LOG. New typed figures become next month's chip
automatically since the chip reads the log. Writes go ONLY through
addRecurringPayment; repaints ride renderRecurringLog. Skip is a
device-local month-scoped note (localStorage, pruned monthly) - the
record itself is never touched by a skip. Fixture sim from the real
engine source: due-on-day, lingering, 1-month exclusion, paid
exclusion, sort - all exact.

**Ledger date cells speak the date alone** (Aug 2026): both organ
ledgers' date cells dropped the ' - today' suffix (screenshot showed
'Aug 25 - today Salon' crowding the name column; the date already says
it, and the ledger is month-scoped). The two orphaned todayIso
declarations retired same-day; the third, still-used one elsewhere
kept.

**DC-1 - the confirm sheet (DC-2N tried and retired same day)**
(Aug 2026): Rahul tried the armed-pill guard and preferred the sheet;
DC-2N's machinery (armedDelete/_disarmDel, is-armed/del-armed clothes)
retired same-day - audited to zero refs. DC-1: a singleton house
overlay (JS-built, body-level per the overlay law) serving BOTH organ
ledgers; every \u00d7 now awaits confirmDelete(label, dateIso), which
names the exact item AND date - 'Delete Salon Rs 600 from 24 Aug?' -
with Cancel / ember Delete. Cancel paths: Cancel button, backdrop tap,
Escape. The data-del-label attributes written for DC-2N survive as the
sheet's text source; both delete bodies run unchanged after consent.

**DC-2N - the armed delete names its victim** (Aug 2026): both organ
ledgers' \u00d7 buttons (Other month ledger + Recurring log share the
.rec-log-del class) now pass through armedDelete(): first tap turns
the \u00d7 into an ember pill reading '<name> <amt> - DELETE?' (label
carried on data-del-label, written at render) and blushes the row;
the second tap on the pill within 4s performs the existing delete
body unchanged; any tap elsewhere (capture-phase doc listener) or the
timer disarms and restores the \u00d7. Only one button can be armed at a
time. Chosen over DC-1's confirm sheet after argued trade-offs: the
sheet taxes every correct delete with a modal and breeds reflex-
confirm; the armed pill stops the accidental brush at near-zero cost
AND names the victim, catching wrong-row arms before harm. One
pattern, both organs, and every future ledger. Sim: arm->confirm
deletes; stray tap re-arms new row, prior stays safe.

**HP-2 + phone trim - loud when closed, calm when open** (Aug 2026):
the navy pill became state-aware, reviving the pill's own original
grammar (the old gold Toggle B was loud-closed/calm-open for the same
reason): CLOSED = solid accent-soft, 4px navy left-stripe, filled navy
+7 badge, semibold - 'fields are folded here, don't forget' while
entering; OPEN = the MP-2 whisper - nothing left to miss. Pure CSS on
the existing aria-expanded flag. Vocabulary deepens, not breaks:
gold = room, navy = reveal, LOUD navy = still folded. Phone: the
Recurring door also drops '- 6 paid' (rec-summary-cta hidden <=480px) -
the glance keeps amount, amber due, and OPEN; the count lives on
desktop and inside the room.

**MP-2 + MB-1 - navy reveals; the phone door keeps one line**
(Aug 2026): the fold-pill takes the ACCENT WHISPER - #F3F6FB ground,
accent-soft solid border, accent-ink text, accent chevron - the one
family the stretch didn't use. The vocabulary gains a fourth stable
word: gold opens rooms, NAVY reveals fields. This also healed the
mixed-clothes leak (the label's old gold-brown text had outranked the
grey costume; .exp-more-label now pinned at the same importance).
MB-1: on <=480px the doors hold ONE line by construction - paddings
tighten, the meta ellipsizes before any wrap, the 'this month - add
more' tail hides (the door's existence implies it), and the owed chip
speaks the short word: 'to pay'/'due' rendered as twin spans, desktop/
mobile each showing its own. Desktop wording byte-identical. Setters
write both twins; CSS chooses - zero behavioural JS change.

**SP-1 - doors above the fold; spine amended and RE-FROZEN**
(Aug 2026): Other + Recurring lifted OUT of the '+more' fold and
seated between P4 and the fold-pill. The reason is stronger than
convenience: the Recurring door carries live pending intelligence
(the amber 'to pay' chip), and intelligence behind a fold must be
remembered to be seen - above the fold it catches the eye daily until
it turns moss. Other earns the seat on frequency; since OD-3 each door
costs one compact row. The pill now tells the new truth: +7, 'more -
lifestyle, hotel, taxes & tracking' (no organ named that is not
inside). Doors stay CLOSED BY DEFAULT in every state - audited: the
only is-expanded adds target section containers (hub focus), never the
organ doors; both organs already re-collapse on every date change.
THE SPINE, AMENDED ONCE DELIBERATELY, IS RE-FROZEN AS: P0-P4 fields ->
OTHER door -> RECURRING door -> fold(P5 Lifestyle, P6 Hotel, Taxes,
Tracking). Future reorders require the same deliberate amendment.

**OD-3 - the label enters the door** (Aug 2026): the crowded stretch
between Transport and Lifestyle (Rahul's screenshot: gold fold-pill +
grey band + gold door + grey band + gold door + three dashed seams)
diagnosed as three golds competing, two visual units per organ, and an
ambiguous tap target. Cure: the organ BANDS retired; each organ is now
ONE tappable gold row with its name INSIDE the door (.door-lbl, mono
0.5938rem gold-brown - the P-heading grammar); the chevron circle
became an explicit OPEN/CLOSE verb that flips via CSS on the existing
is-expanded flag (both words rendered, visibility swapped - zero JS
churn); the fold-pill shed its gold for paper-soft + dashed border, so
gold on this stretch means exactly one thing: a room you can open.
RC-A's settled state moved from the circle to the verb
(.door-open.settled = moss; the JS hooks ride the same element ids).
Dead chev CSS (rotations, brown circles) retired same-day - css refs
audited to zero. The amber owe chip and both summary texts untouched.

**D2 - the band speaks one phrase** (Aug 2026): the day band's three-
voice cluster retired for a single serif sentence - 'Friday, 14 August
2026', the numeral one step larger (14pt inside 12pt) - drawn
piecewise with each piece positioned by its OWN measured width per the
measurement law. The mono month leaves the band (it survives on
continuation headers); the amber away chip now owns the entire right
corner, so long city names can never crowd the date again.

**PDL-3 - the book breathes, the hours align, the day may continue**
(Aug 2026): four refinements on PDL-2 B. Band month seated fully on
its fill - jsPDF's align:'right' measures UNSPACED text so tracking
pushed the tail past the tint (the pct bug's drawing-side twin, now a
paired lesson: measure at the font that draws, and position by the
width that INCLUDES tracking); position computed by hand from the
spaced width, tracking eased to 0.35. Rail-blocks gain ~40% air
(gap 2.5->4mm). The Hours: fixed 14mm mono time column with compact
labels (12-3 AM form) - alignment by construction - and a fine dotted
rule (dash 0.5/0.9, 0.12 width) between consecutive slots, none after
the last. SPILL RULE: ensure(need) guards every row/line/block-start
against FLOOR; when a day cannot fit, the current rail closes at the
floor, the page footers honestly, and the day CONTINUES on a marked
page ('14 Friday - continued - PAGE 2') where the rail resumes in its
colour; the fn returns pagesUsed and the caller advances runningPage
by it, so every next date opens on its own fresh page and page numbers
stay true. Spill sim: guards fire exactly at the floor, final cursor
always above it. Post-ship: the slot TIME column (6.8pt muted) was the
one voice left outside the one-content-voice law - unified to 8.5pt
ink, identical to its own entry text; the compact 12-3 AM labels still
clear the 14mm column at the larger size (measured ~11.5mm). Second
pass: raggedness persisted because single- and double-digit hours gave
labels different widths against a left-aligned fixed column. Cure by
measurement law: the column is now sized from the WIDEST label at the
draw font, times right-align to one shared edge, values start at one
shared x - alignment survives any future font change by construction.

**PDL-2 B (+B2+B3+B4) - the printed day joins the Budget book**
(Aug 2026): the day page's Roman-heading skeleton retired for the
app's own anatomy - every section a rail-block (0.7mm family-colour
rail drawn to the section's true content height, 6.5pt mono head):
Invested and Spent carry their totals ON the head line (separate
total rows retired - one line saved, same truth); recurring folds
into Spent; CC rides muted 'not in total'. B3: every spent rupee
carries its envelope inline in 5.5pt muted mono - fields via a static
P-map (food/dmart P2, transport P4, shopping/entertainment P5,
hotel/travel P6, taxes TAX), other items via their OE-1 env mark
('P3 - other', bare 'other' when unmarked), recurring 'P0/P1 -
recurring'. B2: a four-stat vitals strip (OUTFLOW - INVESTED - WALK -
DAY%) under the band in year-summary voice - the scan line for a
printed decade. B4: the amber away chip (same verdict + streak walk
as the app, NS-B city included) rides the date band, seated left of
MONTH YEAR by measured width. The band's ground bleeds 3mm past both
margins while its text stays AT the margin - the numeral flush with
every rail below (Rahul's alignment catch). One content voice: labels
and values identical 8.5pt ink 400 everywhere (the screenshot's grey/
black split retired); colour appears only where it IS meaning (rails,
heads, away amber). Hide-empties + italic footnotes retained; empty
sections vanish whole; satisfaction keeps bold; footer verbatim. B5
(the rotating quote) deliberately held - the only non-data ink;
machinery stays dormant for any future season.

**PDL - the day page slims inside its own skin** (Aug 2026): the
original single-column design kept - same sections I-VI, same order,
same footer - every recovery made from within. Header: the hero stack
is one baseline (serif 16pt numeral + italic day name, MONTH YEAR
right-aligned), NO rule beneath - the first section heading's hairline
tail is the page's first line (~22mm back). Money: the statement box
retired (no border/padding/row underlines); open ledger at 8.5pt/4.6mm
with coloured group heads; amounts normal weight; totals BACK by
Rahul's call in the exact row voice - no bold, no rule above, a 3mm
breath marks the close. Field rows 8.8pt/4.4mm; wrapped lines 3.7mm;
section headings +=5. Hide-empties returns via the fn's own dormant
helpers (isBlank/isBlankText/blankNote/fieldLineTwoColSmart - built in
an earlier season, re-employed): blank slots/meals/health fields
vanish behind small italic footnotes ('3 slots blank'); Walk+Heart and
Stayed-at+with pair on one line; NS-B City prints when present.
Satisfaction keeps its bold (a verdict, not a total). Net: ~80mm
recovered on a loaded day; the overlap that motivated PDF-FIT is
solved inside the design instead.

**PDF-FIT REVERTED; PDF-ENV pct fix** (Aug 2026, same day): Rahul saw
the two-column day page and preferred the original single-column
statement layout - the ENTIRE original pdfDrawDailyEntry was restored
verbatim (reconstructed from this session's full-function read; parses
clean, caller back to one-page-per-day). PDF-FIT entry below stands as
history; its measure/spill engine is retired. The envelope outflow
pages (PDF-ENV) are KEPT - with the percentage overlap fixed: the pct
x-position had been measured at the pct font (7pt) instead of the
label's own font (bold 9 + 0.4 charSpace), landing the pct on the
label; the label is now measured in its own voice before the font
switches. Lesson recorded: measure text at the font that DREW it.

**PDF-ENV + PDF-FIT - the PDF learns envelopes and fits the page**
(Aug 2026): PDF-ENV retired the category trio (pdfComputeOutflow /
pdfDrawBreakdownSection / pdfDrawOutflowBreakdown) same-day; monthly
and yearly outflow pages now print the envelope book via
pdfDrawEnvelopeOutflow - the SAME monthEnvelopes_ engine as the app
(wrappers built from bare entries; the engine ignores date), family
rails as small colour ticks (PDF_ENV_RAIL, rgb of the app's OFE
colours), each envelope printing share %, total, and top-2 items +
'+N more' (print has no taps), heavy rule + TOTAL OUTFLOW. PDF-FIT
rewrote pdfDrawDailyEntry as measure-before-draw: every block
computes h(width) BEFORE drawing; a y-cursor with hard FLOOR packs two
columns (money left with Day-outflow rule line, invested, health,
night; life right with meals, hours, takeaway, verdict+introspection in
measured serif); whatever cannot fit flows to a clearly-marked
'continued - page N' full-width page - overlap impossible by
construction (the old fn had ZERO guards, verified). Recurring rows
print their (P0)/(P1) group; header gains the NS-B away tag
(AWAY - CITY - NTH NIGHT, same verdict + streak walk as the app);
footer voice kept verbatim on every page. The fn returns pagesUsed and
the caller advances runningPage by it, so page numbers stay honest
across spills. Geometry sim: fabricated heavy day packs both columns
to the floor, overflows exactly the one block that cannot fit, floor
never crossed.

**NS-B - Night Stay in three rows, with memory** (Aug 2026): the
section split into City (NEW night_city column - migrate_night_city.sql,
plain-ASCII, verification counts) / Property (the DIRECT HEIR of
night_stay: same column, same values, so every home tag keeps matching
verbatim and isHomeAddress/away/trips machinery moves ZERO lines - the
banner simply rides under Property now) / Stayed with. nightCity joined
all four registries (FIELD_TO_COL, FIELDS, TEXT_FIELDS, day-sections
spec) + CSV order; backup is select('*') so it rides free; restore
needs no alias (new column, old ZIPs just lack it). Memory chips grown
from history, presets none: top cities; properties SCOPED to the typed
city with most-used fallback; usual companions - tap fills + fires
input so the home banner answers live. Amber 'AWAY - Nth night' tag on
the section head reads the SAME verdict as the counters (filled
property not tagged home) and walks backward for the streak (sim: 3
prior away nights -> 4th). City deliberately plays no part in the
home/away verdict - one truth, displayed twice.

**TR - the all-time envelope book** (Aug 2026): Trends' 'All-time
spending' category card retired for the same closed envelope book,
spanning every logged year: one line per envelope (family rail, share
%, all-time total) with a sub-line carrying avg/mo and DRIFT - this
year's monthly pace vs last year's ('steady' under 5%); open -> per-
year rows with proportional bars + the envelope's biggest all-time
resident from the detail map. History heals backwards: the engine
re-reads old years through today's rules, so new envelopes (P3) have
an all-time story from birth. envYear computed per year + envAll once;
labels read from s.lbl (data-anchor law applied); rails shared with
MO-2's OFE_RAIL; the old attRevealBtn wiring retired same-day; open
toggles re-render Trends (open bodies built fresh). Fixture sim built
FROM the live BUDGET_SECTIONS source per the new sim law.

**MO-2 KEEP-OTHER - Outflow speaks envelopes** (Aug 2026): the Month
and Year Outflow Breakdown's category list retired; the card now
renders the closed envelope book - one line per envelope in Budget-
card anatomy (2px family rail, mono sticker, share %, amount), largest
first, tap-to-open item rows read from monthEnvelopes_ detail (the
engine is span-agnostic: month gets the month's wrappers, year the
year's). Outflow therefore agrees with the Month Budget to the rupee
forever - one arithmetic, two views. Open-state lives in
_outflowEnvOpen keyed containerId|env so month and year remember their
own open envelopes across re-renders. Meta line (daily - recurring
split) and the trailing-6-month / prior-year comparison lines kept
verbatim. Rahul's call: the Other-breakdown cards KEEP one more season
(their shared .outflow-bd-plain-* CSS therefore also stays - checked
before retiring: the Other card wears those classes too). Fixture sim:
home>official>food>taxes, top 59%, P0 rows recurring 17,921 + AI 1,950.
Post-ship fix: headers rendered UNDEFINED - the renderer read s.sticker
but BUDGET_SECTIONS' true property is s.lbl; the fixture sim had
baked in the same wrong name, so it green-lit the bug it should have
caught. Anchor law extended to DATA: property names are read from the
file, never assumed - and a simulation must import the REAL structure
it exercises, not a hand-typed replica (the second sim now builds its
fixture from the live BUDGET_SECTIONS source).

**T-1 + F-1a - Taxes unbands; the footer takes sides** (Aug 2026):
Taxes' organ band retired (the band marked organs; the doors now mark
Other/Recurring, and Taxes is a single envelope field - kin to Food,
not to rooms); plain underlined heading, hd states untouched; Tracking
keeps its band, its outside-the-envelopes specialness being real.
Footer: the grey shell and divider retired; the two tiles took sides -
Spent on the whisper blush #FBF4F2/#EAD6D2 (Redemption's money-out
ground) with ember label+figure (8.4:1), Invested on its exact green
twin #F4F9F5/#D5E4D9 (same distance from white, so neither side
outranks the other) with green-ink (10:1). Direction-of-money grammar
now complete: blush = out, whisper green = to your future self.
Redemption sub-note and all live updates untouched - colour only.

**RD-1 - redemption whispers** (Aug 2026): the redemption family moved
to the whisper blush (#FBF4F2 ground, #EAD6D2 edge, ember rail/symbol)
across idle, focus, filled, and calc states. The faint-total bug Rahul
caught (scoped light-red button outranking .sum-on's navy, keeping the
pale ground while borrowing WHITE text) fixed at the root: redemption's
sum state now lives in the red house at the same winning specificity -
button deepens to #F6E7E4/#D9AFA9 with EMBER figures (7.6:1 measured);
sum-err alone fills ember with white '!'. Navy FILL untouched
everywhere else. Rule affirmed: a state class must be restyled at the
same specificity as the scoped identity it rides on, or it inherits a
half-costume.

**C-2b FILL + S3 revert** (Aug 2026): the duplicate calc row retired
everywhere (JS silences legacy #_calc nodes; CSS closes the class with
display:none !important). The running sum now lives INSIDE each + 
button: while a '+' exists in the field the button fills navy
(white 13.5:1) with the total beneath the glyph in en-IN grouping;
plain amounts leave the button ordinary (no duplication by
construction); invalid sums fill ember with '!'. Buttons self-build
their glyph+total spans on first update (listeners survive innerHTML).
S3 (right-aligned numerals) REVERTED at Rahul's call after the ledger
logic was explained - one CSS block removed, exactly as promised;
numbers sit left as before. State sim: 594->off, 45+45+326+178->on
'594', 45+ ->err, 1.5+2.5->on '4'.

**INV-W + S1 + S2 + S3 - small strokes** (Aug 2026): Regular
Investment and Top-Up whitened to match every field (thin accent
record-stripe kept as identity); Redemption moved moss->quiet red
(--ember-soft ground, ember rail/symbol/plus/calc/focus/filled, ink
text 12.2:1) - deliberate double duty recorded: ember here means
direction-of-money (leaving your future self), elsewhere over-budget.
S1: the section header whispers today's live spend (mono muted,
written by updateExpenseFooter, hidden at zero). S2: hairline dashed
seams above every group header (.subhead.first exempt) - the Budget
card's own rhythm. S3: money inputs read RIGHT in mono tabular
figures via :placeholder-shown flip (empty = sans left placeholder,
typed = ledger column); applies to currency-wrap fields, other amount,
and rec amount; totals machinery untouched - S3 is typography only.

**G-A - one ground everywhere** (Aug 2026): the Investments & Expenses
section's rose ground (#FDF7F6 / #E0CFCC, the maroon era's last
tenant) retired; the section now falls back to the base .section card
- paper on rule with the house shadow, the Month Budget card's exact
ground - and its --section-accent joined var(--accent). Swept with it:
the cream inputs (#FAEFEC) and the entire lavender investment era
(#ECE6F5/#C7BCE0/#534AB7 + green #ECF5EA) - which, notably, had been
silently OUTRANKING the TH accent-soft tints all along
(.section.s-expenses #id beats a bare #id on specificity); the TH
voices were rewritten AT the winning specificity with native focus
states (accent family for Regular/Top-Up, moss family for Redemption).
Lesson: when overriding scoped legacy rules, match or exceed their
specificity - appending later only wins ties. Second sweep closed the
stragglers: Option-5 cream expense fields (white on rule, accent
record-stripe replacing ember), other-entry creams and peach chips,
amt-wrap filled state, the more-toggle's collapsed rose (now gold at
source incl. the 4px rail + count bead), legacy other-summary border,
and the shadowed dead .subhead.invest pill paint. Out of scope and
deliberately untouched: s-night's lavender, the future-banner, and
historical comments. Expense fields' filled-state stripe language
moved ember->accent: ember now means only 'over budget', never
'recorded'. Tracking heading
trimmed to 'Tracking only' in the same turn.

**IX-A - the fold reordered by frequency, then frozen** (Aug 2026):
inside the more-fold the two golden doors now stand first, together -
Other Expenses, Recurring Payments - then Lifestyle, Hotel + Travel,
Taxes, and Tracking-only last; ordered by actual visit frequency (the
doors are the most-visited rooms below the fold; Hotel sees three
months a year). Six blocks extracted by balanced scans and re-spliced;
no field moved between groups, no data touched. Tracking-only joined
the organ bands (paper-soft fill) - its rule-grey underline that never
turns moss/ember remains the honest tell that no envelope watches it.
STANDING DECISION: the spine is now FROZEN - muscle memory compounds
over 30 years and outweighs future micro-optimisation; reorders from
here need a reason stronger than taste.

**OE-R + PL - Other gets the door; the ledgers go plain** (Aug 2026):
Other Expenses now wears the recurring architecture end to end: inner
duplicate label retired, the white summary pill became the golden door
(MONTH total - N items - amber circle; the old renderer was
today-scoped, now month-scoped), the room whitened inside the golden
frame, and the always-visible today-strip + hidden legacy stubs merged
into ONE in-room flat month ledger (date - name - envelope tag -
amount - x, date-aware delete). The envelope tag CYCLES on tap:
P0->P1->P3->P5->MISC (OE_CYCLE), writing the permanent env mark via
the parcel - the recurring flip's five-stop cousin; each tag wears its
envelope's soft family. PL: one voice for every ledger cell in BOTH
organs - 0.6875rem, weight 400, ink, dates same size as names, no bold
anywhere including the total row (the 2px rule alone closes the book);
mono survives only for column alignment. Kept per Claude's argued vote:
Other's ledger stays (tags need rows to live on; Other is where months
leak; read-model only). Cycle simulated round-trip from lifestyle.

**RC-A + OP-2 - the golden door, the white room** (Aug 2026): the
recurring organ's three stacked layers (heading + dated-tag, amber
pending strip, plum summary pill) merged into ONE golden door on a
clean heading. Door anatomy: paid total ('52,408 - 5 paid') + owed in
amber ('3,821 to pay') + filled amber chevron circle - the unambiguous
press-here; on settled months the owe reads 'all settled' in green-ink
and the circle turns moss. Open, the door's bottom corners square off
and the WHITE room continues inside the same golden frame (OP-2):
owed names greet first ('Waiting: Workspace Gmail ~1,227 ...') on a
dashed gold rule, then chips, ONE entry stack (name - amount - group -
accent Log button), then the flat ledger closing on its firm total.
Retired: the pending strip element (renderRecPending now dresses door
+ owed line), the plum summary skin and has-items stripe, the 'What
did you pay today?' question-subhead, and the heading's dated-tag
(now the ledger caption's tooltip). Amber-on-gold text is the
measured 5.42 pair; the door speaks gold/ink/amber, the room
white/ink/accent, and the two read as one object.

**Clean organ heads, golden fold, and the strip in the wrong room**
(Aug 2026): Other Expenses and Recurring Payments headings cleaned of
their deal-tags (bands + underline only); the more-fold went golden
(#F8F1E4 fill, #D9BD8E border, #8A5711 text - 5.5:1 measured). And the
missing pending reminder was found in the wrong room entirely: its
markup insertion had anchored on find('rec-merged-head'), which
matched the CSS RULE first, and the following find('</div>') landed
inside the boot overlay - the strip rendered forever inside the
spinner, invisible. Freed and seated under the real recurring head
(anchored on the full markup string). Lesson joining the anchor law:
a bare class name matches its stylesheet before its markup - anchor on
markup-shaped strings ('<div class=...'), never on a class name alone.

**U + LG - underlined headings, the flat ledger** (Aug 2026): the
section headings grew to 0.75rem mono and the left rail retired for
Rahul's better idea - a 2px UNDERLINE carrying identity and state in
one stroke: accent under Investments (label inked accent), moss under
an envelope with money left, ember when over (hd-ok/hd-ov painted by
paintFormHeadroom as before), rule-grey for plain organs; headroom
values grew to match their headings. LG: the recurring log's grouped
staircase (date headers, indents, 'migrated' annotation) retired for a
flat ledger - date - name - flip-tag - amount - delete, one line per
bill, newest first, ellipsis names, month-named total row on a firm
2px top rule ('August - 5 payments - 52,408'); today rides the date
cell; tap-to-flip and delete unchanged (same data attributes, same
delegated/rewired listeners); orphaned todayMonthPrefix retired with
its only consumer. Splice note: the grouped block was replaced
positionally between stable anchors after a whitespace-mismatched rep
- long blocks splice by anchors, short ones rep exactly.

**TH - the form wears the card's clothes** (Aug 2026): the maroon-and-
cream era of Investments & Expenses retired; the section now speaks the
Month Budget card's exact language via one appended, scoped CSS block
(cascade-final, legacy rules undisturbed elsewhere). Mapping: subhead
pills became the card's header anatomy - transparent, 2px left rail,
mono uppercase micro-label in var(--muted) (the card's own micro-ink;
the first draft's #68789a measured 4.23 and FAILED the 4.5 floor -
measured, caught, corrected); envelope rails follow headroom state
(hd-ok moss / hd-ov ember, painted by paintFormHeadroom on the parent
subhead); headroom values in green-ink 10.15 / ember 8.76. Investment
inputs wear accent-soft with an accent rail (the Total-budget 'plan'
voice), Redemption wears moss-soft (money coming home); section inputs
whitened onto --rule borders; more-toggle calmed to paper-soft +
accent; preset chips re-inked to rule/muted; pending strip's amber
kept. One language, defined once, worn twice - form and budget read as
one book, and any future theme change moves both together.

**CHIP + PEND - the garden grows, the organ remembers** (Aug 2026):
CHIP: both chip gardens (Other, Recurring) end in a dashed '+ chip...'
that opens an inline add row; user chips store as two string arrays in
user_prefs (Supabase-synced, backup-riding, no new table), render after
the preset residents, behave exactly like presets (name-fill +
dispatched input event so pre-lights fire), and an 'edit chips' link
toggles a pruning x on user chips only. All garden interaction is
DELEGATED on the container because custom chips re-render. PEND: an
amber-railed strip at the top of the Recurring organ - 'Still to pay:
X - N bills' with names and ~last-paid amounts (the same lastByName
memory the suggest pill uses), sorted largest first; moss 'All bills
paid - X this month' when settled; hidden when history knows nothing.
Gate: only the CURRENT real month nags - browsing past months shows no
reminder, because a closed month owes nothing. Reuses
getRecurringHistory's usuallyPaid (2-of-last-3-months) untouched.
Simulation: 4 owed bills summing 5,192, largest first.

**RG - two groups, and the tag is the edit** (Aug 2026): the
subscriptions group retired on Rahul's order - the keyword rules now
answer only home or office (chatgpt joined the office words; netflix,
audible, prime, spotify simply fall home), the engine's separate
ChatGPT exception retired with it (the rule now says plainly what the
exception whispered), old 'subscriptions' marks alias home in the
resolver forever, the RE-1 picker slimmed to two chips, and every
three-way breakdown (month cards, year cards, PDF, hub sums, accordion
state keys, orphaned palette row) slimmed to two in the same commit.
Envelope history unmoved: subscriptions already lived in P1 and
ChatGPT already reached P0. New editing gesture, enabled BY the
simplification: every ledger row wears its group as a small tappable
tag (HOME steel-blue / OFFICE warm-brown, both 9+:1) - one tap flips
the payment's mark home<->office, persists via the parcel, repaints,
toasts. With two groups the edit IS the toggle; the ledger items
builder now carries p.grp through (it was rebuilding {date,name,amt,
idx} and would have shown keyword defaults over real marks - the
parser-strips-marks bug's little brother, caught by the same eye).

**THE GREAT REGROUPING - R-B + OE-1 + RE-1 + Books->P0 + H-3**
(Aug 2026): the largest single build, shipped after a written audit
with five flags and Rahul's CONFIRM. What shipped: (1) H-3 - new
'health' envelope at P3 (key free under S1, no SQL anywhere in the
set); stickers renumbered P4 Daily Transport, P5 Lifestyle, P6
Hotel+Travel; modal follows; Medicine chip deals to health. (2)
Books & Magazines moved to P0 - past months' envelope views shift
retroactively (flagged and accepted); standing rule: NAME-LISTS MOVE
HISTORY; MARKS MOVE ONLY THE FUTURE. (3) OE-1 - Other items carry an
optional env mark in their parcel; picker chips (P0/P1/P3/P5/MISC)
pre-lit by shared name-lists (dashed ring = auto, solid = chosen);
engine reads mark first, lists second, misc last. (4) RE-1 - recurring
payments carry an optional grp mark; three group chips; resolver
(mark -> keywords -> home) routed through ALL byGroup consumers,
including the ChatGPT name exception which now yields to an explicit
mark. CRITICAL AUDIT CATCH: both parsers REBUILT parcels as {name,amt}
and would have silently dropped every mark on read - the audit's
existence is justified by this line alone; parsers now carry env/grp
through. (5) R-B - the form regrouped by pure subhead surgery: ZERO
field blocks moved (the existing order already matched the envelope
spine); old INVESTMENTS/Daily/Discretionary badges became envelope
stickers with live headroom spans (green 8.12:1 / red 7.02:1 on the
ember pill, measured); Other and Recurring organs stay whole wearing
deal-tags; Tracking-only badge for CC+GST; fold label rewritten.
Headroom painter reads monthEnvelopes_+budgetsForYm_ for the BROWSED
month; hooks: boot, every upsertEntry, date change; absent budget =
empty chip, never zeros. Post-ship fix: the headroom painter passed bare entry objects where
monthEnvelopes_ destructures {date, entry} wrappers - e became
undefined and e['food'] threw at boot ('Failed to start'). Callers
must match a function's parameter SHAPE, not just its name; the
painter now passes the wrappers untouched. Build lessons: a phantom count in a staged
edit traced to a wrong-guessed class name ('subhead rec' vs the true
'subhead recu rec-merged-head') - anchors are read from the file, never
assumed; and mid-script assertion deaths between staged writes are why
every stage re-runs its own battery.

**N-A, the mobile fold, and handles not inventories** (Aug 2026):
BIS notes moved inline - right-aligned in the row's leftover space
after the amounts, ellipsis when long (full text behind the edit
door); the below-row div and its negative margin retired, making the
touching-line bug structurally impossible. On phones the note was
invisible: no leftover space, flex share shrank to zero width - fixed
by the M1 lesson (mobile folds, never squeezes): under 640px the row
wraps and the note takes its own full-width line. Envelope stickers
became handles (L-A): 'P2 - Food', 'P4 - Lifestyle' - the deciding
argument was staleness, not width: an inventory-label rots (Spa joined
P4 and the sticker didn't know) while a handle never needs re-editing;
the tap-open detail recites live contents on demand. Rule: a good
envelope name is a handle, not an inventory. Keys and budgets unmoved;
modal followed in the same commit.

**BIS-E - edit, the honest close, and the kept promise** (Aug 2026):
three pieces. E-A: every row's name is a dotted-underline edit door
opening a native modal (name, cost, category, status, delete) - even
the answer you gave can change; status edits preserve existing dates
(review_on survives, decided_on backfills only when absent). E-B: the
Bought action asks 'what did it finally cost?' prefilled with the plan;
paid lives in its own new column (migrate_bis_paid.sql, add column if
not exists) while cost keeps the plan, so bought rows show 'paid X'
plus an under/over-plan delta in green/ember forever; old bought rows
without paid show cost, no delta, no breakage. E-C (Claude's piece):
the 30-day promise surfaces - past-due parked items wear an amber
REVIEW DUE badge and sort to the top (due-first, then by date, proven
by simulation); not-yet-due show their quiet review date. Build note:
a mid-script assertion death left three pieces unwritten while a later
script landed wiring that referenced them - node --check cannot catch
markup-less wiring; the id-existence check in the battery now does.

**BIS-X - Before I Spend comes home** (Aug 2026): the purchase-decision
organ moved from My Wealth to the Budget room, below the Month Budget
card - the envelopes say what remains, this card asks should it leave.
Wording BIS-X won by Rahul's phrase 'the deciding argument is your own
data': every money_decisions row speaks the category language (Need /
Comfort / Meaningful / Desire with their four written verdicts,
verbatim), so history stayed readable on day one; the new-checklist
variant would have orphaned it. New power: the verdict gains the
envelope's side - a second line reading the month's left-to-spend from
the budget card (mbLast). DEVIATION FROM MOCK, flagged: the mock showed
per-envelope maths (P4 has X left); shipped is month-total left,
because the app cannot know which envelope a purchase would hit without
asking - a per-envelope selector is a possible follow-up. Month
behaviour per the three-cursor mock: Parked and Planned pinned every
month; Let go and Bought ride decided_on with a 'Resisted this month'
moss line. Build pattern: skeleton built once (dataset.built) so typed
inputs survive renderMonth's frequent re-renders, lists re-render into
their own host, all wiring delegated on the wrap (the trapped-modal
era's lesson applied in advance). Wealth excision: markup, edit modal,
CSS, 14k-char JS block, print/export call sites, and the fetch - the
export object's closing brace was swallowed by the cut and repaired
(excisions that cross an object literal must re-close it). One organ,
one home; money_decisions itself unchanged and already in
backup/audit/restore.

**The trapped modal** (Aug 2026): Set budgets seemed to need many
clicks and 'opened very late' - the diagnosis was geometry, not timing.
The N1 DOOR build wrapped the summary organs into #monthRoomSummary,
and the Set-budgets modal markup was sitting among them; in the budget
room the summary wrapper is display:none, and a fixed overlay inside a
hidden ancestor renders nothing. Every click DID open the modal - it
was open, invisibly, and appeared only when the user wandered back
through the door to the summary room ('opens after clicking somewhere
else'). Fixed by moving the modal outside the summary wrapper, beside
the budget wrap, still above the scripts (the boot-order law). Position
proof: summary-close < budget wrap < modal < first script. Rule
learned: overlays live at the section's top level, never inside a
sibling room - a door that hides a room hides everything it swallowed.

**The hub subtitle's three bugs** (Aug 2026): the Today card under
Investments & Expenses was sometimes wrong and sometimes said 'no
entries yet' over a full day. computeHubPreview had three independent
faults: (1) money fields hold typed expressions ('120+80') and the
function read them with Number(), which NaNs an expression to zero - a
day logged entirely in expressions summed to nothing and the preview
hid itself; fixed with evalExpr, the app's one money reader. (2)
recurring items were read as r.amount when the writer stores {name,
amt} - the SAME writer-not-comments bug fixed in the envelope engine
lives wherever recurringLog is read by hand; fixed with parseRecurring.
(3) entertainment and taxes were missing from the spend list, so those
rupees never reached the 'out' total. Six-figure simulation proves the
repaired sum. Standing rule extended: entry money is read ONLY through
evalExpr, recurringLog ONLY through parseRecurring - any hand-rolled
reader of either is a bug waiting for its day.

**Spa, the word-boundary guard, and P0** (Aug 2026): new Other
Expenses chip Spa beside Salon, dealt to P4 by name. Adding a 3-letter
name exposed a matcher flaw proven by simulation: plain includes()
would file 'spare parts' into P4. The matcher now splits by length -
names over 3 chars match by inclusion as before; short names match as
whole words (exact or \b-bounded), so 'spa', 'spa day', and 'day spa'
reach P4 while 'spare parts' and 'spatula' never do (six-case node
simulation in the transcript). And the Official envelope took the
sticker P0 - Office, completing the P-series on Rahul's theme call;
the key 'official' never moved, per law.

**OPT-2 - the last brand leaves storage** (Aug 2026): Rahul asked to
rename Uber to Daily Transport; the check-first pass found the name at
three depths - screen (form label 'Uber / Petrol / Metro / Parking'),
code (62 lowercase sites incl 7 note-fields, plus 5 capital-label
sites), and the entries table's own column 'uber' (whose note column
was already transport_note - the amount column was the last brand in
the database). OPT-2 chosen over label-only OPT-1 by Rahul's 2050 test,
and rightly: by S1's own law inside names must name contents, and
'uber' names a vendor. Shipped as one commit: guarded migration
(migrate_daily_transport.sql renames the column, idempotent, with
before/after counts), full code sweep to dailyTransport (FIELD_TO_COL
value hand-set to snake_case daily_transport - the sweep would have
camelCased a DATABASE name; mapping values are column names, not JS
fields), labels to 'Daily Transport (Cab / Petrol / Metro / Parking)'
incl the CSV/PDF export header, and the forever-alias in restore.html:
entries rows arriving with an 'uber' key file into daily_transport, so
every backup ZIP ever downloaded stays restorable. audit and
note-editor confirmed column-generic (select *), untouched. Sequence:
SQL first, then upload daily.html + restore.html together.

**O1 + Taxes + the travel remap** (Aug 2026): the verdict pair became
one railed line under the filled accounts row - 'Left to spend X / Y
per day - N to go', moss rail, green and deep-amber numerals, reading
as the tiles' younger sibling (chosen over centered and soft-strip
variants: left-aligned like everything in My Day, no third fill). Over:
ember rail, 'X over / hold the line'; past months drop the per-day
half and the slash. Sections: Taxes became its own envelope above
Miscellaneous (new key 'taxes', no migration - new keys are free),
taking the Taxes & Bills day field out of misc; Travel moved from
transport to the hotel envelope, whose sticker became 'P5 - Hotel +
Travel' (key 'hotel' unmoved - contents grew, the name still holds);
P3's sticker became 'Daily Transport' now that only Uber feeds it.
Modal gained the Taxes field above Misc and both relabels in the same
commit. Probe note: a first-occurrence order check compared the CSS
rule's position, not the renderer's - order probes must scope to the
function that paints, not the whole file.

**The brand leaves the book** (Aug 2026): Swamoney removed from every
file on Rahul's order - the envelope label became 'Official - Office'
(card and modal), the engine's mapping comment followed, and the mocks
were swept. Two sites keep the word deliberately, on
Rahul's ruling: the backup-ZIP recovery README (note-editor.js) and this
file's deployment line point at github.com/swamoney/myday because that
IS the repo - the name there is infrastructure, not branding, and
recovery instructions must state true addresses. Rule: user-facing
labels carry no brand; addresses stay true.

**F2 + L2 - voices and the reading order** (Aug 2026): the two account
tiles gained fills in their own voices - Total budget on accent-soft
(the plan, 14.6) with an accent rail, Total spent on ember-soft (the
event, 6.84) - both from My Day's existing tokens; the verdict pair
stays bare so the two kinds of fact read differently. The lineup became
Rahul's reading order - Official, Home, Food, Transport, P4, Hotel,
Misc - with stickers renumbered to match (L2 over L1: P-numbers read as
positions in this app, and a P2 above a P1 would itch monthly). S1 paid
its first dividend exactly as designed: the reorder + renumber touched
only the labels array and modal markup - keys and saved budgets never
moved, no migration. The modal reordered and relabelled in the same
commit (labels move with their card, always).

**S-A - the room comes home** (Aug 2026): Rahul rejected the built K5-R
hero - 'odd compared to overall My Day, not in that theme, more crowded,
more coloured' - and he was right about the root cause: the hero was
designed in why.html's language (serif, dark gradients, mono chips)
while My Day speaks paper cards on the dotted ground, dashed rules,
2px-rail stat tiles, and SANS tabular numerals. Lesson recorded at
constitution level: A ROOM IS DESIGNED IN ITS HOUSE'S LANGUAGE - read
the host page's tokens before drawing, not another page's habits.
S-A rebuilt the card as literally the Month Summary's grammar: native
card head (title + month + underlined Set-budgets link), four stat
tiles in the six-tile grid's exact anatomy (Left/moss, Per-day/amber
rail with deepened #8A5711 text since My Day's #BA7517 fails as text at
3.56, Budget/plain ink, Spent/ember), dashed divider, envelope rows in
sans with dashed separators and 4px moss/amber/ember bars, details on
paper-soft. Over: Left tile turns ember, per-day says 'hold the line'.
The mb-card base style folded into the coat (one card, one truth).
K5-R's journey (V1, D1, K5, the two refinements) remains recorded below
as the path that taught the lesson.

**K5-R - the split-card hero** (Aug 2026): the Month Budget room's card
grew a proper headline after Rahul called the flat ledger 'off'. Chosen
through four mock rounds: V1 hero-led ledger (over envelope-wall and
ring), then V1-D split verdict (LEFT TO SPEND beside PER DAY - the
number you can carry into a shop tonight; gold because a daily allowance
is a small deadline), then D1 two decks (verdict big, Total budget /
Total spent as a proper second deck - hierarchy follows usefulness:
verdict, guidance, accounts), then coat K5 (ink verdict head flowing
into ivory account body - material says what size says, and the card
ends in white against the white rows), then Rahul's two refinements:
the tricolour composed bar deleted entirely (the envelope rows below
carry all the health colour) and serif numerals replaced with clean
Plex Mono - the face every rupee in My Day already wears; borrowed
grandeur retired for the app's honest money voice. Set budgets moved
into the ink head (the hero owns the numbers, so it owns the door to
change them); the card's title badge retired (the room's door already
names the room). Per-day shows only for the current month (left /
days-remaining incl today); over budget the left cell goes rose and
per-day reads HOLD THE LINE; the no-budget state is the invitation
inside the same ink head. Mock arithmetic drifted across generations
and the audit caught the hero disagreeing with its own rows - the build
computes hero and rows from one totals pass so agreement is structural.

**Two rooms for the month** (N1 DOOR, Aug 2026): the Show-envelopes
toggle retired for the bucket/explore door grammar - the Month section
is now two rooms, Month Summary and Month Budget (name N1, chosen over
My Budget Book / Spending Plan / Money Envelopes / Budget Ledger for
sibling symmetry with Month Summary), swapped by one door chip top-right
under the month arrows that names the OTHER room and wears the
destination's colour (ink #22334f to the budget, ember #B4542A - the
app's money voice - back to the summary; 12.69 and 4.95). The arrows
serve both rooms; the heatmap toggle stayed inside the summary room
where its content lives. Structural lesson that made the door better
than the toggle: a room that is entered needs no switch - the open/
closed state machine evaporated (mbOpen deleted, mbRoom remains).
paintMonthRoom_ runs at the head of every render, before its gates, so
the door always has words. Law restated for My Day: one place, one
purpose, a door between.

**S1 - keys name contents, never positions** (Aug 2026): Rahul flagged
the p6-wearing-P5 mismatch as future confusion and asked for solutions
first, decision second. Three were laid out (S1 semantic keys + one
migration; S2 renumber keys each shuffle; S3 live with it documented);
he chose S1 after a plain-words boxes-and-stickers mock. Stored keys
became food/home/transport/lifestyle/hotel (official and misc already
true); migrate_budget_keys.sql rewrites saved rows idempotently, deletes
dead p5 shopping rows, and carries before/after check queries; the
engine, dealing lines, and modal ids (mbm_<key>) renamed to match;
stickers (P1..P5 labels) untouched. The key-vs-label law is now
structural, not disciplinary: no sticker can contradict an inside name,
because contents are not positions. Supersedes rev 3's 'keys never
move' rule - keys moved exactly once, to names that never need to.

**Envelopes rev 3** (Aug 2026): the two toggles joined one row -
envelopes first, heatmap second - inside the heatmap's own controls
block (.mtoggle-row flex line; the metric row keeps its own line below),
with the card rendering under the buttons. Re-dealing: Ironing moved
from P4 to P2; the P5 Shopping envelope was cancelled and the shopping
field now deals into P4, whose label became Rahul's own words 'P4 -
Books, Entertainment, Shopping, etc.'; Hotel Stay inherited the P5 name.
Storage note recorded deliberately: the hotel envelope KEEPS its stored
key 'p6' while wearing the 'P5' label - the key is storage, the label is
presentation, and re-keying would have orphaned any saved p6 budget row.
Old p5 (shopping) budget rows simply stop rendering; harmless. A future
section shuffle must follow the same rule: labels move freely, keys
never move once budgets exist under them.

**Envelopes rev 2** (Aug 2026): four changes on Rahul's first live use.
(1) BUG: recurring rupees scored zero everywhere - the engine read
r.amount but recurring items are {name, amt}; daily.html even owns a
canonical parseRecurring reader. Fixed by using it. Lesson, kin to the
manifest one: two comments in the same file described two shapes; the
WRITER (setRecurring) is the only truth - read the writer, not the
comments. (2) The card moved from POS-2-always-on to the section's very
start as a Show/Hide envelopes toggle in the heatmap's exact manner
(same .heatmap-toggle clothes, aria-pressed, closed by default,
renders nothing while closed). (3) Hotel Stay left misc for its own
envelope - Rahul asked for 'a separate P5' but P5 was already Shopping
by his own earlier ruling, so it shipped as P6 - Hotel Stay; flagged
aloud for renaming if he wants the numbers shuffled. (4) New Other
Expenses chip Home Cleaning, dealt to P2 Home by name (P2_OTHER list).

**Boot-order lesson** (same day): the envelope modal was first inserted
before </body> - which in daily.html sits AFTER the script blocks, and
init() runs synchronously at parse, so getElementById('mbCancel')
returned null and the whole page failed to start. Fixed by seating the
modal markup beside its card in the month view, far above any script.
Rule: markup that init() wires must exist above the scripts; '</body>'
is not a safe anchor in a page whose scripts live at the body's end.

**Restore manifest lesson**: audit's table list is strings, restore's is
objects - a blind phrase-rep on restore corrupted an object literal and
node caught it. Rule: before repping a shared name across sister files,
read each file's shape at the site; manifest entries are added in the
file's own grammar, never by string adjacency.

**The third verdict** (Aug 2026): Cancelled joined the seal - 'the
question no longer needs an answer; walking away is also a decision'.
Rewired at every site the W1 rule names: seal dialog (with the date
relabelled Decision finalized on, per Rahul), edit modal, the verdict
helpers (dcVerdict_/dcVerdictLong_/dcCanx_ - six wording sites now flow
through one helper, so a fourth verdict someday is a one-function
change), index trail row, page meta, print, export, delete confirm.
Cancelled wears slate - Q4's set-aside colour, a verdict not an alarm -
with an X disc where the tick sits and the same optional stars (some
walk-aways deserve five). The Happened field sleeps when Cancelled is
picked: nothing happens to a cancelled question. And the section chip
traded the old weighing scales for CHIP-A's bare tick - Rahul chose the
mark of resolution over my clipboard counsel; the door now promises what
the room delivers: questions ended.

**One gold grammar for every deadline** (G1, Aug 2026): the bucket
index's two-deck PLANNED FOR chip flattened to the checklist's own BY
form - 'BY DEC 2026' gold, 'PASSED - MAR 2026' dark red when overdue
(9.16) - so a dream's plan and a decision's target are now the same chip
learned once, and the shortest wording serves the phone fold. The stacked
pk/pv anatomy retired from the index chip and its CSS; the dream PAGE's
bkDatesRO keeps its labelled stacked chip on purpose (pages state things
in full - same rule as NOT YET). Probe note, third of its kind: a grep
for 'PLANNED FOR' cried failure at the page's own legitimate words -
probes must scope to the organ they test, not the phrase they fear.

**The rows learn to fold** (M1, Aug 2026): the Decision Pending box
plus the gold chip broke phone-width rows (and the bucket's new rows with
them) - the title was being crushed between chips. M1 chosen from three
folds mocked in 360px frames: the chip cluster of every row (checklist
desk and trail, all bucket statuses) now rides in a .rowdeck span that is
display:contents on desktop - zero layout change above 640px - and
becomes its own full-width second line under 640px, indented per symbol
(47px past the donut, 28px past the trail disc, 24px past the bucket
marks) so chips sit under the text, not under the mark. Principle: the
title is the row's soul; it is never squeezed or truncated - name first,
facts below, the way a thumb scrolls. M3's abbreviations were declined
because 'Pending' without 'Decision' spends the clarity the red box was
added for. The bucket's delete cross and progress edge stay outside the
deck (absolute-positioned organs do not fold).

**The pending debt, and the wing on the line** (Aug 2026): every desk
row now carries a solid-crimson Decision Pending box (#a8323f, white,
6.58) - P2 chosen over the rose whisper deliberately: the bucket's NOT
YET stays soft because a dream can wait sweetly, but a pending decision
is a debt, and it is the one waiting state allowed to interrupt. The
explore wing's rows, chips, count, and add button stepped from the boxed
era's 14px onto the 38px line the bucket rows stand on, with the 20px
mobile step (inline style beat by the media rule via !important - noted
as a wart to clean if the inline pad ever moves to a class).

**The trail's empty throne** (Aug 2026): Rahul's screenshot caught the
build drifting from the C13 mock - the mock's trail was chip-led with no
circle, but the build had carried C3's 34px tick-ring over, an unflagged
deviation. The re-mock named the flaw: the big ring earns 34px on the
desk where the arc shows progress; on the trail nothing fills, so the
circle was an empty throne. T3 chosen: the trail now wears the bucket's
exact 15px ticked disc - a sealed decision and a lived dream carry one
mark - and the row's weight moves to the stars and the date. Lesson
recorded at full strength: a deviation from a chosen mock must be said
out loud in the ship note, even when the builder thinks it an
improvement; the mock is the contract, and silent amendments to a
contract are how trust erodes.

**C13 after all** (Aug 2026): a day with C3's bare docket and Rahul
reversed to the hybrid - the donut rows put C1's rails back on (petrol
desk rail, deep-sea trail rail over the faint wash), keeping the stars.
Two-line change because the C3 build had kept everything else of C13's
anatomy. The rail earns its place: it is what tells desk from trail
before the eye reads a single word.

**The donut docket, and the door crosses the room** (Aug 2026): the
checklist index took C3-with-stars after a C13-hybrid mock round - desk
rows open with a progress donut (r15 arc; the number is the answered
count, the arc is the progress, an empty ring at zero) followed by the
question and a gold BY chip; trail rows open with an ink tick-donut, the
question, the gold satisfaction stars Rahul asked for, and the plum
check-date chip. The donut absorbed three organs (ring, count line,
progress bar) and their CSS retired with them, including the dc-notyet
ring the donut replaced. Index simplification: HAPPENED/NOT-YET-LIVED
pills now live on the page only - the index lists, the page records. The
bucket door moved to the right side above the add buttons in a doorrow
(flex-end, 38px padding, 20px at 640px) - and the Make-a-dream button's
stale 14px inset from the boxed era was set to the 38px line the rows
stand on, with its own mobile step. Process note: the div census caught
an unclosed trail card before ship - the count assertions and the census
are earning their keep weekly.

**The door on the line; NOT YET in rose** (Aug 2026): Rahul's eye
caught the door chip floating off the 38px line that the chip row and
every dream row stand on - aligned with margin-left 38px, stepping to
20px in the 640px media block where the book's own padding steps (the
stack-measurement lesson: an alignment fix that ignores the breakpoints
is only half an alignment). The NOT YET pill took F1: the rose wash
#fbeeef with deep rose ink #8a3540 (6.97), no border - deliberately the
old stamp tiles' rose ground, a memory of the passport kept in the
ledger. F4 solid was declined on principle: solids are how DONE and IN
THE MAKING speak; the waiting state should be the quietest voice in the
book. Ring stays slate: symbol says begun-or-not, pill says waiting.

**The door, the default, and the quiet pill** (Aug 2026): the bucket's
two tab-chips became one door chip, top-left - it always names the OTHER
room and wears that room's colour (ocean 'My Explore List' from the
bucket; teal 'My Bucket List' from among the places), keeping the
chip-wears-the-door rule with a twist: it wears the DESTINATION's door.
Dreams & Doings is the default room and its chip retired entirely - a
room needs no name when you are standing in it. Places was renamed My
Explore List at the door (the count line inside still says PLACES - it
counts things, not the room). And a waiting dream with a planned_on date
drops its NOT YET pill in the index: the hollow ring says 'not begun',
the gold chip says 'but it is coming' - two pills saying one thing was
noise. The dream's own page still states NOT YET in full; print and
export unchanged (words carry status on paper).

**The passport becomes a ledger** (R2, Aug 2026): the whole Dreams &
Doings book converted to rows - the mock stated the trade honestly (the
stamp grid's charm vs a working list's clarity) and Rahul chose the list.
One base .stamp row (white, slate rail) with two variants: wip recolours
the rail teal, done (R2) recolours it ink over a faint ink wash - the
whisper of the old inked stamp's pride. The symbol triad completes:
hollow ring (not yet) -> pulse (in the making) -> ticked disc (lived),
the same promise-language as the checklist desk. Pills follow: outlined
slate / solid teal / solid ink. Rotation retired from the book entirely;
the grid, tile paddings, and per-status tile backgrounds retired with it;
stars, plan chip (overdue red), progress edge, and delete cross all
survive inline. Builder collapsed to one path - symbol, name, stars,
pill, plan - no more wip-only wrapper. Two rep() misses on stale anchors
were caught by count assertions before any write; the file was never
half-changed.

**The pulse and the ring** (L1+N1, Aug 2026): two status marks chosen
against the thirty-year test - drawn, not emoji (emoji render differently
per device and age like slang). WIP rows open with the on-air pulse: a
10px teal dot breathing a soft ring every 2s, stilled under
prefers-reduced-motion (and inherently on paper). Desk decisions open
with the unticked ring: 13px hollow petrol circle - deliberately the
visual question that the trail's existing check-mark chip answers; the
desk promises, the trail fulfils. Both marks are aria-hidden (decorative;
status is already stated in text beside them). Print and export
deliberately carry the WORD not the symbol - same fact, medium-
appropriate encoding; a pulse cannot pulse on paper and a printed word
outlives any glyph. Placement verified single-site each: the pulse only
on wip rows, the ring only on desk cards, never in the trail.

**WIP becomes a ledger row; the room renamed My Checklist** (Aug 2026):
the Dreams & Doings work-in-progress card - solid teal banner, -2deg
lean, 1.44rem serif line, rotated mark - was spending four devices on one
sentence ('this one is alive'). W1 replaces it with the app's own active-
thing grammar: full-width white row, 4px teal rail, title left, solid
teal IN THE MAKING pill, gold plan chip (overdue red kept), progress edge
kept. The banner element retired from builder AND css in one pass (zero
bk-hd2 orphans). The lean now belongs only to DONE stamps, where rotation
celebrates; on a working item it just looked tilted. Principle: active
items everywhere live in ledger rows - desk decisions, person next-steps,
dreams in the making. Separately the section renamed again: My Big
Decisions -> My Checklist (Rahul's call, closing the loop to his original
checklist instinct), all six user-facing sites in one rep.

**The alphabet takes four of five bands** (Aug 2026): a day after the
big bands went alphabetical, Rahul extended it to My Confidants and My
Active Circle - his reasoning: tags already carry any grouping he needs,
so hand-order earns nothing there either. Only Close (five people) keeps
the hand: at that size position is a statement. One-line change because
the arrows and comparator both read ALPHA_BANDS - retiring a band's
arrows and re-sorting it are the same switch. Simulation re-proven across
all bands. The durable shape: order by meaning where order IS meaning;
order by alphabet where finding is the job; group by tags everywhere.

**Directories go alphabetical** (Aug 2026, fixed same day): first ship
defined the comparator but nothing called it on load - sortCircle_() ran
only inside the arrow-mover, which the alphabetical bands no longer have,
so the list still rendered in DB order. Rahul caught it in one look. Fix:
loadCircle now calls sortCircle_() after fetch. Verified by simulation:
mixed-case names across three bands produce A-close,B-close (hand order)
then amit,Zara / Arjun,Meera (alphabetical, case-insensitive). Lesson for
the constitution: wiring a comparator is two changes - define it AND call
it on every path that paints; the mover was the only caller because the
mover used to be the only re-orderer. My Community (51-150) and
The Wider World (150+) now sort by name inside their bands; Close,
Confidants, and Active Circle keep the hand-set order. The reasoning,
argued and agreed: hand-ordering ~250 acquaintances with one-step arrows
is busywork without meaning - the big bands are directories, not
rankings, and directories want the alphabet; in the inner bands position
IS meaning, so the hand stays. localeCompare with sensitivity:base
handles Devanagari and Latin names together; created_at breaks ties. The
reorder arrows retired from alphabetical rows in the same pass - a
control that lies (move someone, the alphabet snaps them back) is worse
than no control. sort_order values in those bands sit ignored, kept
harmless for if a band ever returns to hand order.

**The hero opens, the page locks** (Aug 2026): two asks in one pass.
First, the person's circle/band, rhythm, tag, and note became editable
from the page itself - an 'Edit details' door in the hero (dashed sage
pill, visible only in edit mode) opens the existing circle modal with
that person loaded; no second edit surface was built, the one form kept
its single home. Saving the modal now also repaints the open page's hero
(capture editingPerson BEFORE closeCircleModal nulls it, flush in-page
edits with savePerson_(true), then openPerson re-reads). Second, read
mode became truly read-only: the intent matrix taps, moment date-opens,
moment text inputs (pointer-events:none), the three Add buttons, the talk
delete crosses, and the tap-hint all sleep until Edit - joining the
already-gated essay, moment crosses, and rating box. The rule: a page in
read mode can change nothing; every mutating organ wakes together behind
one Edit button.

**The veil lifts** (Aug 2026): the person page's PERSON_SOFT table -
which muted Priority's quadrant colours for the old tinted grid cells -
retired whole. The softening was tuned to keep full accents from fighting
pastel washes; on the S2 white ledger rows with H3 solid pills it read as
faded, not gentle. Now PERSON_Q's exact Priority accents colour
everything: pill, rail, tick-circle, code, and the closed-archive chips
(which also drew from the soft table and followed in the same pass).
Measured as pill fills: Q1 6.51, Q2 6.79, Q3 4.57 (the closest call),
Q4 5.35. One quadrant, one colour, both rooms.

**The label leaves, the pills return** (Aug 2026): Rahul removed 'What
is next' over my counsel to keep it (I argued it anchors one of four
parallel sections; he judged the four Q-pills beneath make the zone
self-evident - and with H3 landing at the same moment, he is right: four
solid colour pills ARE a heading). The label's toggle button and chevron
retired with it; the count and Add button keep the header row; the other
three section pills stay; print keeps 'What is next' since paper lacks
the pills' context at a glance. H3: quadrant names became solid pills in
each quadrant's accent with white text (6.5-6.8:1) - restoring the old
grid's own .pr-qv voice inside the stacked rows, and completing the pill
grammar: sage for zones, quadrant colours for quadrants, at decreasing
size down the page.

**What-is-next unstacks** (S2, Aug 2026): the person page's 2x2
intentions grid became a single column of slim ledger rows - white cards
with a 4px rail in each quadrant's accent, Q-code + label + count on one
header line, Q1 to Q4 in reading order. The SOONER/LATER and ACTIVE axes
retired with the grid (each box's own words already say what the axes
said); the tinted quadrant washes retired with the cells. Interactions
untouched: tap the circle to close, tap the words to edit; the archive
below unchanged. Scoping mattered: .pr-q and the axis classes are SHARED
with My Priority's matrix, so the stack got its own person-only classes
(p-stack/p-qr) and Priority keeps its 2x2 with URGENT/NOT URGENT axes.
Verification note: my first check greped for SOONER to prove Priority
intact - but Priority's axes say URGENT, so the probe cried failure at
its own wrong assumption. Probes must assert what the OTHER thing
actually contains, not what the changed thing used to.

**One heading grammar** (Aug 2026): the roadmap's hero treatment -
highlighter sweep in the room's wash, solid 88x6 signature bar, then the
facts - extended to the Circle person page and the Big Decisions page,
mocked before-and-after first. Person: the Newsreader name swept in the
sage wash (--pc-wash) with the deep-sage bar signing beneath the name
row. Decision: the Fraunces title swept in the K1 petrol tint (#cfe2e8),
and the old faded ::after underline retired for a real .dc-sig element in
solid petrol - the roadmap's exact bar, signed with conviction. Both
names became inline spans so the sweep hugs the text's own width and
wraps line-by-line like a real marker stroke. The app's three most
important page types - a why, a person, a decision - now open the same
way, each in its room's voice.

**Person pages join the common ground** (Aug 2026): Rahul unified the
app's page backgrounds - the Circle person page's deliberate stone-cream
ground (the old comment read 'a person is not a ledger entry') gave way
to the ivory-blue every other overlay page already stands on (#fbfcfe bg,
white cards, #e2e8f2 borders). Preserved on purpose: the room's sage
voice (deep/wash/ink accents) and Newsreader hand, so the page keeps its
personality while sharing the app's climate. The swap surfaced a
pre-existing contrast debt: --pc-faint measured 3.44 on the new white
(and was already 3.1 on the old cream) - both muted tokens darkened
(mut #63645c 5.6, faint #75766f 4.7) so the unification settled an old
debt instead of inheriting it. One theme, one floor.

**One divider, deeper chip, places step in** (Aug 2026): 'On the desk'
retired - Rahul's call, agreed on sight: the add button and living cards
ARE the desk, so the label narrated what the layout already said; The
trail is now the room's one divider (its CSS left with it; the Edit-the-
checklist button kept its row; print/export keep the 'On the desk'
heading because paper has no interactive cues). The section chip deepened
to K1 (--t-bg #cfe2e8, --t-acc #1d5666, 6.1:1) - darkest tinted chip in
the row while still speaking its siblings' tinted language. And the
places wing gained the 14px inset the dreams book always had (padding on
bkRoomPlaces; the door's own padding retired the same moment to avoid a
double inset) so prow cards no longer touch the section's line - the
third appearance of the same lesson: content never touches the walls.

**B2 ground + the true name** (Aug 2026): the boxed panel's fill became
the bucket's ground one breath deeper (165deg #f4f7fb to #e2e8f2, border
#dfe5ee) - same family as the page so the room shares the app's climate,
deep enough that the walls stay visible. And the section found its final
name: My Big Decisions (M5, over My Decision Checklist/Book/Desk/Trail) -
renamed at all six user-facing sites (chip, page bar, section print h1,
single-decision print eyebrow, export h2, print title) while code
comments keep the historical N3 name. The name says what the checklist
only implies: this room was never for small choices.

**Decisions unboxed, then re-boxed** (Aug 2026): asking for 'the
bucket's background' uncovered that the bucket has no panel at all, so
the box was retired for consistency - and Rahul reversed it on sight:
the boxed panel returned exactly as it was (ivory-blue gradient, hairline
border, 14px wall insets), restored with its insets in one pass so
nothing half-returned. Decisions is now deliberately the one boxed
section in My Why: seeing both on the page beat the consistency argument.
Note kept for honesty: consistency is a reason, not a verdict - the eye
outranks it.

**D1: decisions turn petrol** (Aug 2026): the rust accent family retired
for petrol #23677a with deep-sea #144552 as its evening shade - chosen
from four fresh-coat mocks (petrol / indigo ink / wine / graphite) judged
against the sibling chips in the actual row. The sweep repainted the
section chip family (--t-faint #f0f6f8, --t-bg #dcebf0, --t-acc #23677a),
On-the-desk shelf (petrol) and The-trail shelf (deep-sea - the pair
belongs together where rust/bronze were two unrelated warms), the New
decision and seal buttons, card left rules (desk petrol, trail deep-sea),
the two-tone progress gradient, number circles, the P24 name sweep, the
story shelf, checklist-manager chrome, and the answered-card border.
Kept deliberately: the GOLD ratebox family (#8a6d1a label, gold stars,
amber history line) because satisfaction is the app-wide gold voice, and
the locked plum/green chips. Contrast audit five pairings all clear
(desk 6.38, trail 10.49). Note: a too-broad hex sweep-check flagged the
gold label as 'surviving rust' - reading the actual context showed it was
the ratebox's own gold, a reminder that colour audits check FAMILIES, not
raw hex survival.

**P1: the parchment gives way** (Aug 2026): Rahul liked everything about
the warm redesign except the parchment itself - 'yellowish'. Four palettes
mocked live (app ivory-blue, terracotta blush, sage stone, cool slate
mist); P1 chosen. The sweep replaced every parchment-derived value in the
decisions room - page gradient, panel gradient, cards, hairlines, warm
text tones - with the app's own ivory-blue family, while every SEMANTIC
warm accent stayed: rust rules, rust number circles, the P24 sweep, the
plum and green chips, the gold ratebox. Result: the room matches the
app's climate and the chips pop harder against neutral. Twelve-pair
contrast audit all clear (worst 4.81). Same commit, bucket request: the
Dreams & Doings chip's active state changed from gold to the teal of its
own Add-a-dream door (#2F6F6A, 5.83) - each room's chip now matches each
room's door, completing the identification logic Places started.

**My Decisions warmed, chips merged** (Aug 2026, from a screenshot):
Rahul's screenshot showed verdict and finalized-date wearing the same pale
rust side by side - two chips saying halves of one fact - and named the
room dull. One pass, mocked working first, shipped: the merged verdict
chip (check-mark + 'FINALIZED WITH CARE / FINALIZED WITH MY GUT' + date,
solid plum #5b4a86 white, 7.59), the sparkle happened chip (U+2726 +
'IT HAPPENED' + date, solid green #2f6a4a white, 6.4), a warm-grey NOT
YET LIVED, and chips STACKED one per row - a ledger read top to bottom
(desk pages show NOT YET FINALIZED in the same slot). Wording is Rahul's:
'Finalized with...' makes both verdict halves answer the same question,
where weighed/went answered different ones; swapped at all sites incl.
seal dialog, edit modal, print, md, export, delete confirm; dc-made badge
retired with the old card layout. The page moved onto the bucket page's
bones: sticky top bar, 1000px column (was 600), parchment gradient
replacing the grey-blue, the name at 2rem/700 wearing the P24 signature
sweep in rust, questions in a TWO-COLUMN grid (the width's whole point;
folds to one at 640px) with rust circle number badges, story at a 72ch
measure, warm gold ratebox, warm footer pill. The section warmed to
ivory-cream gradient, desk cards with a 4px rust rule and two-tone
progress, trail cards parchment-gold wearing the chip stack on the card.
Contrast: first mock measurement caught the rust eyebrow at 4.1 and card
meta at 3.5 - darkened to #8a5a1c (5.66) and #75604a (5.86) before build;
final audit of 14 pairings all clear the floor.

**Two dates per decision** (D2, Aug 2026): what began as a wording
question ('When was it decided?') turned out to be a model question -
Rahul meant TWO moments: the day the call was made and the day the
decided thing came true. Built from a working mock: 'Finalized on'
(decided_on, required at sealing, defaults today, amber history line for
the past) and 'Happened on' (new nullable happened_on column via
migrate_decision_happened.sql) - optional at sealing because some
decisions are still waiting to be lived, fillable later through Edit
details. Trail cards and the page's meta row wear the pair: rust for the
call, green for the lived, and a grey NOT YET LIVED pill while the world
catches up - which also quietly explains why satisfaction stars may still
be empty: you rate a decision after it has happened, not before. All four
output paths carry both dates ('finalized X, happened Y' or 'not yet
lived'); 'Opened on' was removed entirely the same day (field, prefill,
save, and the re-sort that existed only for it). Lesson: when a label
feels wrong, ask whether the MODEL is wrong - the bad name was hiding a
missing column.

**Decision pages: read first, pen in the footer** (Aug 2026): the Edit
button moved into the footer pill as its first verb (Edit - Copy -
Download .md - Print/PDF) and became a MODE, not a modal-opener. Every
page opens reading: answers readonly, story rendered without toolbar
(shelf hidden too when the story is empty), stars quiet (unrated box
hidden entirely), and decide/delete/catch-up banner all absent. Edit (to
Done) brings out everything: editable answers on desk pages, the
NoteEditor with toolbar, the golden ratebox, the seal button, deletion,
catch-up, and an 'Edit details' pill that opens the frame modal (name,
dates, verdict). Leaving edit mode flushes the story save and records the
version. Seal-date label reworded to Rahul's 'When did it happen?' in
both the seal dialog and the details modal. 'Opened on' was trimmed from
the new-decision popup (daily door stays minimal) but KEPT in Edit
details - the compromise: everyday capture is two fields, historical
backfill remains one Edit away.

**Decision pages gain Edit** (Aug 2026): a quiet Edit pill beside the
back button opens a frame-editing modal - name, target date, opened-on
(rewrites created_at, then re-sorts the shelves), and on sealed decisions
also the decided-on date and the W1 verdict choice. The modal touches only
the FRAME: answers and the story keep their own doors (textareas on the
desk, the NoteEditor below, the frozen-pairs rule on the trail), so
correcting a typo in a title can never disturb what was written at the
time. The page repaints from openDecision after save.

**My Decisions completes** (Aug 2026): historical entry, honest words,
and the story. The seal dialog gained 'When was it decided?' - a calendar
defaulting to today but free to travel back, with an amber 'Writing
history: sealed N days ago' line when it does - and the new-decision popup
gained an optional 'Opened on' that writes created_at, so an old decision
carries its true beginning and sorts into its true place. Verdict wording
is W1 (chosen over Deliberate/Instinct and Slept on it/In the moment):
'Weighed with care - I sat with it, walked the points, let it settle' vs
'Went with my gut - I knew fast, the heart moved first' - both halves
dignified, because gut calls are often the best ones; data values stay
thoughtful/quick, display strings updated at all five sites (card, page
pill, print, export, delete confirm). The story: a NoteEditor mounted
below the checklist on every decision page, desk and trail alike (answers
freeze at sealing; the story stays alive for later reflection). Decided
against a box: long-form writing gets OPEN PROSE - shelf label, hairline,
breathing room - not a border. Debounced autosave, sanitised, version
history via note_versions source 'decision-note' recorded on page close;
note_html column via migrate_decision_note.sql, carried by select(*).
Each decision page also gained a footer pill - Copy, Download .md,
Print/PDF - built from one shared dcMd_ builder so all three verbs tell
the same story; section print and .md export carry the story too.

**My Decisions, hardened** (Aug 2026, from first use): Rahul found the
missing delete verb and asked how the checklist could grow without ever
mismapping answers. The mapping fear was already structurally impossible
(answers live as frozen {q,a} pairs, never by position) but the tooling
around it was unsafe, so: the replace-all textarea retired for a ROW
MANAGER (rename inline, reorder arrows, remove with confirm, append) whose
every operation shapes future decisions only; open desk decisions get a
CATCH-UP banner counting master points they lack (computed by question
TEXT, never index) and 'Bring them in' APPENDS them as glowing NEW cards -
append is the only operation permitted to touch an open decision, with a
local rollback if the save fails; the trail is never offered catch-up.
Deletion lives on the decision's PAGE only (never the cards): one light
confirm on the desk, and on the trail a stern confirm that names exactly
what is being erased - the sealed answers, the verdict, the stars. Rule
distilled: history may be deleted deliberately, but never edited
accidentally.

**My Decisions** (N3, Aug 2026): a new My Why section - the checklist
before the leap - chosen by name (N3 over Crossroads/Compass/Calls/Forks/
Weighing Room/Turning Points) and by shape from a working mock that went
through one revision: no inner chips, one flowing page with On the desk
first and The trail beneath. Rust hue family (#8a4a22) - distinct from
priority's amethyst and every other chip - with a weighing-scales icon.
The model: the master checklist (why_decision_points, default 11 points
shipped, edited one-per-line via a dashed control visible only in the
room's edit mode) shapes NEW decisions only; each decision freezes its own
{q, a} pairs at creation, so editing the checklist never rewrites history.
A decision opens via a small popup (title + target date) onto its own
overlay page: numbered question cards with debounced-autosave answers and
a progress bar on the desk card. 'I have decided' asks the journaling
question - Thought through or Decided quickly - then seals: status trail,
decided_on stamped, answers frozen, textareas readonly ('(unanswered at
the time)' where blank). Satisfaction (1-5, same-star-clears, its own
caption ladder from 'wrong turn' to 'one of the best calls') is rated only
on the sealed decision's page - the bucket's lesson applied from birth.
Infrastructure grew in the same commit per the standing rule: two new
tables with RLS + range checks (migrate_why_decisions.sql, 19-row check),
EXPORT_TABLES 17 to 19, audit.html manifest + labels to 19, restore.html
+2 rows, note-editor version bumped to 20260818a on all four pages, print
and .md export both carry desk + trail with answered Q&A. Run the audit
after the first backup: the column check proves the new tables arrived.

**The bucket refined by use** (Aug 2026, second pass, mocked working
first): three revisions from Rahul actually using the first build. The add
buttons moved back to the right corner in both rooms - his call, and the
right one: that is where the door lived before the merge, so returning
muscle memory reaches for it (my centring lost to a better argument).
Add-a-dream became a popup in the app's own modal grammar - the dream,
status chips, dreamed-on (prefilled today), optional planned-for, with
Done revealing the lived-on date - and Save inserts then opens the dream's
own page via openDream(newId); the inline dashed card retired with its
handler the same day. The split is deliberate: the popup asks for facts,
the page asks for meaning (the note stays on the page). Stars were half-
built (stamps had them, the page did not - my miss) and the interaction
was wrong: now the stamp's small stars are read-only (hollow and faded
when unrated) so a stamp tap does exactly one thing, and rating lives
ONLY in the golden box on the done dream's page, on its own line beneath
the DONE mark, with a whispered caption per rating (1 'well, it happened'
to 5 'worth every day of the dreaming'), same-star-clears, and the grid
repainting on return so stamp and page always agree. Living dreams carry
no rating box. Print, export, backup, and the rating migration are
unchanged from the first pass.

**The bucket's doors and stars** (Aug 2026): three small builds in one
pass, mocked working first. The Add-a-place button had no stretching CSS
bug - the flaw was placement (justify-content:flex-end stranded the lone
button at the room's far edge after the U2 merge), so it is now centred
under the gold chips. Dreams got the twin: an Add-a-dream button (same
pl-addbtn geometry, teal #2F6F6A vs ocean) that opens a dashed new-dream
card at the head of the grid with Save/Cancel + Enter/Esc; the old
'+ New dream' grid tile retired with its handler the same day - one door
per room, same handle, each room's own hue. Done stamps (and only done -
living dreams never wear stars) carry a lacquered 1-to-5 star box under
the DONE mark; tap to rate, tap the same star to clear (rating -> null).
Data: bucket_items gained a nullable rating column via
migrate_bucket_rating.sql (plain ASCII, idempotent, range-checked 1-5);
select(*) carries it into backups automatically and the audit's
column-completeness check proves it. All four output paths updated
together: screen stars, section print, and the .md export both append
filled/hollow stars after the Done date.

**Explore moves into the Bucket List** (U2, Aug 2026): My Explore List is
no longer a top-level section of My Why - it is the second room of My
Bucket List, behind a gold inner chip pair (Dreams & Doings | Places).
Decided from a WORKING mock built from the app's own harvested CSS and
builders (bkCard, renderPlaces, plHue - which turned out to read the city
list, so scoping it per instance was mandatory), so the choice was made by
feel, not by picture. The merge is UI-only: bucket_items and why_places
stay separate tables - backup, restore, and the audit unchanged. Both
existing UIs survive byte-for-byte inside their rooms (city chips, hue
system, add flows). Print of the bucket section now appends the geography
chapter (grouped by city) after the dreams, because paper has no tabs; the
orphaned places print branch retired the same day. U1 (one long page) lost
to scroll depth; U3 (places as stamps) lost because it demolishes a
working room for a prettier sentence.

**The backup audit** (Aug 2026): a full audit of Backup everything, in two
halves. Static: the app touches exactly 17 tables (grep of every .from()),
EXPORT_TABLES lists the same 17, restore.html restores all 17; _fetchAll
pages at 1000 with a per-table sort map (entries by entry_date,
note_versions by saved_at, wealth_snapshots by on_date, why_journeys by
updated_at, user_prefs/wealth_meta unsorted single-page), retries unsorted
on sort errors, and surfaces failures via alert + export_warnings in the
json; zero localStorage writes exist, so no data lives outside Supabase;
the three files are json (verbatim vault), md (readable book), README.
Live: audit.html is a read-only harness deployed beside the app - it
counts all 17 tables in the live db, then compares a chosen backup json:
per-table row counts, newest-row presence by id, and column completeness
on that newest row, with a PASS / FAIL verdict, daily-log date-range
summary, and drift detection for unknown tables. Its manifest and sort map
are asserted (in the build) to mirror note-editor.js exactly - if
EXPORT_TABLES ever grows, audit.html must grow in the same commit.
Step 0, the security probe (added same week): the harness also knocks on
all 17 tables as a stranger - raw REST with only the public anon key, no
session, deliberately bypassing the signed-in client - and verdicts each
table PROTECTED or EXPOSED. Empty tables prove little, so the probe
cross-references the census when available ("N rows exist, stranger sees
none" is the strongest proof). Privacy stance, recorded: the anon key is
safe to publish only because RLS scopes every table to user_id; audit.html
holds no secrets and uploads nothing (the backup json is read locally);
backup files themselves are the whole life in plaintext and must never be
committed to the repo. Standing sequence: census, probe, backup, verify.
Lesson from the harness's own first run: it shipped against invented
config globals instead of the app's real MYDAY_CONFIG and died on load -
the audit tool failed its own first audit. Even diagnostic pages recon the
bootstrap they join; assumptions are verified against source, never typed
from memory. Standing rule: audit after every backup that matters, and
after any schema change.

**The year-progress block rebalanced** (O2, Aug 2026): Rahul spotted that
after the second polish the 63% stack (13px grid + 1.25rem number + caption,
~90px) outgrew the date column (~80px) beside it. Fix: geometry, not
retreat — the grid and the number now stand side by side (.feat-sym is a
row; pct + caption in .feat-sym-col), dropping the block to ~47px, inside
the row's rhythm, with both arm's-length legibility wins untouched. A 6x2
grid was rejected as calendar-false; shrinking the % was rejected as
giving back a won argument. Lesson: two individually-right growths can
still be jointly wrong — measure the stack, not just the parts.

**The hub's second polish** (Aug 2026, from a Claude Design review): the
review mostly rediscovered what the hub already had (the navy band, gold
remain pill, month grid, and % lived all predate it), so only true deltas
were taken, each argued through an A/B mock: the band deepened to near-ink
(#232f52 to #141d38 — the page's one dark object should anchor like one;
white 16.6:1); the month grid grew to 13px cells and the % to 1.25rem
because the year-spent figure must survive an arm's-length glance; room
cards grew to 200px min-height at 22px radius with larger chips — but the
title stays beside its chip (the bottom-settled title opens a dead zone
with one-line descriptions); the creed left its frosted box (a benediction,
not a widget — rooms are boxes because they are doors); and One Life took
the P24 signature rule, 88x6 centred, in the full rainbow — the biggest
name in the app signed the way every Why is signed. The creed's contrast debt
was settled the same day (F3): Rahul's eye caught the footer reading
wrong; the diagnosis was an inverted hierarchy (the creed at 1.0625rem
introducing its 1.3125rem elaboration) plus the old gradient's washed-out
midsection. Now the creed leads at 1.375rem in deep ink (10.9:1) and the
rainbow line answers at 1rem, rebuilt from the seven pillar solids (worst
stop 3.97 vs the 3.0 large-text floor) - the sentence about the soul's
colours written in the soul's actual colours, rhyming with the dots below.

**The mark on the hub** (M2a→E2, Aug 2026): the prism stands left of the
masthead — tile-free, 58px (46 small screens) — but as a SATELLITE:
absolutely positioned off the text block (right:100%), so the words own
the true page centre. Rahul's eye caught the flaw in plain M2a: centring
icon+gap+text as one unit pushed One Life 36px off the page spine that the
band, creed, dots, and pill all hang from. Below 370px the mark tucks
above the title, centred. Lesson: when a mark joins a centred composition,
the composition's centre must not move. Inlined from
icon.svg with the tile rect stripped at build time; regenerate from the
master, never redraw. The footers (hub and rooms) stay markless by choice.

**The mark** (Aug 2026): a prism — one ink beam enters, seven colours
leave. The theme as physics: living well is what splits one life into all
its colours. Master is `icon.svg` (512 grid, cream tile, ink #16264d, the
seven room hues); everything fits inside r=205 of centre so Android's
circular mask never clips it. Renders: `icon-180.png` (iOS home screen,
repo root) and 192/512 PNGs embedded base64 inside `hub.webmanifest` — the
manifest stays self-contained, zero icon-file dependencies. The hub favicon
is the same SVG inline. Regenerate all three from icon.svg; never edit a
PNG. Noted honestly: the prism-and-spectrum echoes a famous 1973 album
cover; ours is Newton's 1666 diagram — outline triangle, cream ground,
seven named hues — which predates and outlives any album.

Retired Aug 2026: `wisdom.html` and `hub.html` (Wisdom became a native My
Library section; the old hub became `index.html`). The `wisdom` TABLE was
dropped Aug 16 2026 after a four-check verification: equal counts, no missing
titles, byte-identical passages, and live copies newer and larger than the
originals (growth, not loss). A fresh full backup was taken FIRST — the
originals live verbatim in that zip forever. Standard set for any future
table retirement: verify content (not just counts — equal totals can hide a
loss plus a duplicate), compare timestamps to learn which side is truth,
back up while the exporter still knows the table, and only then drop — the
same-day rule (§6) run in reverse. Files are UI, tables are memory, and
backups are memory's memory.

**Stack:** pure HTML, CSS and JavaScript. Supabase for data, Vercel for hosting.
No build step, no framework, no package manager.

**Why no framework.** A framework is a bet that someone else will keep maintaining
it for thirty years. Nobody will. A single HTML file with inline styles and vanilla
JS will open in a browser in 2056; a 2026 build toolchain will not. This is the
most important decision in the project and it should not be revisited without a
very good reason.

---

## 2. Rules that exist because something broke

### 2.1 Every new CSS class carries a prefix

`bk-` bucket, `pl-` places, `mt-` mantra, `pr-` priority, `p-` person page,
`rm-` roadmap, `rmx-` roadmap matrix, `mo-` moments.

**Why.** Six collisions have happened in this file: `.pin`, `.sticky`, `#cardFav`,
`.lib-count`, `.c-ic svg`, and `.rule`. The last one is the clearest lesson —
`.rule` already meant *the gold rule under the roadmap number*, and reusing it for
a divider would have silently restyled it. Nobody would have noticed for weeks.

Assume every short, obvious class name is already taken somewhere in a 5,000-line
file. It usually is.

### 2.2 Scope every search to the thing you mean

When editing, never match on a bare string that could appear in both CSS and
markup. `data-sec="priority"` matched a CSS rule before it matched the nav strip,
and sliced the wrong region of the file.

Anchor to the containing block first, then search within it.

### 2.3 Assert exact counts before replacing

Build edits use a helper that refuses to run unless the anchor appears exactly the
expected number of times:

```python
def rep(h, old, new, n=1):
    assert h.count(old) == n, ('COUNT', h.count(old), old[:70])
    return h.replace(old, new)
```

**Why.** This has caught: a `.rule` collision, an anchor that appeared three times
when one was assumed, an anchor changed by an earlier edit, and several one-character
mismatches (`gap:11px` versus `gap:12px`). Every one of those would have been a
silent bug. **An edit that fails loudly is worth ten that succeed quietly.**

### 2.4 Verify before shipping

Every build run ends with:

- `node --check` on the extracted `<script>` contents
- `<div>` / `</div>` balance
- `<section>` / `</section>` balance
- no dangling `el('id')` references to elements that do not exist
- the specific assertions for whatever was just built

Then copy to `/mnt/user-data/outputs/` and present.

### 2.5 Measure contrast, never judge it by eye

**Floor: 4.5:1** for any text, including 8px eyebrows and chips.

Failures caught this way, every one of which looked fine on screen:

- terracotta mantra chip, selected: **4.28**
- white on the pillar rainbow mid-tones: yellow **2.16**, orange 3.33, green 3.83
- Q3 amber on its own 12% tint: **4.04**
- Active Circle accent on its own wash: **3.96**
- softened Q3 on the cream page: **4.36**

When a colour fails, derive the fix by search rather than guessing a hex:

```python
k = 1.0
while ratio(candidate, ground) < 4.6 and k > 0.3:
    k -= 0.02
    candidate = darken(colour, k)
```

### 2.6 Colours must be spaced in hue, not only in contrast

The six My Why chips sit at hues 42, 65, 175, 211, 257, 345 — closest pair 23°
apart. Two colours can both pass contrast and still be indistinguishable from each
other. Check the gap to every existing colour, not just to the background.

---

### 2.7 Reuse a calculation; never write a second one

**When a calculation already exists, call it. Do not write your own version.**
Two implementations of the same idea will always drift, and the newer one is
usually the naive one.

**What this cost.** The Year card counts nights away from home using
`_isAwayFromHome(value, modalKey)`, which normalises the address (trim,
lowercase, truncate to 64) and treats each year's most-frequent address as home
even when it was never registered. Adding the same figure to the Almanac, a
fresh version was written that did neither — so any year lived at a different
address, or with the address typed slightly differently, counted **every night
as travel**. The Year card was right and the Almanac was wrong, on the same data,
in the same file.

The same applies to output paths. `pParse`, `priFmt`, `moShow_`, `clTagKey`,
`PRI_OUT` and `rhythmOf` each exist once and are called from the screen, the
print builder, the `.md` export and the zip export. Where that discipline
slipped, sections went missing silently — see §8.

**Before writing any helper, search the file for one that already does it.**
A shared function that is slightly awkward to call is always better than two
functions that agree today.

### 2.8 Page geometry is shared across rooms

Every room uses the same page frame: body `padding:26px 18px 70px`, content
capped at `920px`, at every screen size. The header's italic line is
`rgba(255,255,255,0.7)` in every room.

**Never add a per-room media query that changes the page padding.** My Wealth
carried `16px 12px 60px` below 520px for weeks — its cards sat visibly wider
and higher than every other room on a phone, and nothing flagged it until the
rooms were compared side by side. Per-room font-size tweaks inside a media
query are fine; the page frame is not the room's to change.

---

## 3. How work gets done

**Mock first, always.** Static HTML with labelled options at real phone width,
before any code. Rahul picks by code — "B5", "N1 with moments first", "S3". Nothing
is built from a description alone; the mock is the specification.

**Show the honest case in mocks.** If a section is usually empty, mock it empty.
The person-page matrix looks fine with four full quadrants and wrong with one — so
the mock keeps Q4 empty. **A mock that flatters the design is worse than no mock.**

**Show it twice.** Rich and sparse. Desktop and phone. The sparse state is what
most pages will look like for most of thirty years.

**Reverting is normal.** F2 typography, the pin board, the sticky notes, the fading
quadrants — all built, all reverted after seeing them in practice. That is the
process working, not failing.

**Say when a change is wrong.** A matrix on a person's page asks you to sort your
mother into "not thinking, for now". Flag it, mock the alternatives, then build
whatever is chosen.

---

## 4. Design decisions already made

### 4.1 Type

| Face | Used for |
|---|---|
| Fraunces | headings and serif display in most rooms |
| Newsreader | the person page — names and long writing |
| IBM Plex Sans | body text and UI |
| IBM Plex Mono | eyebrows, labels, dates, counts |
| Caveat | handwriting accents |

**All font sizes are in `rem`** in all seven files, with `html { font-size:100% }` anchoring the scale.
This means the reader's own text-size setting is honoured. Borders, radii, padding
and shadows stay in `px` — they are physical measurements, not text, and should not
scale.

### 4.2 Colour

**My Why chips** — Pillars `#8a6f2f` · Circle `#98455a` · Priority `#5b4a86` ·
Mantra `#63682f` · Bucket `#2F6F6A` · Explore `#2c5f96`.

**My Wealth** (Aug 2026 warm recolour) — the page ground stays the app-wide
blue (`#eef2f8`, gradient `#fbfcfe → #e9eef6`, same as My Why), so walking
between rooms feels like one building; the warmth lives inside the cards only.
Warm-white cards `#fefdf8`, coffee-dark crown and decisions card
`#2a2519 → #3b3322`, navy header `#22315e → #121d3d`, gold `#ebd590`.
Accents as text: Mutual funds `#6c7641` · UCITS ETFs `#916b37` · Direct
equity `#8f4f40`. Bars keep the brighter decorative tones `#8d9858` /
`#bd9153` / `#b1725f` — decorative only, never as text: the text versions are
darkened to clear the 4.5 floor. Page-level chrome (footer icon buttons, auth,
loading) uses the blue-room greys, matching every other room.

**The rainbow** (pillar medallions) carries a light tone, a deep tone, an ink and a
`solid` shade. The `solid` exists because the mid-tones cannot carry white text —
use it for anything filled.

**My Circle bands** — Close `#35786f` · Confidants `#3a5b9c` · Active Circle
`#8a6f43` · Community `#6d5474` · Wider World `#5f6b85`. Two of these cannot carry
their own accent on their own wash, so the chip ink is set per band.

**The person page has its own palette** — sage and cream, `#EFEEE9` ground,
`#2F4B3F` deep. This is deliberate: a person is not a ledger entry. It is the one
place the app breaks its own visual language.

### 4.3 The three matrices

Same grid, three vocabularies, and they must not be merged:

| Room | Axes | Q1 · Q2 · Q3 · Q4 |
|---|---|---|
| My Priority | urgent / important | Do · Decide · Delegate · Delete |
| Roadmap | sooner / active | Current priority · Building toward · Long game · Not thinking, for now |
| Person page | sooner / active | Current priority · Next in line · Long game · Not thinking, for now |

**Why they differ.** My Priority sorts tasks by urgency. The roadmap sorts targets
by horizon. A person's page sorts intentions. Same shape, different questions.

### 4.4 Closing something, everywhere

Four doors: **✓ Done · → Delegated · × Cancelled · 🗑 Remove**.

Remove deletes outright with a warning; the other three keep a dated record with a
reason. The archive folds by year, current year open.

**Why four.** A task you decided against is not the same as a task you finished,
and in ten years the difference is the interesting part. Remove exists for mistakes
only.

### 4.5 Emptiness

**An empty section shows its heading and its button. Nothing else.**

No "nothing recorded yet", no reassurance, no placeholder rows. The heading says
the section exists; the button says how to fill it. Anything more is a line you
will read a thousand times.

The header uses **an em dash** for no data — the convention printed tables have used
for centuries. Silent, never wrong, never dated.

**Exception:** the long note keeps its placeholder, because a blank writing surface
gives no clue what to write.

### 4.6 Before I spend (the decision matrix in My Wealth)

A standalone section, deliberately not wired to the daily log — the daily
summaries were working and earned the right not to be touched.

**Always open, below the holdings.** It began life behind a header button and
the button was removed: a pause tool you must summon is a pause tool you stop
summoning. The page now reads top to bottom as the money kept, then the money
asking to leave.

**The lifecycle.** An item enters through one honest question (categories live
in `DC_CATS` only — §8) and takes one of three fates: parked for review
(30 days by default — the wait is the mechanism), planned with a date worth
waiting for, or let go. Bought closes the loop. The let-go record is the
point: a green number that grows for thirty years.

**Delete lives in the status dropdown** as “Delete — no record kept”,
this feature's version of §4.4's Remove: for mistakes only, one confirm,
nothing kept. The temptation it must survive is deleting let-go items that
were later bought anyway — the archive is only as honest as what stays in it.

**The archive folds by year** (§4.4): current year open, each past year one
bar with its count and let-go total, rows one tap away, nothing pruned (§5).

**The look.** The dark chamber shares the crown's gradient so the two dark
cards bracket the page. Typing fields are warm-white paper slips with dark
writing — on a dark card a dark field is invisible — and every field label
is a gold pill, the band's own colour carried down through the form and into
the edit popup.

### 4.7 The pillar passbook (My Why, Aug 2026)

Each why's four-quadrant time matrix became a **passbook**: a standing block
and a dated ledger. Not *when will I act* but *where I am heading, and what I
actually did*.

**The standing block** holds two renamable lists — starter names “Now” and
“Lineups”, two-three items each works best — with a “since Month Year” on
the first. **Every why names its own sections** (Parents may speak of rituals
and dreams, Health of habits and milestones); renaming never touches data.
**Items are individual rows**, each with a tap-circle in the pillar's solid.
**Completing is the only bridge to the trail**: tap the circle (or Complete in
the item popup) and the item leaves the list and lands in the trail as ✓,
dated that month, on its own. The item popup's other doors are edit-and-save
and “Delete — no record kept” (§4.4's Remove). Any change to the Now list
— add, complete, delete — refreshes its “since”. **One door for
everything: + Add Journey**, up top in the pillar's solid (solid carries
white), serves all three places — its popup asks where (Now, Lineups, or The
trail, the first two wearing the why's own heading names) and the month field
appears only for the trail. Editing a trail entry never moves it between
places. **Rename pencils show only in the roadmap's existing Edit mode**
(rm-editing) — reading mode is circles, items, and the one button, nothing
else. There is deliberately no
automatic changed-course logging: with explicit doors, a direction that ends
is either completed (recorded) or deleted (not); anything worth narrating goes
into the trail in the person's own words.

**The ledger** is task-first, then Month Year; every new entry is a ✓.
The note kind is retired from the interface — legacy migrated notes
(“Parked:…”, delegations) keep their quiet · read-only, and editing one
never changes its kind. Current year flat, past years folded (§4.4, reusing
pr-yr), counted “N · M ✓”. Nothing pruned (§5). The standing block and
the trail carry no buttons of their own; old records enter through the one
door with their true month, and the present writes itself, one completed
circle at a time. **Completing always asks for the month** — things are
often finished before they are marked, and a trail that silently stamps
“now” lies a little every time.

**Journey pages** (Aug 2026): every trail entry can open into its own page,
laid out at the shared room width (§2.8) as a card on the room's blue
ground. The header is the pillar's **soft tint with ink text** and a thin
solid rule — the same clothing the pillar pages wear; never a loud
gradient. The body is rich text written with the app's own **NoteEditor**
(the pillar-essay editor: one toolbar, one sanitiser, one language for all
writing), stored as sanitised HTML in why_journeys; legacy plain-text bodies
render fine because toHtml converts them. Tapping a row opens the page; the
entry popup moved one tap deeper (the ✎ in the page header, which also
deletes — the page goes with the entry, and the confirm says so). Storied
rows wear a quiet ¶ in the trail and in print, md, and export; the room
zip echoes each story via xRich_ and files it standalone as .md through
NoteEditor.toMarkdown.

**The trail runs flat** (Aug 2026): newest first, no year folding — at 4–5
entries a year, furniture would outweigh content. The folding can return in
an afternoon if a year ever grows heavy; entries carry full dates either
way. Dates wear mono #5A6478 at weight 600 (5.95:1) — subtle but present.
Empty Now/Lineups are omitted on screen AND in print, md, and the room
export: paper never claims a heading the screen doesn't show (an agreed
exception to §4.5's honest-empty dashes — in the passbook, absence IS the
honest state, and the one door keeps both places reachable).

**Optional date ranges** (R2): an entry may carry an end month, `m2`, beside
its start `m`. The "+ until…" link in the completion popup and the Add
Journey / edit popup reveals the field; backwards ranges are refused at
save. Singles keep full month names; ranges compress to one line ("Mar 2025
– Aug 2026", ppShort_). A ranged entry sorts by its END (ppKey_ = m2||m):
it joins the story where it concluded. ppFrom_'s log normaliser must carry
m2 through explicitly — the norm() trap repeats at every level: any field
not named in a rebuild map is silently deleted on the next reload.

**The signature** (P24, Aug 2026): a marked name in the pillar's own colour
is the mark of My Why. The pillar page's name (rm-num, weight 700) wears a
highlighter sweep — the pillar's solid at 30% behind the lower half of the
letters — with an 88x6 rule in the same solid beneath: highlight says the
name is alive, the rule anchors it like a signature line. The journey page's
story title wears the same sweep on its tinted header. The sweep is pure
decoration behind ink text (never colour-as-text): worst measured pairs
across all seven hues are 12.04 (name on page) and 6.45 (title on tint),
gated in the build before writing. Sweeps use box-decoration-break:clone so
wrapped lines each carry their mark; hues wire per pillar via --rm-sw /
--rm-sol / --pgsw from hueA_(solid, 0.30).

**Items have identities from birth** (Aug 2026): pp.now / pp.toward hold
{id, t} objects, never bare strings — the normaliser converts legacy strings
on load and flags one save so ids persist (_migrated, deleted before save).
Completion carries the id across into the trail, so **a story page follows
its item through life**: written as a Now, still attached as a ✓. Tapping
any row — Now, Lineups, or trail — opens its page; the chip wears the
pillar's NAME (p.num) and the item's status; the ✎ routes to the item or
entry popup by kind; deleting an item deletes its page and says so.

**How a room signs off** (X3, Aug 2026): every room except My Day ends the
same way — a compact hairline pill of that room's own verbs (icon + word at
caption size; rooms without a verb simply have no segment for it), then the
soul dots (16px, live pillars via the shared fetch pattern, each a ?rm= door
to its roadmap; My Why renders them from its local pillars and opens the
roadmap directly), then the colophon line. The hub keeps its own ending —
it already closes with the soul line and full-size dots, and a signature
repeated too often becomes wallpaper. Sign out always leans red on hover.

**The spine reaches the hub** (H1, Aug 2026): under the footer's soul line,
index.html fetches the real pillars (ids and names only) and draws the
rainbow in the user's true order, hues, and count — RAINBOW and hueFor are
copied verbatim from why.html at build time, never re-invented. Tapping a
dot opens why.html?rm=<id>; why.html reads the parameter after pillars load
and opens that roadmap on arrival. The ?rm= deep link now exists for any
future pointer (bookmarks, other rooms). Under the line that says each
colour completes your soul sit the actual colours, not a stock rainbow.

**The spine rides everywhere** (W1, Aug 2026): the rainbow dot-row lives
directly under the section chips on the main page (one fixed home, every
section — a landmark that moves is half a landmark), and under the bar inside
every pillar page. Journey/entry pages carry no spine (removed Aug 2026): a
page for reading and writing one thing is a destination, not a crossroads —
the named back button already says where you are. One builder
(whyDots_) renders all three from the live pillars in order; the Why you are
standing on wears a ring (.pchip.here). Jumps are guarded: rmDirty asks
before leaving an edited roadmap, an open story writer is guarded by the page's own back button.

**Free movement** (Aug 2026): the item popup carries Where chips (Now /
Lineups / The trail ✓, wearing renamed headings, current place selected);
Save moves the item, id and story intact. Choosing the trail routes through
the month-ask — nothing enters the record undated — and the old Complete
button retired into that chip. The entry popup carries the same chips as the
road BACK: a trail entry can return to the living lists, its month retiring,
its id and page remaining. An open page's chip follows every crossing.
Reordering: ▲▼ per row, visible only in the roadmap's Edit mode (the
rename-pencil pattern), with the wealth room's at-the-edge toasts. The trail
itself never reorders — its order is time's.

**The passbook's colour grammar**: Now/Lineups headings are full-fill
seal-gold pills (#f4c430 / #4a3410, 7.14) — gold marks the living lists;
every row's text wears the pillar's sweep at 30% (worst 7.47 across all
hues and grounds) — the pillar's hue marks every line of this Why; and the
heavyweight swept names (pillar + story titles) rank above both. Row sweeps
live on inner spans (.pp-itxt / .pp-wt) inside the flex shells so the mark
hugs the words, not the row.

**Each page carries its own three output paths** (copy / download .md /
print, as header icons beside the ✎) so a story can be handed over
without handing over the app. **Writing happens on the page itself, never
in a box** (Aug 2026): Edit keeps the story in place with reading
typography (the writer wears .pp-rd), the toolbar sits above a hairline,
and the only cues are the toolbar and a caret in the pillar's solid — the
pillar-essay feeling. Hue vars (--pgt/--pgs/--pgi) are set on the page ROOT
so header and caret both inherit. The why-name eyebrow is a **chip: white on the
pillar's solid** — solid carrying white is what solid exists for. It first
shipped as solid-coloured text on the tint (≈4.1), the exact
decoration-as-text trap this very section warns about; the rule catches its
own author too.

**Full-screen layers in why.html have a stacking ladder**: rmw 500, person
window 520, journey page 560, modal overlays 900. A new layer must take a
rung on this ladder, not a guessed number — the journey page first shipped
at 260 and opened invisibly underneath the roadmap window it was tapped
from; no verification suite catches a layer hidden below the floor.

**Journey storage rule**: bodies live in their own table, `why_journeys`
(one row per page, unique on user_id + entry_id), and NEVER in the roadmap
JSON — that blob is rewritten on every circle-tap, and thirty years of
essays inside it would make each tap slower and riskier every year. Page ids
load per pillar (one light query on open); a body loads only when its page
does. `why_journeys` joined `EXPORT_TABLES` (18) and the restore list on the
day it was born (§6). The room's zip export is the complete archive: each
story is echoed under its trail line in the book AND written as a standalone
.md in `why-journeys/` (the wisdom-library pattern); the quick per-pillar
print/copy stay lines-only with the ¶ — the page is the story's home.

**Colour**: each why wears its own RAINBOW hue — ink for all text, solid for
decoration only (borders, bullets); solid fails the 4.5 floor as text on the
tints, ink clears 9.4–13.8 on all seven. Tint = lt blended 26% into white.

**Data**: rides `why_pillars.roadmap` JSON as `pp` — no new table, no backup
change. `rmParse.norm()` strips unknown keys, so `pp` is carried through
explicitly; forgetting that would silently drop the passbook on every read.
**The old `targets` array is never rewritten**: `ppFrom_` reads it once when
`pp` is absent (open q1 → now, q2+q3 → toward, open q4 → “Parked” notes,
closed → dated entries), so the migration is fully reversible and the
quadrants remain in every backup. The long-view essay below is untouched.

---

## 5. Things that will grow without limit

Most sections have a natural ceiling — four quadrants, five bands, a handful of
moments. Three do not:

**The long note.** Could be forty paragraphs by 2056. It gets full width at a
**660px measure** (about 70 characters) and lives below the structured sections so
it can grow without touching the layout.

**Recent conversation.** A weekly call is 52 records a year, 1,500 over thirty
years. Currently a plain list, which is fine while entries are selective. When it
starts feeling heavy, the answer is **not** paging: keep recent entries in full and
collapse older years into counts. A line reading "Sunday, as always" from 2029 is
worth nothing alone and a great deal in aggregate.

**Never prune the data, whatever the display shows.** The aggregate view only works
if nothing was thrown away.

---

## 6. Backup — the part that actually matters

> **ND-185 (17 Dec 2026): superseded.** There is now ONE list, in `tables.js`. To add a table: write its SQL, add one line to `tables.js`, take a backup and confirm the table appears in it, then run `audit.html`. The text below is kept as the history of why.

Two lists must contain **exactly the same table names**:

- `EXPORT_TABLES` in `note-editor.js`
- `TABLES` in `restore.html`

Currently thirteen: `entries`, `user_prefs`, `bookmarks`, `iw_entries`, `wip_notes`,
`why_pillars`, `why_mantras`, `why_circle`, `why_priority`, `bucket_items`,
`why_places`, `wisdom`, `note_versions`.

**Adding a table without adding it to both lists means that data sits outside every
backup ever taken, silently.** This happened: `bucket_items`, `why_places` and
`why_priority` were missing from both for weeks. Nothing warned about it.

**When adding a table, in order:**

1. Write the migration in `migrate_catchup.sql` — `if not exists`, RLS enabled, own-rows policy
2. Add it to `EXPORT_TABLES`
3. Add it to `TABLES` in `restore.html`
4. Take a backup and confirm the new table appears in it

**Test a restore occasionally.** A backup you have never restored is a hope, not a
backup.

### 6.1 Four ways a backup has silently failed

All four were found on one evening in August 2026, by checking rather than trusting.
Every one produced a backup that looked perfectly healthy.

**1 · Tables missing from the lists.** `bucket_items`, `why_places` and
`why_priority` were in neither list for weeks. Nothing warned. See the procedure
above.

**2 · Supabase caps a plain `select()` at 1000 rows.** The database held 2,761
daily entries; the backup contained exactly 1,000 and said nothing. A round number
in a row count is a warning sign, not a coincidence.

The export now pages with `.range(from, from + 999)` until a short block returns.
**This applies to every table**, and will bite again the first time another table
crosses 1,000 rows — `note_versions` is at 109 and grows with every edit.

*How to check:* run `select count(*) from public.<table>;` in Supabase and compare
it against the count `restore.html` reports. They must match.

**3 · Not every table has `created_at`.** Adding `ORDER BY created_at` to the
paging broke `user_prefs` and `note_versions`, exporting **zero rows** from both.
The sort column is now chosen per table, and a rejected sort falls back to an
unsorted fetch rather than losing the table. **Never let a sorting preference cost
you data.**

**4 · A shared script with no `?v=` never updates.** `note-editor.js` was loaded
unversioned by all four pages, so a fixed file could sit on GitHub while every
browser kept running the old one. A fix can look deployed and not be.

**Every `<script src>` for a shared file carries a version parameter.**

**The lesson common to all four:** the backup reported success in each case.
Only counting rows against the database found them.

---

## 7. Migrations

`migrate_catchup.sql` is **idempotent** — safe to run any number of times. Every
statement is `if not exists`, or drops a policy before recreating it.

It ends with a query listing the tables the backup expects. **It should return 17
rows.** A missing row means data is not being backed up.

Never write a migration that cannot be run twice. You will lose track of what has
run, and a migration you are afraid to re-run is a migration you will not run.

---

### 7.1 SQL is plain ASCII with sparse comments

**No em dashes, no box-drawing rules, no decorative comment headers.** Write the
statements and little else.

**Why.** A migration written in the prose style of this document failed twice in
one session. A header line reading `-- MY LIBRARY — Wisdom becomes...` lost its
`--` somewhere between here and the SQL editor, so Postgres read `MY LIBRARY` and
went looking for a table called `My`. It also tripped Supabase's RLS linter into
warning about a table of that name. Removing every comment and every non-ASCII
character fixed both at once.

The style that reads well in a document is not the style that survives being
copied into a query editor.

## 8. Working practices

**Files:** working copies in `/home/claude/myday/`, deliverables copied to
`/mnt/user-data/outputs/` and presented.

**Deployment:** push to `swamoney/myday` (the GitHub repo; the name is infrastructure, not branding), bump `?v=` on changed assets. Without the
bump the browser serves stale CSS and the change appears not to have happened.

**A section in My Library is defined in four places** and they must agree: the
chip markup in `favSeg`, the option in the `fSection` dropdown, the entry in
`SECTIONS`, and the colour variables in the chip's own CSS. Adding Wisdom needed
all four; missing the chip made the section unreachable, and missing the dropdown
option made every wisdom-only field invisible. The first two now check themselves
on load and warn in the console when they diverge.

**The decision matrix's categories are defined once**, in `DC_CATS` in
`wealth.html`. The question buttons, the chips, the verdicts, the edit
dropdown, the print body and the `.md` export all read from it. Never restate
a category, its colour or its wording anywhere else.

**There are four output paths, and they are separate code.** The screen, the
print builder, the person `.md` export and the zip export each render the same
data independently. Changing one does **not** change the others.

This has caused four bugs: print missing the matrix and ledger; the roadmap print
missing its targets; the zip export reading `c.why_html`, a field that no longer
existed, so every person exported as a name with nothing under it; and the person
`.md` missing last spoke, the matrix, the ledger, conversations, tag and rhythm.

**When a section is added or renamed, update all four.** They share helpers where
possible (§2.7); where they cannot, they must be changed together in one edit.

**Build scripts live in `/tmp/`** and are throwaway. The output is the deliverable,
not the script.

---

## 9. Open questions

- Should My Circle and My Priority become their own hub rooms? They are the most
  used and live in a room designed for reflection. Advice: use it for a month, then
  decide from experience.
- Should the roadmap and My Priority adopt the person page's softened palette, or
  stay full-strength on their blue-white ground?
- Recent conversation will need the aggregate view eventually. Not yet.
- `restore.html` writes with upsert on id, so a restore adds and updates but never
  deletes. Verify that still holds if the restore logic is ever rewritten.

---

## 10. The test for any future change

> Will this still make sense to me in 2056, when I have forgotten why I built it?

If the answer needs a paragraph of explanation, the design is wrong. If it needs a
framework, a build step or a third-party service, it will not survive. If it makes
an empty page feel like a reproach, it is unkind, and this app is meant to be lived
with rather than obeyed.
