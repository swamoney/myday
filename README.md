# MyDay — one life, tracked well

A private life-tracking app built for thirty years of daily use. Self-hosted,
no cost, pure HTML/CSS/JS in the browser — no framework, no build step — with
all data in your own Supabase database. Design decisions and hard-won lessons
live in `DESIGN.md`, the project's constitution.

## The rooms

| File | Room |
|---|---|
| `index.html` | The Hub — the way in (installable via `hub.webmanifest`) |
| `myday.html` | My Day — today: money, the hours, night stay |
| `summaries.html` | My Day — summaries, search, export, the Year book |
| `statement.html` | My Day — the statement check |
| `review.html` | My Day — the annual review |
| `why.html` | My Why — pillars & journey pages, circle, priority, mantras, bucket list |
| `wealth.html` | My Wealth — investments, snapshots, Before-I-spend |
| `favourites.html` | My Library — music, podcasts, books, wisdom & more |
| `restore.html` | Restore — reading a backup back in |
| `audit.html` | The Hub's audit of the records |

The old My Day page (`daily.html`) was retired on 31 Dec 2026 (DESIGN.md, ND-285). Its records
stay in the database and in every backup.

Shared machinery:

| File | What it does |
|---|---|
| `config.js` | Your Supabase project address and publishable key |
| `tables.js` | The one list of every table, used by backup, restore and audit |
| `note-editor.js` | Rich text, and backup/export for all rooms |
| `attachments.js` | Photos and files on notes (the album) |
| `recall.js` | Today's five and Today's three |
| `stickies.js` | Sticky notes in My Why |
| `foot.js` | The footer every room shares |
| `lib/` | Outside libraries kept in the repo: Supabase, zip, PDF and EPUB readers |
| `icon.svg`, `icon-180.png`, `hub.webmanifest` | The app's mark: the master drawing, the iOS home-screen icon, the install file |
| `sql/` | The database's setup files; `sql/readme.txt` says which to run |
| `docs/new-my-day/` | The rule book and table list of the new My Day |

## Setup

1. Create a free Supabase project and run **only** `sql/myday_setup.sql` in it. It builds the whole
   database. The other `.sql` files are history, already inside that one: never run them.
   `sql/readme.txt` has the full steps, including restoring from a backup.
2. Put your project URL and publishable key in `config.js`.
3. Host the repo anywhere static (Vercel works well) — or open locally.
4. Sign in with your Supabase email + password. Add the hub to your phone's
   home screen for the full-app feel.

## Backups

Every room can export its own pages. The full-app backup is made from the Hub only
(its Keep strip) and holds every table. `restore.html` reads a backup back in, table by table.
Rule of the house: any new table joins the backup and restore lists the same
day it is born.

## Credentials safety

The values in `config.js` are public credentials (the project address and the
publishable key), designed for browser code and safe to commit. Your data is protected by Supabase row-level
security, not by hiding these values.

Never put the secret key (`sb_secret_...`, once called `service_role`) in this file or anywhere in the repository —
that key bypasses security.
