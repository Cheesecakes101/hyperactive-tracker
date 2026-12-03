-- HyperActive360 Command Centre: run once in Supabase → SQL Editor → New query.

-- 1. Data: every record (task, organisation, document, note, check-in, setting)
create table if not exists public.items (
  collection text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (collection, id)
);
alter table public.items replica identity full;

-- 2. Who may sign in, and what they can do: owner / editor / viewer
create table if not exists public.members (
  email text primary key,
  role text not null check (role in ('owner','editor','viewer'))
);

create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.members where email = lower(auth.jwt() ->> 'email')
$$;

alter table public.items enable row level security;
alter table public.members enable row level security;

drop policy if exists "members read" on public.items;
drop policy if exists "editors insert" on public.items;
drop policy if exists "editors update" on public.items;
drop policy if exists "editors delete" on public.items;
create policy "members read"   on public.items for select to authenticated using (public.my_role() is not null);
create policy "editors insert" on public.items for insert to authenticated with check (public.my_role() in ('owner','editor'));
create policy "editors update" on public.items for update to authenticated using (public.my_role() in ('owner','editor')) with check (public.my_role() in ('owner','editor'));
create policy "editors delete" on public.items for delete to authenticated using (public.my_role() in ('owner','editor'));

drop policy if exists "see own membership" on public.members;
create policy "see own membership" on public.members for select to authenticated
  using (email = lower(auth.jwt() ->> 'email') or public.my_role() = 'owner');

-- 3. Live updates
do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;

-- 4. Private file storage for uploads
insert into storage.buckets (id, name, public) values ('files', 'files', false)
on conflict (id) do nothing;
drop policy if exists "members read files" on storage.objects;
drop policy if exists "editors upload files" on storage.objects;
drop policy if exists "editors delete files" on storage.objects;
create policy "members read files" on storage.objects for select to authenticated
  using (bucket_id = 'files' and public.my_role() is not null);
create policy "editors upload files" on storage.objects for insert to authenticated
  with check (bucket_id = 'files' and public.my_role() in ('owner','editor'));
create policy "editors delete files" on storage.objects for delete to authenticated
  using (bucket_id = 'files' and public.my_role() in ('owner','editor'));

-- 5. You. Add Robert later with:  insert into public.members values ('his@email.com', 'viewer');
insert into public.members (email, role) values ('manyadsouza@gmail.com', 'owner')
on conflict (email) do update set role = excluded.role;
