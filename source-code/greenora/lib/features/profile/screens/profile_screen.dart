import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';

/// Profile screen — Tab 5 of the primary navigation shell.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          Card(
            color: eco.sageSurface,
            child: Padding(
              padding: AppSpacing.cardInsets,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.person_rounded,
                      size: AppSpacing.iconLg,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Greenora Member', style: textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Eco Explorer • Guest mode',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.bookmark_outline_rounded),
                  title: Text('Saved Guides'),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.favorite_outline_rounded),
                  title: Text('Favorite Eco Hubs'),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Appearance'),
                  subtitle: Text('System theme'),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.settings_outlined),
                  title: Text('Settings'),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
