import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/eco_image.dart';

/// Explore screen — Tab 2 of the primary navigation shell.
///
/// Showcases organic gardens, vegetables, flowers, composting, planting, and
/// watering destinations with category filter chips preserved across tabs.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const List<String> _filters = [
    'All',
    'Nurseries',
    'Vegetables',
    'Flowers',
    'Composting',
    'Planting',
  ];

  static const List<
    ({
      String title,
      String category,
      String meta,
      String imageAsset,
      IconData icon,
    })
  >
  _items = [
    (
      title: 'Fernwood Plant Nursery',
      category: 'Nurseries',
      meta: '1.4 km • Native & indoor plants',
      imageAsset: AppAssets.gardenBotanical,
      icon: Icons.yard_outlined,
    ),
    (
      title: 'Oakridge Organic Harvest Beds',
      category: 'Vegetables',
      meta: '0.9 km • Heirloom tomatoes, herbs & greens',
      imageAsset: AppAssets.gardenVegetables,
      icon: Icons.eco_outlined,
    ),
    (
      title: 'Pollinator Lavender Meadow',
      category: 'Flowers',
      meta: '1.8 km • Lavender, marigolds & bee habitats',
      imageAsset: AppAssets.gardenFlowers,
      icon: Icons.local_florist_outlined,
    ),
    (
      title: 'GreenLoop Compost Exchange',
      category: 'Composting',
      meta: '2.1 km • Layered organic compost drop-off',
      imageAsset: AppAssets.gardenComposting,
      icon: Icons.compost_rounded,
    ),
    (
      title: 'Community Seedling Swap',
      category: 'Planting',
      meta: '1.2 km • Starter trays & organic soil mix',
      imageAsset: AppAssets.gardenPlanting,
      icon: Icons.spa_outlined,
    ),
    (
      title: 'Leaf & Jar Watering Station',
      category: 'Nurseries',
      meta: '0.8 km • Rainwater cistern & metal cans',
      imageAsset: AppAssets.gardenWatering,
      icon: Icons.water_drop_outlined,
    ),
  ];

  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final visibleItems = _selectedFilter == 'All'
        ? _items
        : _items.where((item) => item.category == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: ListView(
                padding: AppSpacing.pageInsets,
                children: [
                  Text(
                    'Discover sustainable swaps and local eco hubs',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final filter in _filters)
                        FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) {
                            setState(() => _selectedFilter = filter);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (isWide)
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final item in visibleItems)
                          SizedBox(
                            width: (constraints.maxWidth - 40 - AppSpacing.md) /
                                2,
                            child: _ExploreCard(
                              title: item.title,
                              category: item.category,
                              meta: item.meta,
                              imageAsset: item.imageAsset,
                              icon: item.icon,
                              colorScheme: colorScheme,
                            ),
                          ),
                      ],
                    )
                  else
                    for (final item in visibleItems) ...[
                      _ExploreCard(
                        title: item.title,
                        category: item.category,
                        meta: item.meta,
                        imageAsset: item.imageAsset,
                        icon: item.icon,
                        colorScheme: colorScheme,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.category,
    required this.meta,
    required this.imageAsset,
    required this.icon,
    required this.colorScheme,
  });

  final String title;
  final String category;
  final String meta;
  final String imageAsset;
  final IconData icon;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                EcoImage(
                  source: imageAsset,
                  semanticLabel: title,
                  fallbackIcon: icon,
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cream.withValues(alpha: 0.94),
                      borderRadius: AppSpacing.borderRadiusPill,
                    ),
                    child: Text(
                      category,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.secondaryContainer,
              child: Icon(
                icon,
                color: colorScheme.primary,
                size: AppSpacing.iconSm,
              ),
            ),
            title: Text(title, style: textTheme.titleMedium),
            subtitle: Text(meta, style: textTheme.bodyMedium),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ),
        ],
      ),
    );
  }
}
