-- Hide member emails from other members.
--
-- Before: the authenticated API role (and, on the old project, anon too) had a
-- column grant on alumni_profiles.email. Any signed-in member could read the
-- email of every verified alumnus, even where no screen showed it.
--
-- After:
--   * anon and authenticated cannot read, filter or sort on alumni_profiles.email.
--     "select email" or ".eq('email', ...)": permission denied for column email.
--   * Your own email comes from your sign-in (auth.users) and from
--     claim_alumni_profile(), which returns only your own row.
--   * Admins keep emails through the admin_* functions (SECURITY DEFINER).
--   * The dashboard (postgres), service_role, seed files and every SECURITY
--     DEFINER function are unchanged: Farrel still sees and edits every email.
--   * No other column changes. A role that had no select keeps none (live
--     anon stays locked out).
--
-- Deploy together with the app build that no longer asks for email in
-- kProfileColumns. The previous build fails every profile read.
--
-- Idempotent. Rollback: supabase/rollback_hide_member_email.sql.

do $$
declare
  r text;
  cols text;
begin
  foreach r in array array['anon', 'authenticated'] loop
    -- A table-wide select covers email, so swap it for column grants first.
    if has_table_privilege(r, 'public.alumni_profiles', 'select') then
      execute format('revoke select on public.alumni_profiles from %I', r);
      select string_agg(format('%I', column_name), ', ' order by ordinal_position)
        into cols
        from information_schema.columns
       where table_schema = 'public'
         and table_name = 'alumni_profiles'
         and column_name <> 'email';
      execute format('grant select (%s) on public.alumni_profiles to %I', cols, r);
    end if;
    execute format('revoke select (email) on public.alumni_profiles from %I', r);
  end loop;
end $$;
