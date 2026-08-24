package trippg

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/leventkok/NavGo/internal/domain/trip"
	domainErr "github.com/leventkok/NavGo/internal/shared/errors"
)

// ItineraryRepo implements trip.Repository.
type ItineraryRepo struct {
	db *pgxpool.Pool
}

func NewItineraryRepo(db *pgxpool.Pool) *ItineraryRepo {
	return &ItineraryRepo{db: db}
}

const itineraryCols = `
	id, user_id, organization_id, title, prompt, locale, area, duration_label, model,
	client_meta, stops, overview_polyline, google_maps_url, distance_meters,
	duration_seconds, visibility, share_slug, published_at, centroid_lat, centroid_lng,
	like_count, comment_count, last_opened_at, created_at, updated_at
`

func scanItinerary(row pgx.Row) (*trip.Itinerary, error) {
	var it trip.Itinerary
	var stops, meta []byte
	var shareSlug *string
	err := row.Scan(
		&it.ID, &it.UserID, &it.OrganizationID, &it.Title, &it.Prompt, &it.Locale, &it.Area, &it.DurationLabel, &it.Model,
		&meta, &stops, &it.OverviewPolyline, &it.GoogleMapsURL, &it.DistanceMeters, &it.DurationSeconds,
		&it.Visibility, &shareSlug, &it.PublishedAt, &it.CentroidLat, &it.CentroidLng,
		&it.LikeCount, &it.CommentCount, &it.LastOpenedAt, &it.CreatedAt, &it.UpdatedAt,
	)
	if err != nil {
		return nil, err
	}
	if shareSlug != nil {
		it.ShareSlug = *shareSlug
	}
	_ = json.Unmarshal(stops, &it.Stops)
	_ = json.Unmarshal(meta, &it.ClientMeta)
	if it.Visibility == "" {
		it.Visibility = trip.VisibilityPrivate
	}
	return &it, nil
}

func scanItineraryRows(rows pgx.Rows) ([]trip.Itinerary, error) {
	defer rows.Close()
	var out []trip.Itinerary
	for rows.Next() {
		it, err := scanItinerary(rows)
		if err != nil {
			return nil, domainErr.New(domainErr.ErrInternal, "failed to scan itinerary", err)
		}
		out = append(out, *it)
	}
	if err := rows.Err(); err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to iterate itineraries", err)
	}
	return out, nil
}

func (r *ItineraryRepo) Create(ctx context.Context, it *trip.Itinerary) error {
	if it.ID == uuid.Nil {
		it.ID = uuid.New()
	}
	now := time.Now().UTC()
	it.CreatedAt = now
	it.UpdatedAt = now
	if it.Visibility == "" {
		it.Visibility = trip.VisibilityPrivate
	}
	if it.Title == "" {
		it.Title = strings.TrimSpace(it.Prompt)
		if it.Title == "" {
			it.Title = "Rota"
		}
	}
	applyCentroid(it)

	stops, err := json.Marshal(it.Stops)
	if err != nil {
		return domainErr.New(domainErr.ErrValidation, "invalid stops", err)
	}
	meta, err := json.Marshal(it.ClientMeta)
	if err != nil || it.ClientMeta == nil {
		meta = []byte("{}")
	}
	var share any
	if it.ShareSlug != "" {
		share = it.ShareSlug
	}

	_, err = r.db.Exec(ctx, `
		INSERT INTO itineraries (
			id, user_id, organization_id, title, prompt, locale, area, duration_label, model,
			client_meta, stops, overview_polyline, google_maps_url, distance_meters,
			duration_seconds, visibility, share_slug, published_at, centroid_lat, centroid_lng,
			like_count, comment_count, last_opened_at, created_at, updated_at
		) VALUES (
			$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25
		)
	`,
		it.ID, it.UserID, it.OrganizationID, it.Title, it.Prompt, it.Locale, it.Area, it.DurationLabel, it.Model,
		meta, stops, it.OverviewPolyline, it.GoogleMapsURL, it.DistanceMeters, it.DurationSeconds,
		it.Visibility, share, it.PublishedAt, it.CentroidLat, it.CentroidLng,
		it.LikeCount, it.CommentCount, it.LastOpenedAt, it.CreatedAt, it.UpdatedAt,
	)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to create itinerary", err)
	}
	return nil
}

