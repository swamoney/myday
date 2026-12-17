# New My Day · Document 3 of 3 · The spec

**Approved by Rahul on 17 Dec 2026 ("rules are good"), with every pick accepted.**

Stage 0 document. Nothing is built. This writes down what was locked in the mock, so the real build follows a text.

**Picture reference:** `MyDay2-prototype-254-not-entered-wording.html`. Where this text and that file disagree, tell me; one of them is wrong. That file is kept until the build is finished and then deleted with the other mock files.

**Codes:** each rule has a code starting `ND-` (New Day). I checked DESIGN.md: no code there starts with `ND-`, so none clashes. On your approval this document becomes a new section of DESIGN.md.

**How to read it:** you do not need to check every line. Section 1 (what counts as what) matters most. Section 12 records what was decided on approval; section 13 lists the two items still open. The rest is for reference when a question comes up.

---

## 1. What counts as what (the rules that decide every number)

| Code | Rule |
|---|---|
| ND-1 | Six groups: **Invest, Spend, Home, Office, People, Track.** Order on screen: Invest, Spend, Home, Office, People, Track. |
| ND-2 | **Expenses** = Spend + Home + Office. Nothing else. |
| ND-3 | **Investments** = Invest lines except Redemption. **Taken out** = Redemption. **Net invested** = Investments minus Taken out. |
| ND-4 | **People** (Given, Lent, Got back) is shown apart and never counted in Expenses. |
| ND-5 | **Track** (Card bill, GST payment) is tracked only and never counted in Expenses. |
| ND-6 | A card spend counts on the day it was spent, under its own type. The card bill payment is Track. |
| ND-7 | An office bill that includes GST is entered as the full amount paid. |
| ND-8 | The group decides how a line counts, not the type's name. A new type can be added in any group. |
| ND-9 | Ten budget lines: P0 Office, P1 Home, P2 Food, P3 Health, P4 Daily transport, P5 Lifestyle, P6 Hotel + Travel, Insurance, Miscellaneous, Taxes. Budget codes (P0, P1…) are not shown on Today. |
| ND-10 | A month's budget = the repeating items due that month + one flexible amount per budget line. Past months never change on their own when an item or amount is edited later. |
| ND-11 | A bill higher than its usual amount shows as "over". |
| ND-12 | A refund enters only through the bank or card check, with your yes each time, as a minus line of the same type, in the month the money comes back. Cashback reduces Expenses. |
| ND-13 | Bank charges and card fees are added only by the check, under Spend · Miscellaneous. |
| ND-14 | A week is fixed, Monday to Sunday. In Week, repeating items paid that week are listed apart and counted in the month, not in the week's Expenses. |
| ND-15 | Each amount is its own line. Typing `500+1000` saves two lines. |
| ND-16 | Away night: the night's address is not one of your home addresses on that date. No-sleep night: the first slot has text and it does not contain "sleep". Both as in the old page. |
| ND-17 | Satisfaction is a percent, 0 to 100, with its word. It lives inside Night stay. |
| ND-18 | The words on screen are **Expenses** and **Investments**, everywhere, including exports. Also: "Satisfaction", "taken out" (the type stays "Redemption"), "Net invested", "missed", "Axis card". |

---

## 2. The frame

| Code | Rule |
|---|---|
| ND-20 | Phone first. Desktop shows the phone column. |
| ND-21 | Frozen navy band at the top: Hub button, title "My Day" centred, Search at the right. Under it three tabs with icons: **Today, Summaries, Export.** |
| ND-22 | Under the tabs, one more row in the same band. On Today: **Money · Hours · Night stay**, each with its symbol (rupee, clock, moon). On Summaries: Week · Month · Year · Fin. year · Trends. |
| ND-23 | The Today row: gold underline on the card you are on, following the scroll; no underline when all three cards are folded. A small dot on the symbol: gold = started, green = done, none = not done. Tap a name to open that card and jump to it. |
| ND-24 | Once the date card (or the period bar in Summaries) scrolls out of view, the title "My Day" becomes the date: a small gold label (Today, Yesterday, "7 days ago", Week, Month, Year, Fin. year) over the date in plain white. Year reads "Jan – Dec 2026"; Fin. year reads "Apr 2026 – Mar 2027". Tapping it returns to the top. |
| ND-25 | While you are typing in a box on Today, the Today / Summaries / Export row hides, and returns when you leave the box. |
| ND-26 | While any pop-up is open, the whole top band is dimmed and locked. |
| ND-27 | Look: navy header, soft white cards on a pale blue ground, gold as the only accent. Type and colours as DESIGN.md 4.1 and 4.2. |
| ND-28 | No text under 12px. Tap targets at least 40px. Known exceptions, accepted: chart letters, calendar cell figures (11px); month calendar cells at 360 wide (39px); the "Edit types" link; the satisfaction slider. |

