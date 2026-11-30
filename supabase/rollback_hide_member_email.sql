-- Undo 20261130120000_hide_member_email.sql. Safe to run twice.
-- Lets signed-in members read every member's email again. Use it only together
-- with the previous app build, which asks for email on every profile read.
grant select (email) on public.alumni_profiles to authenticated;
