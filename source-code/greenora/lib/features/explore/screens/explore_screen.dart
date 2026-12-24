import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Explore screen — Tab 2 of the primary navigation shell.
///
/// Preserves the selected category filter across bottom navigation switches.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const List<String> _filters = [
    'All',
    'Refill Hubs',
    'Nurseries',
    'Zero Waste',
    'Recycling',
  ];

  static const List<({String title, String category, IconData icon, String meta})>
  _items = [
    (
      title: 'Leaf & Jar Refill Bar',
      category: 'Refill Hubs',
      icon: Icons.water_drop_outlined,
      meta: '0.8 km • Bulk soaps & pantry',
    ),
    (
      title: 'Fernwood Plant Nursery',
      category: 'Nurseries',
      icon: Icons.yard_outlined,
      meta: '1.4 km • Native & indoor plants',
    ),
    (
      title: 'Bamboo Home Essentials',
      category: 'Zero Waste',
      icon: Icons.shopping_bag_outlined,
      meta: 'Plastic-free kitchen swaps',
    ),
    (
      title: 'GreenLoop Drop-off Point',
      category: 'Recycling',
      icon: Icons.recycling_rounded,
      meta: '2.1 km • Glass, e-waste & compost',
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
      body: ListView(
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
          for (final item in visibleItems) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Icon(
                    item.icon,
                    color: colorScheme.primary,
                    size: AppSpacing.iconSm,
                  ),
                ),
                title: Text(item.title, style: textTheme.titleMedium),
                subtitle: Text(item.meta, style: textTheme.bodyMedium),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
