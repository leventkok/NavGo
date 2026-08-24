import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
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

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _refresh();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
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

  Future<void> _createRoute() async {
    final titleCtrl = TextEditingController();
    final queryCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t.trips.newRoute),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: context.t.trips.titleLabel),
            ),
            TextField(
              controller: areaCtrl,
              decoration: InputDecoration(labelText: context.t.trips.areaLabel),
            ),
            TextField(
              controller: queryCtrl,
              decoration: InputDecoration(hintText: context.t.trips.addStopHint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.t.common.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.t.common.save)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final title = titleCtrl.text.trim();
    final query = queryCtrl.text.trim();
    if (title.isEmpty || query.isEmpty) return;
    try {
      final places = await _svc.searchPlaces(query: query, area: areaCtrl.text.trim());
      if (places.isEmpty || !mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.trips.noPlacesFound)),
        );
        return;
      }
      final created = await _svc.save(
        title: title,
        prompt: title,
        area: areaCtrl.text.trim(),
        stops: places.take(4).toList(),
      );
      if (!mounted) return;
      await context.push('${NavGoRoutes.trips}/detail/${created.id}');
      await _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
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
        padding: context.paddingNormal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final it = items[i];
          return ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: context.cSurface,
            title: Text(it.title),
            subtitle: Text(
              [
                if (it.area.isNotEmpty) it.area,
                if (it.isPublic) t.trips.publicBadge else t.trips.privateBadge,
                if (it.likeCount > 0) '${it.likeCount} ♥',
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('${NavGoRoutes.trips}/detail/${it.id}');
              await _refresh();
            },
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
