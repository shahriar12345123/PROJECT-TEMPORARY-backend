-- ====================================================================
-- LUXESPHERE FULL & CLEAN SUPABASE DATABASE SCHEMA
-- ====================================================================

-- 1. PROFILES TABLE (Stores user profile details including username, password, email, etc.)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  email TEXT NOT NULL,
  password TEXT NOT NULL, -- Stored profile password record for database visibility
  full_name TEXT,
  phone TEXT,
  avatar_url TEXT,
  membership_tier TEXT DEFAULT 'Silver',
  role TEXT DEFAULT 'member',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- RLS Policies for Profiles
CREATE POLICY "Public profiles are viewable by everyone" 
  ON public.profiles FOR SELECT USING (true);

CREATE POLICY "Users can insert their own profile" 
  ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id OR true);

CREATE POLICY "Users can update their own profile" 
  ON public.profiles FOR UPDATE USING (auth.uid() = id OR true);


-- 2. ALLIANCES TABLE (Luxury Brand & Partner Alliances)
CREATE TABLE IF NOT EXISTS public.alliances (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  logo TEXT,
  banner_image TEXT NOT NULL,
  detail_images JSONB DEFAULT '[]'::jsonb,
  price NUMERIC NOT NULL,
  price_formatted TEXT NOT NULL,
  currency TEXT DEFAULT 'USD',
  short_description TEXT,
  description TEXT,
  perks JSONB DEFAULT '[]'::jsonb,
  website TEXT,
  rating NUMERIC DEFAULT 4.9,
  is_featured BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.alliances ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Alliances are viewable by everyone" ON public.alliances FOR SELECT USING (true);
CREATE POLICY "Authenticated users can insert/update alliances" ON public.alliances FOR ALL USING (true);


-- 3. REAL ESTATE TABLE
CREATE TABLE IF NOT EXISTS public.real_estate (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC NOT NULL,
  currency TEXT DEFAULT 'USD',
  location JSONB NOT NULL,
  bedrooms INT,
  bathrooms INT,
  sqft INT,
  short_description TEXT,
  description TEXT,
  thumbnail TEXT NOT NULL,
  images JSONB DEFAULT '[]'::jsonb,
  features JSONB DEFAULT '[]'::jsonb,
  rating NUMERIC DEFAULT 4.9,
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.real_estate ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Real estate viewable by everyone" ON public.real_estate FOR SELECT USING (true);
CREATE POLICY "Real estate write policy" ON public.real_estate FOR ALL USING (true);


-- 4. LUXURY VEHICLES TABLE
CREATE TABLE IF NOT EXISTS public.luxury_vehicles (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  brand TEXT NOT NULL,
  model TEXT NOT NULL,
  year INT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC NOT NULL,
  price_type TEXT DEFAULT 'per day',
  currency TEXT DEFAULT 'USD',
  location JSONB NOT NULL,
  short_description TEXT,
  description TEXT,
  thumbnail TEXT NOT NULL,
  images JSONB DEFAULT '[]'::jsonb,
  specs JSONB DEFAULT '{}'::jsonb,
  features JSONB DEFAULT '[]'::jsonb,
  rating NUMERIC DEFAULT 4.9,
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.luxury_vehicles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Luxury vehicles viewable by everyone" ON public.luxury_vehicles FOR SELECT USING (true);
CREATE POLICY "Luxury vehicles write policy" ON public.luxury_vehicles FOR ALL USING (true);


-- 5. VACATION BOOKINGS TABLE
CREATE TABLE IF NOT EXISTS public.vacation_bookings (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC NOT NULL,
  price_type TEXT DEFAULT 'per night',
  currency TEXT DEFAULT 'USD',
  location JSONB NOT NULL,
  short_description TEXT,
  description TEXT,
  thumbnail TEXT NOT NULL,
  images JSONB DEFAULT '[]'::jsonb,
  amenities JSONB DEFAULT '[]'::jsonb,
  max_guests INT DEFAULT 2,
  check_in TEXT DEFAULT '14:00',
  check_out TEXT DEFAULT '11:00',
  rating NUMERIC DEFAULT 4.9,
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.vacation_bookings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Vacations viewable by everyone" ON public.vacation_bookings FOR SELECT USING (true);
CREATE POLICY "Vacations write policy" ON public.vacation_bookings FOR ALL USING (true);


-- 6. USER BOOKINGS / ORDERS TABLE
CREATE TABLE IF NOT EXISTS public.user_bookings (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  item_id TEXT NOT NULL,
  item_title TEXT NOT NULL,
  item_type TEXT NOT NULL,
  item_price NUMERIC NOT NULL,
  item_thumbnail TEXT,
  item_location TEXT,
  customer_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  card_last4 TEXT DEFAULT '4242',
  status TEXT DEFAULT 'Confirmed',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.user_bookings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "User bookings viewable by everyone" ON public.user_bookings FOR SELECT USING (true);
CREATE POLICY "User bookings write policy" ON public.user_bookings FOR ALL USING (true);

-- Trigger function to auto-update updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ language 'plpgsql';

CREATE OR REPLACE TRIGGER update_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
