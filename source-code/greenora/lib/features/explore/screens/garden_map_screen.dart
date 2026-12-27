import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/eco_feedback.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/models/garden.dart';
import '../providers/explore_providers.dart';
import '../providers/map_providers.dart';

/// Interactive OpenStreetMap view displaying Greenora's sample community gardens
/// with custom markers, category filtering, zoom controls, marker selection
/// preview card, and current-location lookup with permission handling.
class GardenMapScreen extends ConsumerStatefulWidget {
  const GardenMapScreen({
    this.initialGardenId,
    super.key,
  });

  final String? initialGardenId;

  @override
  ConsumerState<GardenMapScreen> createState() => _GardenMapScreenState();
}

class _GardenMapScreenState extends ConsumerState<GardenMapScreen> {
  static const LatLng _defaultCenter = LatLng(12.9716, 77.6010);
  static const double _defaultZoom = 13.4;
  static const double _minZoom = 4.0;
  static const double _maxZoom = 18.0;
  static const Distance _distanceCalc = Distance();

  final MapController _mapController = MapController();

  GardenCategory? _selectedCategory;
  Garden? _selectedGarden;
  LatLng? _userLocation;
  double _currentZoom = _defaultZoom;
  bool _isLocating = false;
  bool _tileLoadError = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialGardenId != null) {
      _selectedGarden = GardensSeedData.findById(widget.initialGardenId!);
    }
    _selectedGarden ??= GardensSeedData.all.first;
  }

  List<Garden> get _visibleGardens {
    if (_selectedCategory == null) return GardensSeedData.all;
    return GardensSeedData.all
        .where((g) => g.category == _selectedCategory)
        .toList();
  }

  LatLng get _initialCenter => _selectedGarden != null
      ? LatLng(_selectedGarden!.latitude, _selectedGarden!.longitude)
      : _defaultCenter;

  void _zoomBy(double delta) {
    final nextZoom = (_currentZoom + delta).clamp(_minZoom, _maxZoom);
    _mapController.move(_mapController.camera.center, nextZoom);
    setState(() => _currentZoom = nextZoom);
  }

  void _fitAllGardens() {
    final gardens = _visibleGardens;
    if (gardens.isEmpty) return;
    if (gardens.length == 1) {
      final only = gardens.first;
      _mapController.move(LatLng(only.latitude, only.longitude), 15);
      setState(() => _currentZoom = 15);
      return;
    }
    final bounds = LatLngBounds.fromPoints([
      for (final g in gardens) LatLng(g.latitude, g.longitude),
    ]);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(56, 130, 56, 220),
      ),
    );
  }

  void _selectGarden(Garden garden) {
    setState(() => _selectedGarden = garden);
    final nextZoom = _currentZoom < 14 ? 14.2 : _currentZoom;
    _mapController.move(LatLng(garden.latitude, garden.longitude), nextZoom);
    setState(() => _currentZoom = nextZoom);
  }

  Future<void> _locateUser() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    final result = await ref.read(locationServiceProvider).getCurrentLocation();
    if (!mounted) return;

    setState(() => _isLocating = false);

    if (result.isSuccess) {
      final position = result.position!;
      setState(() {
        _userLocation = position;
        _currentZoom = 14.5;
      });
      _mapController.move(position, 14.5);
      EcoFeedback.showSuccess(context, 'Centered on your current location');
      return;
    }

    EcoFeedback.showError(
      context,
      result.message ?? 'Location unavailable right now.',
    );
  }

  String _distanceLabelFor(Garden garden) {
    if (_userLocation == null) return '${garden.distanceLabel} (sample)';
    final km = _distanceCalc.as(
      LengthUnit.Kilometer,
      _userLocation!,
      LatLng(garden.latitude, garden.longitude),
    );
    return '${km.toStringAsFixed(1)} km away';
  }

  Color _markerColor(GardenCategory category, GreenoraColors eco) {
    return switch (category) {
      GardenCategory.nurseries => eco.ecoNursery,
      GardenCategory.vegetables => eco.ecoRefill,
      GardenCategory.flowers => const Color(0xFF7B5B9A),
      GardenCategory.composting => eco.ecoPickup,
      GardenCategory.community => eco.ecoRecycling,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final eco = context.ecoColors;
    final tileProvider = ref.watch(mapTileProviderProvider);
    final joinedIds = ref.watch(joinedGardensProvider);
    final gardens = _visibleGardens;
    final selected =
        _selectedGarden != null && gardens.contains(_selectedGarden)
        ? _selectedGarden
        : (gardens.isNotEmpty ? gardens.first : null);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Garden Map'),
        actions: [
          IconButton(
            tooltip: 'Fit all gardens',
            onPressed: _fitAllGardens,
            icon: const Icon(Icons.fit_screen_rounded),
          ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: _defaultZoom,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              onPositionChanged: (camera, _) {
                _currentZoom = camera.zoom;
              },
              onTap: (_, _) {
                setState(() => _selectedGarden = null);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.greenora.greenora',
                tileProvider: tileProvider,
                errorTileCallback: (tile, error, stackTrace) {
                  if (!_tileLoadError && mounted) {
                    setState(() => _tileLoadError = true);
                  }
                },
              ),
              MarkerLayer(
                markers: [
                  for (final garden in gardens)
                    Marker(
                      point: LatLng(garden.latitude, garden.longitude),
                      width: selected?.id == garden.id ? 54 : 44,
                      height: selected?.id == garden.id ? 54 : 44,
                      child: GestureDetector(
                        onTap: () => _selectGarden(garden),
                        child: Semantics(
                          button: true,
                          label: '${garden.name} marker',
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _markerColor(garden.category, eco),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected?.id == garden.id
                                    ? AppColors.cream
                                    : AppColors.white,
                                width: selected?.id == garden.id ? 3.5 : 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x44000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              garden.category.icon,
                              color: AppColors.white,
                              size: selected?.id == garden.id ? 24 : 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 28,
                      height: 28,
                      child: Semantics(
                        label: 'Your current location',
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.info,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x550277BD),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // OpenStreetMap attribution pill (required by OSM tile usage policy)
          Positioned(
            left: AppSpacing.xs,
            bottom: selected != null ? 148 : AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: AppSpacing.borderRadiusPill,
                border: Border.all(color: eco.cardBorder),
              ),
              child: Text(
                '© OpenStreetMap contributors',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),

          // Top overlays: sample coordinates notice + category filter chips + offline warning
          Positioned(
            top: AppSpacing.xs,
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final category in GardenCategory.values) ...[
                        const SizedBox(width: AppSpacing.xs),
                        FilterChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (isSelected) => setState(() {
                            _selectedCategory = isSelected ? category : null;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withValues(alpha: 0.94),
                        borderRadius: AppSpacing.borderRadiusPill,
                        border: Border.all(color: eco.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Sample coordinates • ${gardens.length} ${gardens.length == 1 ? 'garden' : 'gardens'}',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_tileLoadError)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: eco.warning.withValues(alpha: 0.16),
                          borderRadius: AppSpacing.borderRadiusPill,
                          border: Border.all(color: eco.warning),
                        ),
                        child: Text(
                          'Map tiles offline — markers still active',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Right-side map controls: Zoom In, Zoom Out, Current Location
          Positioned(
            right: AppSpacing.sm,
            bottom: selected != null ? 196 : AppSpacing.xl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapControlButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add_rounded,
                  onPressed: () => _zoomBy(1),
                ),
                const SizedBox(height: AppSpacing.xs),
                _MapControlButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove_rounded,
                  onPressed: () => _zoomBy(-1),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MapControlButton(
                  tooltip: 'My current location',
                  icon: Icons.my_location_rounded,
                  isHighlighted: true,
                  isLoading: _isLocating,
                  onPressed: _locateUser,
                ),
              ],
            ),
          ),

          // Bottom selected garden preview card
          if (selected != null)
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.md,
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Card(
                        key: ValueKey(selected.id),
                        elevation: 3,
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 84,
                              height: 84,
                              child: EcoImage(
                                source: selected.imageAsset,
                                borderRadius: AppSpacing.borderRadiusMd,
                                semanticLabel: selected.name,
                                fallbackIcon: selected.category.icon,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          selected.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 15,
                                        color: AppColors.accent,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        selected.rating.toStringAsFixed(1),
                                        style: textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selected.location} • ${_distanceLabelFor(selected)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selected.memberCount + (joinedIds.contains(selected.id) ? 1 : 0)} members • ${selected.coordinatesLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  SizedBox(
                                    height: 36,
                                    child: FilledButton.icon(
                                      onPressed: () => context.pushNamed(
                                        RouteNames.gardenDetail,
                                        pathParameters: {
                                          'gardenId': selected.id,
                                        },
                                      ),
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.md,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 15,
                                      ),
                                      label: const Text('View Details'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.isHighlighted = false,
    this.isLoading = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isHighlighted;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = isHighlighted ? colorScheme.primary : colorScheme.surface;
    final fg = isHighlighted ? colorScheme.onPrimary : colorScheme.onSurface;

    return Material(
      color: bg,
      elevation: 2,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 46, minHeight: 46),
        icon: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fg,
                ),
              )
            : Icon(icon, color: fg),
      ),
    );
  }
}
