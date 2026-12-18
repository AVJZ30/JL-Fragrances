-- First create josue@gmail.com in Authentication > Users and confirm its email.
-- Run this only from the trusted Supabase SQL editor.
begin;
do $$
begin
  if not exists (select 1 from auth.users where lower(email) = 'josue@gmail.com' and email_confirmed_at is not null) then
    raise exception 'Primero crea y confirma josue@gmail.com en Authentication > Users.';
  end if;
end $$;
insert into public.jl_admins (user_id)
select id from auth.users
where lower(email) = 'josue@gmail.com' and email_confirmed_at is not null
on conflict (user_id) do nothing;
commit;
select u.email from public.jl_admins a join auth.users u on u.id = a.user_id
where lower(u.email) = 'josue@gmail.com';