func (r *ItineraryRepo) Update(ctx context.Context, it *trip.Itinerary) error {
	it.UpdatedAt = time.Now().UTC()
	if it.Visibility == "" {
		it.Visibility = trip.VisibilityPrivate
	}
	applyCentroid(it)
	stops, err := json.Marshal(it.Stops)
	if err != nil {
		return domainErr.New(domainErr.ErrValidation, "invalid stops", err)
	}
	meta, err := json.Marshal(it.ClientMeta)
	if err != nil || it.ClientMeta == nil {
		meta = []byte("{}")
	}
	var share any
	if it.ShareSlug != "" {
		share = it.ShareSlug
	}
	tag, err := r.db.Exec(ctx, `
		UPDATE itineraries SET
			title=$2, prompt=$3, locale=$4, area=$5, duration_label=$6, model=$7,
			client_meta=$8, stops=$9, overview_polyline=$10, google_maps_url=$11,
			distance_meters=$12, duration_seconds=$13, visibility=$14, share_slug=$15,
			published_at=$16, centroid_lat=$17, centroid_lng=$18, updated_at=$19
		WHERE id=$1 AND user_id=$20
	`,
		it.ID, it.Title, it.Prompt, it.Locale, it.Area, it.DurationLabel, it.Model,
		meta, stops, it.OverviewPolyline, it.GoogleMapsURL, it.DistanceMeters, it.DurationSeconds,
		it.Visibility, share, it.PublishedAt, it.CentroidLat, it.CentroidLng, it.UpdatedAt, it.UserID,
	)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to update itinerary", err)
	}
	if tag.RowsAffected() == 0 {
		return domainErr.New(domainErr.ErrNotFound, "itinerary not found", nil)
	}
	return nil
}

func (r *ItineraryRepo) Delete(ctx context.Context, id, userID uuid.UUID) error {
	tag, err := r.db.Exec(ctx, `DELETE FROM itineraries WHERE id=$1 AND user_id=$2`, id, userID)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to delete itinerary", err)
	}
	if tag.RowsAffected() == 0 {
		return domainErr.New(domainErr.ErrNotFound, "itinerary not found", nil)
	}
	return nil
}

func (r *ItineraryRepo) GetByID(ctx context.Context, id uuid.UUID) (*trip.Itinerary, error) {
	it, err := scanItinerary(r.db.QueryRow(ctx, `SELECT `+itineraryCols+` FROM itineraries WHERE id=$1`, id))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domainErr.New(domainErr.ErrNotFound, "itinerary not found", nil)
		}
		return nil, domainErr.New(domainErr.ErrInternal, "failed to get itinerary", err)
	}
	return it, nil
}

func (r *ItineraryRepo) GetByShareSlug(ctx context.Context, slug string) (*trip.Itinerary, error) {
	slug = strings.TrimSpace(slug)
	if slug == "" {
		return nil, domainErr.New(domainErr.ErrNotFound, "itinerary not found", nil)
	}
	it, err := scanItinerary(r.db.QueryRow(ctx,
		`SELECT `+itineraryCols+` FROM itineraries WHERE share_slug=$1 AND visibility=$2`,
		slug, trip.VisibilityPublic,
	))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domainErr.New(domainErr.ErrNotFound, "itinerary not found", nil)
		}
		return nil, domainErr.New(domainErr.ErrInternal, "failed to get itinerary by slug", err)
	}
	return it, nil
}

func (r *ItineraryRepo) ListByUser(ctx context.Context, userID uuid.UUID, limit, offset int) ([]trip.Itinerary, error) {
	if limit <= 0 {
		limit = 20
	}
	rows, err := r.db.Query(ctx, `
		SELECT `+itineraryCols+` FROM itineraries
		WHERE user_id=$1 ORDER BY created_at DESC LIMIT $2 OFFSET $3
	`, userID, limit, offset)
	if err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to list itineraries", err)
	}
	return scanItineraryRows(rows)
}

func (r *ItineraryRepo) ListRecentOpened(ctx context.Context, userID uuid.UUID, limit int) ([]trip.Itinerary, error) {
	if limit <= 0 {
		limit = 10
	}
	rows, err := r.db.Query(ctx, `
		SELECT `+itineraryCols+` FROM itineraries
		WHERE user_id=$1 AND last_opened_at IS NOT NULL
		ORDER BY last_opened_at DESC LIMIT $2
	`, userID, limit)
	if err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to list recent itineraries", err)
	}
	return scanItineraryRows(rows)
}

