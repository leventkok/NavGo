package usecase

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/leventkok/NavGo/internal/application/trip/dto"
	"github.com/leventkok/NavGo/internal/domain/places"
	"github.com/leventkok/NavGo/internal/domain/trip"
	domainErr "github.com/leventkok/NavGo/internal/shared/errors"
)

// Service implements trip application use cases shared by HTTP and MCP.
type Service struct {
	places      places.PlacesClient
	directions  places.DirectionsClient
	cache       places.PlaceCache
	itineraries trip.Repository
}

func NewService(
	placesClient places.PlacesClient,
	directions places.DirectionsClient,
	cache places.PlaceCache,
	itineraries trip.Repository,
) *Service {
	return &Service{
		places:      placesClient,
		directions:  directions,
		cache:       cache,
		itineraries: itineraries,
	}
}

func (s *Service) SearchPlaces(ctx context.Context, req dto.SearchPlacesRequest) (*places.SearchResponse, error) {
	if req.Query == "" {
		return nil, domainErr.New(domainErr.ErrValidation, "query is required", nil)
	}
	return s.places.Search(ctx, places.SearchRequest{
		Query:      req.Query,
		Area:       req.Area,
		Language:   req.Language,
		Lat:        req.Lat,
		Lng:        req.Lng,
		RadiusM:    req.RadiusM,
		MaxResults: req.MaxResults,
	})
}

func (s *Service) BuildRoute(ctx context.Context, req dto.BuildRouteRequest) (*places.BuildRouteResponse, error) {
	hasOrigin := req.OriginLat != 0 || req.OriginLng != 0
	minPlaces := 2
	if hasOrigin {
		minPlaces = 1
	}
	if len(req.PlaceIDs) < minPlaces {
		return nil, domainErr.New(domainErr.ErrValidation, "not enough place_ids for route", nil)
	}
	resolved, err := s.resolvePlaceIDs(ctx, req.PlaceIDs)
	if err != nil {
		return nil, err
	}
	return s.directions.BuildRoute(ctx, places.BuildRouteRequest{
		PlaceIDs:              req.PlaceIDs,
		TravelMode:            req.TravelMode,
		OptimizeWaypointOrder: req.OptimizeWaypointOrder,
		Language:              req.Language,
		OriginLat:             req.OriginLat,
		OriginLng:             req.OriginLng,
	}, resolved)
}

func (s *Service) SaveItinerary(ctx context.Context, userID uuid.UUID, req dto.SaveItineraryRequest) (*trip.Itinerary, error) {
	if userID == uuid.Nil {
		return nil, domainErr.New(domainErr.ErrUnauthorized, "user required", nil)
	}
	if req.Prompt == "" || len(req.Stops) == 0 {
		return nil, domainErr.New(domainErr.ErrValidation, "prompt and stops are required", nil)
	}

	ids := make([]string, 0, len(req.Stops))
	for _, st := range req.Stops {
		if st.PlaceID == "" {
			return nil, domainErr.New(domainErr.ErrValidation, "each stop requires place_id", nil)
		}
		ids = append(ids, st.PlaceID)
	}

	// Grounding: every place_id must exist in cache or upstream Places.
	if err := s.ensureGrounded(ctx, ids); err != nil {
		return nil, err
	}

	locale := req.Locale
	if locale == "" {
		locale = "tr"
	}
	stops := make([]trip.Stop, 0, len(req.Stops))
	for i, st := range req.Stops {
		order := st.Order
		if order == 0 {
			order = i + 1
		}
		stops = append(stops, resolveStop(ctx, s.places, st, order))
	}

	it := &trip.Itinerary{
		UserID:           userID,
		OrganizationID:   req.OrganizationID,
		Title:            strings.TrimSpace(req.Title),
		Prompt:           req.Prompt,
		Locale:           locale,
		Area:             req.Area,
		DurationLabel:    req.DurationLabel,
		Model:            req.Model,
		ClientMeta:       req.ClientMeta,
		Stops:            stops,
		OverviewPolyline: req.OverviewPolyline,
		GoogleMapsURL:    req.GoogleMapsURL,
		DistanceMeters:   req.DistanceMeters,
		DurationSeconds:  req.DurationSeconds,
		Visibility:       trip.VisibilityPrivate,
	}
	if it.Title == "" {
		it.Title = strings.TrimSpace(req.Prompt)
	}
	vis := strings.ToLower(strings.TrimSpace(req.Visibility))
	if vis == trip.VisibilityPublic {
		if err := s.publish(it); err != nil {
			return nil, err
		}
	}
	if err := s.itineraries.Create(ctx, it); err != nil {
		return nil, err
	}
	it.OwnedByMe = true
	return it, nil
}