---

## 3. Today

| Code | Rule |
|---|---|
| ND-30 | One page. Date card at the top, then three cards: **Money open, Hours and Night stay folded.** Each new day opens this way. |
| ND-31 | Date card: the date, a line under it (Today, Yesterday, "N days ago"), and arrows for the day before and after. The arrow forward stops at today. |
| ND-32 | On any day that is not today: the date card turns amber, and a **"Back to today"** pill appears under the date. |
| ND-33 | Card headings: centred name in the heading typeface with the section's symbol, the status centred under it, in a band of the card's own tint (rose Money, amber Hours, violet Night stay). Status mark at the left, fold arrow at the right. Folded and open cards carry the same heading. |
| ND-34 | Money status: lines entered, or "Nothing today" when the tick is on, or "Not done"; then "N due today" and "N missed" when they apply. On a past day, "N were due". |
| ND-35 | Money turns green only when it has a line or the tick, **and** today's due items are confirmed or skipped. Until then it is gold. Missed items from older days do not block green. |
| ND-36 | Hours status: "N of 6 slots", in both folded and open states. Night stay status: Done or Not done. |
| ND-37 | No reminder pop-up when moving between sections. No status strip in the page; the top band carries it (ND-22). |
| ND-38 | A day counts as done only when all three parts are filled. |

### Money

| Code | Rule |
|---|---|
| ND-40 | Order of entry: group, then type, then amount. A note is optional and sits under the amount. |
| ND-41 | Groups are listed one under another, all closed to start. "Due today" comes first, as a line that opens on tap. Only one thing is open at a time; opening one closes the other. |
| ND-42 | Types are small chips as wide as their words. After a type is picked the chips fold away, and return after Add. |
| ND-43 | Today's Money is the entry form. A past day's Money is a ledger with two headings, Investments and Expenses, their totals, and "Show all fields (to add or fix)". |
| ND-44 | Entries show inside their own group, and again in a small quiet whole-day list at the bottom. |
| ND-45 | "No money moved today" is a tick-box row, in colours unlike any group. |
| ND-46 | "Paid by": one chip per bank account and card, plus Cash. Many accounts and many cards are supported. |
| ND-47 | People: Given, Lent, Got back. A person is required; the list can be added to, renamed and merged. A name alone never decides the group. |
| ND-48 | **Edit types:** a small grey pencil and the words "Edit types" on the open group's row. It shows the types read-only, each with a small edit button that opens a pop-up. Repeating types are listed first, with the repeat symbol. "Move" and "Remove" come last in the pop-up, quietly. Every edit pop-up has a quiet "Done". People is edited the same way as every other group. Leaving Money closes Edit types. |
| ND-49 | Adding a type: the name shows live in a new chip as it is typed. For Spend, the budget is picked next, and "Add" appears only on the one confirmation line after it. A repeating type waits for its day in the same way. |
| ND-50 | Removing a type: one "Remove" link, then a pop-up that says plainly whether it will be deleted (never used) or hidden (used before). A hidden type is shown struck through in Edit types. Stopping a repeating item always asks first. |
| ND-51 | Removed: the Refund button; the progress line ("0 of 3 done"); budget codes on Today. |

### Repeating items

| Code | Rule |
|---|---|
| ND-55 | The word is **Repeat**. Choices: No, Weekday (Mon–Fri), Week, Month, Quarter, Year. Available in every group, People included. |
| ND-56 | An item due today appears under "Due today" with its usual amount filled; you tick to confirm, changing the amount if needed. Items whose amount changes every month come with an empty box. |
| ND-57 | An unconfirmed item does not vanish at month end; it carries on as "missed" until confirmed or skipped. |
| ND-58 | Missed weekdays show as one row with "Add all". A missed item is saved on its own due date when ticked. "Skip today" covers a market holiday. |
| ND-59 | A small symbol with a count in the Money heading shows how many items wait; tapping it opens the list. |
| ND-60 | After picking a repeating type and typing an amount, one quiet line says "Counts as this month's payment · change". |
| ND-61 | Insurance is one budget line in Spend, with its types (Health, Car, Term life, Home, Office), usually yearly. |

### Hours

