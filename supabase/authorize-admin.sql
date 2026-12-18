-- Create the user in Authentication > Users first, then replace this placeholder with their email.
-- Run only from the trusted Supabase SQL editor.
insert into public.jl_admins (user_id)
select id from auth.users
where lower(email) = lower('CORREO_DEL_ADMIN')
on conflict (user_id) do nothing;
-- Check that the selected user was authorized.
select u.email from public.jl_admins a join auth.users u on u.id = a.user_id;
