-- ============================================================
-- Xtract — Migration 0003: RLS lockdown on Blueprint-era tables
-- Run this in the Supabase SQL Editor (Project > SQL Editor)
-- ============================================================
-- Fixes Supabase Security Advisor "RLS Disabled in Public" on the tables
-- below. The frontend never talks to Supabase directly — only FastAPI does,
-- via DATABASE_URL as the `postgres` table owner, which bypasses RLS. So:
-- RLS on with NO policies (deny-all for PostgREST) + revoke every grant from
-- the anon/authenticated API roles. Idempotent; safe to re-run.
--
-- RULE: every new table in `public` must enable RLS in the same migration
-- that creates it.

ALTER TABLE public.projects           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blueprints         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blueprint_fields   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.extraction_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.llm_calls          ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE
    public.projects,
    public.blueprints,
    public.blueprint_fields,
    public.extraction_results,
    public.llm_calls
FROM anon, authenticated;

-- Tables SQLAlchemy creates later must not inherit Supabase's default
-- anon/authenticated grants.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
    REVOKE ALL ON TABLES FROM anon, authenticated;
