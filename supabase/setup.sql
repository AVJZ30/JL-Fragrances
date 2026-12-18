-- JL Fragrances. Run in the SQL editor of emxokyleepehhxuwtpqa as project owner.
-- No changes to existing unrelated tables or buckets. No demo products or admin credentials.
begin;
create table if not exists public.jl_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.jl_admins enable row level security;
revoke all on public.jl_admins from anon, authenticated;
grant select on public.jl_admins to authenticated;
drop policy if exists jl_admin_can_read_self on public.jl_admins;
create policy jl_admin_can_read_self on public.jl_admins for select to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.jl_products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 100),
  brand text not null default '' check (length(brand) <= 80),
  category text not null check (category in ('Hombre','Mujer','Unisex')),
  line text not null check (line in ('generic','inspired')),
  family text not null default '' check (family in ('','Floral','Amaderado','Cítrico','Oriental','Fresco')),
  description text not null default '' check (length(description) <= 350),
  top text not null default '' check (length(top) <= 120),
  heart text not null default '' check (length(heart) <= 120),
  base text not null default '' check (length(base) <= 120),
  volume text not null default '' check (length(volume) <= 40),
  "priceCents" integer not null check ("priceCents" between 1 and 9999900),
  "offerCents" integer check ("offerCents" is null or ("offerCents" between 1 and "priceCents"-1)),
  "imageId" text not null check ("imageId" ~ '^products/[0-9a-f-]{36}\.webp$'),
  "createdAt" timestamptz not null default now(),
  check (line <> 'generic' or volume in ('35 ml','50 ml','100 ml'))
);
create index if not exists jl_products_created_at_idx on public.jl_products ("createdAt" desc);
alter table public.jl_products enable row level security;
revoke all on public.jl_products from anon, authenticated;
grant select on public.jl_products to anon, authenticated;
grant insert, update, delete on public.jl_products to authenticated;
drop policy if exists jl_public_catalog on public.jl_products;
create policy jl_public_catalog on public.jl_products for select to anon,authenticated using (true);
drop policy if exists jl_admin_insert on public.jl_products;
create policy jl_admin_insert on public.jl_products for insert to authenticated
  with check (exists (select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_admin_update on public.jl_products;
create policy jl_admin_update on public.jl_products for update to authenticated
  using (exists (select 1 from public.jl_admins where user_id=(select auth.uid())))
  with check (exists (select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_admin_delete on public.jl_products;
create policy jl_admin_delete on public.jl_products for delete to authenticated
  using (exists (select 1 from public.jl_admins where user_id=(select auth.uid())));

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('jl-perfumes','jl-perfumes',true,3145728,array['image/webp'])
on conflict (id) do nothing;
-- Public bucket permits public delivery by direct URL; listing and mutations limited to authorized admins.
drop policy if exists jl_storage_admin_read on storage.objects;
create policy jl_storage_admin_read on storage.objects for select to authenticated
  using (bucket_id='jl-perfumes' and exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_storage_admin_insert on storage.objects;
create policy jl_storage_admin_insert on storage.objects for insert to authenticated
  with check (bucket_id='jl-perfumes' and name ~ '^products/[0-9a-f-]{36}\.webp$'
     and exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_storage_admin_delete on storage.objects;
create policy jl_storage_admin_delete on storage.objects for delete to authenticated
  using (bucket_id='jl-perfumes' and exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='jl_products') then
    alter publication supabase_realtime add table public.jl_products;
  end if;
end $$;
commit;
-- After creating your administrator in Authentication > Users:
-- insert into public.jl_admins (user_id)
-- select id from auth.users where lower(email)=lower('josue@gmail.com')
-- on conflict (user_id) do nothing;

-- Dynamic product categories (also available as catalog-categories.sql for existing installations).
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
-- Run once after setup.sql. Existing catalog and images are preserved.
begin;
create table if not exists public.jl_sales (
  id uuid primary key default gen_random_uuid(),
  product_id uuid references public.jl_products(id) on delete set null,
  product_name text not null check (length(trim(product_name)) between 1 and 180),
  quantity integer not null check (quantity between 1 and 10000),
  unit_price_cents integer not null check (unit_price_cents between 1 and 9999900),
  unit_cost_cents integer check (unit_cost_cents between 0 and 9999900),
  sold_on date not null default (now() at time zone 'America/Guayaquil')::date,
  created_at timestamptz not null default now()
);
create index if not exists jl_sales_sold_on_idx on public.jl_sales(sold_on desc);
alter table public.jl_sales enable row level security;
revoke all on public.jl_sales from anon, authenticated;
grant select, insert, update, delete on public.jl_sales to authenticated;
drop policy if exists jl_sales_select on public.jl_sales;
create policy jl_sales_select on public.jl_sales for select to authenticated
  using (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_sales_insert on public.jl_sales;
create policy jl_sales_insert on public.jl_sales for insert to authenticated
  with check (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_sales_update on public.jl_sales;
create policy jl_sales_update on public.jl_sales for update to authenticated
  using (exists(select 1 from public.jl_admins where user_id=(select auth.uid())))
  with check (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
drop policy if exists jl_sales_delete on public.jl_sales;
create policy jl_sales_delete on public.jl_sales for delete to authenticated
  using (exists(select 1 from public.jl_admins where user_id=(select auth.uid())));
commit;