func (s *Service) UpdateItinerary(ctx context.Context, userID, id uuid.UUID, req dto.UpdateItineraryRequest) (*trip.Itinerary, error) {
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return nil, err
	}
	if it.UserID != userID {
		return nil, domainErr.New(domainErr.ErrForbidden, "itinerary access denied", nil)
	}
	if req.Title != nil {
		it.Title = strings.TrimSpace(*req.Title)
	}
	if req.Prompt != nil {
		it.Prompt = strings.TrimSpace(*req.Prompt)
	}
	if req.Locale != nil {
		it.Locale = *req.Locale
	}
	if req.Area != nil {
		it.Area = *req.Area
	}
	if req.DurationLabel != nil {
		it.DurationLabel = *req.DurationLabel
	}
	if req.ClientMeta != nil {
		it.ClientMeta = req.ClientMeta
	}
	if req.OverviewPolyline != nil {
		it.OverviewPolyline = *req.OverviewPolyline
	}
	if req.GoogleMapsURL != nil {
		it.GoogleMapsURL = *req.GoogleMapsURL
	}
	if req.DistanceMeters != nil {
		it.DistanceMeters = *req.DistanceMeters
	}
	if req.DurationSeconds != nil {
		it.DurationSeconds = *req.DurationSeconds
	}
	if req.Stops != nil {
		if len(req.Stops) == 0 {
			return nil, domainErr.New(domainErr.ErrValidation, "stops cannot be empty", nil)
		}
		ids := make([]string, 0, len(req.Stops))
		for _, st := range req.Stops {
			if st.PlaceID == "" {
				return nil, domainErr.New(domainErr.ErrValidation, "each stop requires place_id", nil)
			}
			ids = append(ids, st.PlaceID)
		}
		if err := s.ensureGrounded(ctx, ids); err != nil {
			return nil, err
		}
		stops := make([]trip.Stop, 0, len(req.Stops))
		for i, st := range req.Stops {
			order := st.Order
			if order == 0 {
				order = i + 1
			}
			stops = append(stops, resolveStop(ctx, s.places, st, order))
		}
		it.Stops = stops
	}
	if req.Visibility != nil {
		vis := strings.ToLower(strings.TrimSpace(*req.Visibility))
		switch vis {
		case trip.VisibilityPublic:
			if err := s.publish(it); err != nil {
				return nil, err
			}
		case trip.VisibilityPrivate:
			it.Visibility = trip.VisibilityPrivate
			it.ShareSlug = ""
			it.PublishedAt = nil
		default:
			return nil, domainErr.New(domainErr.ErrValidation, "visibility must be private or public", nil)
		}
	}
	if err := s.itineraries.Update(ctx, it); err != nil {
		return nil, err
	}
	it.OwnedByMe = true
	return it, nil
}

func (s *Service) DeleteItinerary(ctx context.Context, userID, id uuid.UUID) error {
	return s.itineraries.Delete(ctx, id, userID)
}

