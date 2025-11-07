# Troubleshooting Edge Function "Unauthorized" Error

The Edge Function is returning "Unauthorized" which means:
1. ✅ The request is reaching the Edge Function
2. ✅ The Authorization header is being received
3. ❌ The token verification is failing

## Possible Causes:

1. **Token format issue**: The Edge Function might not be reading the token correctly
2. **Token expiration**: The access token might have expired
3. **getUser() method issue**: The way we're calling `getUser()` in the Edge Function might not work

## Solution:

The Edge Function needs to verify the JWT token directly instead of using `getUser()`. Here's the fix:

### Update Edge Function to verify JWT directly:

Instead of:
```typescript
const supabaseClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
  global: { headers: { Authorization: authHeader } },
});

const { data: callerData, error: callerError } = await supabaseClient.auth.getUser();
```

Use:
```typescript
// Extract token from Bearer header
const token = authHeader.replace('Bearer ', '');

// Verify token using Supabase's JWT verification
const supabaseClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
const { data: { user }, error } = await supabaseClient.auth.getUser(token);

if (error || !user) {
  return new Response(JSON.stringify({ error: "Unauthorized" }), {
    status: 401,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
```

## Quick Check:

1. **Check Edge Function logs**:
   ```bash
   supabase functions logs create-user --project-ref gyqgietzqratsqthzxpl
   ```

2. **Verify the function is deployed**:
   ```bash
   supabase functions list --project-ref gyqgietzqratsqthzxpl
   ```

3. **Check if secrets are set**:
   ```bash
   supabase secrets list --project-ref gyqgietzqratsqthzxpl
   ```

## Alternative: Skip authentication check temporarily

If you want to test quickly, you can temporarily skip the authentication check in the Edge Function (NOT recommended for production):

```typescript
// TEMPORARY: Skip auth check for testing
// const { data: callerData, error: callerError } = await supabaseClient.auth.getUser();
// if (callerError || !callerData?.user) {
//   return new Response(JSON.stringify({ error: "Unauthorized" }), {
//     status: 401,
//     headers: { ...corsHeaders, "Content-Type": "application/json" },
//   });
// }
```

But this is NOT secure - only use for testing!

