-- ====================================================================
-- SKEMA DATABASE SUPABASE: UQUUDUL JUMAAN (TQN SURYALAYA)
-- Jalankan skrip ini di: Supabase Dashboard -> SQL Editor -> New Query
-- ====================================================================

-- 1. TABEL PROFIL PENGGUNA (ROLE: admin, editor, jamaah)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  full_name TEXT,
  role TEXT DEFAULT 'jamaah' CHECK (role IN ('admin', 'editor', 'jamaah')),
  fcm_token TEXT,
  created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Trigger otomatis membuat profile saat pengguna register di Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Ikhwan TQN'),
    COALESCE(NEW.raw_user_meta_data->>'role', 'jamaah')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 2. TABEL LIVE STREAMING MANAQIBAN & PENGAJIAN
CREATE TABLE IF NOT EXISTS public.live_streaming_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT,
  youtube_url TEXT NOT NULL,
  scheduled_at TIMESTAMPTZ NOT NULL,
  status TEXT DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'live', 'ended')),
  notified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 3. TABEL ARTIKEL & BERITA PESANTREN
CREATE TABLE IF NOT EXISTS public.articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  category TEXT DEFAULT 'Berita' CHECK (category IN ('Berita', 'Tausiyah', 'Agenda', 'Khidmah')),
  image_url TEXT,
  is_published BOOLEAN DEFAULT true,
  notified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 4. TABEL JADWAL RESMI MANAQIBAN (Ketetapan Pondok)
CREATE TABLE IF NOT EXISTS public.manaqiban_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  hijri_month INT NOT NULL,
  hijri_year INT NOT NULL,
  official_date DATE NOT NULL,
  is_shifted BOOLEAN DEFAULT false,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 5. ROW LEVEL SECURITY (RLS) POLICIES
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_streaming_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.manaqiban_schedules ENABLE ROW LEVEL SECURITY;

-- Helper function: cek apakah user saat ini adalah admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Policies Profiles:
-- Pengguna bisa membaca & mengedit profilnya sendiri
CREATE POLICY "Users can view own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);
-- Admin bisa melihat semua profile (untuk list jamaah)
CREATE POLICY "Admins can view all profiles" ON public.profiles FOR SELECT USING (public.is_admin());

-- Policies Live Streaming:
-- Semua orang (termasuk tamu tanpa login) bisa melihat live streaming
CREATE POLICY "Public read live events" ON public.live_streaming_events FOR SELECT USING (true);
-- Hanya admin yang bisa create, update, delete
CREATE POLICY "Admins manage live events" ON public.live_streaming_events FOR ALL USING (public.is_admin());

-- Policies Articles:
-- Semua orang bisa membaca artikel yang di-publish
CREATE POLICY "Public read published articles" ON public.articles FOR SELECT USING (is_published = true);
CREATE POLICY "Admins manage articles" ON public.articles FOR ALL USING (public.is_admin());

-- Policies Manaqiban Schedules:
-- Semua orang bisa melihat jadwal
CREATE POLICY "Public read manaqiban schedules" ON public.manaqiban_schedules FOR SELECT USING (true);
CREATE POLICY "Admins manage manaqiban schedules" ON public.manaqiban_schedules FOR ALL USING (public.is_admin());

-- Sample Data (Awal):
INSERT INTO public.live_streaming_events (title, description, youtube_url, scheduled_at, status)
VALUES (
  'Siaran Langsung Manaqiban Syaikh Abdul Qodir Al-Jailani Qs.',
  'Amaliah Manaqiban rutin disiarkan langsung dari Masjid Nurul Asrar Pondok Pesantren Suryalaya.',
  'https://www.youtube.com',
  NOW() + INTERVAL '3 days',
  'upcoming'
) ON CONFLICT DO NOTHING;

