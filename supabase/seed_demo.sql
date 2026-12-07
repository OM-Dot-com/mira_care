-- ============================================================================
-- DEVELOPMENT / DEMO SEED DATA (DO NOT RUN IN PRODUCTION MIGRATIONS)
-- ============================================================================
-- This file contains optional sample data for testing and local demonstration.
-- Run this SQL manually in the Supabase SQL Editor if you want demo records.
-- ============================================================================

-- Ensure services exist (seeded by core_schema migration, but referenced here)
-- Sample seed data can be inserted if test users exist in auth.users.
-- Example: Inserting companion profile for a test user UUID (replace with actual auth.users uuid if needed)

/*
insert into public.companions (
  user_id,
  bio,
  skills,
  city,
  languages,
  verification_status,
  rating_avg,
  rating_count,
  available
) values (
  '00000000-0000-0000-0000-000000000000', -- Replace with valid auth.users uuid
  'Experienced senior companion with 5+ years of hospital escort and caregiving background.',
  ARRAY['Hospital visit assistance', 'Mobility & Wheelchair support', 'Technology & Smartphone help'],
  'New Delhi',
  ARRAY['English', 'Hindi', 'Punjabi'],
  'approved',
  4.90,
  12,
  true
) on conflict (user_id) do nothing;
*/
