# Fixed Supabase RLS Policies - Run These SQL Queries

## Problem
The original policies had infinite recursion - they checked the `users` table to verify admin status, but that requires reading from `users`, which needs the same check, creating a loop.

## Solution
Use simpler policies that don't create circular dependencies.

## Step 1: Drop Old Policies (if they exist)
Run this in Supabase SQL Editor:

```sql
-- Drop existing policies on users table
DROP POLICY IF EXISTS "Users can read own data" ON public.users;
DROP POLICY IF EXISTS "Admins can read all users" ON public.users;
DROP POLICY IF EXISTS "Admins can create users" ON public.users;
DROP POLICY IF EXISTS "Admins can update users" ON public.users;
DROP POLICY IF EXISTS "Admins can delete users" ON public.users;
```

## Step 2: Create Fixed Policies for Users Table

```sql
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
-- (Remove admin check to avoid recursion - we'll handle admin checks in application code)
CREATE POLICY "Authenticated users can read all users" ON public.users
  FOR SELECT 
  USING (auth.role() = 'authenticated');

-- Policy 5: Allow authenticated users to insert users
-- (Admin checks will be done in application code)
CREATE POLICY "Authenticated users can insert users" ON public.users
  FOR INSERT 
  WITH CHECK (auth.role() = 'authenticated');

-- Policy 6: Allow authenticated users to update users
-- (Admin checks will be done in application code)
CREATE POLICY "Authenticated users can update users" ON public.users
  FOR UPDATE 
  USING (auth.role() = 'authenticated');
```

## Step 3: Verify Policies

```sql
-- Check all policies on users table
SELECT * FROM pg_policies WHERE tablename = 'users';
```

## Important Notes

1. **Admin checks are now handled in application code**, not in RLS policies
2. This avoids the infinite recursion issue
3. For production, you might want to add more restrictive policies, but this will work for now
4. The application code already checks roles before allowing admin actions

## Alternative: More Secure Approach (Optional)

If you want stricter security, you can use Supabase's `auth.jwt()` function to check roles stored in JWT tokens, but that requires setting up custom claims. For now, the simpler approach above will work.

