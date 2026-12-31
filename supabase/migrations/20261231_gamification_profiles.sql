-- Phase 2 Gamification, Player Profiles, Avatars, Cloud Sync & Leaderboard
-- Non-destructive extension of existing `public.profiles` + new `public.game_progress`.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS avatar_id text NOT NULL DEFAULT 'crown_knight',
  ADD COLUMN IF NOT EXISTS total_xp integer NOT NULL DEFAULT 0 CHECK (total_xp >= 0),
  ADD COLUMN IF NOT EXISTS coins integer NOT NULL DEFAULT 100 CHECK (coins >= 0),
  ADD COLUMN IF NOT EXISTS hints integer NOT NULL DEFAULT 3 CHECK (hints >= 0),
  ADD COLUMN IF NOT EXISTS undos integer NOT NULL DEFAULT 3 CHECK (undos >= 0),
  ADD COLUMN IF NOT EXISTS skips integer NOT NULL DEFAULT 1 CHECK (skips >= 0),
  ADD COLUMN IF NOT EXISTS current_streak integer NOT NULL DEFAULT 1 CHECK (current_streak >= 0),
  ADD COLUMN IF NOT EXISTS best_streak integer NOT NULL DEFAULT 1 CHECK (best_streak >= 0),
  ADD COLUMN IF NOT EXISTS last_play_date text,
  ADD COLUMN IF NOT EXISTS last_spin_date text,
  ADD COLUMN IF NOT EXISTS active_skin_id text NOT NULL DEFAULT 'walnut',
  ADD COLUMN IF NOT EXISTS owned_skins text[] NOT NULL DEFAULT ARRAY['walnut']::text[],
  ADD COLUMN IF NOT EXISTS unlocked_achievements text[] NOT NULL DEFAULT ARRAY[]::text[],
  ADD COLUMN IF NOT EXISTS play_games_id text,
  ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();

CREATE TABLE IF NOT EXISTS public.game_progress (
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  game_id text NOT NULL,
  unlocked_level integer NOT NULL DEFAULT 1 CHECK (unlocked_level BETWEEN 1 AND 15),
  level_stars jsonb NOT NULL DEFAULT '{}'::jsonb,
  best_score integer NOT NULL DEFAULT 0 CHECK (best_score >= 0),
  wins integer NOT NULL DEFAULT 0 CHECK (wins >= 0),
  plays integer NOT NULL DEFAULT 0 CHECK (plays >= 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, game_id)
);

CREATE INDEX IF NOT EXISTS idx_profiles_total_xp ON public.profiles (total_xp DESC);
CREATE INDEX IF NOT EXISTS idx_game_progress_best_score ON public.game_progress (game_id, best_score DESC);

-- Ensure Row-Level Security is enabled on both tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_progress ENABLE ROW LEVEL SECURITY;

-- Owner-only policies for profiles (additive safe names)
DROP POLICY IF EXISTS "profiles_select_own_v2" ON public.profiles;
CREATE POLICY "profiles_select_own_v2"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_insert_own_v2" ON public.profiles;
CREATE POLICY "profiles_insert_own_v2"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_update_own_v2" ON public.profiles;
CREATE POLICY "profiles_update_own_v2"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Owner-only policies for game_progress
DROP POLICY IF EXISTS "game_progress_select_own" ON public.game_progress;
CREATE POLICY "game_progress_select_own"
  ON public.game_progress FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "game_progress_insert_own" ON public.game_progress;
CREATE POLICY "game_progress_insert_own"
  ON public.game_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "game_progress_update_own" ON public.game_progress;
CREATE POLICY "game_progress_update_own"
  ON public.game_progress FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "game_progress_delete_own" ON public.game_progress;
CREATE POLICY "game_progress_delete_own"
  ON public.game_progress FOR DELETE
  USING (auth.uid() = user_id);

-- Public read-only leaderboard RPC exposing ONLY safe public fields
CREATE OR REPLACE FUNCTION public.get_leaderboard(limit_count integer DEFAULT 25)
RETURNS TABLE (
  user_id uuid,
  username text,
  avatar_id text,
  total_xp integer,
  total_stars bigint,
  total_wins bigint
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    p.id AS user_id,
    COALESCE(NULLIF(TRIM(p.username), ''), 'Adventurer') AS username,
    p.avatar_id,
    p.total_xp,
    COALESCE((
      SELECT SUM((star_val)::integer)
      FROM public.game_progress gp,
           LATERAL jsonb_each_text(gp.level_stars) AS s(lvl_key, star_val)
      WHERE gp.user_id = p.id
    ), 0)::bigint AS total_stars,
    COALESCE((
      SELECT SUM(gp.wins)
      FROM public.game_progress gp
      WHERE gp.user_id = p.id
    ), 0)::bigint AS total_wins
  FROM public.profiles p
  WHERE p.total_xp > 0 OR p.username IS NOT NULL
  ORDER BY p.total_xp DESC, total_stars DESC
  LIMIT LEAST(GREATEST(limit_count, 1), 100);
$$;

GRANT EXECUTE ON FUNCTION public.get_leaderboard(integer) TO anon, authenticated;
