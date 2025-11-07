# Login Troubleshooting Guide

## Common Login Issues and Solutions

### Issue 1: "Invalid email or password"
**Possible causes:**
- User doesn't exist in Supabase Auth
- Wrong password
- Email confirmation required

**Solution:**
1. Go to Supabase Dashboard → Authentication → Users
2. Check if your user exists
3. If not, create the user:
   - Click "Add user" → "Create new user"
   - Enter email and password
   - **Check "Auto Confirm User"** (important!)
   - Click "Create user"
4. Make sure the user exists in `public.users` table:
   ```sql
   SELECT * FROM public.users WHERE email = 'your-email@example.com';
   ```
5. If user doesn't exist in `public.users`, run:
   ```sql
   INSERT INTO public.users (id, email, role, display_name)
   VALUES (
     'USER_UID_FROM_AUTH_USERS',
     'your-email@example.com',
     'admin',
     'Your Name'
   );
   ```

### Issue 2: "User account not found"
**Cause:** User exists in Supabase Auth but not in `public.users` table

**Solution:**
1. Get the user UID from Supabase Dashboard → Authentication → Users
2. Run this SQL in SQL Editor:
   ```sql
   INSERT INTO public.users (id, email, role, display_name)
   VALUES (
     'PASTE_USER_UID_HERE',
     'your-email@example.com',
     'admin',
     'Your Name'
   );
   ```

### Issue 3: Login succeeds but stays on login screen
**Cause:** AuthWrapper not detecting auth state change

**Solution:**
- The app should automatically redirect after successful login
- If it doesn't, check browser console for errors
- Try refreshing the page

### Issue 4: "Email not confirmed"
**Cause:** Email confirmation is required in Supabase settings

**Solution:**
1. Go to Supabase Dashboard → Authentication → Providers → Email
2. Disable "Confirm email" (for development)
   OR
3. Check your email and click the confirmation link

### Issue 5: Supabase connection error
**Cause:** Wrong API keys or Supabase not initialized

**Solution:**
1. Check `lib/services/supabase_service.dart` has correct:
   - Project URL
   - Anon key
2. Make sure Supabase project is active
3. Check browser console for connection errors

## Quick Test Steps

1. **Verify Supabase Connection:**
   - Open browser console (F12)
   - Look for any Supabase connection errors

2. **Check User Exists:**
   - Go to Supabase Dashboard → Authentication → Users
   - Verify your user exists and is confirmed

3. **Check User in Database:**
   - Go to Supabase Dashboard → Table Editor → users
   - Verify your user exists with correct role

4. **Test Login:**
   - Try logging in with your credentials
   - Check the error message shown
   - Check browser console for detailed errors

## Still Not Working?

Share:
1. The exact error message you see
2. Browser console errors (F12 → Console tab)
3. Whether the user exists in Supabase Auth
4. Whether the user exists in `public.users` table

