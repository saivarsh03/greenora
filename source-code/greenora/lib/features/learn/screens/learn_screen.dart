import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/eco_image.dart';

/// Learn screen — Tab 4 of the primary navigation shell.
///
/// Features visual gardening guides for composting, planting, watering, and
/// organic garden care, preserving bookmarks across navigation switches.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  static const List<
    ({
      String id,
      String title,
      String duration,
      String imageAsset,
      IconData icon,
    })
  >
  _guides = [
    (
      id: 'guide-1',
      title: 'Beginner Guide to Home Composting',
      duration: '5 min read • Soil health',
      imageAsset: AppAssets.gardenComposting,
      icon: Icons.compost_rounded,
    ),
    (
      id: 'guide-2',
      title: 'Planting Seedlings for Strong Roots',
      duration: '4 min read • Getting started',
      imageAsset: AppAssets.gardenPlanting,
      icon: Icons.spa_outlined,
    ),
    (
      id: 'guide-3',
      title: 'Smart Morning Watering Habits',
      duration: '6 min read • Water saving',
      imageAsset: AppAssets.gardenWatering,
      icon: Icons.water_drop_outlined,
    ),
    (
      id: 'guide-4',
      title: 'Growing Organic Vegetables at Home',
      duration: '7 min read • Kitchen garden',
      imageAsset: AppAssets.gardenVegetables,
      icon: Icons.eco_outlined,
    ),
  ];

  final Set<String> _savedIds = {};

  void _toggleSaved(String id) {
    setState(() {
      if (!_savedIds.add(id)) {
        _savedIds.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              Text(
                'Practical guides for everyday sustainable living',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final guide in _guides) ...[
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: EcoImage(
                          source: guide.imageAsset,
                          semanticLabel: guide.title,
                          fallbackIcon: guide.icon,
                        ),
                      ),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.secondaryContainer,
                          child: Icon(
                            guide.icon,
                            color: colorScheme.primary,
                            size: AppSpacing.iconSm,
                          ),
                        ),
                        title: Text(guide.title, style: textTheme.titleMedium),
                        subtitle: Text(
                          guide.duration,
                          style: textTheme.bodyMedium,
                        ),
                        trailing: IconButton(
                          tooltip: _savedIds.contains(guide.id)
                              ? 'Remove bookmark'
                              : 'Bookmark guide',
                          onPressed: () => _toggleSaved(guide.id),
                          icon: Icon(
                            _savedIds.contains(guide.id)
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: _savedIds.contains(guide.id)
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
