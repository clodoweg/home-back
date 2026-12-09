-- Supabase exposes the public schema through PostgREST (Data API) to the `anon` and
-- `authenticated` roles, whose key is public by design. The app never uses that API: it reaches
-- the database through Prisma as the table owner, which bypasses RLS (no FORCE). Enabling RLS
-- without any policy therefore closes PostgREST access while leaving the back unchanged.
-- The older tables had RLS turned on by hand in the Supabase dashboard; it is restated here
-- (idempotent) so that a fresh database gets the same protection. Every new table must add
-- its own `ENABLE ROW LEVEL SECURITY` (checked by __tests__/unit/rls-migrations.test.ts).
ALTER TABLE "User" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "UserGroup" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Notification" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "WebPushSubscription" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "SystemSettings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "SystemState" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "EnedisDailyConsumption" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "EnedisDailyMaxPower" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "EnedisLoadCurve" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DailyUsage" ENABLE ROW LEVEL SECURITY;
