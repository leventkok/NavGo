import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/app/routes.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/core/utils/maps_launcher.dart';
import 'package:navgo_mobile/core/widgets/manual_area_dialog.dart';
import 'package:navgo_mobile/core/models/itinerary_model.dart';
import 'package:navgo_mobile/data/itinerary_service.dart';
import 'package:navgo_mobile/data/location_service.dart';
import 'package:navgo_mobile/data/session_repository.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';
import 'package:navgo_mobile/views/plan/models/plan_suggestion.dart';
import 'package:navgo_mobile/views/plan/models/preference_query_builder.dart';
import 'package:navgo_mobile/views/plan/repository/service/planner_service.dart';
import 'package:navgo_mobile/views/plan/view_model/planner_view_model.dart';
import 'package:navgo_mobile/views/plan/plan_chat_view.dart';
import 'package:navgo_mobile/views/plan/widgets/planner_widgets.dart';
import 'package:navgo_mobile/views/plan/widgets/route_preview_sheet.dart';
import 'package:navgo_mobile/views/route_map/route_map_args.dart';

class PlanView extends StatelessWidget {
  const PlanView({super.key, required this.session});

  final SessionRepository session;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlannerViewModel(),
      child: _PlanViewContent(session: session),
    );
  }
}

class _PlanViewContent extends StatefulWidget {
  const _PlanViewContent({required this.session});

  final SessionRepository session;

  @override
  State<_PlanViewContent> createState() => _PlanViewContentState();
}

