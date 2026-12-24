-- ML2 team space: one-time setup.
-- Paste ALL of this into Supabase → SQL Editor → New query, then press Run.
-- It only ADDS new tables (ml2_…). Corner's table (corner_docs) is not touched.
--
-- BEFORE YOU RUN: on the last lines, put the email you use to sign in to Corner.

-- 1) who is on the team (only the owner can add or remove people)
create table if not exists public.ml2_members (
  uid      uuid primary key references auth.users (id) on delete cascade,
  email    text,
  role     text not null default 'member' check (role in ('owner', 'member')),
  added_at timestamptz not null default now()
);

-- 2) people asking to join (they appear in the owner's Team list)
create table if not exists public.ml2_requests (
  uid   uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  email text,
  at    timestamptz not null default now()
);

-- 3) the team's data: only ever locked (encrypted) text
create table if not exists public.ml2_docs (
  path       text primary key,
  iv         text,
  data       text not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);

-- what role the signed-in person has ('owner', 'member', or nothing)
create or replace function public.ml2_role() returns text
  language sql stable security definer set search_path = public
  as $$ select role from public.ml2_members where uid = auth.uid() $$;
revoke all on function public.ml2_role() from public, anon;
grant execute on function public.ml2_role() to authenticated;

alter table public.ml2_members  enable row level security;
alter table public.ml2_requests enable row level security;
alter table public.ml2_docs     enable row level security;

drop policy if exists "team can see the team list" on public.ml2_members;
create policy "team can see the team list" on public.ml2_members
  for select to authenticated using (public.ml2_role() is not null or uid = auth.uid());
drop policy if exists "owner adds people" on public.ml2_members;
create policy "owner adds people" on public.ml2_members
  for insert to authenticated with check (public.ml2_role() = 'owner' and role = 'member');
drop policy if exists "owner removes people" on public.ml2_members;
create policy "owner removes people" on public.ml2_members
  for delete to authenticated using (public.ml2_role() = 'owner' and role = 'member');

drop policy if exists "ask to join" on public.ml2_requests;
create policy "ask to join" on public.ml2_requests
  for insert to authenticated with check (uid = auth.uid());
drop policy if exists "see requests" on public.ml2_requests;
create policy "see requests" on public.ml2_requests
  for select to authenticated using (uid = auth.uid() or public.ml2_role() = 'owner');
drop policy if exists "clear requests" on public.ml2_requests;
create policy "clear requests" on public.ml2_requests
  for delete to authenticated using (uid = auth.uid() or public.ml2_role() = 'owner');

-- shared parts: everyone on the team. data/users/<id>/…: only that person.
drop policy if exists "team data" on public.ml2_docs;
create policy "team data" on public.ml2_docs
  for all to authenticated
  using (public.ml2_role() is not null and (path not like 'data/users/%' or path like 'data/users/' || auth.uid()::text || '/%'))
  with check (public.ml2_role() is not null and (path not like 'data/users/%' or path like 'data/users/' || auth.uid()::text || '/%'));

revoke all on public.ml2_members, public.ml2_requests, public.ml2_docs from anon;
grant select, insert, delete on public.ml2_members, public.ml2_requests to authenticated;
grant select, insert, update, delete on public.ml2_docs to authenticated;

-- live updates between people and devices
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'ml2_docs') then
    alter publication supabase_realtime add table public.ml2_docs;
  end if;
end $$;

-- 4) YOU are the owner. Put your Corner sign-in email between the quotes:
insert into public.ml2_members (uid, email, role)
  select id, email, 'owner' from auth.users where lower(email) = lower('PUT-YOUR-EMAIL-HERE')
  on conflict (uid) do update set role = 'owner';

-- This should show one row with your email and "owner". If it shows nothing, the email didn't match.
select email, role from public.ml2_members;
