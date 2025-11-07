# Supabase Migration Guide

## Step 1: Create a Supabase Project

1. Go to https://app.supabase.com
2. Sign up/login
3. Create a new project
4. Wait for the project to be ready (takes ~2 minutes)

## Step 2: Get Your Supabase Credentials

1. Go to Project Settings → API
2. Copy your:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon/public key** (starts with `eyJ...`)

## Step 3: Update Supabase Service

Update `lib/services/supabase_service.dart` with your credentials:
```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

## Step 4: Set Up Database Tables

Run these SQL commands in Supabase SQL Editor:

```sql
-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT NOT NULL,
  display_name TEXT,
  role TEXT NOT NULL CHECK (role IN ('admin', 'manager', 'counsellor')),
  business_id UUID,
  branch_id UUID,
  manager_id UUID,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Businesses table
CREATE TABLE public.businesses (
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

-- Branches table
CREATE TABLE public.branches (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  business_id UUID REFERENCES public.businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Universities table
CREATE TABLE public.universities (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  location TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Students table
CREATE TABLE public.students (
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

-- Leads table
CREATE TABLE public.leads (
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

-- Enable Row Level Security (RLS)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.universities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;

-- Create policies (adjust based on your needs)
-- For now, allow authenticated users to read/write their own data
CREATE POLICY "Users can read own data" ON public.users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Admins can read all users" ON public.users
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can create users" ON public.users
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Similar policies for other tables...
-- (You'll need to create comprehensive RLS policies based on your requirements)
```

## Step 5: Enable Email Auth

1. Go to Authentication → Providers
2. Enable Email provider
3. Configure email templates if needed

## Step 6: Test the Migration

1. Run the app
2. Create an admin user first (you'll need to do this manually or via Supabase dashboard)
3. Test creating managers/counsellors - admin should stay logged in!

## Key Advantages of Supabase:

✅ **Create users without signing them in** - Admin stays logged in!
✅ **Free tier includes serverless functions**
✅ **Better for relational data** - PostgreSQL with proper relationships
✅ **Row Level Security** - Built-in security policies
✅ **Real-time subscriptions** - Built-in real-time updates

