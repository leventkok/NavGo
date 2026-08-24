import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/models/place_model.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/core/utils/map_camera_utils.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
import 'package:navgo_mobile/data/library_refresh.dart';
import 'package:navgo_mobile/data/location_service.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';
import 'package:navgo_mobile/views/plan/repository/service/planner_service.dart';

/// Map-first create flow: search & add stops, reorder, save to trips library.
class CreateRouteView extends StatefulWidget {
  const CreateRouteView({super.key});

  @override
  State<CreateRouteView> createState() => _CreateRouteViewState();
}

class _CreateRouteViewState extends State<CreateRouteView> {
  final _mapCompleter = Completer<GoogleMapController>();
  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _itinerary = ItineraryService();
  final _planner = PlannerService();
  final _location = LocationService();

  GoogleMapController? _controller;
  final _stops = <PlaceModel>[];
  List<PlaceModel> _results = const [];
  var _searching = false;
  var _saving = false;
  var _showResults = false;
  var _mapPicking = false;
  LatLng? _tapPin;
  String _area = '';
  double? _lat;
  double? _lng;
  Timer? _debounce;
  String? _error;
  String? _titleError;

  static const _fallback = LatLng(41.0082, 28.9784);

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _searchFocus.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final pos = await _location.currentPosition();
    if (!mounted) return;
    if (pos != null) {
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      final c = await _mapCompleter.future;
      await followUserOnMap(c, LatLng(pos.latitude, pos.longitude), zoom: 14);
    }
    final area = await _location.resolveArea();
    if (!mounted) return;
    if (area != null) {
      setState(() => _area = area.area);
    }
  }

  Set<Marker> get _markers {
    final out = <Marker>{
      for (var i = 0; i < _stops.length; i++)
        Marker(
          markerId: MarkerId(_stops[i].placeId.isEmpty
              ? 'stop_$i'
              : _stops[i].placeId),
          position: LatLng(_stops[i].latitude, _stops[i].longitude),
          infoWindow: InfoWindow(
            title: '${i + 1}. ${_stops[i].displayName}',
            snippet: _stops[i].formattedAddress,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            [
              BitmapDescriptor.hueAzure,
              BitmapDescriptor.hueOrange,
              BitmapDescriptor.hueGreen,
              BitmapDescriptor.hueViolet,
              BitmapDescriptor.hueRose,
              BitmapDescriptor.hueYellow,
            ][i % 6],
          ),
        ),
    };
    if (_tapPin != null) {
      out.add(
        Marker(
          markerId: const MarkerId('tap_pin'),
          position: _tapPin!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          zIndexInt: 2,
        ),
      );
    }
    return out;
  }

  Future<void> _fitStops() async {
    if (_stops.isEmpty || _controller == null) return;
    await fitMapToPoints(
      _controller!,
      [
        for (final s in _stops) LatLng(s.latitude, s.longitude),
      ],
      padding: 100,
    );
  }

  Future<void> _zoomBy(double delta) async {
    final c = _controller;
    if (c == null) return;
    final z = await c.getZoomLevel();
    await animateMapCamera(
      c,
      CameraUpdate.zoomTo((z + delta).clamp(3.0, 20.0)),
      iosDelay: Duration.zero,
    );
  }

  Future<void> _goToMyLocation() async {
    final pos = await _location.currentPosition();
    if (!mounted) return;
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.trips.locateFailed)),
      );
      return;
    }
    setState(() {
      _lat = pos.latitude;
      _lng = pos.longitude;
    });
    final c = _controller;
    if (c == null) return;
    await followUserOnMap(c, LatLng(pos.latitude, pos.longitude), zoom: 15);
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();
    if (q.length < 2) {
      setState(() {
        _results = const [];
        _showResults = false;
        _searching = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _showResults = true;
      _tapPin = null;
    });
    _debounce = Timer(const Duration(milliseconds: 380), () {
      unawaited(_runSearch(q));
    });
  }

  Future<void> _runSearch(String query) async {
    try {
      final token = await _planner.ensureSession();
      final places = await _planner.searchPlaces(
        token: token,
        area: _area,
        query: query,
        maxResults: 8,
        lat: _lat,
        lng: _lng,
      );
      if (!mounted || _searchCtrl.text.trim() != query) return;
      setState(() {
        _results = places;
        _searching = false;
        _showResults = true;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = e.toString();
      });
    }
  }

  Future<({String name, String address})> _labelForTap(LatLng point) async {
    try {
      final marks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      ).timeout(const Duration(seconds: 4));
      if (marks.isNotEmpty) {
        final m = marks.first;
        final name = [
          m.name,
          m.street,
        ]
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty && s.toLowerCase() != 'unnamed road')
            .toSet()
            .take(1)
            .join();
        final address = [
          m.street,
          m.subLocality,
          m.locality,
          m.administrativeArea,
        ]
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .join(', ');
        return (
          name: name.isNotEmpty
              ? name
              : (address.isNotEmpty ? address.split(',').first.trim() : 'Durak'),
          address: address.isNotEmpty
              ? address
              : '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
        );
      }
    } catch (_) {}
    return (
      name: 'Durak',
      address:
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
    );
  }

  /// Drop a pin and add that map point as a stop (no search sheet).
  Future<void> _onMapTap(LatLng point) async {
    if (_mapPicking) return;
    _searchFocus.unfocus();
    _debounce?.cancel();
    setState(() {
      _tapPin = point;
      _mapPicking = true;
      _showResults = false;
      _results = const [];
      _searching = false;
      _searchCtrl.clear();
    });

    try {
      final label = await _labelForTap(point);
      final token = await _planner.ensureSession();
      final query = label.name.isNotEmpty
          ? label.name
          : (_area.isNotEmpty ? _area : 'yer');
      final places = await _planner.searchPlaces(
        token: token,
        area: _area,
        query: query,
        maxResults: 6,
        lat: point.latitude,
        lng: point.longitude,
        radiusM: 600,
      );
      if (!mounted) return;
      if (places.isEmpty) {
        setState(() {
          _mapPicking = false;
          _tapPin = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.trips.mapPinFailed)),
        );
        return;
      }
      places.sort((a, b) {
        final da = Geolocator.distanceBetween(
          point.latitude,
          point.longitude,
          a.latitude,
          a.longitude,
        );
        final db = Geolocator.distanceBetween(
          point.latitude,
          point.longitude,
          b.latitude,
          b.longitude,
        );
        return da.compareTo(db);
      });
      final nearest = places.first;
      // Keep grounded place_id; pin the stop at the tapped coordinates.
      final stop = PlaceModel(
        placeId: nearest.placeId,
        displayName: label.name,
        formattedAddress: label.address,
        latitude: point.latitude,
        longitude: point.longitude,
        googleMapsUri: nearest.googleMapsUri,
      );
      setState(() => _mapPicking = false);
      await _addStop(stop);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mapPicking = false;
        _tapPin = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _addStop(PlaceModel place) async {
    final t = context.t;
    if (_stops.any((s) => s.placeId == place.placeId && place.placeId.isNotEmpty)) {
      setState(() => _tapPin = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.trips.alreadyAdded)),
      );
      return;
    }
    setState(() {
      _stops.add(place);
      _showResults = false;
      _results = const [];
      _searchCtrl.clear();
      _searchFocus.unfocus();
      _tapPin = null;
    });
    await _fitStops();
  }

  void _removeStop(int index) {
    setState(() => _stops.removeAt(index));
    unawaited(_fitStops());
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _stops.removeAt(oldIndex);
      _stops.insert(newIndex, item);
    });
    unawaited(_fitStops());
  }

  Future<void> _save() async {
    final t = context.t;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = t.trips.titleRequired);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.trips.titleRequired)),
      );
      return;
    }
    if (_stops.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.trips.minStops)),
      );
      return;
    }
    if (_saving) return;
    setState(() {
      _saving = true;
      _titleError = null;
    });
    try {
      final created = await _itinerary.save(
        title: title,
        prompt: title,
        area: _area,
        stops: List<PlaceModel>.from(_stops),
      );
      LibraryRefresh.bump();
      if (!mounted) return;
      context.pushReplacement('${NavGoRoutes.trips}/detail/${created.id}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  void _dismissResults() {
    setState(() {
      _showResults = false;
      _results = const [];
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final initial = _lat != null && _lng != null
        ? LatLng(_lat!, _lng!)
        : _fallback;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: initial, zoom: 13),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            markers: _markers,
            onMapCreated: (c) {
              _controller = c;
              if (!_mapCompleter.isCompleted) _mapCompleter.complete(c);
            },
            onTap: _onMapTap,
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.surface,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: IconButton(
                          onPressed: () {
                            if (_showResults) {
                              _dismissResults();
                            } else {
                              context.pop();
                            }
                          },
                          icon: Icon(
                            _showResults ? Icons.close : Icons.arrow_back,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: AppColors.surface,
                          elevation: 2,
                          borderRadius: BorderRadius.circular(28),
                          child: ListenableBuilder(
                            listenable: _searchCtrl,
                            builder: (context, _) {
                              return TextField(
                                controller: _searchCtrl,
                                focusNode: _searchFocus,
                                onChanged: _onSearchChanged,
                                onTap: () {
                                  if (_results.isNotEmpty) {
                                    setState(() => _showResults = true);
                                  }
                                },
                                textInputAction: TextInputAction.search,
                                onSubmitted: (v) {
                                  final q = v.trim();
                                  if (q.length >= 2) unawaited(_runSearch(q));
                                },
                                decoration: InputDecoration(
                                  hintText: t.trips.searchPlaces,
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _searchCtrl.text.isEmpty
                                      ? null
                                      : IconButton(
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            _dismissResults();
                                          },
                                          icon: const Icon(Icons.close),
                                        ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 14,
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
                if (_showResults)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: _SearchResultsCard(
                        searching: _searching,
                        results: _results,
                        error: _error,
                        onAdd: _addStop,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: _MapControls(
                          onZoomIn: () => _zoomBy(1),
                          onZoomOut: () => _zoomBy(-1),
                          onMyLocation: _goToMyLocation,
                        ),
                      ),
                    ),
                  ),
                if (!_showResults)
                  _StopsPanel(
                    titleCtrl: _titleCtrl,
                    titleError: _titleError,
                    stops: _stops,
                    saving: _saving,
                    onTitleChanged: (_) {
                      if (_titleError != null) {
                        setState(() => _titleError = null);
                      }
                    },
                    onReorder: _reorder,
                    onRemove: _removeStop,
                    onAddNew: () {
                      _searchFocus.requestFocus();
                    },
                    onSave: _save,
                  ),
              ],
            ),
          ),
          if (_mapPicking)
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.12),
                  child: Center(
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 12),
                            Text(t.trips.mapPickLoading),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (_showResults)
            Positioned(
              right: 12,
              top: MediaQuery.paddingOf(context).top + 72,
              child: _MapControls(
                onZoomIn: () => _zoomBy(1),
                onZoomOut: () => _zoomBy(-1),
                onMyLocation: _goToMyLocation,
                compact: true,
              ),
            ),
        ],
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  const _MapControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onMyLocation,
    this.compact = false,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onMyLocation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MapFab(icon: Icons.add, onPressed: onZoomIn),
        SizedBox(height: compact ? 6 : 8),
        _MapFab(icon: Icons.remove, onPressed: onZoomOut),
        SizedBox(height: compact ? 6 : 8),
        _MapFab(
          icon: Icons.my_location,
          onPressed: onMyLocation,
          tooltip: context.t.trips.myLocation,
        ),
      ],
    );
  }
}