class _PlanViewContentState extends State<_PlanViewContent>
    with PlannerWidgets {
  final _queryBuilder = const PreferenceQueryBuilder();
  final _location = LocationService();
  final _plannerService = PlannerService();
  var _resolvingLocation = false;
  var _loadingSuggestions = false;
  List<PlanSuggestion> _homeSuggestions = const [];
  String _suggestionsForArea = '';
  final _itineraryService = ItineraryService();
  List<ItineraryModel> _recentRoutes = const [];
  List<ItineraryModel> _ownedRoutes = const [];
  List<ItineraryModel> _communityRoutes = const [];
  String? _savedItineraryId;
  var _savingItinerary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refreshLocationOnOpen());
      unawaited(_loadLibrarySections());
    });
  }

  Future<void> _loadLibrarySections() async {
    try {
      final recent = await _itineraryService.list(tab: 'recent', limit: 8);
      final owned = await _itineraryService.list(tab: 'owned', limit: 8);
      final community = await _itineraryService.explore(
        mode: 'top',
        interests: widget.session.interests,
        tempo: widget.session.tempo,
        groupType: widget.session.groupType,
        limit: 8,
      );
      if (!mounted) return;
      setState(() {
        _recentRoutes = recent;
        _ownedRoutes = owned;
        _communityRoutes = community;
      });
    } catch (_) {
      // Home sections are best-effort.
    }
  }

  Future<void> _refreshLocationOnOpen() async {
    final outcome = await _location.resolveAreaDetailed();
    if (!mounted) return;
    if (outcome.result != null &&
        outcome.result!.fromGps &&
        outcome.result!.area.trim().isNotEmpty) {
      final gpsArea = outcome.result!.area.trim();
      if (gpsArea.toLowerCase() != widget.session.defaultArea.trim().toLowerCase()) {
        await widget.session.setDefaultArea(gpsArea);
        if (mounted) setState(() {});
      }
      await _loadSuggestions(gpsArea);
      return;
    }
    final area = widget.session.defaultArea.trim();
    if (area.isNotEmpty) {
      await _loadSuggestions(area);
    }
  }

  Future<void> _loadSuggestions(String area) async {
    final trimmed = area.trim();
    if (trimmed.isEmpty) return;
    if (_loadingSuggestions && _suggestionsForArea == trimmed) return;

    setState(() {
      _loadingSuggestions = true;
      _suggestionsForArea = trimmed;
    });

    try {
      final token = await _plannerService.ensureSession();
      final locale = LocaleSettings.currentLocale.languageCode;
      final cards = await _plannerService.suggestDayCards(
        token: token,
        area: trimmed,
        locale: locale,
        tempo: widget.session.tempo,
        interests: widget.session.interests,
        groupType: widget.session.groupType,
        transportMode: widget.session.transportMode,
      );
      if (!mounted) return;
      setState(() {
        // LLM may return 200 with [] (bad JSON / filtered); keep mood cards so home isn't empty.
        _homeSuggestions =
            (cards != null && cards.isNotEmpty) ? cards : fallbackSuggestionsFor(context.t);
        _loadingSuggestions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _homeSuggestions = fallbackSuggestionsFor(context.t);
        _loadingSuggestions = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerViewModel, PlannerState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.cBackground,
          body: SafeArea(
            child: switch (state.phase) {
              PlannerPhase.home => _buildHome(context, state),
              PlannerPhase.working => Padding(
                padding: context.paddingNormal,
                child: progressBody(context, message: state.statusMessage),
              ),
              PlannerPhase.done => _buildDone(context, state),
            },
          ),
        );
      },
    );
  }

  String get _area => widget.session.defaultArea;

  String _buildQuery(PlanSuggestion s) {
    return _queryBuilder.build(
      interests: widget.session.interests,
      groupType: widget.session.groupType,
      seedQuery: s.query,
    );
  }

  Widget _buildHome(BuildContext context, PlannerState state) {
    final t = context.t;
    final name = widget.session.displayName.isEmpty
        ? t.common.defaultTravelerName
        : widget.session.displayName;
    final areaLabel = _area.isEmpty ? null : _area;
    final suggestions = _homeSuggestions;

    return ListView(
      padding: context.paddingNormal,
      children: [
        homeHeader(context, name: name),
        const SizedBox(height: 4),
        if (areaLabel != null)
          Text(
            areaLabel,
            style: context.textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          )
        else
          TextButton.icon(
            onPressed: _resolvingLocation ? null : () => _resolveOrPromptArea(),
            icon: _resolvingLocation
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, size: 18),
            label: Text(
              t.plan.selectLocation,
              style: context.textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        const SizedBox(height: 16),
        heroCard(context, onStart: () => _openStartSheet(context)),
        if (state.errorMessage != null) ...[
          const SizedBox(height: 12),
          planErrorBanner(
            context,
            message: state.errorMessage!,
            canRetry: state.lastPlanEvent != null,
            onRetry: () =>
                context.read<PlannerViewModel>().add(PlannerRetryEvent()),
            onDismiss: () => context.read<PlannerViewModel>().add(
              PlannerDismissErrorEvent(),
            ),
          ),
        ],
        const SizedBox(height: 28),
        Text(t.plan.quickStart, style: context.textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          areaLabel == null
              ? t.plan.quickStartNeedLocation
              : t.plan.quickStartBody,
          style: context.textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _loadingSuggestions && areaLabel != null
                ? 4
                : suggestions.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              if (_loadingSuggestions && areaLabel != null) {
                return suggestionCardShimmer(context);
              }
              final s = suggestions[i];
              return suggestionCard(
                context,
                suggestion: s,
                onTap: () => _startSuggestion(context, s),
              );
            },
          ),
        ),
        ..._homeItinerarySection(
          context,
          title: t.plan.sectionRecent,
          items: _recentRoutes,
        ),
        ..._homeItinerarySection(
          context,
          title: t.plan.sectionYours,
          items: _ownedRoutes,
        ),
        ..._homeItinerarySection(
          context,
          title: t.plan.sectionCommunity,
          items: _communityRoutes,
        ),
        const SizedBox(height: 24),
        tipBanner(context),
        const SizedBox(height: 12),
      ],
    );
  }

  List<Widget> _homeItinerarySection(
    BuildContext context, {
    required String title,
    required List<ItineraryModel> items,
  }) {
    final t = context.t;
    return [
      const SizedBox(height: 28),
      Text(title, style: context.textTheme.titleLarge),
      const SizedBox(height: 10),
      if (items.isEmpty)
        Text(t.plan.sectionEmpty, style: context.textTheme.bodyMedium)
      else
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final it = items[i];
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.push('${NavGoRoutes.trips}/detail/${it.id}'),
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        it.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Text(
                        it.area.isEmpty ? t.trips.noArea : it.area,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
    ];
  }

  Future<String?> _resolveOrPromptArea() async {
    setState(() => _resolvingLocation = true);
    try {
      final outcome = await _location.resolveAreaDetailed();
      if (outcome.result != null && outcome.result!.area.isNotEmpty) {
        await widget.session.setDefaultArea(outcome.result!.area);
        if (mounted) setState(() {});
        await _loadSuggestions(outcome.result!.area);
        return outcome.result!.area;
      }
      if (!mounted) return null;
      final manual = await promptLocationAreaAfterFailure(
        context,
        failure: outcome.failure,
        resolveAgain: _location.resolveAreaDetailed,
        initialValue: _area,
      );
      if (manual == null || manual.trim().isEmpty) return null;
      await widget.session.setDefaultArea(manual.trim());
      if (mounted) setState(() {});
      await _loadSuggestions(manual.trim());
      return manual.trim();
    } finally {
      if (mounted) setState(() => _resolvingLocation = false);
    }
  }

  Future<void> _ensureAreaThen(
    BuildContext context,
    Future<void> Function(String area) run,
  ) async {
    var area = _area.trim();
    if (area.isEmpty) {
      final picked = await _resolveOrPromptArea();
      if (picked == null || picked.trim().isEmpty) return;
      area = picked.trim();
    }
    await run(area);
  }

  void _startSuggestion(BuildContext context, PlanSuggestion s) {
    _ensureAreaThen(context, (area) async {
      if (!context.mounted) return;
      await _previewThenPlan(context, area: area, suggestion: s);
    });
  }

  Future<void> _previewThenPlan(
    BuildContext context, {
    required String area,
    required PlanSuggestion suggestion,
  }) async {
    final query = _buildQuery(suggestion);
    final outcome = await showModalBottomSheet<RoutePreviewOutcome>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => RoutePreviewSheet(
        area: area,
        suggestion: suggestion,
        query: query,
        service: _plannerService,
      ),
    );
    if (outcome != RoutePreviewOutcome.confirmed || !context.mounted) return;
    final prompt = '${suggestion.title}. $area. ${suggestion.subtitle}. $query';
    context.read<PlannerViewModel>().add(
      PlannerPlanDayEvent(
        area: area,
        query: query,
        title: suggestion.title,
        prompt: prompt,
        maxResults: widget.session.maxResultsForTempo,
        travelMode: widget.session.apiTravelMode,
        tempo: widget.session.tempo,
        interests: widget.session.interests,
        groupType: widget.session.groupType,
        transportMode: widget.session.transportMode,
      ),
    );
  }

  Future<void> _openStartSheet(BuildContext context) async {
    final pick = await showModalBottomSheet<_PlanStartPick>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _PlanStartSheet(
        initialArea: _area,
        location: _location,
        plannerService: _plannerService,
        onAreaResolved: (area) async {
          await widget.session.setDefaultArea(area);
          await _loadSuggestions(area);
        },
      ),
    );
    if (pick == null || !context.mounted) return;
    await widget.session.setDefaultArea(pick.area);
    if (pick.area.trim() != _suggestionsForArea) {
      await _loadSuggestions(pick.area);
    }
    if (!context.mounted) return;
    if (pick.startPlan) {
      final query = _buildQuery(pick.suggestion);
      final prompt =
          '${pick.suggestion.title}. ${pick.area}. ${pick.suggestion.subtitle}. $query';
      context.read<PlannerViewModel>().add(
        PlannerPlanDayEvent(
          area: pick.area,
          query: query,
          title: pick.suggestion.title,
          prompt: prompt,
          maxResults: widget.session.maxResultsForTempo,
          travelMode: widget.session.apiTravelMode,
          tempo: widget.session.tempo,
          interests: widget.session.interests,
          groupType: widget.session.groupType,
          transportMode: widget.session.transportMode,
        ),
      );
    } else {
      await _previewThenPlan(
        context,
        area: pick.area,
        suggestion: pick.suggestion,
      );
    }
    setState(() {});
  }

  Widget _buildDone(BuildContext context, PlannerState state) {
    final t = context.t;
    final route = state.route!;
    final km = (route.distanceMeters / 1000).toStringAsFixed(1);
    final mins = (route.durationSeconds / 60).round();
    final title = state.planTitle.isEmpty
        ? t.plan.defaultPlanTitle
        : state.planTitle;

    return Padding(
      padding: context.paddingNormal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            t.plan.routeSummary(km: km, mins: mins, provider: route.provider),
            style: context.textTheme.bodyMedium,
          ),
          context.sizedHeightBoxNormal,
          Expanded(child: stopsTimeline(context, stops: state.stops)),
          context.sizedHeightBoxNormal,
          planActions(
            context: context,
            onOpenRoute: () {
              context.push(
                '${NavGoRoutes.plan}/route-map',
                extra: RouteMapArgs(
                  title: title,
                  stops: state.stops,
                  travelMode: widget.session.apiTravelMode,
                  route: route,
                ),
              );
            },
            onOpenMaps: () => openMapsUrl(route.googleMapsUrl),
            onReset: () {
              setState(() => _savedItineraryId = null);
              context.read<PlannerViewModel>().add(PlannerResetEvent());
            },
            saving: _savingItinerary,
            saved: _savedItineraryId != null,
            onSaveToTrips: () async {
              if (_savingItinerary || _savedItineraryId != null) return;
              setState(() => _savingItinerary = true);
              try {
                final saved = await _itineraryService.save(
                  title: title,
                  prompt: state.query.isEmpty ? title : state.query,
                  area: state.area.isEmpty ? _area : state.area,
                  stops: state.stops,
                  route: route,
                );
                if (!mounted) return;
                setState(() {
                  _savedItineraryId = saved.id;
                  _savingItinerary = false;
                });
                await _itineraryService.setFavorite(saved.id, favorited: true);
                await _loadLibrarySections();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.t.trips.saved)),
                );
              } catch (e) {
                if (!mounted) return;
                setState(() => _savingItinerary = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _PlanStartPick {
  const _PlanStartPick({
    required this.area,
    required this.suggestion,
    this.startPlan = false,
  });

  final String area;
  final PlanSuggestion suggestion;
  final bool startPlan;
}

class _PlanStartSheet extends StatefulWidget {
  const _PlanStartSheet({
    required this.initialArea,
    required this.location,
    required this.plannerService,
    required this.onAreaResolved,
  });

  final String initialArea;
  final LocationService location;
  final PlannerService plannerService;
  final Future<void> Function(String area) onAreaResolved;

  @override
  State<_PlanStartSheet> createState() => _PlanStartSheetState();
}

class _PlanStartSheetState extends State<_PlanStartSheet> {
  late final TextEditingController _areaCtrl;
  var _resolving = false;

  @override
  void initState() {
    super.initState();
    _areaCtrl = TextEditingController(text: widget.initialArea);
  }

  @override
  void dispose() {
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _useLocation() async {
    setState(() => _resolving = true);
    try {
      final outcome = await widget.location.resolveAreaDetailed();
      if (outcome.result != null && outcome.result!.area.isNotEmpty) {
        _areaCtrl.text = outcome.result!.area;
        await widget.onAreaResolved(outcome.result!.area);
        return;
      }
      if (!mounted) return;
      final area = await promptLocationAreaAfterFailure(
        context,
        failure: outcome.failure,
        resolveAgain: widget.location.resolveAreaDetailed,
        initialValue: _areaCtrl.text,
      );
      if (area != null && area.isNotEmpty) {
        _areaCtrl.text = area;
        await widget.onAreaResolved(area);
      }
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  void _pickSuggestion(PlanSuggestion suggestion) {
    final t = context.t;
    final area = _areaCtrl.text.trim();
    if (area.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.plan.startSheet.areaRequiredSnack)),
      );
      return;
    }
    Navigator.pop(context, _PlanStartPick(area: area, suggestion: suggestion));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final suggestions = fallbackSuggestionsFor(t);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            20,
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
          const SizedBox(height: 16),
          Text(
            t.plan.startSheet.title,
            style: context.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(t.plan.startSheet.body, style: context.textTheme.bodyMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _areaCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: t.plan.startSheet.destinationLabel,
              hintText: t.plan.startSheet.destinationHint,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: TextButton.icon(
                  onPressed: _resolving ? null : _useLocation,
                  icon: _resolving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 18),
                  label: Text(
                    _resolving
                        ? t.plan.startSheet.resolvingLocation
                        : t.plan.startSheet.useMyLocation,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Flexible(
                child: TextButton.icon(
                  onPressed: () async {
                    final built = await Navigator.of(context)
                        .push<PlanChatBuildResult>(
                          MaterialPageRoute(
                            builder: (_) => PlanChatView(
                              service: widget.plannerService,
                              initialArea: _areaCtrl.text.trim(),
                            ),
                          ),
                        );
                    if (built == null || !context.mounted) return;
                    Navigator.pop(
                      context,
                      _PlanStartPick(
                        area: built.area,
                        suggestion: built.suggestion,
                        startPlan: true,
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(
                    t.plan.startSheet.openInChat,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final s in suggestions) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: s.accent.withValues(alpha: 0.12),
                child: Icon(s.icon, color: s.accent),
              ),
              title: Text(s.title, style: context.textTheme.titleMedium),
              subtitle: Text(s.subtitle),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => _pickSuggestion(s),
            ),
            const Divider(height: 8),
          ],
        ],
      ),
    );
  }
}
