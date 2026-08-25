import 'package:dio/dio.dart';
import 'package:navgo_mobile/core/constants/api_constants.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/models/place_model.dart';
import 'package:navgo_mobile/core/models/route_models.dart';
import 'package:navgo_mobile/data/auth_service.dart';
import 'package:navgo_mobile/data/auth_token_store.dart';

class ItineraryService {
  ItineraryService({Dio? dio, String? baseUrl, AuthService? auth})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? defaultApiBaseUrl(),
                connectTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 120),
                sendTimeout: const Duration(seconds: 60),
                headers: {'Content-Type': 'application/json'},
              ),
            ),
        _auth = auth ?? AuthService(baseUrl: baseUrl) {
    AuthService.attachUnauthorizedInterceptor(_dio);
  }

  final Dio _dio;
  final AuthService _auth;

  Future<String> _token() => _auth.requireToken();

  Options _authOpts(String token) => Options(
        headers: {'Authorization': 'Bearer $token'},
      );

  Future<ItineraryModel> _withOwnership(
    ItineraryModel it, {
    bool forceOwned = false,
  }) async {
    if (it.ownedByMe || forceOwned) {
      return forceOwned && !it.ownedByMe ? it.copyWith(ownedByMe: true) : it;
    }
    final uid = await AuthTokenStore.readUserId();
    if (uid != null && uid == it.userId) {
      return it.copyWith(ownedByMe: true);
    }
    return it;
  }

  Future<ItineraryModel> save({
    required String title,
    required String prompt,
    required String area,
    required List<PlaceModel> stops,
    RouteModel? route,
    String locale = 'tr',
    String visibility = 'private',
  }) async {
    final token = await _token();
    final body = {
      'title': title,
      'prompt': prompt.isEmpty ? title : prompt,
      'locale': locale,
      'area': area,
      'stops': [
        for (var i = 0; i < stops.length; i++)
          {
            'place_id': stops[i].placeId,
            'displayName': stops[i].displayName,
            'formattedAddress': stops[i].formattedAddress,
            'location': {
              'latitude': stops[i].latitude,
              'longitude': stops[i].longitude,
            },
            'order': i + 1,
            'googleMapsUri': stops[i].googleMapsUri,
          },
      ],
      'overview_polyline': route?.overviewPolyline ?? '',
      'google_maps_url': route?.googleMapsUrl ?? '',
      'distance_meters': route?.distanceMeters ?? 0,
      'duration_seconds': route?.durationSeconds ?? 0,
      'visibility': visibility,
    };
    final res = await _dio.post(
      '/api/v1/itineraries/',
      data: body,
      options: _authOpts(token),
    );
    return _withOwnership(
      ItineraryModel.fromJson(Map<String, dynamic>.from(res.data as Map)),
      forceOwned: true,
    );
  }

  Future<ItineraryModel> update(
    String id, {
    String? title,
    String? area,
    List<PlaceModel>? stops,
    String? visibility,
    RouteModel? route,
  }) async {
    final token = await _token();
    final data = <String, dynamic>{};
    if (title != null) data['title'] = title;
    if (area != null) data['area'] = area;
    if (visibility != null) data['visibility'] = visibility;
    if (stops != null) {
      data['stops'] = [
        for (var i = 0; i < stops.length; i++)
          {
            'place_id': stops[i].placeId,
            'displayName': stops[i].displayName,
            'formattedAddress': stops[i].formattedAddress,
            'location': {
              'latitude': stops[i].latitude,
              'longitude': stops[i].longitude,
            },
            'order': i + 1,
            'googleMapsUri': stops[i].googleMapsUri,
          },
      ];
    }
    if (route != null) {
      data['overview_polyline'] = route.overviewPolyline;
      data['google_maps_url'] = route.googleMapsUrl;
      data['distance_meters'] = route.distanceMeters;
      data['duration_seconds'] = route.durationSeconds;
    }
    final res = await _dio.patch(
      '/api/v1/itineraries/$id',
      data: data,
      options: _authOpts(token),
    );
    return _withOwnership(
      ItineraryModel.fromJson(Map<String, dynamic>.from(res.data as Map)),
      forceOwned: true,
    );
  }

  Future<void> delete(String id) async {
    final token = await _token();
    await _dio.delete('/api/v1/itineraries/$id', options: _authOpts(token));
  }

  Future<List<ItineraryModel>> list({String tab = 'owned', int limit = 30}) async {
    final token = await _token();
    final res = await _dio.get(
      '/api/v1/itineraries/',
      queryParameters: {'tab': tab, 'limit': limit},
      options: _authOpts(token),
    );
    final items = (res.data['items'] as List<dynamic>? ?? []);
    final forceOwned = tab == 'owned' || tab == 'recent';
    final out = <ItineraryModel>[];
    for (final item in items) {
      if (item is! Map) continue;
      out.add(
        await _withOwnership(
          ItineraryModel.fromJson(Map<String, dynamic>.from(item)),
          forceOwned: forceOwned,
        ),
      );
    }
    return out;
  }

  Future<ItineraryModel> getById(String id) async {
    final token = await _token();
    final res =
        await _dio.get('/api/v1/itineraries/$id', options: _authOpts(token));
    return _withOwnership(
      ItineraryModel.fromJson(Map<String, dynamic>.from(res.data as Map)),
    );
  }

  Future<ItineraryModel> getBySlug(String slug) async {
    final token = await _token();
    final res = await _dio.get(
      '/api/v1/itineraries/public/$slug',
      options: _authOpts(token),
    );
    return _withOwnership(
      ItineraryModel.fromJson(Map<String, dynamic>.from(res.data as Map)),
    );
  }

  Future<void> setFavorite(String id, {required bool favorited}) async {
    final token = await _token();
    if (favorited) {
      await _dio.post('/api/v1/itineraries/$id/favorite', options: _authOpts(token));
    } else {
      await _dio.delete('/api/v1/itineraries/$id/favorite', options: _authOpts(token));
    }
  }

  Future<void> setLiked(String id, {required bool liked}) async {
    final token = await _token();
    if (liked) {
      await _dio.post('/api/v1/itineraries/$id/like', options: _authOpts(token));
    } else {
      await _dio.delete('/api/v1/itineraries/$id/like', options: _authOpts(token));
    }
  }

  Future<List<ItineraryComment>> listComments(String id) async {
    final token = await _token();
    final res = await _dio.get(
      '/api/v1/itineraries/$id/comments',
      options: _authOpts(token),
    );
    final items = (res.data['items'] as List<dynamic>? ?? []);
    return [
      for (final item in items)
        if (item is Map)
          ItineraryComment.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<ItineraryComment> addComment(String id, String body) async {
    final token = await _token();
    final res = await _dio.post(
      '/api/v1/itineraries/$id/comments',
      data: {'body': body},
      options: _authOpts(token),
    );
    return ItineraryComment.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  Future<List<ItineraryModel>> explore({
    required String mode,
    double? lat,
    double? lng,
    List<String> interests = const [],
    String tempo = '',
    String groupType = '',
    int limit = 30,
    int offset = 0,
  }) async {
    final token = await _token();
    final res = await _dio.get(
      '/api/v1/explore/routes',
      queryParameters: {
        'mode': mode,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (interests.isNotEmpty) 'interests': interests.join(','),
        if (tempo.isNotEmpty) 'tempo': tempo,
        if (groupType.isNotEmpty) 'group_type': groupType,
        'limit': limit,
        'offset': offset,
      },
      options: _authOpts(token),
    );
    final items = (res.data['items'] as List<dynamic>? ?? []);
    final out = <ItineraryModel>[];
    for (final item in items) {
      if (item is! Map) continue;
      out.add(
        await _withOwnership(
          ItineraryModel.fromJson(Map<String, dynamic>.from(item)),
        ),
      );
    }
    return out;
  }

  Future<List<PlaceModel>> searchPlaces({
    required String query,
    String area = '',
  }) async {
    final token = await _token();
    final res = await _dio.post(
      '/api/v1/places/search',
      data: {'query': query, 'area': area, 'max_results': 8},
      options: _authOpts(token),
    );
    final places = (res.data['places'] as List<dynamic>? ?? []);
    return [
      for (final p in places)
        if (p is Map) PlaceModel.fromJson(Map<String, dynamic>.from(p)),
    ];
  }
}
