# HyperActive360 Command Centre

Manya's work tracker for HyperActive360: Today, Pipeline (CRM), Tasks, Docs, Robert's page.
Plain HTML and JavaScript, hosted on GitHub Pages at https://hyperactive.manyadsouza.tech, with data, login and files in Supabase.

## Setup
1. Supabase → SQL Editor: run `supabase/setup.sql`, then the private `seed.sql` (not in this repo).
2. Supabase → Authentication → URL Configuration: Site URL `https://hyperactive.manyadsouza.tech`, and add it to Redirect URLs.
3. Put the project URL and anon key in `config.js`.
4. DNS: CNAME `hyperactive` → `cheesecakes101.github.io`.

## Access
Only emails in the `members` table can see data. Roles: `owner`, `editor`, `viewer`.
Add Robert as a viewer: `insert into public.members values ('his@email.com', 'viewer');`
Open `#robert` to land on his page.