class _MapFab extends StatelessWidget {
  const _MapFab({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: AppColors.surface,
      elevation: 3,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.secondary, size: 22),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

class _SearchResultsCard extends StatelessWidget {
  const _SearchResultsCard({
    required this.searching,
    required this.results,
    required this.onAdd,
    this.error,
  });

  final bool searching;
  final List<PlaceModel> results;
  final String? error;
  final Future<void> Function(PlaceModel) onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Material(
      color: AppColors.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: searching && results.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            : error != null && results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(error!, textAlign: TextAlign.center),
                    ),
                  )
                : results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(t.trips.noPlacesFound),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        children: [
                          Text(
                            t.trips.bestMatch.toUpperCase(),
                            style: context.textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _PlaceResultRow(
                            place: results.first,
                            highlighted: true,
                            onAdd: () => onAdd(results.first),
                          ),
                          if (results.length > 1) ...[
                            const SizedBox(height: 16),
                            Text(
                              t.trips.suggestedPlaces.toUpperCase(),
                              style: context.textTheme.labelSmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final p in results.skip(1))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _PlaceResultRow(
                                  place: p,
                                  onAdd: () => onAdd(p),
                                ),
                              ),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class _PlaceResultRow extends StatelessWidget {
  const _PlaceResultRow({
    required this.place,
    required this.onAdd,
    this.highlighted = false,
  });

  final PlaceModel place;
  final VoidCallback onAdd;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: highlighted
            ? Border.all(color: AppColors.primary.withValues(alpha: 0.45), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: highlighted
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.surfaceMuted,
            child: Icon(
              highlighted ? Icons.place : Icons.storefront_outlined,
              color: highlighted ? AppColors.primary : AppColors.neutral,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  place.formattedAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: onAdd,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              t.trips.addStop,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopsPanel extends StatelessWidget {
  const _StopsPanel({
    required this.titleCtrl,
    required this.stops,
    required this.saving,
    required this.onReorder,
    required this.onRemove,
    required this.onAddNew,
    required this.onSave,
    this.titleError,
    this.onTitleChanged,
  });

  final TextEditingController titleCtrl;
  final String? titleError;
  final List<PlaceModel> stops;
  final bool saving;
  final ValueChanged<String>? onTitleChanged;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index) onRemove;
  final VoidCallback onAddNew;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Material(
      color: AppColors.surface,
      elevation: 8,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t.trips.createTitle,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t.trips.stopsHint,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.neutral,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: titleCtrl,
              onChanged: onTitleChanged,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: t.trips.titleHint,
                errorText: titleError,
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.danger),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.danger),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (stops.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  t.trips.minStops,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.neutral,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.32,
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  buildDefaultDragHandles: false,
                  itemCount: stops.length,
                  onReorder: onReorder,
                  itemBuilder: (context, i) {
                    final stop = stops[i];
                    return Dismissible(
                      key: ValueKey('${stop.placeId}_$i'),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) {
                        final idx = stops.indexWhere(
                          (s) =>
                              s.placeId == stop.placeId &&
                              s.displayName == stop.displayName,
                        );
                        if (idx >= 0) onRemove(idx);
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.delete_outline, color: Colors.white),
                            const SizedBox(height: 2),
                            Text(
                              t.trips.deleteStop,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.15),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: AppColors.primary,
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
                                    stop.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    stop.formattedAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(color: AppColors.neutral),
                                  ),
                                ],
                              ),
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.drag_indicator,
                                  color: AppColors.neutral,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: onAddNew,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.add),
              label: Text(
                t.trips.addNewStop,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: saving ? null : onSave,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(t.trips.saveRoute),
            ),
          ],
        ),
      ),
    );
  }
}
