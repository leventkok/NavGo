import 'package:navgo_mobile/core/models/place_model.dart';
import 'package:navgo_mobile/core/models/route_models.dart';

class ItineraryModel {
  const ItineraryModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.prompt,
    required this.area,
    required this.stops,
    this.locale = 'tr',
    this.durationLabel = '',
    this.overviewPolyline = '',
    this.googleMapsUrl = '',
    this.distanceMeters = 0,
    this.durationSeconds = 0,
    this.visibility = 'private',
    this.shareSlug = '',
    this.likeCount = 0,
    this.commentCount = 0,
    this.favoritedByMe = false,
    this.likedByMe = false,
    this.ownedByMe = false,
    this.centroidLat,
    this.centroidLng,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String prompt;
  final String area;
  final String locale;
  final String durationLabel;
  final List<PlaceModel> stops;
  final String overviewPolyline;
  final String googleMapsUrl;
  final int distanceMeters;
  final int durationSeconds;
  final String visibility;
  final String shareSlug;
  final int likeCount;
  final int commentCount;
  final bool favoritedByMe;
  final bool likedByMe;
  final bool ownedByMe;
  final double? centroidLat;
  final double? centroidLng;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? publishedAt;

  bool get isPublic => visibility == 'public';

  factory ItineraryModel.fromJson(Map<String, dynamic> json) {
    final stopsRaw = json['stops'] as List<dynamic>? ?? const [];
    return ItineraryModel(
      id: '${json['id'] ?? ''}',
      userId: '${json['user_id'] ?? ''}',
      title: (json['title'] as String? ?? '').trim().isEmpty
          ? (json['prompt'] as String? ?? 'Rota')
          : (json['title'] as String).trim(),
      prompt: json['prompt'] as String? ?? '',
      area: json['area'] as String? ?? '',
      locale: json['locale'] as String? ?? 'tr',
      durationLabel: json['duration_label'] as String? ?? '',
      stops: [
        for (final s in stopsRaw)
          if (s is Map) PlaceModel.fromJson(Map<String, dynamic>.from(s)),
      ],
      overviewPolyline: json['overview_polyline'] as String? ?? '',
      googleMapsUrl: json['google_maps_url'] as String? ?? '',
      distanceMeters: (json['distance_meters'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      visibility: json['visibility'] as String? ?? 'private',
      shareSlug: json['share_slug'] as String? ?? '',
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      favoritedByMe: json['favorited_by_me'] as bool? ?? false,
      likedByMe: json['liked_by_me'] as bool? ?? false,
      ownedByMe: json['owned_by_me'] as bool? ?? false,
      centroidLat: (json['centroid_lat'] as num?)?.toDouble(),
      centroidLng: (json['centroid_lng'] as num?)?.toDouble(),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
      updatedAt: DateTime.tryParse('${json['updated_at'] ?? ''}'),
      publishedAt: DateTime.tryParse('${json['published_at'] ?? ''}'),
    );
  }

  ItineraryModel copyWith({
    String? title,
    String? prompt,
    String? area,
    String? visibility,
    String? shareSlug,
    List<PlaceModel>? stops,
    int? likeCount,
    int? commentCount,
    bool? favoritedByMe,
    bool? likedByMe,
    bool? ownedByMe,
    String? overviewPolyline,
    String? googleMapsUrl,
    int? distanceMeters,
    int? durationSeconds,
  }) {
    return ItineraryModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      prompt: prompt ?? this.prompt,
      area: area ?? this.area,
      locale: locale,
      durationLabel: durationLabel,
      stops: stops ?? this.stops,
      overviewPolyline: overviewPolyline ?? this.overviewPolyline,
      googleMapsUrl: googleMapsUrl ?? this.googleMapsUrl,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      visibility: visibility ?? this.visibility,
      shareSlug: shareSlug ?? this.shareSlug,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      favoritedByMe: favoritedByMe ?? this.favoritedByMe,
      likedByMe: likedByMe ?? this.likedByMe,
      ownedByMe: ownedByMe ?? this.ownedByMe,
      centroidLat: centroidLat,
      centroidLng: centroidLng,
      createdAt: createdAt,
      updatedAt: updatedAt,
      publishedAt: publishedAt,
    );
  }

  RouteModel? toRouteModel() {
    if (overviewPolyline.isEmpty && googleMapsUrl.isEmpty) return null;
    return RouteModel(
      overviewPolyline: overviewPolyline,
      googleMapsUrl: googleMapsUrl,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      provider: 'saved',
      legs: const [],
    );
  }

  Map<String, dynamic> toSaveBody() => {
        'title': title,
        'prompt': prompt.isEmpty ? title : prompt,
        'locale': locale,
        'area': area,
        'duration_label': durationLabel,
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
              'types': <String>[],
              'googleMapsUri': stops[i].googleMapsUri,
            },
        ],
        'overview_polyline': overviewPolyline,
        'google_maps_url': googleMapsUrl,
        'distance_meters': distanceMeters,
        'duration_seconds': durationSeconds,
        'visibility': visibility,
      };
}

class ItineraryComment {
  const ItineraryComment({
    required this.id,
    required this.itineraryId,
    required this.userId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String itineraryId;
  final String userId;
  final String body;
  final DateTime createdAt;

  factory ItineraryComment.fromJson(Map<String, dynamic> json) {
    return ItineraryComment(
      id: '${json['id'] ?? ''}',
      itineraryId: '${json['itinerary_id'] ?? ''}',
      userId: '${json['user_id'] ?? ''}',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}') ??
          DateTime.now().toUtc(),
    );
  }
}