| Code | Rule |
|---|---|
| ND-65 | Six slots: 12–3 am · 3–8 am · 8 am–12 · 12–4 pm · 4–8 pm · 8 pm–12. One format everywhere. |
| ND-66 | The day is a vertical line with one mark per slot, each a time-of-day symbol. A short gold bar sits under each time label. |
| ND-67 | The whole slot card is the writing box, full width. Enter makes a new line. A very small "Next slot" link sits at the right corner. Recent-phrase chips are kept. |
| ND-68 | The "Slept through the night" line is quiet. |

### Night stay

| Code | Rule |
|---|---|
| ND-70 | Laid out like the original: City, Property, Stayed with, then "How was the day" (satisfaction). Navy and gold look; a short gold bar under each sub-heading. |
| ND-71 | City is chips from your history. Property is typed by you (so a room number can be added); it is not a chip. Stayed with is chips: "alone" fixed, the rest from history, six most used shown. |
| ND-72 | "Same as yesterday" is the first button and is the only one that fills Stayed with. |
| ND-73 | Once everything is filled, the section turns into a stay card. A past night shows only that card, with a small edit symbol. "Away night" is one quiet line. |
| ND-74 | Home addresses are managed in a pop-up, each with the date it began, so a move keeps old nights right. |

---

## 4. Summaries, all tabs

| Code | Rule |
|---|---|
| ND-80 | Summaries opens on **Week**, the first time in a visit, and every tab starts on the current period. After that it remembers the tab you were on. |
| ND-81 | Look: as the original summaries page, roomy, with folded cards; several may be open at once. Each tab remembers what is open. |
| ND-82 | Open by default. Week: Cash flow, Day-wise summary. Month: Cash flow, Expenses & satisfaction day by day. Year: Cash flow, Month by month. Fin. year: Tax year snapshot, Cash flow, Month by month. Trends: Then and now, All years, What changes how you feel, Records. |
| ND-83 | "In short" at the top: Expenses and Investments as two headlines, other figures in a slim row. A running period is compared with the same days of the period before. |
| ND-84 | The period bar: tap the name to pick a period; a faint "Back to this month" pill (and its equals on other tabs). |
| ND-85 | A day anywhere opens a pop-up: Money, Hours, Night stay, each a heading that opens. Money says "not entered" / "Nothing entered yet" unless the tick is on, then "no money moved". Hours says "left blank", "N of 6 slots", or "six slots". Night stay says "Not logged" until filled. **"Open this day to add or fix"** goes to that day on Today. |
| ND-86 | The "not yet checked with the bank" notice appears in Summaries only: a symbol by Search, opening a small pop-up under it. |
| ND-87 | Notes on these tabs are 12px. |

### Week

| Code | Rule |
|---|---|
| ND-90 | Cards: In short, Cash flow, Day by day (one row per day with a bar, two quiet column headings), Day-wise summary. |
| ND-91 | Day-wise summary shows four lines per day, one per daytime slot, time labels in plain light text. |

### Month

| Code | Rule |
|---|---|
| ND-95 | Order: Bank check (first, above In short), In short, Cash flow (simple list under the bars), Month budget, Expenses & satisfaction day by day, Paid from, People, Tracked only, Away from home, No-sleep nights, Day-wise summary. |
| ND-96 | Month budget: one headline figure and one bar; "₹… a day · … days to go" under it; "Set budgets" as a button; all ten lines shown; no red bars, only the word "over" in red. The 6-month average line, then "How this budget is made" folded. |
| ND-97 | Day by day: the original calendar look. Expenses view shades by everyday spending, with a dot for a repeating item. Satisfaction view runs rose to green. A day tapped in the Satisfaction view opens with only Hours and Night stay open. |
| ND-98 | Paid from: grouped as bank accounts, cards, cash, with subtotals. |
| ND-99 | People: this month's rows, then "Still owed to you" in its own soft box. |
| ND-100 | Tracked only: grouped as card bills and other tracked payments, with subtotals. |
| ND-101 | Away from home: one line per trip. Day-wise: the latest 7 days, then "Show all". |
| ND-102 | Bank check card: looks like the other cards; larger bank names; status lines in quiet grey with a small colour dot; its edge turns green when the month is tallied. |

### Year and Fin. year

