# SCADA Risk Database

A searchable SCADA / ICS cyber-physical risk database: ~1,368 CVEs, 491 CISA ICS
advisories, 1,113 affected products, 490 OT incidents and 20 CISA KEV entries,
viewed through a NIST lens (NIST CSF 2.0 categories, SP 800-82 OT system
categories, FIPS 199 impact).

It is a static site (no build step) backed by **Supabase** for shared data and
sign-in. Live at: **https://purduefmdb.github.io/scada-fmdb/**

## Tabs
- **NIST Categories** — every vulnerability through the NIST lens, with legend, search and filters
- **NIST Matrix** — CSF category / OT system × severity grid; click a cell to filter
- **Products** — all 1,113 affected products grouped by vendor (Siemens, ABB, Mitsubishi, Rockwell), with CVE counts
- **Incidents** — real OT incidents, filterable by attack type and country
- **Lloyd's** — insurance loss scenarios (Business Blackout) with dollar figures
- **Add data** (admin only) — upload new vulnerabilities / incidents by CSV or PDF; saved to the shared database
- **Sources** — where each record comes from (Purdue-generated, client-recommended, public reference)

Browsing, filtering, the matrix, and **CSV / PDF export** work for everyone.
Only **admin** can add data, and added data is shared with all users.

## Data store — Supabase
The app reads and writes a Supabase project. To stand up a fresh project:
1. Create a new Supabase project.
2. In the SQL Editor, run **`supabase_setup.sql`** (tables, RLS, users, login function).
3. Then run **`migrate_data.sql`** (loads 1,368 CVEs + 490 incidents). Verify the
   final counts show **1368 / 490**.
4. Copy the **Project URL** and **publishable key** (Settings → API) into the
   `SUPA_URL` / `SUPA_KEY` lines near the top of `index.html`.

## Publish free with GitHub Pages
1. Upload `index.html`, `meta.json`, `vulnerabilities.json` (and this README) to the repo.
2. **Settings → Pages →** Source: *Deploy from a branch* → `main` / `root` → **Save**.
3. Wait ~1 minute. The site is at `https://purduefmdb.github.io/scada-fmdb/`.

`vulnerabilities.json` is a fallback the page uses only if Supabase returns no rows.

## Login
Sign-in is checked server-side by Supabase (a `login` function with bcrypt-hashed
passwords; the browser never sees the hashes). Two roles are seeded:
- **admin** — view, filter, export, **and add data**
- **guest** — view, filter, export (read-only)

To change or add passwords, run SQL in Supabase (examples are in the comments at
the bottom of `supabase_setup.sql`), e.g.:

```sql
update app_users
set password_hash = extensions.crypt('NEW-PASSWORD', extensions.gen_salt('bf'))
where username = 'admin';
```

The publishable key in `index.html` is safe to expose — it is the browser-side key;
row-level security and the login function control what it can do.
