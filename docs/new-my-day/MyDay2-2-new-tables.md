# New My Day · Document 2 of 3 · The new tables, in plain words

**Approved by Rahul on 17 Dec 2026, with every pick in section 6 accepted.**

Stage 0 document. Nothing is built. This describes where the new My Day will keep its data, and why each choice should still make sense in 2066.

A "table" is a list kept in your database, like a sheet in a workbook. The new My Day needs eleven. The old tables (`entries`, `day_budgets`) stay exactly as they are, untouched.

Table names below are working names. Before the build I will check each against DESIGN.md so none clashes with a name already in use.

---

## 1. The six rules behind every table

| Rule | What it means | Why it matters over 40 years |
|---|---|---|
| **One amount, one row** | Every rupee amount is its own line, never a total | You can tally to the bank line by line at year end, and one wrong line never hides inside a sum |
| **Lines point to a type; they do not copy its name** | A line holds the type's number. The name is looked up. | Rename "Groceries" in 2040 and every past line follows, with no rewrite of history |
| **The counting answer is frozen on the line** | Each line stores how it counted on the day it was saved: expense, investment, taken out, tracked only, or people; and which budget | Move a type to another budget in 2035 and the years before do not silently change |
| **Nothing is truly deleted at once** | A removed line goes to a bin for 30 days | A slip of the thumb is reversible |
| **Every row says where it came from** | Typed by hand, taken from a statement, or copied from the old app | When a figure is questioned in 2050, you can see its origin |
| **No bank identity is stored** | No account number, no card number, no statement file | Nothing in the database can identify an account |

These follow DESIGN.md's own law: labels are clothes, keys are law.

---

## 2. The eleven tables

### The two that hold your life

**1. Money lines** · one row per amount

| It holds | Example |
|---|---|
| The day | 10 Dec 2026 |
| The type (by number) | Food |
| The amount | 450 (a refund is a minus amount) |
| A note | lunch at Vaishali |
| The person, for People lines | Mother |
| Paid by | Axis card, or "not recorded" |
| How it counted, frozen | Expense · budget P2 Food |
| The repeating item and its period, if it is one | Flat rent · Dec 2026 |
| Where it came from | hand, statement, or old app |
| Provisional or confirmed | For unbilled card spends awaiting the statement |
| A matching mark, if a statement line confirmed it | A short fingerprint of the bank line, never the account |
| "Entered together" mark | Links the parts of an old `500+1000` |
| When created, when last changed, when binned | |

Person and note are two separate boxes. That closes the first gap the joined mock exposed.

**2. Days** · one row per day

| It holds | Example |
|---|---|
| The day | 10 Dec 2026 |
| The six hour slots | text, as typed |
| Night stay: city, property (address), stayed with | Pune · the address · alone |
| Away night, frozen | yes or no, worked out from your home addresses on that date |
| Satisfaction | 78 (a percent), or blank |
| "No money moved today" tick | on or off |
| How the day was closed, if not filled | "can't remember", "from statement", or "gap" |
| When last changed; and for copied days, when it was last changed in the old app | |

Address, "stayed with" and the "No money moved" tick are all stored. That closes the second and third gaps from the joined mock.

### The five lists you can edit

**3. Types** · the buttons under each group

Number, group (Invest, Spend, Home, Office, People, Track), name, budget, order, hidden or shown, and an "old" mark for types that exist only in copied history.

**4. Repeating items**

Number, the type it belongs to, name, rhythm (weekday, week, month, quarter, year), the day it falls due, the date it started, and the date it was stopped if it was.

**5. Repeating item history** · one row per item per period

The amount confirmed for that period, or that it was skipped. This is what makes "past months never change on their own" true: December's rent is stored as December's rent, even if the item is edited in January.

**6. People**

Number and name. Renaming or merging two people changes this list; the money lines follow because they point to the number.

**7. Places**

Home addresses and saved places, each with the date it started and, if you moved, the date it ended. This decides "away night".

### The four that keep the app honest

**8. Budgets** · one row per month per budget line

The flexible amount you set for each of the ten budget lines (P0 Office, P1 Home, P2 Food, P3 Health, P4 Daily transport, P5 Lifestyle, P6 Hotel + Travel, Insurance, Miscellaneous, Taxes). Old months are copied from the old budgets table as they stand.

**9. Paid-by list**

The chips for your bank accounts, cards and cash: a name you choose ("Axis card"), its kind, and the month it was closed, if it was. A name only. No number.

**10. Check records** · one row per account per month

That the month was checked against the bank or card, when, whether it tallied or was left part-done, and the totals compared. Never the file, never a line you did not approve.

**11. Remembered choices and settings**

What the app has learned from you (this shop is Groceries; this name is a person you gave to), the date of the last full export, your start date, and the sign-out setting.

---

## 3. What is deliberately not stored

| Not stored | Why |
|---|---|
| Statement files (PDF, Excel, CSV) | Read on your device only, then gone |
| Statement lines you did not approve | Your rule: only approved lines are kept |
| Account numbers, card numbers, IFSC, customer IDs | Your rule: no personal bank data |
| Passwords of protected statements | Typed on your device, used once, never saved |
| Totals for a week, month or year | Always added up fresh from the lines, so a total can never disagree with its lines |

The last row matters most for accuracy. The app keeps no stored totals. Every figure on every summary is added from the lines each time. There is only one source of truth.

---

## 4. Safety built into the tables

| Safeguard | What it does |
|---|---|
| **Your rows only** | Every table carries the same lock the rest of MyDay uses: a row can be read or changed only by the signed-in owner |
| **Paged reads** | Every list is read in pages, because the database returns at most 1,000 rows at a time and the money lines will pass that within a year or two |
| **Bin** | Removed lines and days wait 30 days before they are gone |
| **Unsaved writing kept on the device** | If a save fails, the entry is held on the phone and shown as "not saved" until it goes through |
| **Backup, restore and audit pages** | Taught all eleven tables in stage 1, before any new data exists, with one shared list so backup and restore can never fall out of step |
| **A standing check page** | Re-adds every month from the lines and compares with what the summaries show; for copied months, also with the old table. You can run it any day, in any year. |

---

## 5. How big this gets

A rough guide, so the 40-year question has numbers behind it.

| Table | Rows per year | Rows after 40 years |
|---|---|---|
| Money lines | about 2,500 to 4,000 | about 100,000 to 160,000 |
| Days | 365 | about 14,600 |
| Everything else | small | a few thousand |

This is an estimate from the mock's sample month, not from your real entries. At that size the app stays comfortably inside what the database handles. The one thing to respect is the 1,000-row page limit, which is why paged reads are a rule and not an option.

---

## 6. Decided on 17 Dec 2026

| | Question | Decision |
|---|---|---|
| **A** | Should the bin for money lines be the same 30 days as My Why's bin? | Yes, one rule across the app |
| **B** | When a type is hidden, do its past lines stay in summaries and search? | Yes, always. Hiding only removes the button. |
| **C** | Should a People line be allowed with no note at all? | Yes. The person is required; the note is optional. |
| **D** | Your start date is still open. Is it fine that the table for settings holds it as empty until you decide? | Yes. Nothing else depends on it until stage 5. |

## 7. What this document does not settle

- The exact column names and types. Those are written in the build files of stage 2 and shown to you as one SQL file to run.
- Whether the old table's dropped fields ever get a reading screen in the new app. Today's decision is no: they go to the final Excel file.