func (r *ItineraryRepo) ListFavorites(ctx context.Context, userID uuid.UUID, limit, offset int) ([]trip.Itinerary, error) {
	if limit <= 0 {
		limit = 20
	}
	rows, err := r.db.Query(ctx, `
		SELECT i.id, i.user_id, i.organization_id, i.title, i.prompt, i.locale, i.area, i.duration_label, i.model,
		       i.client_meta, i.stops, i.overview_polyline, i.google_maps_url, i.distance_meters,
		       i.duration_seconds, i.visibility, i.share_slug, i.published_at, i.centroid_lat, i.centroid_lng,
		       i.like_count, i.comment_count, i.last_opened_at, i.created_at, i.updated_at
		FROM itinerary_favorites f
		JOIN itineraries i ON i.id = f.itinerary_id
		WHERE f.user_id=$1
		ORDER BY f.created_at DESC
		LIMIT $2 OFFSET $3
	`, userID, limit, offset)
	if err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to list favorites", err)
	}
	list, err := scanItineraryRows(rows)
	if err != nil {
		return nil, err
	}
	for i := range list {
		list[i].FavoritedByMe = true
	}
	return list, nil
}

func (r *ItineraryRepo) TouchOpened(ctx context.Context, id, userID uuid.UUID) error {
	_, err := r.db.Exec(ctx, `
		UPDATE itineraries SET last_opened_at=$1 WHERE id=$2 AND user_id=$3
	`, time.Now().UTC(), id, userID)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to touch itinerary", err)
	}
	return nil
}

func (r *ItineraryRepo) AddFavorite(ctx context.Context, userID, itineraryID uuid.UUID) error {
	_, err := r.db.Exec(ctx, `
		INSERT INTO itinerary_favorites (user_id, itinerary_id, created_at)
		VALUES ($1,$2,$3) ON CONFLICT DO NOTHING
	`, userID, itineraryID, time.Now().UTC())
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to add favorite", err)
	}
	return nil
}

func (r *ItineraryRepo) RemoveFavorite(ctx context.Context, userID, itineraryID uuid.UUID) error {
	_, err := r.db.Exec(ctx, `DELETE FROM itinerary_favorites WHERE user_id=$1 AND itinerary_id=$2`, userID, itineraryID)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to remove favorite", err)
	}
	return nil
}

func (r *ItineraryRepo) IsFavorited(ctx context.Context, userID, itineraryID uuid.UUID) (bool, error) {
	var exists bool
	err := r.db.QueryRow(ctx, `
		SELECT EXISTS(SELECT 1 FROM itinerary_favorites WHERE user_id=$1 AND itinerary_id=$2)
	`, userID, itineraryID).Scan(&exists)
	if err != nil {
		return false, domainErr.New(domainErr.ErrInternal, "failed to check favorite", err)
	}
	return exists, nil
}

func (r *ItineraryRepo) AddLike(ctx context.Context, userID, itineraryID uuid.UUID) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to begin like tx", err)
	}
	defer tx.Rollback(ctx)

	tag, err := tx.Exec(ctx, `
		INSERT INTO itinerary_likes (user_id, itinerary_id, created_at)
		VALUES ($1,$2,$3) ON CONFLICT DO NOTHING
	`, userID, itineraryID, time.Now().UTC())
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to add like", err)
	}
	if tag.RowsAffected() > 0 {
		if _, err := tx.Exec(ctx, `UPDATE itineraries SET like_count = like_count + 1 WHERE id=$1`, itineraryID); err != nil {
			return domainErr.New(domainErr.ErrInternal, "failed to bump like_count", err)
		}
	}
	return tx.Commit(ctx)
}

func (r *ItineraryRepo) RemoveLike(ctx context.Context, userID, itineraryID uuid.UUID) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to begin unlike tx", err)
	}
	defer tx.Rollback(ctx)

	tag, err := tx.Exec(ctx, `DELETE FROM itinerary_likes WHERE user_id=$1 AND itinerary_id=$2`, userID, itineraryID)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to remove like", err)
	}
	if tag.RowsAffected() > 0 {
		if _, err := tx.Exec(ctx, `
			UPDATE itineraries SET like_count = GREATEST(like_count - 1, 0) WHERE id=$1
		`, itineraryID); err != nil {
			return domainErr.New(domainErr.ErrInternal, "failed to decrement like_count", err)
		}
	}
	return tx.Commit(ctx)
}

