import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/theme/theme.dart';

/// Home dashboard screen — Tab 1 of the primary navigation shell.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.eco_rounded, color: colorScheme.primary),
            const SizedBox(width: AppSpacing.xs),
            const Text(AppConfig.appName),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          Text('Welcome back', style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text('Make today a little greener', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: eco.sageSurface,
            child: Padding(
              padding: AppSpacing.cardInsets,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.energy_savings_leaf_rounded,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your Eco Snapshot', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '12.4 kg CO₂ saved • 18 plastics avoided',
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
          Text('Daily Highlights', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const _HomeHighlightTile(
            icon: Icons.water_drop_outlined,
            title: 'Refill Station Nearby',
            subtitle: 'Bring your bottle and save up to 3 single-use plastics.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _HomeHighlightTile(
            icon: Icons.compost_rounded,
            title: 'Compost Starter Tip',
            subtitle: 'Balance kitchen scraps with dry leaves for rich soil.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _HomeHighlightTile(
            icon: Icons.local_florist_outlined,
            title: 'Featured Indoor Plants',
            subtitle: 'Low-maintenance air-purifying plants for small spaces.',
          ),
        ],
      ),
    );
  }
}

class _HomeHighlightTile extends StatelessWidget {
  const _HomeHighlightTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.secondaryContainer,
          child: Icon(icon, color: colorScheme.primary, size: AppSpacing.iconSm),
        ),
        title: Text(title, style: textTheme.titleMedium),
        subtitle: Text(subtitle, style: textTheme.bodyMedium),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
