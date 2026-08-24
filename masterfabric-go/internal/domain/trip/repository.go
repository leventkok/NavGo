package trip

import (
	"context"

	"github.com/google/uuid"
)

// Repository persists itineraries and social engagement.
type Repository interface {
	Create(ctx context.Context, itinerary *Itinerary) error
	Update(ctx context.Context, itinerary *Itinerary) error
	Delete(ctx context.Context, id, userID uuid.UUID) error
	GetByID(ctx context.Context, id uuid.UUID) (*Itinerary, error)
	GetByShareSlug(ctx context.Context, slug string) (*Itinerary, error)
	ListByUser(ctx context.Context, userID uuid.UUID, limit, offset int) ([]Itinerary, error)
	ListRecentOpened(ctx context.Context, userID uuid.UUID, limit int) ([]Itinerary, error)
	ListFavorites(ctx context.Context, userID uuid.UUID, limit, offset int) ([]Itinerary, error)
	TouchOpened(ctx context.Context, id, userID uuid.UUID) error

	AddFavorite(ctx context.Context, userID, itineraryID uuid.UUID) error
	RemoveFavorite(ctx context.Context, userID, itineraryID uuid.UUID) error
	IsFavorited(ctx context.Context, userID, itineraryID uuid.UUID) (bool, error)

	AddLike(ctx context.Context, userID, itineraryID uuid.UUID) error
	RemoveLike(ctx context.Context, userID, itineraryID uuid.UUID) error
	IsLiked(ctx context.Context, userID, itineraryID uuid.UUID) (bool, error)

	AddComment(ctx context.Context, c *Comment) error
	ListComments(ctx context.Context, itineraryID uuid.UUID, limit, offset int) ([]Comment, error)

	ListExplore(ctx context.Context, f ExploreFilter) ([]Itinerary, error)
}