func (r *ItineraryRepo) IsLiked(ctx context.Context, userID, itineraryID uuid.UUID) (bool, error) {
	var exists bool
	err := r.db.QueryRow(ctx, `
		SELECT EXISTS(SELECT 1 FROM itinerary_likes WHERE user_id=$1 AND itinerary_id=$2)
	`, userID, itineraryID).Scan(&exists)
	if err != nil {
		return false, domainErr.New(domainErr.ErrInternal, "failed to check like", err)
	}
	return exists, nil
}

func (r *ItineraryRepo) AddComment(ctx context.Context, c *trip.Comment) error {
	if c.ID == uuid.Nil {
		c.ID = uuid.New()
	}
	c.CreatedAt = time.Now().UTC()
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to begin comment tx", err)
	}
	defer tx.Rollback(ctx)

	_, err = tx.Exec(ctx, `
		INSERT INTO itinerary_comments (id, itinerary_id, user_id, body, created_at)
		VALUES ($1,$2,$3,$4,$5)
	`, c.ID, c.ItineraryID, c.UserID, c.Body, c.CreatedAt)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to add comment", err)
	}
	if _, err := tx.Exec(ctx, `UPDATE itineraries SET comment_count = comment_count + 1 WHERE id=$1`, c.ItineraryID); err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to bump comment_count", err)
	}
	return tx.Commit(ctx)
}

