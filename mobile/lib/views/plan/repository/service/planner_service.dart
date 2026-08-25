import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:navgo_mobile/core/constants/api_constants.dart';
import 'package:navgo_mobile/core/models/place_model.dart';
import 'package:navgo_mobile/core/models/route_models.dart';
import 'package:navgo_mobile/data/auth_service.dart';
import 'package:navgo_mobile/views/plan/models/plan_suggestion.dart';

class PlanIntent {
  const PlanIntent({
    required this.area,
    required this.query,
    required this.durationLabel,
    required this.maxStops,
  });

  final String area;
  final String query;
  final String durationLabel;
  final int maxStops;

  factory PlanIntent.fromJson(Map<String, dynamic> json) {
    return PlanIntent(
      area: (json['area'] ?? '') as String,
      query: (json['query'] ?? '') as String,
      durationLabel: (json['duration_label'] ?? '') as String,
      maxStops: (json['max_stops'] as num?)?.toInt() ?? 5,
    );
  }
}

class PlannerService {
  PlannerService({Dio? dio, String? baseUrl, AuthService? auth})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? defaultApiBaseUrl(),
                connectTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 180),
                sendTimeout: const Duration(seconds: 60),
                headers: {'Content-Type': 'application/json'},
              ),
            ),
        _auth = auth ?? AuthService(baseUrl: baseUrl) {
    AuthService.attachUnauthorizedInterceptor(_dio);
  }

  final Dio _dio;
  final AuthService _auth;

  /// Requires a prior login/register bind session (no silent demo).
  Future<String> ensureSession() => _auth.requireToken();

  /// Returns null when LLM is unavailable (503) or request fails.
  Future<PlanIntent?> parseIntent({
    required String token,
    required String prompt,
    String defaultArea = '',
    String tempo = '',
    List<String> interests = const [],
    String groupType = '',
    String transportMode = '',
  }) async {
    try {
      final res = await _dio.post(
        '/api/v1/llm/parse-intent',
        data: {
          'prompt': prompt,
          'default_area': defaultArea,
          'tempo': tempo,
          'interests': interests,
          'group_type': groupType,
          'transport_mode': transportMode,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          receiveTimeout: const Duration(seconds: 180),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      return PlanIntent.fromJson(res.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  /// Returns null when LLM is unavailable; otherwise zero-based indices.
  Future<List<int>?> pickStops({
    required String token,
    required String prompt,
    required List<PlaceModel> places,
    int maxStops = 5,
  }) async {
    try {
      final res = await _dio.post(
        '/api/v1/llm/pick-stops',
        data: {
          'prompt': prompt,
          'max_stops': maxStops,
          'places': [
            for (final p in places)
              {
                'display_name': p.displayName,
                'formatted_address': p.formattedAddress,
              },
          ],
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          receiveTimeout: const Duration(seconds: 180),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      final raw = (res.data['indices'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .where((i) => i >= 0 && i < places.length)
          .toList();
      return raw;
    } on DioException {
      return null;
    }
  }

  /// Location-aware quick-start cards. Null when LLM is unavailable.
  Future<List<PlanSuggestion>?> suggestDayCards({
    required String token,
    required String area,
    String locale = 'tr',
    String tempo = '',
    List<String> interests = const [],
    String groupType = '',
    String transportMode = '',
  }) async {
    try {
      final res = await _dio.post(
        '/api/v1/llm/suggest-day-cards',
        data: {
          'area': area,
          'locale': locale,
          'tempo': tempo,
          'interests': interests,
          'group_type': groupType,
          'transport_mode': transportMode,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      final raw = (res.data['cards'] as List<dynamic>? ?? []);
      final cards = <PlanSuggestion>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final card = PlanSuggestion.fromApi(Map<String, dynamic>.from(item));
        if (card.title.isEmpty || card.query.isEmpty) continue;
        cards.add(card);
      }
      if (cards.isEmpty) {
        debugPrint('PlannerService.suggestDayCards: OK but empty cards');
        return null;
      }
      debugPrint(
        'PlannerService.suggestDayCards: OK count=${cards.length} '
        'titles=${cards.map((c) => c.title).take(4).join(" | ")}',
      );
      return cards.take(4).toList();
    } on DioException catch (e) {
      debugPrint(
        'PlannerService.suggestDayCards: ${e.response?.statusCode} '
        '${e.response?.data ?? e.message}',
      );
      return null;
    }
  }

  /// Single routelist card from a chat prompt.
  /// [previous] is the card being revised; [messages] is the full chat thread.
  Future<PlanSuggestion> suggestRouteCard({
    required String token,
    required String prompt,
    String locale = 'tr',
    String defaultArea = '',
    PlanSuggestion? previous,
    List<Map<String, dynamic>> messages = const [],
  }) async {
    final data = <String, dynamic>{
      'prompt': prompt,
      'locale': locale,
      'default_area': defaultArea,
    };
    if (previous != null) {
      data['previous'] = {
        'title': previous.title,
        'subtitle': previous.subtitle,
        'query': previous.query,
        'icon': previous.iconKey,
        'intent': previous.intent,
        'area': previous.area,
      };
    }
    if (messages.isNotEmpty) {
      data['messages'] = messages;
    }
    final res = await _dio.post(
      '/api/v1/llm/suggest-route-card',
      data: data,
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        receiveTimeout: const Duration(seconds: 180),
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    final raw = res.data;
    Map<String, dynamic> cardJson;
    var area = '';
    if (raw is Map && raw['card'] is Map) {
      cardJson = Map<String, dynamic>.from(raw['card'] as Map);
      area = (raw['area'] as String? ?? '').trim();
    } else if (raw is Map) {
      cardJson = Map<String, dynamic>.from(raw);
      area = (raw['area'] as String? ?? '').trim();
    } else {
      throw StateError('invalid route card');
    }
    if (area.isNotEmpty) {
      cardJson['area'] = area;
    }
    final card = PlanSuggestion.fromApi(cardJson);
    if (card.title.isEmpty || card.query.isEmpty) {
      throw StateError('invalid route card');
    }
    return card;
  }

  Future<List<PlaceModel>> searchPlaces({
    required String token,
    required String area,
    required String query,
    int maxResults = 5,
    double? lat,
    double? lng,
    int? radiusM,
  }) async {
    final data = <String, dynamic>{
      'query': query.isEmpty ? area : query,
      'area': area,
      'language': 'tr',
      'max_results': maxResults,
    };
    if (lat != null && lng != null) {
      data['lat'] = lat;
      data['lng'] = lng;
      data['radius_m'] = radiusM ?? 2500;
    }
    final res = await _dio.post(
      '/api/v1/places/search',
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    final list = (res.data['places'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(PlaceModel.fromJson)
        .toList();
    return list;
  }

  Future<RouteModel> buildRoute({
    required String token,
    required List<String> placeIds,
    String travelMode = 'WALK',
    double? originLat,
    double? originLng,
    bool optimizeWaypointOrder = false,
  }) async {
    final data = <String, dynamic>{
      'place_ids': placeIds,
      'travel_mode': travelMode,
      'optimize_waypoint_order': optimizeWaypointOrder,
      'language': 'tr',
    };
    if (originLat != null && originLng != null) {
      data['origin_lat'] = originLat;
      data['origin_lng'] = originLng;
    }
    try {
      final res = await _dio.post(
        '/api/v1/routes/build',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return RouteModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      debugPrint(
        'PlannerService.buildRoute: ${e.response?.statusCode} '
        '${e.response?.data ?? e.message}',
      );
      rethrow;
    }
  }
}
