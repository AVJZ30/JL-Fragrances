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