func (r *ItineraryRepo) ListComments(ctx context.Context, itineraryID uuid.UUID, limit, offset int) ([]trip.Comment, error) {
	if limit <= 0 {
		limit = 50
	}
	rows, err := r.db.Query(ctx, `
		SELECT id, itinerary_id, user_id, body, created_at
		FROM itinerary_comments WHERE itinerary_id=$1
		ORDER BY created_at DESC LIMIT $2 OFFSET $3
	`, itineraryID, limit, offset)
	if err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to list comments", err)
	}
	defer rows.Close()
	var out []trip.Comment
	for rows.Next() {
		var c trip.Comment
		if err := rows.Scan(&c.ID, &c.ItineraryID, &c.UserID, &c.Body, &c.CreatedAt); err != nil {
			return nil, domainErr.New(domainErr.ErrInternal, "failed to scan comment", err)
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

func (r *ItineraryRepo) ListExplore(ctx context.Context, f trip.ExploreFilter) ([]trip.Itinerary, error) {
	if f.Limit <= 0 {
		f.Limit = 20
	}
	if f.RadiusKm <= 0 {
		f.RadiusKm = 80
	}
	mode := f.Mode
	if mode == "" {
		mode = trip.ExploreAll
	}

	hasLoc := f.Lat != 0 || f.Lng != 0
	orderSQL := "published_at DESC NULLS LAST, created_at DESC"
	whereExtra := ""
	args := []any{trip.VisibilityPublic}
	argN := 2

	switch mode {
	case trip.ExploreTop:
		orderSQL = "like_count DESC, published_at DESC NULLS LAST"
	case trip.ExploreHot:
		orderSQL = `(like_count + comment_count * 2)::float /
			POWER(EXTRACT(EPOCH FROM (NOW() - COALESCE(published_at, created_at)))/3600.0 + 2, 1.5) DESC`
	case trip.ExploreNearby:
		if !hasLoc {
			return []trip.Itinerary{}, nil
		}
		latPos, lngPos, radPos := argN, argN+1, argN+2
		whereExtra = fmt.Sprintf(` AND centroid_lat IS NOT NULL AND centroid_lng IS NOT NULL
			AND (6371 * acos(LEAST(1, GREATEST(-1,
				cos(radians($%d)) * cos(radians(centroid_lat)) * cos(radians(centroid_lng) - radians($%d))
				+ sin(radians($%d)) * sin(radians(centroid_lat))
			)))) <= $%d`, latPos, lngPos, latPos, radPos)
		args = append(args, f.Lat, f.Lng, f.RadiusKm)
		argN += 3
		orderSQL = fmt.Sprintf(`(6371 * acos(LEAST(1, GREATEST(-1,
			cos(radians($%d)) * cos(radians(centroid_lat)) * cos(radians(centroid_lng) - radians($%d))
			+ sin(radians($%d)) * sin(radians(centroid_lat))
		)))) ASC`, latPos, lngPos, latPos)
	case trip.ExploreForYou:
		parts := make([]string, 0)
		for _, interest := range f.Interests {
			interest = strings.TrimSpace(strings.ToLower(interest))
			if interest == "" {
				continue
			}
			parts = append(parts, fmt.Sprintf(`(LOWER(area) LIKE $%d OR LOWER(title) LIKE $%d OR LOWER(prompt) LIKE $%d)`, argN, argN, argN))
			args = append(args, "%"+interest+"%")
			argN++
		}
		if t := strings.TrimSpace(strings.ToLower(f.Tempo)); t != "" {
			parts = append(parts, fmt.Sprintf(`(LOWER(COALESCE(client_meta->>'tempo','')) LIKE $%d OR LOWER(prompt) LIKE $%d)`, argN, argN))
			args = append(args, "%"+t+"%")
			argN++
		}
		if g := strings.TrimSpace(strings.ToLower(f.GroupType)); g != "" {
			parts = append(parts, fmt.Sprintf(`(LOWER(COALESCE(client_meta->>'group_type','')) LIKE $%d)`, argN))
			args = append(args, "%"+g+"%")
			argN++
		}
		if len(parts) > 0 {
			whereExtra = " AND (" + strings.Join(parts, " OR ") + ")"
		}
		orderSQL = "like_count DESC, published_at DESC NULLS LAST"
	default:
		orderSQL = "published_at DESC NULLS LAST, created_at DESC"
	}

	limitPos := argN
	offsetPos := argN + 1
	args = append(args, f.Limit, f.Offset)

	q := fmt.Sprintf(`
		SELECT `+itineraryCols+` FROM itineraries
		WHERE visibility=$1 %s
		ORDER BY %s
		LIMIT $%d OFFSET $%d
	`, whereExtra, orderSQL, limitPos, offsetPos)

	rows, err := r.db.Query(ctx, q, args...)
	if err != nil {
		return nil, domainErr.New(domainErr.ErrInternal, "failed to list explore feed", err)
	}
	list, err := scanItineraryRows(rows)
	if err != nil {
		return nil, err
	}

	// Soft distance bias for top/hot/all when location present.
	if hasLoc && (mode == trip.ExploreTop || mode == trip.ExploreHot || mode == trip.ExploreAll) {
		type scored struct {
			it    trip.Itinerary
			score float64
		}
		scoredList := make([]scored, 0, len(list))
		for _, it := range list {
			s := float64(it.LikeCount)
			if it.CentroidLat != nil && it.CentroidLng != nil {
				d := haversineKm(f.Lat, f.Lng, *it.CentroidLat, *it.CentroidLng)
				s = s - d*0.05
			}
			scoredList = append(scoredList, scored{it: it, score: s})
		}
		for i := 0; i < len(scoredList); i++ {
			for j := i + 1; j < len(scoredList); j++ {
				if scoredList[j].score > scoredList[i].score {
					scoredList[i], scoredList[j] = scoredList[j], scoredList[i]
				}
			}
		}
		out := make([]trip.Itinerary, len(scoredList))
		for i, s := range scoredList {
			out[i] = s.it
		}
		return out, nil
	}
	return list, nil
}

func applyCentroid(it *trip.Itinerary) {
	if len(it.Stops) == 0 {
		return
	}
	var latSum, lngSum float64
	n := 0
	for _, st := range it.Stops {
		if st.Location.Latitude == 0 && st.Location.Longitude == 0 {
			continue
		}
		latSum += st.Location.Latitude
		lngSum += st.Location.Longitude
		n++
	}
	if n == 0 {
		return
	}
	lat := latSum / float64(n)
	lng := lngSum / float64(n)
	it.CentroidLat = &lat
	it.CentroidLng = &lng
}

func haversineKm(lat1, lng1, lat2, lng2 float64) float64 {
	const r = 6371.0
	dLat := (lat2 - lat1) * math.Pi / 180
	dLng := (lng2 - lng1) * math.Pi / 180
	a := math.Sin(dLat/2)*math.Sin(dLat/2) +
		math.Cos(lat1*math.Pi/180)*math.Cos(lat2*math.Pi/180)*math.Sin(dLng/2)*math.Sin(dLng/2)
	return 2 * r * math.Asin(math.Sqrt(a))
}
