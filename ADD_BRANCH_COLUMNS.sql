-- ============================================
-- ADD MISSING COLUMNS TO BRANCHES TABLE
-- Run this in Supabase SQL Editor
-- ============================================

-- Add email and phone_number columns to branches table
ALTER TABLE public.branches 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS phone_number TEXT;

-- Verify the columns were added
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'branches' 
ORDER BY ordinal_position;

