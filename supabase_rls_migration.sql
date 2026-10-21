-- ============================================================
-- Xtract — Supabase RLS lockdown (bootstrap / reset)
-- Run this in the Supabase SQL Editor (Project > SQL Editor).
-- Safe before or after the first backend startup: missing tables are
-- skipped; re-run after the first backend startup creates the tables.
-- ============================================================
-- The backend connects via DATABASE_URL as the `postgres` table owner,
-- which bypasses RLS — all backend operations work unchanged. The frontend
-- never talks to Supabase directly, so no policies are defined: RLS with no
-- policies + no anon/authenticated grants = PostgREST returns nothing.
--
-- RULE: every new table in `public` must enable RLS in the same migration
-- that creates it, and be added to the list below.

DO $$
DECLARE
    t text;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'users', 'projects', 'blueprints', 'blueprint_fields', 'jobs',
        'job_pages', 'extraction_results', 'gemini_quota', 'llm_calls'
    ] LOOP
        IF to_regclass('public.' || t) IS NOT NULL THEN
            EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
            EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, authenticated', t);
        END IF;
    END LOOP;
END $$;

-- Tables created later (e.g. by SQLAlchemy create_all) get no API-role grants.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
    REVOKE ALL ON TABLES FROM anon, authenticated;
