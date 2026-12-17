# New My Day · Document 1 of 3 · Old-to-new mapping

**Approved by Rahul on 17 Dec 2026, with every pick in section 7 accepted.**

Stage 0 document. Nothing is built. This says where every piece of the old My Day goes when its history is copied once into the new format (stage 3).

**How to read it:** each table gives an old column and its new home. Section 7 records the seven decisions taken.

**What I read to write this:** the old page's code on GitHub (`daily.html`, last changed 10 Dec 2026) and the table setup file. **What I have not seen:** your actual entries. So every statement here is about the structure, not the contents.

---

## 1. The big picture

| | Old My Day | New My Day |
|---|---|---|
| Money | One row per day. Each kind of spending is one box holding text, such as `500+1000`. | One row per amount. `500+1000` becomes two lines. |
| Bills and other items | Two lists packed inside the day's row | One line per item |
| Hours, night stay, satisfaction | Columns in the day's row | One row per day in a separate "days" table |
| Budgets | One table, per month and section | Copied into the new budgets table |

**The old tables are only read. Nothing in them is changed or deleted, in this stage or any other.**

---

## 2. Money boxes (15 columns)

Each of these boxes can hold a single amount or a sum like `500+1000`. The old page adds the parts. In the copy, **each part becomes its own line** on the same day.

| # | Old column | Old label | New group | New type | Budget | Counts as |
|---|---|---|---|---|---|---|
| 1 | `regular_investment` | Regular Investment | Invest | Regular | none | Investment |
| 2 | `top_up` | Top-Up Investment | Invest | Top-up | none | Investment |
| 3 | `direct_equity` | Direct Equity | Invest | Direct equity | none | Investment |
| 4 | `global_invest` | Global Investment | Invest | Global | none | Investment |
| 5 | `investment_redemption` | Investment Redemption | Invest | Redemption | none | Taken out |
| 6 | `food` | Food | Spend | Food | P2 Food | Expense |
| 7 | `dmart` | Groceries | Spend | Groceries | P2 Food | Expense |
| 8 | `daily_transport` | Transport | Spend | Transport | P4 Daily transport | Expense |
| 9 | `shopping` | Shopping | Spend | Shopping | P5 Lifestyle | Expense |
| 10 | `hotel_stay` | Hotel Stay | Spend | Hotel stay | P6 Hotel + Travel | Expense |
| 11 | `travel` | Travel Booking | Spend | Travel booking | P6 Hotel + Travel | Expense |
| 12 | `entertainment` | Entertainment | Spend | Entertainment | P5 Lifestyle | Expense |
| 13 | `taxes` | Taxes | Spend | Taxes | Taxes | Expense |
| 14 | `credit_card_bill` | Credit card bill | Track | Card bill | none | Tracked only |
| 15 | `gst_payment` | GST payment | Track | GST payment | none | Tracked only |

The budget for rows 6 to 13 is the same one the old page uses for that box, so old months land in the same budget lines as before.

## 3. Note boxes (10 columns)

Each money box from row 6 to row 15 has one note for the whole day.

| # | Old column | Goes with |
|---|---|---|
| 16 | `food_note` | Food |
| 17 | `groceries_note` | Groceries |
| 18 | `transport_note` | Transport |
| 19 | `shopping_note` | Shopping |
| 20 | `hotel_stay_note` | Hotel stay |
| 21 | `travel_note` | Travel booking |
| 22 | `entertainment_note` | Entertainment |
| 23 | `taxes_note` | Taxes |
| 24 | `credit_card_bill_note` | Card bill |
| 25 | `gst_payment_note` | GST payment |

The four investment boxes and Redemption have no note box in the old page, so their lines are copied with no note.

**Trap:** one note, but possibly several amounts (`500+1000` with the note "lunch, dinner"). The old data does not say which words belong to which amount. See decision A in section 7.

## 4. The two packed lists (2 columns)

### 26. `recurring_log` (bills paid that day)

A list of items, each with a name, an amount, and sometimes a mark saying office or home.

| Case | New group | Budget |
|---|---|---|
| Item is marked office | Office | P0 Office |
| Item is marked home (or the retired "subscriptions" mark) | Home | P1 Home |
| No mark, and the name contains "office", "workspace", "gmail" or "chatgpt" | Office | P0 Office |
| No mark, anything else | Home | P1 Home |

These are exactly the old page's own rules, so each bill lands where the old page shows it today. The copy **freezes** that answer on the line, so a later change to a rule never moves an old bill.

The type is the item's name. Where the name matches a type that exists in the new design (Flat rent, Netflix, Office rent and so on), it uses that type. Where it does not, see decision B.

### 27. `other_log` (itemised other expenses)

A list of items, each with a name, an amount, and sometimes a mark for its budget.

| Mark on the item | New group | New type | Budget |
|---|---|---|---|
| Name is "AI" or "AI usage" (any mark) | Office | AI usage | P0 Office |
| official | Office | by name | P0 Office |
| home | Home | by name | P1 Home |
| health | Spend | Medicine, or Doctor & tests | P3 Health |
| lifestyle | Spend | Salon or Spa, by name | P5 Lifestyle |
| misc | Spend | Other | Miscellaneous |
| no mark | decided by the old page's name lists (below) | | |