func (s *Service) GetItineraryForViewer(ctx context.Context, viewerID, id uuid.UUID) (*trip.Itinerary, error) {
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return nil, err
	}
	if it.UserID != viewerID && it.Visibility != trip.VisibilityPublic {
		return nil, domainErr.New(domainErr.ErrForbidden, "itinerary access denied", nil)
	}
	if viewerID != uuid.Nil {
		it.FavoritedByMe, _ = s.itineraries.IsFavorited(ctx, viewerID, id)
		it.LikedByMe, _ = s.itineraries.IsLiked(ctx, viewerID, id)
		it.OwnedByMe = it.UserID == viewerID
		if it.UserID == viewerID {
			_ = s.itineraries.TouchOpened(ctx, id, viewerID)
		}
	}
	return it, nil
}

func (s *Service) GetPublicBySlug(ctx context.Context, slug string, viewerID uuid.UUID) (*trip.Itinerary, error) {
	it, err := s.itineraries.GetByShareSlug(ctx, slug)
	if err != nil {
		return nil, err
	}
	if viewerID != uuid.Nil {
		it.FavoritedByMe, _ = s.itineraries.IsFavorited(ctx, viewerID, it.ID)
		it.LikedByMe, _ = s.itineraries.IsLiked(ctx, viewerID, it.ID)
		it.OwnedByMe = it.UserID == viewerID
	}
	return it, nil
}

func (s *Service) ListMyItineraries(ctx context.Context, userID uuid.UUID, tab string, limit, offset int) ([]trip.Itinerary, error) {
	switch strings.ToLower(strings.TrimSpace(tab)) {
	case "favorites", "favorited":
		list, err := s.itineraries.ListFavorites(ctx, userID, limit, offset)
		if err != nil {
			return nil, err
		}
		for i := range list {
			list[i].OwnedByMe = list[i].UserID == userID
			list[i].FavoritedByMe = true
		}
		return list, nil
	case "recent":
		list, err := s.itineraries.ListRecentOpened(ctx, userID, limit)
		if err != nil {
			return nil, err
		}
		for i := range list {
			list[i].OwnedByMe = true
		}
		return list, nil
	default:
		list, err := s.itineraries.ListByUser(ctx, userID, limit, offset)
		if err != nil {
			return nil, err
		}
		for i := range list {
			list[i].OwnedByMe = true
		}
		return list, nil
	}
}

func (s *Service) AddFavorite(ctx context.Context, userID, id uuid.UUID) error {
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return err
	}
	if it.UserID != userID && it.Visibility != trip.VisibilityPublic {
		return domainErr.New(domainErr.ErrForbidden, "itinerary access denied", nil)
	}
	return s.itineraries.AddFavorite(ctx, userID, id)
}

func (s *Service) RemoveFavorite(ctx context.Context, userID, id uuid.UUID) error {
	return s.itineraries.RemoveFavorite(ctx, userID, id)
}

func (s *Service) AddLike(ctx context.Context, userID, id uuid.UUID) error {
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return err
	}
	if it.Visibility != trip.VisibilityPublic {
		return domainErr.New(domainErr.ErrValidation, "only public itineraries can be liked", nil)
	}
	return s.itineraries.AddLike(ctx, userID, id)
}

func (s *Service) RemoveLike(ctx context.Context, userID, id uuid.UUID) error {
	return s.itineraries.RemoveLike(ctx, userID, id)
}

func (s *Service) AddComment(ctx context.Context, userID, id uuid.UUID, body string) (*trip.Comment, error) {
	body = strings.TrimSpace(body)
	if body == "" {
		return nil, domainErr.New(domainErr.ErrValidation, "body is required", nil)
	}
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return nil, err
	}
	if it.Visibility != trip.VisibilityPublic {
		return nil, domainErr.New(domainErr.ErrValidation, "only public itineraries accept comments", nil)
	}
	c := &trip.Comment{ItineraryID: id, UserID: userID, Body: body}
	if err := s.itineraries.AddComment(ctx, c); err != nil {
		return nil, err
	}
	return c, nil
}

