-- 旅忆・数字旅行记忆馆 — Supabase 全新项目一键初始化
-- 在 Supabase Dashboard → SQL Editor → New query 中整段执行

-- ========== 1. 用户档案 ==========
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nickname VARCHAR(50) NOT NULL DEFAULT '',
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ========== 2. 日记（鸿蒙 App / Web 共用） ==========
CREATE TABLE IF NOT EXISTS diary_entries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title VARCHAR(200),
  content TEXT NOT NULL DEFAULT '',
  location VARCHAR(200),
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  images JSONB DEFAULT '[]'::jsonb,
  tags JSONB DEFAULT '[]'::jsonb,
  weather VARCHAR(100),
  mood VARCHAR(50),
  is_public BOOLEAN NOT NULL DEFAULT true,
  date DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS diary_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  diary_id UUID NOT NULL REFERENCES diary_entries(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS diary_likes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  diary_id UUID NOT NULL REFERENCES diary_entries(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (diary_id, user_id)
);

-- ========== 3. RLS ==========
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE diary_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE diary_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE diary_likes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "profiles_select_all" ON profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON profiles;
CREATE POLICY "profiles_select_all" ON profiles FOR SELECT USING (true);
CREATE POLICY "profiles_insert_own" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "profiles_update_own" ON profiles FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "diary_select_public" ON diary_entries;
DROP POLICY IF EXISTS "diary_select_own" ON diary_entries;
DROP POLICY IF EXISTS "diary_insert_own" ON diary_entries;
DROP POLICY IF EXISTS "diary_update_own" ON diary_entries;
DROP POLICY IF EXISTS "diary_delete_own" ON diary_entries;
CREATE POLICY "diary_select_public" ON diary_entries FOR SELECT USING (is_public = true);
CREATE POLICY "diary_select_own" ON diary_entries FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "diary_insert_own" ON diary_entries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "diary_update_own" ON diary_entries FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "diary_delete_own" ON diary_entries FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "comments_select_public" ON diary_comments;
DROP POLICY IF EXISTS "comments_insert_own" ON diary_comments;
DROP POLICY IF EXISTS "comments_delete_own" ON diary_comments;
CREATE POLICY "comments_select_public" ON diary_comments FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM diary_entries d
    WHERE d.id = diary_comments.diary_id AND (d.is_public = true OR d.user_id = auth.uid())
  )
);
CREATE POLICY "comments_insert_own" ON diary_comments FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "comments_delete_own" ON diary_comments FOR DELETE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "likes_select_public" ON diary_likes;
DROP POLICY IF EXISTS "likes_insert_own" ON diary_likes;
DROP POLICY IF EXISTS "likes_delete_own" ON diary_likes;
CREATE POLICY "likes_select_public" ON diary_likes FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM diary_entries d
    WHERE d.id = diary_likes.diary_id AND (d.is_public = true OR d.user_id = auth.uid())
  )
);
CREATE POLICY "likes_insert_own" ON diary_likes FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "likes_delete_own" ON diary_likes FOR DELETE USING (auth.uid() = user_id);

-- ========== 4. Storage ==========
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('diary-images', 'diary-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "avatars_upload_own" ON storage.objects;
DROP POLICY IF EXISTS "avatars_select_all" ON storage.objects;
DROP POLICY IF EXISTS "avatars_update_own" ON storage.objects;
DROP POLICY IF EXISTS "avatars_delete_own" ON storage.objects;
DROP POLICY IF EXISTS "diary_images_upload_own" ON storage.objects;
DROP POLICY IF EXISTS "diary_images_select_all" ON storage.objects;

CREATE POLICY "avatars_upload_own" ON storage.objects FOR INSERT WITH CHECK (
  bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]
);
CREATE POLICY "avatars_select_all" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
CREATE POLICY "avatars_update_own" ON storage.objects FOR UPDATE USING (
  bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]
);
CREATE POLICY "avatars_delete_own" ON storage.objects FOR DELETE USING (
  bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]
);
CREATE POLICY "diary_images_upload_own" ON storage.objects FOR INSERT WITH CHECK (
  bucket_id = 'diary-images' AND auth.uid()::text = (storage.foldername(name))[1]
);
CREATE POLICY "diary_images_select_all" ON storage.objects FOR SELECT USING (bucket_id = 'diary-images');

-- ========== 5. 触发器：注册自动建档案 ==========
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, nickname)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'nickname', split_part(NEW.email, '@', 1))
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS handle_profiles_updated_at ON profiles;
CREATE TRIGGER handle_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS handle_diary_entries_updated_at ON diary_entries;
CREATE TRIGGER handle_diary_entries_updated_at
  BEFORE UPDATE ON diary_entries
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ========== 6. 索引 ==========
CREATE INDEX IF NOT EXISTS idx_diary_entries_user_id ON diary_entries(user_id);
CREATE INDEX IF NOT EXISTS idx_diary_entries_created_at ON diary_entries(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_diary_entries_location ON diary_entries(location);
CREATE INDEX IF NOT EXISTS idx_diary_comments_diary_id ON diary_comments(diary_id);
CREATE INDEX IF NOT EXISTS idx_diary_likes_diary_id ON diary_likes(diary_id);

SELECT 'TravelMemoryMuseum Supabase setup OK' AS status;
