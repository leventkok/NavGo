import 'package:flutter/material.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';
import 'package:navgo_mobile/views/plan/models/plan_suggestion.dart';

/// Instagram-style route card shared by Explore and Trips feeds.
class ItineraryFeedCard extends StatelessWidget {
  const ItineraryFeedCard({
    super.key,
    required this.itinerary,
    required this.onOpen,
    this.onLike,
    this.onComment,
    this.onFavorite,
    this.showSocialActions = true,
  });

  final ItineraryModel itinerary;
  final VoidCallback onOpen;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onFavorite;
  final bool showSocialActions;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final style = suggestionFromItinerary(itinerary);
    final area = itinerary.area.isEmpty ? t.trips.noArea : itinerary.area;
    final author = itinerary.userId.isEmpty
        ? 'NavGo'
        : 'u${itinerary.userId.substring(0, itinerary.userId.length.clamp(0, 4))}';
    final stops = itinerary.stops.take(4).toList();
    final km = itinerary.distanceMeters > 0
        ? (itinerary.distanceMeters / 1000).toStringAsFixed(1)
        : null;
    final mins = itinerary.durationSeconds > 0
        ? (itinerary.durationSeconds / 60).round()
        : null;
    final social = showSocialActions && itinerary.isPublic;

    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: style.accent.withValues(alpha: 0.18),
                    child: Text(
                      area.isNotEmpty ? area[0].toUpperCase() : 'N',
                      style: TextStyle(
                        color: style.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          area,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          [
                            if (!itinerary.ownedByMe) t.trips.communityBadge,
                            if (itinerary.ownedByMe)
                              itinerary.isPublic
                                  ? t.trips.publicBadge
                                  : t.trips.privateBadge,
                            author,
                          ].join(' · '),
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.neutral,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onFavorite != null)
                    IconButton(
                      onPressed: onFavorite,
                      icon: Icon(
                        itinerary.favoritedByMe
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: itinerary.favoritedByMe
                            ? AppColors.primary
                            : AppColors.secondary,
                      ),
                    ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      style.accent,
                      Color.lerp(style.accent, const Color(0xFF0F1720), 0.55)!,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -10,
                      child: Icon(
                        style.icon,
                        size: 160,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itinerary.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          if (km != null && mins != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '$km km · ~$mins dk',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ],
                          if (stops.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final s in stops.take(3))
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      s.displayName,
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (social) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                child: Row(
                  children: [
                    if (onLike != null)
                      IconButton(
                        onPressed: onLike,
                        icon: Icon(
                          itinerary.likedByMe
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: itinerary.likedByMe
                              ? AppColors.danger
                              : AppColors.secondary,
                          size: 26,
                        ),
                      ),
                    if (onComment != null)
                      IconButton(
                        onPressed: onComment,
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: AppColors.secondary,
                          size: 24,
                        ),
                      ),
                    const Spacer(),
                    if (itinerary.shareSlug.isNotEmpty)
                      IconButton(
                        onPressed: onOpen,
                        icon: const Icon(
                          Icons.send_outlined,
                          color: AppColors.secondary,
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${itinerary.likeCount} ${t.explore.likes}',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondary,
                          height: 1.35,
                        ),
                        children: [
                          TextSpan(
                            text: '${itinerary.title} ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: itinerary.prompt.isNotEmpty
                                ? itinerary.prompt
                                : area,
                          ),
                        ],
                      ),
                    ),
                    if (itinerary.commentCount > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${itinerary.commentCount} ${t.explore.comments}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.neutral,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Text(
                  itinerary.prompt.isNotEmpty ? itinerary.prompt : area,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondary,
                    height: 1.35,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
