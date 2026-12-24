import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Learn screen — Tab 4 of the primary navigation shell.
///
/// Preserves bookmarked guides across bottom navigation switches.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  static const List<({String id, String title, String duration, IconData icon})>
  _guides = [
    (
      id: 'guide-1',
      title: 'Beginner Guide to Home Composting',
      duration: '5 min read',
      icon: Icons.compost_rounded,
    ),
    (
      id: 'guide-2',
      title: 'Reading Plastic Recycling Codes',
      duration: '4 min read',
      icon: Icons.recycling_rounded,
    ),
    (
      id: 'guide-3',
      title: 'Saving Energy with Smart Habits',
      duration: '6 min read',
      icon: Icons.bolt_outlined,
    ),
    (
      id: 'guide-4',
      title: 'Low-Waste Grocery Shopping List',
      duration: '3 min read',
      icon: Icons.checklist_rounded,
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
      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          Text(
            'Practical guides for everyday sustainable living',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final guide in _guides) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Icon(
                    guide.icon,
                    color: colorScheme.primary,
                    size: AppSpacing.iconSm,
                  ),
                ),
                title: Text(guide.title, style: textTheme.titleMedium),
                subtitle: Text(guide.duration, style: textTheme.bodyMedium),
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
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
