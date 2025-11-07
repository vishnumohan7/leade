# Supabase Edge Function Setup Guide

This guide will help you set up the Edge Function to create users without signing them in, which prevents the admin from being logged out.

## Step 1: Install Supabase CLI

1. **Install Supabase CLI:**
   ```bash
   # macOS
   brew install supabase/tap/supabase
   
   # Windows (using Scoop)
   scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
   scoop install supabase
   
   # Linux
   curl -fsSL https://supabase.com/install.sh | sh
   ```

2. **Verify installation:**
   ```bash
   supabase --version
   ```

## Step 2: Login to Supabase

```bash
supabase login
```

This will open your browser to authenticate.

## Step 3: Link Your Project

```bash
cd /Users/vishnumk/StudioProjects/leade
supabase link --project-ref gyqgietzqratsqthzxpl
```

When prompted, enter your database password.

## Step 4: Get Your Service Role Key

1. Go to your Supabase Dashboard: https://supabase.com/dashboard/project/gyqgietzqratsqthzxpl
2. Go to **Settings** → **API**
3. Copy the **service_role** key (NOT the anon key - keep this secret!)
4. You'll need this for the Edge Function

## Step 5: Deploy the Edge Function

1. **Make sure you're in the project directory:**
   ```bash
   cd /Users/vishnumk/StudioProjects/leade
   ```

2. **Deploy the function:**
   ```bash
   supabase functions deploy create-user
   ```

3. **Set the service role key as a secret:**
   ```bash
   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
   ```

   Replace `your_service_role_key_here` with your actual service role key from Step 4.

## Step 6: Test the Function

You can test the function using curl:

```bash
curl -X POST \
  'https://gyqgietzqratsqthzxpl.supabase.co/functions/v1/create-user' \
  -H 'Authorization: Bearer YOUR_ANON_KEY' \
  -H 'Content-Type: application/json' \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123",
    "displayName": "Test User",
    "role": "counsellor",
    "businessId": null,
    "branchId": null,
    "managerId": null
  }'
```

Replace `YOUR_ANON_KEY` with your anon key.

## Step 7: Update Flutter Code

The Flutter code has been updated to use the Edge Function. Make sure you've accepted the changes to `auth_service.dart`.

## Troubleshooting

### Error: "Function not found"
- Make sure you deployed the function: `supabase functions deploy create-user`
- Check that you're using the correct project ref

### Error: "Unauthorized"
- Make sure you're passing the Authorization header with a valid access token
- The user making the request must be authenticated

### Error: "Missing service role key"
- Make sure you set the secret: `supabase secrets set SUPABASE_SERVICE_ROLE_KEY=...`
- The service role key must be set as a secret, not hardcoded

### Function works but user creation fails
- Check the Supabase logs: `supabase functions logs create-user`
- Make sure the `users` table exists and has the correct schema
- Verify RLS policies allow the service role to insert into `users` table

## Security Notes

⚠️ **IMPORTANT:**
- The service role key has full admin access to your database
- Never expose it in client-side code
- Only use it in Edge Functions or server-side code
- Keep it secret and secure

## Next Steps

After deploying the Edge Function:
1. Update your Flutter app to use the new `createUserViaEdgeFunction` method
2. Test creating a manager/counsellor from the admin dashboard
3. Verify that the admin stays logged in after user creation