| Code | Rule |
|---|---|
| ND-105 | Year order: In short, Cash flow, Where it went, Month by month, Biggest expenses, "Hotel, shopping, card bills", Paid from, People, Tracked only, Away from home, No-sleep nights. |
| ND-106 | Where it went: largest first, each line with its change from last year, all ten lines. |
| ND-107 | Month by month: a row per month, with a small graph: Expenses as soft red bars (the highest month a deeper red), Investments as a purple line. |
| ND-108 | Biggest expenses: two lists, repeating items and everything else. "Hotel, shopping, card bills": one card, three plain lines; tap a line to see its months. |
| ND-109 | Fin. year adds the **Tax year snapshot** card, first after In short, open by default: a navy and gold band with Taxes paid, Insurance, Invested; other lines as rows that open to dated entries. The band says "Tax year 2026-27 · from your entries" from 2026-27, and "FY 2025-26" for earlier years. The tab stays "Fin. year". |
| ND-110 | The Tax year snapshot shows your own entries only. It applies no tax rule and gives no tax figure. |

### Trends

| Code | Rule |
|---|---|
| ND-115 | Trends has its own navy and gold look, to show it holds different data. "The long view" band at the top, centred. |
| ND-116 | Order: Then and now, All years, Where it went all time, What changes how you feel, Records, People all time. |
| ND-117 | Then and now: just the two years with a one-line summary, one line across the card; folded until two full years exist. |
| ND-118 | All years: equal buttons for the views, a colour per view. Felt is coloured by its own scale (under 45, 45–59, 60–74, 75 and over) and its bars start from 50%, with a note saying so. Away is sky blue. |
| ND-119 | Where it went, all time: each line with its share then and now, a small year graph and the total. The total must equal the figure in All years and in the band. |
| ND-120 | What changes how you feel: bold findings; a gap under 3 points is shown grey as "No clear link". |
| ND-121 | Records: an honours list, with medal, large figure and the "Next best". People all time: three soft boxes, Lent, Given, Year by year. |

### Search

| Code | Rule |
|---|---|
| ND-125 | Search reads: every money line's type, note, person and amount; the hours text; the night's city, address and "stayed with". Any written field added later must be added to Search too. |
| ND-126 | Results by year: year bars with count and total, newest open, 24 shown then "Show all". An answer strip on top. |
| ND-127 | A total is labelled by kind (in Expenses, invested, taken out, tracked only, given or lent, got back); mixed kinds are shown apart, never added together. |
| ND-128 | Quick picks before typing: People, Places you stayed, Often logged, Recent. Recent remembers a word once it has settled for about a second and a half. |
| ND-129 | Amounts are searchable exactly; a hint explains how to search a date. Counts are hidden before typing. |

### Export

| Code | Rule |
|---|---|
| ND-135 | Which days: All days, This month, This fin. year, Choose dates. An empty range blocks the download. |
| ND-136 | Main button, navy: **Download the full workbook**, with a joined strip "See the eleven sheets inside". Under it, "Last full export" with the date. Only the full workbook updates that date. |
| ND-137 | Then "or", and **Download one part only**: four tiles, each saying what it contains. |
| ND-138 | File names: `MyDay <name> <from> to <to>.xlsx`. |
| ND-139 | The setup lists (types, repeating items, places) ride inside each export as a reference sheet. Columns say Expenses and Investments. "No money moved" has three answers: yes, no, not entered. |
| ND-140 | Year book (PDF), Sign-out on this device, and About these files are folds at the bottom. The sign-out setting's final home is decided at the next Hub review. |

---

## 5. Statement checks

| Code | Rule |
|---|---|
| ND-145 | The file is read on your device only. Only lines you approve are kept. The file is never stored. No account number or personal bank data is ever stored. |
| ND-146 | Bank statements: CSV, Excel (old and new), and PDF with or without a password. A password is typed on your device, used once, never saved. |
| ND-147 | A new bank or a changed layout is not refused: you teach the columns once. The app never guesses columns. |
| ND-148 | Matching a bank line to an entry you typed. The app asks you when: the amount is the same and the dates are up to two days apart; or the amount differs by up to ₹5 or 2%; or up to three bank lines make one entry. After "Different" you can pick the bank line by hand. |
| ND-149 | The statement is the truth. Unmatched bank lines are offered as new lines. Your unmatched entries are kept or deleted by your choice. |
| ND-150 | Screens are steps as lines, like Money's groups. A long step shows five lines at a time. In "Needs you", group first, then type, on a second row under the quick chips. "Correct · keep these" and an edit on any wrongly sorted line. |
| ND-151 | A check can be saved part-done. It says plainly that the file must be chosen again to finish, because the file and unapproved lines are never stored. |
| ND-152 | The app remembers a shop's type after you tag it once. |
| ND-153 | Fund payments: mandate payments are Regular, lump sums are Top-up; saved as one line per day per type. Redemption is one type with the source in the note. Names of people paid are kept as the note. |
| ND-154 | Money received that looks like income is left out for now. Transfers between your own accounts are cross-checked in a later step. |
| ND-155 | Card statement: each spend on its own date, with a tally per statement. Payments to the card are left out. |
| ND-156 | Unbilled card spends: a tick-off screen, one card at a time. Tick the spends already entered that show in the card app, add any missing, and prove against the total unbilled amount you type. Saved as provisional until a statement confirms them. The period runs from the day after the last statement to today and can span two months; each ticked entry stays in its own month. "Finish later" keeps the ticks. |
| ND-157 | A first-time explanation appears on both the bank check and the unbilled tick-off. |
| ND-158 | After month end, a "not yet checked with the bank" nudge per account (see ND-86). An account can be marked "closed from this month". |

