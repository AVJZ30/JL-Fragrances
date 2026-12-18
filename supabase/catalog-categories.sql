-- Run once in the JL Fragrances Supabase SQL editor, after setup.sql.
-- Existing product rows and images are preserved. New categories start empty.
begin;
create table if not exists public.jl_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 60),
  created_at timestamptz not null default now()
);
create unique index if not exists jl_categories_name_unique on public.jl_categories (lower(trim(name)));
alter table public.jl_categories enable row level security;
revoke all on public.jl_categories from anon, authenticated;
grant select on public.jl_categories to anon, authenticated;
grant insert, update, delete on public.jl_categories to authenticated;
drop policy if exists jl_categories_read on public.jl_categories;
create policy jl_categories_read on public.jl_categories for select to anon,authenticated using(true);
drop policy if exists jl_categories_insert on public.jl_categories;
create policy jl_categories_insert on public.jl_categories for insert to authenticated
with check (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_categories_update on public.jl_categories;
create policy jl_categories_update on public.jl_categories for update to authenticated
using (exists(select 1 from public.jl_admins where user_id=(select auth.uid())))
with check (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_categories_delete on public.jl_categories;
create policy jl_categories_delete on public.jl_categories for delete to authenticated
using (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
alter table public.jl_products add column if not exists category_id uuid references public.jl_categories(id) on delete set null;
alter table public.jl_products alter column category drop not null;
alter table public.jl_products alter column line drop not null;
create index if not exists jl_products_category_id_idx on public.jl_products(category_id);
do $$ begin
 if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='jl_categories') then
  alter publication supabase_realtime add table public.jl_categories;
 end if;
end $$;
commit;
