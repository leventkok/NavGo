import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/core/widgets/itinerary_feed_card.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
import 'package:navgo_mobile/data/library_refresh.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';

class TripsView extends StatefulWidget {
  const TripsView({super.key});

  @override
  State<TripsView> createState() => _TripsViewState();
}

class _TripsViewState extends State<TripsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _svc = ItineraryService();
  List<ItineraryModel> _owned = const [];
  List<ItineraryModel> _favorites = const [];
  var _loading = true;
  String? _error;
  final _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    LibraryRefresh.signal.addListener(_onLibraryRefresh);
    _refresh();
  }

  @override
  void dispose() {
    LibraryRefresh.signal.removeListener(_onLibraryRefresh);
    _tabs.dispose();
    super.dispose();
  }

  void _onLibraryRefresh() {
    if (!mounted) return;
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final owned = await _svc.list(tab: 'owned');
      final favorites = await _svc.list(tab: 'favorites');
      if (!mounted) return;
      setState(() {
        _owned = owned;
        _favorites = favorites;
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

  void _replaceInLists(ItineraryModel next) {
    setState(() {
      _owned = [
        for (final it in _owned)
          if (it.id == next.id) next else it,
      ];
      _favorites = [
        for (final it in _favorites)
          if (it.id == next.id) next else it,
      ];
    });
  }

  Future<void> _toggleFavorite(ItineraryModel it) async {
    if (_busyIds.contains(it.id)) return;
    setState(() => _busyIds.add(it.id));
    final nextFav = !it.favoritedByMe;
    _replaceInLists(it.copyWith(favoritedByMe: nextFav));
    try {
      await _svc.setFavorite(it.id, favorited: nextFav);
      LibraryRefresh.bump();
      await _refresh();
    } catch (_) {
      _replaceInLists(it);
    } finally {
      if (mounted) setState(() => _busyIds.remove(it.id));
    }
  }

  Future<void> _toggleLike(ItineraryModel it) async {
    if (!it.isPublic || _busyIds.contains(it.id)) return;
    setState(() => _busyIds.add(it.id));
    final nextLiked = !it.likedByMe;
    _replaceInLists(
      it.copyWith(
        likedByMe: nextLiked,
        likeCount: it.likeCount + (nextLiked ? 1 : -1),
      ),
    );
    try {
      await _svc.setLiked(it.id, liked: nextLiked);
      LibraryRefresh.bump();
    } catch (_) {
      _replaceInLists(it);
    } finally {
      if (mounted) setState(() => _busyIds.remove(it.id));
    }
  }

  Future<void> _createRoute() async {
    await context.push('${NavGoRoutes.trips}/create');
    await _refresh();
  }

  Widget _list(List<ItineraryModel> items) {
    final t = context.t;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: context.paddingNormal,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.luggage_outlined, size: 48, color: AppColors.neutral),
              const SizedBox(height: 12),
              Text(t.trips.emptyTitle, style: context.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                t.trips.emptyBody,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          0,
          8,
          0,
          context.paddingNormal.bottom + 88,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 18),
        itemBuilder: (context, i) {
          final it = items[i];
          return ItineraryFeedCard(
            itinerary: it,
            onOpen: () async {
              await context.push('${NavGoRoutes.trips}/detail/${it.id}');
              await _refresh();
            },
            onLike: it.isPublic ? () => _toggleLike(it) : null,
            onComment: it.isPublic
                ? () async {
                    await context.push('${NavGoRoutes.trips}/detail/${it.id}');
                    await _refresh();
                  }
                : null,
            onFavorite: () => _toggleFavorite(it),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: context.cBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRoute,
        icon: const Icon(Icons.add),
        label: Text(t.trips.newRoute),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: context.paddingNormal.copyWith(bottom: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.trips.title, style: context.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(t.trips.subtitle, style: context.textTheme.bodyMedium),
                ],
              ),
            ),
            TabBar(
              controller: _tabs,
              tabs: [
                Tab(text: t.trips.tabOwned),
                Tab(text: t.trips.tabFavorites),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _list(_owned),
                  _list(_favorites),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