func (s *Service) ListComments(ctx context.Context, id uuid.UUID, limit, offset int) ([]trip.Comment, error) {
	it, err := s.itineraries.GetByID(ctx, id)
	if err != nil {
		return nil, err
	}
	if it.Visibility != trip.VisibilityPublic {
		return nil, domainErr.New(domainErr.ErrForbidden, "comments are private", nil)
	}
	return s.itineraries.ListComments(ctx, id, limit, offset)
}

func (s *Service) ExploreRoutes(ctx context.Context, viewerID uuid.UUID, req dto.ExploreRoutesRequest) ([]trip.Itinerary, error) {
	mode := trip.ExploreMode(strings.ToLower(strings.TrimSpace(req.Mode)))
	switch mode {
	case trip.ExploreTop, trip.ExploreHot, trip.ExploreForYou, trip.ExploreNearby, trip.ExploreAll:
	default:
		mode = trip.ExploreAll
	}
	list, err := s.itineraries.ListExplore(ctx, trip.ExploreFilter{
		Mode: mode, Lat: req.Lat, Lng: req.Lng, RadiusKm: req.RadiusKm,
		Interests: req.Interests, Tempo: req.Tempo, GroupType: req.GroupType,
		Limit: req.Limit, Offset: req.Offset,
	})
	if err != nil {
		return nil, err
	}
	if viewerID != uuid.Nil {
		for i := range list {
			list[i].FavoritedByMe, _ = s.itineraries.IsFavorited(ctx, viewerID, list[i].ID)
			list[i].LikedByMe, _ = s.itineraries.IsLiked(ctx, viewerID, list[i].ID)
			list[i].OwnedByMe = list[i].UserID == viewerID
		}
	}
	return list, nil
}

func (s *Service) publish(it *trip.Itinerary) error {
	it.Visibility = trip.VisibilityPublic
	now := time.Now().UTC()
	it.PublishedAt = &now
	if it.ShareSlug == "" {
		slug, err := randomSlug(10)
		if err != nil {
			return domainErr.New(domainErr.ErrInternal, "failed to generate share slug", err)
		}
		it.ShareSlug = slug
	}
	return nil
}

func randomSlug(n int) (string, error) {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return hex.EncodeToString(b)[:n], nil
}

func (s *Service) GetItinerary(ctx context.Context, id uuid.UUID) (*trip.Itinerary, error) {
	return s.itineraries.GetByID(ctx, id)
}

func (s *Service) ListItineraries(ctx context.Context, userID uuid.UUID, limit, offset int) ([]trip.Itinerary, error) {
	return s.itineraries.ListByUser(ctx, userID, limit, offset)
}

