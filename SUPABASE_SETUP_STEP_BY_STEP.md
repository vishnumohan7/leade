# Complete Supabase Setup Guide - Step by Step

## Part 1: Create Supabase Account and Project

### Step 1: Sign Up for Supabase
1. Go to **https://app.supabase.com**
2. Click **"Start your project"** or **"Sign Up"**
3. Sign up using:
   - GitHub account (recommended), OR
   - Email address
4. Verify your email if needed

### Step 2: Create a New Project
1. After logging in, you'll see the dashboard
2. Click the **"New Project"** button (usually green, top right)
3. Fill in the project details:
   - **Name**: Enter `leade-crm` (or any name you prefer)
   - **Database Password**: Create a strong password (SAVE THIS - you'll need it!)
     - Example: `MySecurePassword123!`
   - **Region**: Choose the closest region to you
     - Examples: `US East`, `EU West`, `Asia Pacific`
4. Click **"Create new project"**
5. **Wait 2-3 minutes** for the project to be created (you'll see a loading screen)

### Step 3: Get Your API Keys
1. Once your project is ready, you'll see the dashboard
2. Click on **"Settings"** (gear icon) in the left sidebar
3. Click on **"API"** under Project Settings
4. You'll see two important values:
   - **Project URL**: Looks like `https://xxxxxxxxxxxxx.supabase.co`
     - Copy this entire URL
   - **anon public key**: A long string starting with `eyJ...`
     - Click the eye icon to reveal it, then copy it
5. **Save both values** - you'll need them in the next step

---

## Part 2: Update Your Flutter App

### Step 4: Update Supabase Service File
1. Open your project in your code editor
2. Open the file: `lib/services/supabase_service.dart`
3. Replace the placeholder values:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'PASTE_YOUR_PROJECT_URL_HERE', // From Step 3
      anonKey: 'PASTE_YOUR_ANON_KEY_HERE', // From Step 3
      debug: false, // Set to true for development logs
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
```

**Example:**
```dart
await Supabase.initialize(
  url: 'https://abcdefghijklmnop.supabase.co',
  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYxNjIzOTAyMiwiZXhwIjoxOTMxODE1MDIyfQ.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
  debug: false,
);
```

---

## Part 3: Set Up Database Tables

### Step 5: Open SQL Editor
1. In Supabase dashboard, click **"SQL Editor"** in the left sidebar
2. Click **"New query"** button

### Step 6: Create Users Table
Copy and paste this SQL code, then click **"Run"**:

```sql
-- Users table (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT NOT NULL,
  display_name TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin', 'manager', 'counsellor')),
  business_id UUID,
  branch_id UUID,
  manager_id UUID,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Step 7: Create Businesses Table
Click **"New query"** again, paste this, and click **"Run"**:

```sql
-- Businesses table
CREATE TABLE IF NOT EXISTS public.businesses (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  address TEXT,
  office_number TEXT,
  gst_number TEXT,
  registration_number TEXT,
  email TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Step 8: Create Branches Table
Click **"New query"**, paste this, and click **"Run"**:

```sql
-- Branches table
CREATE TABLE IF NOT EXISTS public.branches (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  business_id UUID REFERENCES public.businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Step 9: Create Universities Table
Click **"New query"**, paste this, and click **"Run"**:

```sql
-- Universities table
CREATE TABLE IF NOT EXISTS public.universities (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  location TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Step 10: Create Students Table
Click **"New query"**, paste this, and click **"Run"**:

```sql
-- Students table
CREATE TABLE IF NOT EXISTS public.students (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  highest_qualification TEXT,
  email TEXT,
  phone_number TEXT,
  parents_details TEXT,
  parents_contact_number TEXT,
  course_enquired_for TEXT,
  lead_id UUID,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Step 11: Create Leads Table
Click **"New query"**, paste this, and click **"Run"**:

```sql
-- Leads table
CREATE TABLE IF NOT EXISTS public.leads (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  company TEXT NOT NULL,
  title TEXT,
  status TEXT NOT NULL DEFAULT 'new',
  notes TEXT,
  estimated_value DECIMAL,
  business_id UUID REFERENCES public.businesses(id),
  branch_id UUID REFERENCES public.branches(id),
  manager_id UUID REFERENCES public.users(id),
  counsellor_id UUID REFERENCES public.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

---

## Part 4: Enable Row Level Security (RLS)

### Step 12: Enable RLS on All Tables
Run this query (one at a time):

```sql
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.universities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
```

### Step 13: Create Security Policies
Run these queries one by one:

**Policy 1: Users can read their own data**
```sql
CREATE POLICY "Users can read own data" ON public.users
  FOR SELECT USING (auth.uid() = id);
```

**Policy 2: Admins can read all users**
```sql
CREATE POLICY "Admins can read all users" ON public.users
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
```

**Policy 3: Admins can create users**
```sql
CREATE POLICY "Admins can create users" ON public.users
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
```

**Policy 4: Allow authenticated users to read businesses**
```sql
CREATE POLICY "Authenticated users can read businesses" ON public.businesses
  FOR SELECT USING (auth.role() = 'authenticated');
```

**Policy 5: Admins can manage businesses**
```sql
CREATE POLICY "Admins can manage businesses" ON public.businesses
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
```

**Policy 6: Similar policies for other tables**
```sql
-- Branches
CREATE POLICY "Authenticated users can read branches" ON public.branches
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage branches" ON public.branches
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Universities
CREATE POLICY "Authenticated users can read universities" ON public.universities
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Authenticated users can manage universities" ON public.universities
  FOR ALL USING (auth.role() = 'authenticated');

-- Students
CREATE POLICY "Authenticated users can read students" ON public.students
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Authenticated users can manage students" ON public.students
  FOR ALL USING (auth.role() = 'authenticated');

-- Leads
CREATE POLICY "Authenticated users can read leads" ON public.leads
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Authenticated users can manage leads" ON public.leads
  FOR ALL USING (auth.role() = 'authenticated');
```

---

## Part 5: Enable Email Authentication

### Step 14: Configure Email Auth
1. In Supabase dashboard, click **"Authentication"** in the left sidebar
2. Click **"Providers"** tab
3. Find **"Email"** provider
4. Make sure it's **enabled** (toggle should be ON)
5. (Optional) Configure email templates if needed

---

## Part 6: Update Your Flutter App

### Step 15: Update main.dart
Open `lib/main.dart` and update it:

```dart
import 'package:flutter/material.dart';
import 'services/supabase_service.dart'; // Changed from firebase_service
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'models/user.dart';
import 'screens/login_screen.dart';
import 'screens/dashboards.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage service
  await StorageService.init();
  
  try {
    await SupabaseService.initialize(); // Changed from FirebaseService
  } catch (e) {
    debugPrint('Supabase initialization error: $e');
  }
  
  runApp(const LeadeApp());
}
```

### Step 16: Update main.dart AuthWrapper
Update the auth state stream:

```dart
class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final user = snapshot.data?.session?.user;
        
        // If user is logged in, show appropriate dashboard based on role
        if (user != null) {
          return FutureBuilder<AppUser?>(
            future: authService.getCurrentUserData(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              final appUser = userSnapshot.data;
              if (appUser == null) {
                return const LoginScreen();
              }
              
              // Route to appropriate dashboard based on role
              switch (appUser.role) {
                case UserRole.admin:
                  return const AdminDashboard();
                case UserRole.manager:
                  return const ManagerDashboard();
                case UserRole.counsellor:
                  return const CounsellorDashboard();
              }
            },
          );
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
```

---

## Part 7: Create Your First Admin User

### Step 17: Create Admin User via Supabase Dashboard
1. Go to **"Authentication"** → **"Users"** in Supabase dashboard
2. Click **"Add user"** → **"Create new user"**
3. Enter:
   - **Email**: `admin@example.com` (use your email)
   - **Password**: Create a password
   - **Auto Confirm User**: Check this box
4. Click **"Create user"**
5. Copy the **User UID** (you'll need it)

### Step 18: Add Admin Role to User
Go to SQL Editor and run:

```sql
-- Replace 'USER_UID_HERE' with the actual UID from Step 17
INSERT INTO public.users (id, email, role, display_name)
VALUES ('USER_UID_HERE', 'admin@example.com', 'admin', 'Admin User');
```

**Example:**
```sql
INSERT INTO public.users (id, email, role, display_name)
VALUES ('123e4567-e89b-12d3-a456-426614174000', 'admin@example.com', 'admin', 'Admin User');
```

---

## Part 8: Test Your App

### Step 19: Run Your App
1. Save all files
2. Run: `flutter pub get` (if you haven't already)
3. Run: `flutter run -d chrome` (for web) or `flutter run` (for mobile)
4. Try logging in with your admin credentials

---

## Troubleshooting

### Problem: "Invalid API key"
- **Solution**: Double-check your Project URL and anon key in `supabase_service.dart`
- Make sure there are no extra spaces or quotes

### Problem: "Table does not exist"
- **Solution**: Make sure you ran all the SQL queries in Steps 6-11
- Check the "Table Editor" in Supabase dashboard to verify tables exist

### Problem: "Permission denied"
- **Solution**: Make sure you ran the RLS policies in Steps 12-13
- Check that your user has the correct role

### Problem: "Cannot sign in"
- **Solution**: 
  - Make sure Email provider is enabled (Step 14)
  - Make sure you created the user in the `public.users` table (Step 18)
  - Check that "Auto Confirm User" was checked when creating the user

---

## Next Steps

After completing these steps:
1. ✅ Your app should connect to Supabase
2. ✅ You can log in as admin
3. ✅ You can create managers/counsellors **without being logged out**!
4. ✅ All your data will be stored in PostgreSQL

If you get stuck at any step, let me know which step number and what error you're seeing!

