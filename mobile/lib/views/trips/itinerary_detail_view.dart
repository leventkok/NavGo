import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/core/models/place_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';
import 'package:navgo_mobile/views/route_map/route_map_args.dart';

class ItineraryDetailView extends StatefulWidget {
  const ItineraryDetailView({
    super.key,
    this.itineraryId,
    this.shareSlug,
    this.initial,
  });

  final String? itineraryId;
  final String? shareSlug;
  final ItineraryModel? initial;

  @override
  State<ItineraryDetailView> createState() => _ItineraryDetailViewState();
}

class _ItineraryDetailViewState extends State<ItineraryDetailView> {
  final _svc = ItineraryService();
  final _titleCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  final _stopQueryCtrl = TextEditingController();

  ItineraryModel? _it;
  List<ItineraryComment> _comments = const [];
  var _loading = true;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _commentCtrl.dispose();
    _stopQueryCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final it = widget.initial ??
          (widget.shareSlug != null && widget.shareSlug!.isNotEmpty
              ? await _svc.getBySlug(widget.shareSlug!)
              : await _svc.getById(widget.itineraryId!));
      List<ItineraryComment> comments = const [];
      if (it.isPublic) {
        comments = await _svc.listComments(it.id);
      }
      if (!mounted) return;
      _titleCtrl.text = it.title;
      setState(() {
        _it = it;
        _comments = comments;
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

  Future<void> _toggleFavorite() async {
    final it = _it;
    if (it == null || _busy) return;
    setState(() => _busy = true);
    try {
      final next = !it.favoritedByMe;
      await _svc.setFavorite(it.id, favorited: next);
      if (!mounted) return;
      setState(() {
        _it = ItineraryModel(
          id: it.id,
          userId: it.userId,
          title: it.title,
          prompt: it.prompt,
          area: it.area,
          locale: it.locale,
          durationLabel: it.durationLabel,
          stops: it.stops,
          overviewPolyline: it.overviewPolyline,
          googleMapsUrl: it.googleMapsUrl,
          distanceMeters: it.distanceMeters,
          durationSeconds: it.durationSeconds,
          visibility: it.visibility,
          shareSlug: it.shareSlug,
          likeCount: it.likeCount,
          commentCount: it.commentCount,
          favoritedByMe: next,
          likedByMe: it.likedByMe,
          centroidLat: it.centroidLat,
          centroidLng: it.centroidLng,
          createdAt: it.createdAt,
          updatedAt: it.updatedAt,
          publishedAt: it.publishedAt,
        );
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleLike() async {
    final it = _it;
    if (it == null || !it.isPublic || _busy) return;
    setState(() => _busy = true);
    try {
      final next = !it.likedByMe;
      await _svc.setLiked(it.id, liked: next);
      if (!mounted) return;
      setState(() {
        _it = ItineraryModel(
          id: it.id,
          userId: it.userId,
          title: it.title,
          prompt: it.prompt,
          area: it.area,
          locale: it.locale,
          durationLabel: it.durationLabel,
          stops: it.stops,
          overviewPolyline: it.overviewPolyline,
          googleMapsUrl: it.googleMapsUrl,
          distanceMeters: it.distanceMeters,
          durationSeconds: it.durationSeconds,
          visibility: it.visibility,
          shareSlug: it.shareSlug,
          likeCount: it.likeCount + (next ? 1 : -1),
          commentCount: it.commentCount,
          favoritedByMe: it.favoritedByMe,
          likedByMe: next,
          centroidLat: it.centroidLat,
          centroidLng: it.centroidLng,
          createdAt: it.createdAt,
          updatedAt: it.updatedAt,
          publishedAt: it.publishedAt,
        );
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setVisibility(bool makePublic) async {
    final it = _it;
    if (it == null || _busy) return;
    setState(() => _busy = true);
    try {
      final updated = await _svc.update(
        it.id,
        visibility: makePublic ? 'public' : 'private',
      );
      if (!mounted) return;
      setState(() {
        _it = updated;
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveTitle() async {
    final it = _it;
    if (it == null) return;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || title == it.title) return;
    setState(() => _busy = true);
    try {
      final updated = await _svc.update(it.id, title: title);
      if (!mounted) return;
      setState(() {
        _it = updated;
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addStop() async {
    final it = _it;
    final q = _stopQueryCtrl.text.trim();
    if (it == null || q.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final found = await _svc.searchPlaces(query: q, area: it.area);
      if (!mounted) return;
      if (found.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final place = await showModalBottomSheet<PlaceModel>(
        context: context,
        builder: (ctx) => ListView(
          children: [
            for (final p in found)
              ListTile(
                title: Text(p.displayName),
                subtitle: Text(p.formattedAddress),
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      );
      if (place == null) {
        setState(() => _busy = false);
        return;
      }
      final stops = [...it.stops, place];
      final updated = await _svc.update(it.id, stops: stops);
      if (!mounted) return;
      _stopQueryCtrl.clear();
      setState(() {
        _it = updated;
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeStop(int index) async {
    final it = _it;
    if (it == null || it.stops.length <= 1 || _busy) return;
    setState(() => _busy = true);
    try {
      final stops = [...it.stops]..removeAt(index);
      final updated = await _svc.update(it.id, stops: stops);
      if (!mounted) return;
      setState(() {
        _it = updated;
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _postComment() async {
    final it = _it;
    final body = _commentCtrl.text.trim();
    if (it == null || body.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final c = await _svc.addComment(it.id, body);
      if (!mounted) return;
      _commentCtrl.clear();
      setState(() {
        _comments = [c, ..._comments];
        _it = ItineraryModel(
          id: it.id,
          userId: it.userId,
          title: it.title,
          prompt: it.prompt,
          area: it.area,
          locale: it.locale,
          durationLabel: it.durationLabel,
          stops: it.stops,
          overviewPolyline: it.overviewPolyline,
          googleMapsUrl: it.googleMapsUrl,
          distanceMeters: it.distanceMeters,
          durationSeconds: it.durationSeconds,
          visibility: it.visibility,
          shareSlug: it.shareSlug,
          likeCount: it.likeCount,
          commentCount: it.commentCount + 1,
          favoritedByMe: it.favoritedByMe,
          likedByMe: it.likedByMe,
          centroidLat: it.centroidLat,
          centroidLng: it.centroidLng,
          createdAt: it.createdAt,
          updatedAt: it.updatedAt,
          publishedAt: it.publishedAt,
        );
        _busy = false;
      });
    } catch (_) {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    final it = _it;
    if (it == null || !it.isPublic || it.shareSlug.isEmpty) return;
    final link = 'https://navgo.app/r/${it.shareSlug}';
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.t.trips.linkCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _it == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? t.trips.loadError)),
      );
    }
    final it = _it!;
    final km = (it.distanceMeters / 1000).toStringAsFixed(1);
    final mins = (it.durationSeconds / 60).round();

    return Scaffold(
      backgroundColor: context.cBackground,
      appBar: AppBar(
        title: Text(t.trips.detailTitle),
        actions: [
          IconButton(
            onPressed: _busy ? null : _toggleFavorite,
            icon: Icon(
              it.favoritedByMe ? Icons.bookmark : Icons.bookmark_border,
              color: it.favoritedByMe ? AppColors.primary : null,
            ),
          ),
          if (it.isPublic)
            IconButton(
              onPressed: _busy ? null : _toggleLike,
              icon: Icon(
                it.likedByMe ? Icons.favorite : Icons.favorite_border,
                color: it.likedByMe ? Colors.redAccent : null,
              ),
            ),
          if (it.isPublic && it.shareSlug.isNotEmpty)
            IconButton(onPressed: _share, icon: const Icon(Icons.ios_share)),
        ],
      ),
      body: ListView(
        padding: context.paddingNormal,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(labelText: t.trips.titleLabel),
            onEditingComplete: _saveTitle,
          ),
          const SizedBox(height: 8),
          Text(
            it.area.isEmpty ? t.trips.noArea : it.area,
            style: context.textTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          if (it.distanceMeters > 0) ...[
            const SizedBox(height: 4),
            Text(t.plan.routeSummary(km: km, mins: mins, provider: 'saved')),
          ],
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.trips.publicToggle),
            subtitle: Text(
              it.isPublic ? t.trips.publicHint : t.trips.privateHint,
            ),
            value: it.isPublic,
            onChanged: _busy ? null : (v) => _setVisibility(v),
          ),
          const SizedBox(height: 8),
          Text(t.trips.stops, style: context.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < it.stops.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(it.stops[i].displayName),
              subtitle: Text(it.stops[i].formattedAddress),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: it.stops.length <= 1 ? null : () => _removeStop(i),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _stopQueryCtrl,
                  decoration: InputDecoration(hintText: t.trips.addStopHint),
                  onSubmitted: (_) => _addStop(),
                ),
              ),
              IconButton(
                onPressed: _busy ? null : _addStop,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              context.push(
                '${NavGoRoutes.plan}/route-map',
                extra: RouteMapArgs(
                  title: it.title,
                  stops: it.stops,
                  travelMode: 'WALK',
                  route: it.toRouteModel(),
                ),
              );
            },
            child: Text(t.routeMap.openRoute),
          ),
          if (it.isPublic) ...[
            const SizedBox(height: 28),
            Text(
              '${t.trips.likes}: ${it.likeCount} · ${t.trips.comments}: ${it.commentCount}',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final c in _comments)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.body),
                subtitle: Text(c.createdAt.toLocal().toString()),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: InputDecoration(hintText: t.trips.commentHint),
                  ),
                ),
                IconButton(
                  onPressed: _busy ? null : _postComment,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