---

## 6. Never-miss

| Code | Rule |
|---|---|
| ND-165 | When the Hub opens with unfinished days, a full catch-up page shows first, once a day. If you tap Later, or days stay pending, a band sits at the top of the Hub. |
| ND-166 | A day can be closed as "Can't remember" or "From statement". |
| ND-167 | Days from 1 Nov 2026 to your start date are marked as a gap, not as open days. They can be filled at any time, by hand or from statements, and are never nagged about. |
| ND-168 | No phone home-screen icon and no calendar reminder. |

## 7. Hub

| Code | Rule |
|---|---|
| ND-170 | The Hub's day card opens the new My Day. |
| ND-171 | Until the old page is retired, one quiet line sits under the day card: "OLD MY DAY · RECORDS TO 31 OCT 2026 →". |

## 8. Old data and the old page

| Code | Rule |
|---|---|
| ND-175 | Old data is copied once into the new format and checked month by month against the old page's numbers. See Document 1. |
| ND-176 | The old tables are never changed or deleted. |
| ND-177 | At the end, the old table is exported whole to one Excel file, and the old page and its Hub line are removed. The dropped fields (meals, walk, reading, feelings, heart, introspection) live on only in that file and in the old table. |

## 9. Rules for the build itself

| Code | Rule |
|---|---|
| ND-180 | Every page carries the app lock (DESIGN.md WL-1). |
| ND-181 | The word "dream" never reaches the screen (BKT-4). |
| ND-182 | Sizes in rem. Type and colour from DESIGN.md 4.1 and 4.2. |
| ND-183 | The mock achieved several things by fixing the page after it was drawn (the 12px notes, sentence case on Today, tap sizes, the one-page Today). In the real build each is done properly in the styles and markup. |
| ND-184 | Screen order must be the true order of the page, not a visual re-ordering. |
| ND-185 | Backup, restore and audit pages share one list of tables, including the new ones. |
| ND-186 | Every read is paged. |
| ND-187 | Tested on a stand-in database before any live step, and said so each time. |

---

## 10. Checked in the mock, and not checked

**Checked** (invented data, automated, phone widths 320 to 390): every Summaries tab audited and fixed; Today audited in its one-page shape and fixed; Today and Summaries joined on one history and matched line for line; a whole-app walk-through with the December total agreeing by four routes.

**Never checked anywhere:**

- A real phone and its keyboard
- Desktop width
- Forty years of data
- The bank and card check steps, end to end
- What the Export files actually contain
- Any of it against your real entries

Each of these has a place in the roadmap; none is settled by this document.

---

## 11. Small things decided along the way

- "Open this day" lands on that day with Money open.
- Summaries figures are always added fresh from the lines; nothing is stored as a total.
- A past day's hours and night stay can be edited; the stay card has its edit symbol.
- The main tab still says "Today" when a past day is open; the amber date card and the date title carry the difference.

## 12. Decided on 17 Dec 2026

| Code | Rule |
|---|---|
| ND-190 | Heading typeface: the serif is kept for the page title, the date, Today's card names and the Trends band; card titles in Summaries are plain. |
| ND-191 | Donations are a Spend type, "Donation", so they count as an expense. People · Given stays for family and friends. |
| ND-192 | "Skip today" stays as the wording for a weekday item on a market holiday. |
| ND-193 | An unbilled purchase that posts late: the statement decides, and the provisional line is corrected to the statement's date. |
| ND-194 | The first-time explanation shows once per check type, with a small "?" to see it again. |
| ND-195 | Day-wise summary stays open by default on Week. |
| ND-196 | The decisions in Document 1 (section 7) and Document 2 (section 6) are part of this spec. |

## 13. Still open

| | Open item | When it is needed |
|---|---|---|
| 1 | Your start date for new entries | Before stage 5; nothing waits on it earlier |
| 2 | Where the sign-out setting finally lives | Next Hub review |
