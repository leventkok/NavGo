package trip

import (
	"time"

	"github.com/google/uuid"
	"github.com/leventkok/NavGo/internal/domain/places"
)

const (
	VisibilityPrivate = "private"
	VisibilityPublic  = "public"
)

// Stop is a grounded itinerary stop (must come from Places search).
type Stop struct {
	PlaceID          string         `json:"place_id"`
	DisplayName      string         `json:"displayName"`
	FormattedAddress string         `json:"formattedAddress,omitempty"`
	Location         places.LatLng  `json:"location"`
	Order            int            `json:"order"`
	Types            []string       `json:"types,omitempty"`
	GoogleMapsURI    string         `json:"googleMapsUri,omitempty"`
}

// Itinerary is a persisted client decision (LLM-agnostic).
type Itinerary struct {
	ID               uuid.UUID      `json:"id"`
	UserID           uuid.UUID      `json:"user_id"`
	OrganizationID   *uuid.UUID     `json:"organization_id,omitempty"`
	Title            string         `json:"title"`
	Prompt           string         `json:"prompt"`
	Locale           string         `json:"locale"`
	Area             string         `json:"area"`
	DurationLabel    string         `json:"duration_label"`
	Model            string         `json:"model,omitempty"`
	ClientMeta       map[string]any `json:"client_meta,omitempty"`
	Stops            []Stop         `json:"stops"`
	OverviewPolyline string         `json:"overview_polyline,omitempty"`
	GoogleMapsURL    string         `json:"google_maps_url,omitempty"`
	DistanceMeters   int64          `json:"distance_meters,omitempty"`
	DurationSeconds  int64          `json:"duration_seconds,omitempty"`
	Visibility       string         `json:"visibility"`
	ShareSlug        string         `json:"share_slug,omitempty"`
	PublishedAt      *time.Time     `json:"published_at,omitempty"`
	CentroidLat      *float64       `json:"centroid_lat,omitempty"`
	CentroidLng      *float64       `json:"centroid_lng,omitempty"`
	LikeCount        int64          `json:"like_count"`
	CommentCount     int64          `json:"comment_count"`
	LastOpenedAt     *time.Time     `json:"last_opened_at,omitempty"`
	CreatedAt        time.Time      `json:"created_at"`
	UpdatedAt        time.Time      `json:"updated_at"`
	// Viewer flags (not persisted on itinerary row).
	FavoritedByMe bool `json:"favorited_by_me,omitempty"`
	LikedByMe     bool `json:"liked_by_me,omitempty"`
	OwnedByMe     bool `json:"owned_by_me,omitempty"`
}

// Favorite links a user to an itinerary library entry.
type Favorite struct {
	UserID      uuid.UUID `json:"user_id"`
	ItineraryID uuid.UUID `json:"itinerary_id"`
	CreatedAt   time.Time `json:"created_at"`
}

// Like is public engagement on a public itinerary.
type Like struct {
	UserID      uuid.UUID `json:"user_id"`
	ItineraryID uuid.UUID `json:"itinerary_id"`
	CreatedAt   time.Time `json:"created_at"`
}

// Comment is a public comment on a public itinerary.
type Comment struct {
	ID          uuid.UUID `json:"id"`
	ItineraryID uuid.UUID `json:"itinerary_id"`
	UserID      uuid.UUID `json:"user_id"`
	Body        string    `json:"body"`
	CreatedAt   time.Time `json:"created_at"`
}

// ExploreMode is a Reddit-style explore feed sort.
type ExploreMode string

const (
	ExploreTop    ExploreMode = "top"
	ExploreHot    ExploreMode = "hot"
	ExploreForYou ExploreMode = "for_you"
	ExploreNearby ExploreMode = "nearby"
	ExploreAll    ExploreMode = "all"
)

// ExploreFilter drives public feed queries.
type ExploreFilter struct {
	Mode      ExploreMode
	Lat       float64
	Lng       float64
	RadiusKm  float64
	Interests []string
	Tempo     string
	GroupType string
	Limit     int
	Offset    int
}