The old page's name lists, used only when an item has no mark:

- **Office:** ai usage, software, printing & stationery, books & magazines
- **Home:** home cleaning, ironing
- **Health:** medicine, chemist, pharmacy, doctor, lab test
- **Lifestyle:** salon, spa
- **Everything else:** Miscellaneous

For health: a name with "doctor" or "lab test" goes to Doctor & tests; "medicine", "chemist" or "pharmacy" goes to Medicine.

## 5. Day details

| # | Old column | New home | Change on the way |
|---|---|---|---|
| 28 | `entry_date` | The day | None |
| 29 to 34 | `slot1` to `slot6` | The six hour slots | Text copied as it is |
| 35 | `night_city` | Night stay · City | None |
| 36 | `night_stay` | Night stay · Property (address) | None |
| 37 | `stayed_with` | Night stay · Stayed with | None |
| 38 | `overall_satisfaction` | Satisfaction | Old value is 0 to 1 (0.72). New value is a percent (72). Blank stays blank. |
| 39 | `updated_at` | Kept on the day as "last changed in the old app" | None |
| 40 | `user_id` | Owner of the row | None |

**Away night** is not stored in the old table; the old page works it out from your list of home addresses, each with its from and to dates. The copy works it out the same way, once, and stores the answer on the day.

**No-sleep night** is also worked out, not stored: the first slot (12 to 3 am) has text and that text does not contain the word "sleep". The new app keeps exactly this rule.

## 6. Not copied (9 columns)

You dropped these from the new design. They stay in the old table, and go into the final Excel file before the old page is removed.

| # | Old column | What it held |
|---|---|---|
| 41 | `breakfast` | Meal text |
| 42 | `lunch` | Meal text |
| 43 | `dinner` | Meal text |
| 44 | `walk` | Walk figure |
| 45 | `heart` | Heart figure |
| 46 | `reading` | Reading yes or no |
| 47 | `reading_takeaway` | Reading note |
| 48 | `introspection` | Introspection text |
| 49 | `emotions` | Feelings words |

That is every column of the old table: 15 money, 10 notes, 2 lists, 13 day details, 9 not copied. Total 49.

## 6b. Other old stores

| Old store | What it holds | New home |
|---|---|---|
| `day_budgets` table | A budget amount per month and section | Copied to the new budgets table. Sections map: official to P0, home to P1, food to P2, health to P3, transport to P4, lifestyle to P5, hotel to P6, misc to Miscellaneous, taxes to Taxes. |
| Settings · home addresses | Your home addresses with dates | Copied to the new places list |
| Settings · reminder bills | The old recurring-bills reminder list | **Not copied automatically.** Shown to you once as suggestions for the new repeating items; you tick the ones to keep. |
| Settings · month skips, hidden chips | Old page's own switches | Not copied |

**New things with no old source:** People (Given, Lent, Got back), the "paid by" mark, Insurance as its own budget, and the "No money moved today" tick. For copied days these start empty. See decisions D and E.

---

## 7. Decided on 17 Dec 2026

| | Question | Decision |
|---|---|---|
| **A** | One note, several amounts (`500+1000`, note "lunch, dinner"). Where does the note go? | The note goes on the **first** line; the other parts carry a quiet mark "entered together with the line above". Search still finds it once. |
| **B** | A bill or other item whose name is not a type in the new design (say an old subscription you stopped). | It becomes **its own type, marked "old"**: kept by name in history and search, hidden from the entry buttons, and you can bring it back in Edit types. Before the copy, the count-only report tells you how many such names exist. |
| **C** | Insurance. The old page has no insurance box. Old premiums, if any, sit inside the two lists under whatever name you typed. | Any old item whose name contains "insurance" or "premium" goes to the matching Insurance type and the Insurance budget. You see the list of names first and correct it. |
| **D** | "Paid by" for copied lines. | Left as "not recorded". Never guessed. |
| **E** | An old day with hours filled but no money at all. The old page has no "No money moved" tick. | Treated as "No money moved". An old day with nothing at all is "Nothing entered". |
| **F** | A box holding text the old page cannot add up (letters, a stray symbol). The old page silently counts it as nothing. | The copy **stops and lists** each such box for you to decide, instead of dropping it silently. |
| **G** | A day whose row exists but every box is empty. | Not copied; it is "Nothing entered". |

## 8. How the copy is proved right

For **every month from the first entry to October 2026**, the copy is compared with what the old page itself adds up. A month passes only if all of these match exactly:

1. Everyday expenses (food, groceries, transport, AI usage, shopping, hotel, travel booking, entertainment, taxes, other)
2. Bills (the recurring list), split office and home
3. Investments (regular, top-up, direct equity, global)
4. Redemption
5. Card bill and GST payment (tracked only)
6. Number of days with any entry
7. Average satisfaction and the number of days it was given
8. Nights away and no-sleep nights

The check also counts rows both ways (how many amounts went in, how many lines came out), reading in pages so the 1,000-row limit cannot hide anything.

**If one month differs by one rupee, the copy stops.** It runs on the stand-in database first, and on your live data only after a clean run there.

**Honest limit:** I have not seen your entries. The first run will very likely find cases this document does not cover. That is what the stand-in run is for.
