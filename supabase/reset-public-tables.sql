-- CAUTION: deletes application tables and their rows in the public schema.
-- Use ONLY in project emxokyleepehhxuwtpqa after backing up anything you wish to retain.
-- This file does not delete Authentication users, Storage files, schemas or extensions.
-- Review the first result separately before proceeding.
select n.nspname as schema_name,c.relname as table_name
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind in ('r','p','f')
  and not exists (select 1 from pg_depend d where d.classid='pg_class'::regclass and d.objid=c.oid and d.deptype='e')
order by c.relname;

-- Run the block below only after reviewing the list.
-- Change false to true if you explicitly want to remove every listed table.
-- RESTRICT deliberately aborts if dependencies outside the selected tables exist;
-- no CASCADE is used. The whole block is atomic.
do $$
declare
  confirm_reset boolean := false;
  regular_tables text;
  foreign_tables text;
begin
  if not confirm_reset then
    raise notice 'Modo seguro: no se borró nada. Revisa las tablas y cambia false por true solo si deseas eliminarlas.';
    return;
  end if;
  select string_agg(format('%I.%I',n.nspname,c.relname),', ')
    into regular_tables
  from pg_class c join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public' and c.relkind in ('r','p')
    and not exists (select 1 from pg_depend d where d.classid='pg_class'::regclass and d.objid=c.oid and d.deptype='e');
  select string_agg(format('%I.%I',n.nspname,c.relname),', ')
    into foreign_tables
  from pg_class c join pg_namespace n on n.oid=c.relnamespace
  where n.nspname='public' and c.relkind='f'
    and not exists (select 1 from pg_depend d where d.classid='pg_class'::regclass and d.objid=c.oid and d.deptype='e');
  if regular_tables is not null then
    execute 'drop table ' || regular_tables || ' restrict';
  end if;
  if foreign_tables is not null then
    execute 'drop foreign table ' || foreign_tables || ' restrict';
  end if;
end $$;
-- Afterwards run setup.sql to recreate the JL tables, then authorize-admin.sql.
-- Empty old Storage buckets via the Storage dashboard, not SQL.
