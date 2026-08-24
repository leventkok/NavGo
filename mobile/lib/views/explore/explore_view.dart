import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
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
        interests: widget.session.interests,
        tempo: widget.session.tempo,
        groupType: widget.session.groupType,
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
                                padding: context.paddingNormal,
                                itemCount: _items.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, i) {
                                  final it = _items[i];
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => context.push(
                                      '${NavGoRoutes.trips}/detail/${it.id}',
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            it.title,
                                            style: context.textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            it.area.isEmpty
                                                ? t.trips.noArea
                                                : it.area,
                                            style: context.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '${it.likeCount} ${t.explore.likes} · ${it.commentCount} ${t.explore.comments}',
                                            style: context.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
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
