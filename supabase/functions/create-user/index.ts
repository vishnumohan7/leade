// import { createClient } from "npm:@supabase/supabase-js@2.31.0";

// const corsHeaders = {
//   "Access-Control-Allow-Origin": "*",
//   "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
//   "Access-Control-Allow-Methods": "POST, OPTIONS",
// };

// type ReqBody = {
//   email: string;
//   password: string;
//   displayName: string;
//   role: string;
//   businessId?: string | null;
//   branchId?: string | null;
//   managerId?: string | null;
// };

// // Updated to match your app's roles: admin, manager, counsellor
// const ROLE_WHITELIST = ["admin", "manager", "counsellor"];

// Deno.serve(async (req: Request) => {
//   // Handle CORS preflight requests
//   if (req.method === "OPTIONS") {
//     return new Response("ok", { headers: corsHeaders });
//   }

//   if (req.method !== "POST") {
//     return new Response(JSON.stringify({ error: "Method not allowed" }), {
//       status: 405,
//       headers: { ...corsHeaders, "Content-Type": "application/json" },
//     });
//   }

//   try {
//     // Get the authorization header
//     const authHeader = req.headers.get("authorization") || req.headers.get("Authorization");
//     if (!authHeader) {
//       return new Response(JSON.stringify({ error: "Missing authorization header" }), {
//         status: 401,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     // Extract token from Bearer header
//     const token = authHeader.replace(/^Bearer\s+/i, "");

//     // Create Supabase admin client (service role)
//     const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
//     const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
//     if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
//       return new Response(JSON.stringify({ error: "Server configuration missing" }), {
//         status: 500,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     const supabaseAdmin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
//       auth: { autoRefreshToken: false, persistSession: false },
//     });

//     // Create Supabase client for caller to verify authentication
//     const SUPABASE_ANON_KEY = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
//     if (!SUPABASE_ANON_KEY) {
//       return new Response(JSON.stringify({ error: "Server configuration missing" }), {
//         status: 500,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     // Verify caller is authenticated by passing token directly to getUser()
//     const supabaseClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
//     const { data: callerData, error: callerError } = await supabaseClient.auth.getUser(token);

//     if (callerError || !callerData?.user) {
//       console.error("Auth error:", callerError);
//       return new Response(JSON.stringify({ error: "Unauthorized" }), {
//         status: 401,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     // Optional: check caller role/claims (example)
//     // const callerRole = callerData.user.user_metadata?.role ?? (callerData.user.app_metadata?.role ?? null);
//     // if (callerRole !== "admin") { ... } // enforce only admins can create users

//     // Parse request body
//     let body: ReqBody;
//     try {
//       body = (await req.json()) as ReqBody;
//     } catch (e) {
//       return new Response(JSON.stringify({ error: "Invalid JSON body" }), {
//         status: 400,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     const email = (body.email || "").toLowerCase().trim();
//     const password = (body.password || "").trim();
//     const displayName = (body.displayName || "").trim();
//     const role = (body.role || "").trim();

//     if (!email || !password || !displayName || !role) {
//       return new Response(
//         JSON.stringify({ error: "Missing required fields: email, password, displayName, role" }),
//         { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
//       );
//     }

//     // Basic validation
//     if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
//       return new Response(JSON.stringify({ error: "Invalid email format" }), {
//         status: 400,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }
//     if (password.length < 8) {
//       return new Response(JSON.stringify({ error: "Password must be at least 8 characters" }), {
//         status: 400,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }
//     if (!ROLE_WHITELIST.includes(role)) {
//       return new Response(
//         JSON.stringify({ error: `Invalid role. Must be one of: ${ROLE_WHITELIST.join(", ")}` }),
//         { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
//       );
//     }

//     // Create user using Admin API (doesn't sign them in)
//     const { data: newUserData, error: createError } = await supabaseAdmin.auth.admin.createUser({
//       email,
//       password,
//       email_confirm: true,
//       user_metadata: { display_name: displayName, role },
//     });

//     if (createError || !newUserData?.user) {
//       // Do not expose raw error in production; return a concise message
//       return new Response(JSON.stringify({ error: createError?.message ?? "Failed to create user" }), {
//         status: 400,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     const newUser = newUserData.user;

//     // Insert profile into users table
//     const { error: profileError } = await supabaseAdmin.from("users").insert({
//       id: newUser.id,
//       email,
//       display_name: displayName,
//       role,
//       business_id: body.businessId ?? null,
//       branch_id: body.branchId ?? null,
//       manager_id: body.managerId ?? null,
//       created_at: new Date().toISOString(),
//     });

//     if (profileError) {
//       // rollback auth user creation; handle delete error gracefully
//       try {
//         await supabaseAdmin.auth.admin.deleteUser(newUser.id);
//       } catch (delErr) {
//         // ignore
//       }
//       return new Response(JSON.stringify({ error: "Failed to create user profile" }), {
//         status: 500,
//         headers: { ...corsHeaders, "Content-Type": "application/json" },
//       });
//     }

//     // Success response (minimal user info)
//     return new Response(
//       JSON.stringify({
//         success: true,
//         user: {
//           uid: newUser.id,
//           email: newUser.email,
//           displayName,
//           role,
//           businessId: body.businessId ?? null,
//           branchId: body.branchId ?? null,
//           managerId: body.managerId ?? null,
//         },
//       }),
//       { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
//     );
//   } catch (err: unknown) {
//     // Minimal error output
//     const msg = err instanceof Error ? err.message : "Unknown error";
//     return new Response(JSON.stringify({ error: msg }), {
//       status: 500,
//       headers: { ...corsHeaders, "Content-Type": "application/json" },
//     });
//   }
// });
