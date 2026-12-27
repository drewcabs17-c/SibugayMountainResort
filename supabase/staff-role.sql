-- Run AFTER creating the staff user in Supabase Dashboard → Authentication → Users.
-- Run in SQL Editor AFTER creating the staff user drewcabs17@gmail.com.
-- The staff user must sign out and sign in again for the role to apply.

update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"staff"}'::jsonb
where email = 'drewcabs17@gmail.com';
