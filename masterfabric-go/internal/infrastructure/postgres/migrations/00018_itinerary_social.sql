-- +goose Up
ALTER TABLE itineraries
    ADD COLUMN IF NOT EXISTS title TEXT NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS visibility TEXT NOT NULL DEFAULT 'private',
    ADD COLUMN IF NOT EXISTS share_slug TEXT,
    ADD COLUMN IF NOT EXISTS published_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS centroid_lat DOUBLE PRECISION,
    ADD COLUMN IF NOT EXISTS centroid_lng DOUBLE PRECISION,
    ADD COLUMN IF NOT EXISTS like_count BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS comment_count BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS last_opened_at TIMESTAMPTZ;

UPDATE itineraries SET title = COALESCE(NULLIF(TRIM(prompt), ''), 'Rota') WHERE title = '';

CREATE UNIQUE INDEX IF NOT EXISTS idx_itineraries_share_slug
    ON itineraries (share_slug) WHERE share_slug IS NOT NULL AND share_slug <> '';

CREATE INDEX IF NOT EXISTS idx_itineraries_visibility_published
    ON itineraries (visibility, published_at DESC NULLS LAST)
    WHERE visibility = 'public';

CREATE INDEX IF NOT EXISTS idx_itineraries_public_likes
    ON itineraries (like_count DESC, published_at DESC)
    WHERE visibility = 'public';

CREATE INDEX IF NOT EXISTS idx_itineraries_centroid
    ON itineraries (centroid_lat, centroid_lng)
    WHERE visibility = 'public' AND centroid_lat IS NOT NULL AND centroid_lng IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_itineraries_user_opened
    ON itineraries (user_id, last_opened_at DESC NULLS LAST);

CREATE TABLE IF NOT EXISTS itinerary_favorites (
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    itinerary_id UUID NOT NULL REFERENCES itineraries(id) ON DELETE CASCADE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, itinerary_id)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_favorites_user
    ON itinerary_favorites (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS itinerary_likes (
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    itinerary_id UUID NOT NULL REFERENCES itineraries(id) ON DELETE CASCADE,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, itinerary_id)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_likes_itinerary
    ON itinerary_likes (itinerary_id, created_at DESC);

CREATE TABLE IF NOT EXISTS itinerary_comments (
    id           UUID PRIMARY KEY,
    itinerary_id UUID NOT NULL REFERENCES itineraries(id) ON DELETE CASCADE,
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body         TEXT NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_itinerary_comments_itinerary
    ON itinerary_comments (itinerary_id, created_at DESC);

-- +goose Down
DROP TABLE IF EXISTS itinerary_comments;
DROP TABLE IF EXISTS itinerary_likes;
DROP TABLE IF EXISTS itinerary_favorites;
DROP INDEX IF EXISTS idx_itineraries_user_opened;
DROP INDEX IF EXISTS idx_itineraries_centroid;
DROP INDEX IF EXISTS idx_itineraries_public_likes;
DROP INDEX IF EXISTS idx_itineraries_visibility_published;
DROP INDEX IF EXISTS idx_itineraries_share_slug;
ALTER TABLE itineraries
    DROP COLUMN IF EXISTS last_opened_at,
    DROP COLUMN IF EXISTS comment_count,
    DROP COLUMN IF EXISTS like_count,
    DROP COLUMN IF EXISTS centroid_lng,
    DROP COLUMN IF EXISTS centroid_lat,
    DROP COLUMN IF EXISTS published_at,
    DROP COLUMN IF EXISTS share_slug,
    DROP COLUMN IF EXISTS visibility,
    DROP COLUMN IF EXISTS title;
