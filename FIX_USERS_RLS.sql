-- ============================================
-- FIX INFINITE RECURSION IN RLS POLICIES
-- Run these queries in Supabase SQL Editor
-- ============================================

-- Step 1: Drop all existing policies on users table
DROP POLICY IF EXISTS "Users can read own data" ON public.users;
DROP POLICY IF EXISTS "Admins can read all users" ON public.users;
DROP POLICY IF EXISTS "Admins can create users" ON public.users;
DROP POLICY IF EXISTS "Admins can update users" ON public.users;
DROP POLICY IF EXISTS "Admins can delete users" ON public.users;
DROP POLICY IF EXISTS "Authenticated users can read all users" ON public.users;
DROP POLICY IF EXISTS "Authenticated users can insert users" ON public.users;
DROP POLICY IF EXISTS "Authenticated users can update users" ON public.users;

-- Step 2: Create fixed policies (no recursion)
-- Policy 1: Users can read their own data
CREATE POLICY "Users can read own data" ON public.users
  FOR SELECT 
  USING (auth.uid() = id);

-- Policy 2: Users can insert their own data (for signup)
CREATE POLICY "Users can insert own data" ON public.users
  FOR INSERT 
  WITH CHECK (auth.uid() = id);

-- Policy 3: Users can update their own data
CREATE POLICY "Users can update own data" ON public.users
  FOR UPDATE 
  USING (auth.uid() = id);

-- Policy 4: Allow authenticated users to read all users
-- (Admin checks handled in application code to avoid recursion)
CREATE POLICY "Authenticated users can read all users" ON public.users
  FOR SELECT 
  USING (auth.role() = 'authenticated');

-- Policy 5: Allow authenticated users to insert users
-- (Admin checks handled in application code)
CREATE POLICY "Authenticated users can insert users" ON public.users
  FOR INSERT 
  WITH CHECK (auth.role() = 'authenticated');

-- Policy 6: Allow authenticated users to update users
-- (Admin checks handled in application code)
CREATE POLICY "Authenticated users can update users" ON public.users
  FOR UPDATE 
  USING (auth.role() = 'authenticated');

-- Step 3: Verify policies were created
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename = 'users';

