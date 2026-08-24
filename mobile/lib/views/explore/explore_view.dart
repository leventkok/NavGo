import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/widgets/itinerary_feed_card.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
import 'package:navgo_mobile/data/library_refresh.dart';
import 'package:navgo_mobile/data/session_repository.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';

class ExploreView extends StatefulWidget {
  const ExploreView({super.key, required this.session});

  final SessionRepository session;

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  final _svc = ItineraryService();
  var _mode = 'top';
  List<ItineraryModel> _items = const [];
  var _loading = true;
  String? _error;
  double? _lat;
  double? _lng;
  final _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final pos = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition();
      _lat = pos.latitude;
      _lng = pos.longitude;
    } catch (_) {}
    await _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _svc.explore(
        mode: _mode,
        lat: _lat,
        lng: _lng,
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _replaceItem(ItineraryModel next) {
    setState(() {
      _items = [
        for (final it in _items)
          if (it.id == next.id) next else it,
      ];
    });
  }

  Future<void> _toggleLike(ItineraryModel it) async {
    if (_busyIds.contains(it.id)) return;
    setState(() => _busyIds.add(it.id));
    final nextLiked = !it.likedByMe;
    _replaceItem(
      it.copyWith(
        likedByMe: nextLiked,
        likeCount: it.likeCount + (nextLiked ? 1 : -1),
      ),
    );
    try {
      await _svc.setLiked(it.id, liked: nextLiked);
      LibraryRefresh.bump();
    } catch (_) {
      _replaceItem(it);
    } finally {
      if (mounted) setState(() => _busyIds.remove(it.id));
    }
  }

  Future<void> _toggleFavorite(ItineraryModel it) async {
    if (_busyIds.contains(it.id)) return;
    setState(() => _busyIds.add(it.id));
    final nextFav = !it.favoritedByMe;
    _replaceItem(it.copyWith(favoritedByMe: nextFav));
    try {
      await _svc.setFavorite(it.id, favorited: nextFav);
      LibraryRefresh.bump();
    } catch (_) {
      _replaceItem(it);
    } finally {
      if (mounted) setState(() => _busyIds.remove(it.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final modes = <(String, String)>[
      ('top', t.explore.modeTop),
      ('hot', t.explore.modeHot),
      ('for_you', t.explore.modeForYou),
      ('nearby', t.explore.modeNearby),
      ('all', t.explore.modeAll),
    ];

    return Scaffold(
      backgroundColor: context.cBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.paddingNormal.left,
                context.paddingNormal.top,
                context.paddingNormal.right,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.explore.title, style: context.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(t.explore.subtitle, style: context.textTheme.bodyMedium),
                ],
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: context.paddingNormal.left,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: modes.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final m = modes[i];
                  final selected = _mode == m.$1;
                  return ChoiceChip(
                    label: Text(m.$2),
                    selected: selected,
                    onSelected: (_) {
                      if (_mode == m.$1) return;
                      setState(() => _mode = m.$1);
                      _load();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!))
                      : _items.isEmpty
                          ? Center(child: Text(t.explore.empty))
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  0,
                                  4,
                                  0,
                                  context.paddingNormal.bottom + 16,
                                ),
                                itemCount: _items.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 18),
                                itemBuilder: (context, i) {
                                  final it = _items[i];
                                  return ItineraryFeedCard(
                                    itinerary: it,
                                    onOpen: () => context.push(
                                      '${NavGoRoutes.trips}/detail/${it.id}',
                                    ),
                                    onLike: () => _toggleLike(it),
                                    onComment: () => context.push(
                                      '${NavGoRoutes.trips}/detail/${it.id}',
                                    ),
                                    onFavorite: () => _toggleFavorite(it),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