func (s *Service) PlanDay(ctx context.Context, req dto.PlanDayRequest) (*dto.PlanDayResponse, error) {
	maxStops := req.MaxStops
	if maxStops <= 0 {
		maxStops = 5
	}
	search, err := s.SearchPlaces(ctx, dto.SearchPlacesRequest{
		Query:      req.Prompt,
		Area:       req.Area,
		Language:   req.Locale,
		MaxResults: maxStops,
	})
	if err != nil {
		return nil, err
	}
	if len(search.Places) < 2 {
		return nil, domainErr.New(domainErr.ErrValidation, "not enough grounded places for a day plan", nil)
	}

	ids := make([]string, 0, len(search.Places))
	for _, p := range search.Places {
		ids = append(ids, p.PlaceID)
	}
	route, err := s.BuildRoute(ctx, dto.BuildRouteRequest{
		PlaceIDs:              ids,
		TravelMode:            req.TravelMode,
		OptimizeWaypointOrder: req.OptimizeWaypointOrder,
		Language:              req.Locale,
	})
	if err != nil {
		return nil, err
	}

	resp := &dto.PlanDayResponse{Search: search, Route: route}
	if req.Save {
		if req.UserID == uuid.Nil {
			return nil, domainErr.New(domainErr.ErrUnauthorized, "user required to save itinerary", nil)
		}
		stops := make([]dto.StopInput, 0, len(search.Places))
		order := route.WaypointOrder
		if len(order) != len(search.Places) {
			order = make([]int, len(search.Places))
			for i := range order {
				order[i] = i
			}
		}
		for i, idx := range order {
			p := search.Places[idx]
			stops = append(stops, dto.StopInput{
				PlaceID:          p.PlaceID,
				DisplayName:      p.DisplayName,
				FormattedAddress: p.FormattedAddress,
				Location:         p.Location,
				Order:            i + 1,
				Types:            p.Types,
				GoogleMapsURI:    p.GoogleMapsURI,
			})
		}
		it, err := s.SaveItinerary(ctx, req.UserID, dto.SaveItineraryRequest{
			Prompt:           req.Prompt,
			Locale:           req.Locale,
			Area:             req.Area,
			DurationLabel:    req.DurationLabel,
			Model:            req.Model,
			Stops:            stops,
			OverviewPolyline: route.OverviewPolyline,
			GoogleMapsURL:    route.GoogleMapsURL,
			DistanceMeters:   route.DistanceMeters,
			DurationSeconds:  route.DurationSeconds,
		})
		if err != nil {
			return nil, err
		}
		resp.Itinerary = it
	}
	return resp, nil
}

func resolveStop(ctx context.Context, client places.PlacesClient, st dto.StopInput, order int) trip.Stop {
	out := trip.Stop{
		PlaceID:          st.PlaceID,
		DisplayName:      strings.TrimSpace(st.DisplayName),
		FormattedAddress: strings.TrimSpace(st.FormattedAddress),
		Location:         st.Location,
		Order:            order,
		Types:            st.Types,
		GoogleMapsURI:    st.GoogleMapsURI,
	}
	p, err := client.GetByPlaceID(ctx, st.PlaceID)
	if err != nil || p == nil {
		return out
	}
	out.PlaceID = p.PlaceID
	if out.DisplayName == "" {
		out.DisplayName = p.DisplayName
	}
	if out.FormattedAddress == "" {
		out.FormattedAddress = p.FormattedAddress
	}
	// Keep client map-pin coordinates when provided; otherwise use Places location.
	if out.Location.Latitude == 0 && out.Location.Longitude == 0 {
		out.Location = p.Location
	}
	if len(out.Types) == 0 {
		out.Types = p.Types
	}
	if out.GoogleMapsURI == "" {
		out.GoogleMapsURI = p.GoogleMapsURI
	}
	return out
}

func (s *Service) resolvePlaceIDs(ctx context.Context, ids []string) ([]places.Place, error) {
	out := make([]places.Place, 0, len(ids))
	for _, id := range ids {
		p, err := s.places.GetByPlaceID(ctx, id)
		if err != nil || p == nil {
			return nil, domainErr.New(domainErr.ErrValidation, fmt.Sprintf("ungrounded place_id: %s", id), err)
		}
		out = append(out, *p)
	}
	return out, nil
}

func (s *Service) ensureGrounded(ctx context.Context, ids []string) error {
	// Prefer cache membership, then upstream lookup (which also warms cache).
	if s.cache != nil {
		found, err := s.cache.ExistsPlaceIDs(ctx, ids)
		if err != nil {
			return err
		}
		missing := make([]string, 0)
		for _, id := range ids {
			if !found[id] {
				missing = append(missing, id)
			}
		}
		for _, id := range missing {
			if _, err := s.places.GetByPlaceID(ctx, id); err != nil {
				return domainErr.New(domainErr.ErrValidation, fmt.Sprintf("ungrounded place_id: %s", id), err)
			}
		}
		return nil
	}
	_, err := s.resolvePlaceIDs(ctx, ids)
	return err
}
