-- ============================================
-- ADD MISSING COLUMNS TO ALL TABLES
-- Run this in Supabase SQL Editor
-- ============================================

-- Add missing columns to branches table
ALTER TABLE public.branches 
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS phone_number TEXT;

-- Add missing columns to universities table
ALTER TABLE public.universities 
ADD COLUMN IF NOT EXISTS website TEXT,
ADD COLUMN IF NOT EXISTS email TEXT,
ADD COLUMN IF NOT EXISTS phone_number TEXT,
ADD COLUMN IF NOT EXISTS description TEXT;

-- Verify columns were added
SELECT 'branches' as table_name, column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'branches' 
UNION ALL
SELECT 'universities' as table_name, column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'universities'
ORDER BY table_name, column_name;

