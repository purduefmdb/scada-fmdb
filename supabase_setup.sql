-- ============================================================
-- SCADA Risk Database — Supabase setup  (safe to run again)
-- SQL Editor -> New query -> paste all -> Run
-- ============================================================

-- 1) Shared tables for uploaded rows --------------------------------
create table if not exists rows_vulnerabilities (
  id bigint generated always as identity primary key,
  data jsonb not null,
  created_at timestamptz default now()
);
create table if not exists rows_incidents (
  id bigint generated always as identity primary key,
  data jsonb not null,
  created_at timestamptz default now()
);
alter table rows_vulnerabilities enable row level security;
alter table rows_incidents enable row level security;

drop policy if exists "read_vulns"       on rows_vulnerabilities;
drop policy if exists "read_incidents"   on rows_incidents;
drop policy if exists "insert_vulns"     on rows_vulnerabilities;
drop policy if exists "insert_incidents" on rows_incidents;

create policy "read_vulns"       on rows_vulnerabilities for select using (true);
create policy "read_incidents"   on rows_incidents       for select using (true);
create policy "insert_vulns"     on rows_vulnerabilities for insert with check (true);
create policy "insert_incidents" on rows_incidents       for insert with check (true);
-- (no update/delete policies -> uploads are append-only)

-- 2) Users + server-side login (passwords never leave the server) ---
create extension if not exists pgcrypto with schema extensions;

create table if not exists app_users (
  username      text primary key,
  password_hash text not null,
  role          text not null check (role in ('admin','guest'))
);
alter table app_users enable row level security;
-- no anon policies on app_users -> not readable/writable by the public key

-- seed the two accounts (change passwords below before running if you like)
insert into app_users (username, password_hash, role) values
  ('admin', extensions.crypt('purdue-admin', extensions.gen_salt('bf')), 'admin'),
  ('guest', extensions.crypt('fm-guest',     extensions.gen_salt('bf')), 'guest')
on conflict (username) do nothing;

-- login(username, password) -> returns the role, or null if wrong
create or replace function login(u text, p text)
returns text
language sql
security definer
set search_path = public, extensions
as $$
  select role from app_users
  where username = lower(u)
    and password_hash = extensions.crypt(p, password_hash);
$$;
grant execute on function login(text, text) to anon;

-- ---- Managing users later ----
-- change a password:
--   update app_users set password_hash = extensions.crypt('NEW-PASSWORD', extensions.gen_salt('bf')) where username = 'admin';
-- add a user:
--   insert into app_users (username, password_hash, role)
--   values ('diego', extensions.crypt('somepassword', extensions.gen_salt('bf')), 'guest');
-- remove a user:
--   delete from app_users where username = 'guest';
