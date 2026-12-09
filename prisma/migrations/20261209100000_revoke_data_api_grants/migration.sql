-- Supabase grants every privilege on `public` to the Data API roles (`anon`, `authenticated`), for
-- existing objects and, through default privileges, for every object `postgres` creates later.
-- The app never uses the Data API (Prisma connects as `postgres`, the owner), so these grants are
-- only attack surface: RLS hides the rows but not everything (TRUNCATE ignores RLS). They are
-- revoked here, defaults included, so tables created by future migrations get none either.
-- Default privileges of `supabase_admin` are left alone: `postgres` cannot change them, and that
-- role creates nothing in `public` for this app.
-- The roles only exist on Supabase: a plain local Postgres (or Prisma's shadow database) skips it.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon')
        AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
        REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
        REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
        REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;
        ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON TABLES FROM anon, authenticated;
        ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
        ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
    END IF;
END
$$;
