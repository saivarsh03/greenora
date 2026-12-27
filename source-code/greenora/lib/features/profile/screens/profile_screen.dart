import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_names.dart';
import '../../../app/theme/theme.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../data/datasources/events_seed_data.dart';
import '../../../data/datasources/gardens_seed_data.dart';
import '../../../data/datasources/learning_seed_data.dart';
import '../../../data/models/user_profile.dart';
import '../../events/providers/events_providers.dart';
import '../../explore/providers/explore_providers.dart';
import '../../learn/providers/learn_providers.dart';
import '../../progress/providers/progress_providers.dart';
import '../providers/profile_providers.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_avatar.dart';

/// Greenora Profile screen — Tab 5 of the primary navigation shell.
///
/// Displays editable personal details & profile photo, live joined gardens,
/// learning history, activity history, and shortcuts to Progress & Task Manager.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openEditProfile(
    BuildContext context,
    UserProfile profile,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditProfileSheet(profile: profile),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
    }
  }

  Future<void> _showPhotoPickerOptions(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;

        Future<void> pick({required bool fromCamera}) async {
          Navigator.of(sheetContext).pop();
          try {
            final picker = ref.read(imagePickerServiceProvider);
            final result = fromCamera
                ? await picker.pickFromCamera()
                : await picker.pickFromGallery();
            if (result != null && context.mounted) {
              ref
                  .read(userProfileProvider.notifier)
                  .setAvatar(bytes: result.bytes, name: result.name);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Profile photo updated')),
                );
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'Could not access ${fromCamera ? 'camera' : 'photo library'}.',
                    ),
                  ),
                );
            }
          }
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile Photo', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from Gallery'),
                  onTap: () => pick(fromCamera: false),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a Photo'),
                  onTap: () => pick(fromCamera: true),
                ),
                if (profile.avatarBytes != null)
                  ListTile(
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: colorScheme.error,
                    ),
                    title: Text(
                      'Remove Photo',
                      style: TextStyle(color: colorScheme.error),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      ref.read(userProfileProvider.notifier).removeAvatar();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Profile photo removed'),
                          ),
                        );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;

    final profile = ref.watch(userProfileProvider);
    final progress = ref.watch(myProgressProvider);
    final joinedIds = ref.watch(joinedGardensProvider);
    final completedTopicIds = ref.watch(completedTopicsProvider);
    final stepMap = ref.watch(completedStepsProvider);
    final registeredIds = ref.watch(eventRsvpProvider);

    final joinedGardens = GardensSeedData.all
        .where((g) => joinedIds.contains(g.id))
        .toList();
    final learningHistory = LearningSeedData.topics
        .where(
          (t) =>
              completedTopicIds.contains(t.id) ||
              (stepMap[t.id]?.isNotEmpty ?? false),
        )
        .toList();
    final registeredUpcoming = EventsSeedData.upcoming
        .where((e) => registeredIds.contains(e.id))
        .toList();
    final completedActivities = EventsSeedData.completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _openEditProfile(context, profile),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final horizontalPad = isWide
              ? AppSpacing.xl
              : AppSpacing.screenPadding;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPad,
                  vertical: AppSpacing.md,
                ),
                children: [
                  // Hero Profile Card with banner, avatar, bio, and Edit button
                  Card(
                    color: eco.sageSurface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 118,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const EcoImage(
                                source: AppAssets.gardenCommunity,
                                semanticLabel:
                                    'Greenora community garden banner',
                                fallbackIcon: Icons.park_outlined,
                              ),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x18000000),
                                      Color(0x550D1F15),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: AppSpacing.sm,
                                right: AppSpacing.sm,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream.withValues(
                                      alpha: 0.94,
                                    ),
                                    borderRadius: AppSpacing.borderRadiusPill,
                                  ),
                                  child: Text(
                                    profile.favoriteFocus,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: AppSpacing.cardInsets,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  ProfileAvatar(
                                    initials: profile.initials,
                                    imageBytes: profile.avatarBytes,
                                    radius: 38,
                                    onEditTap: () => _showPhotoPickerOptions(
                                      context,
                                      ref,
                                      profile,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          profile.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.headlineSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on_outlined,
                                              size: 14,
                                              color: colorScheme.primary,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                '${profile.location} • Joined ${profile.joinedYear}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodySmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (profile.bio.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  profile.bio,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _openEditProfile(context, profile),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 42),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Edit Profile'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _showPhotoPickerOptions(
                                      context,
                                      ref,
                                      profile,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 42),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Update Photo'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Quick metrics row
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          value: '${joinedGardens.length}',
                          label: 'Gardens',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _MiniStat(
                          value: '${completedTopicIds.length}',
                          label: 'Learned',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _MiniStat(
                          value:
                              '${registeredUpcoming.length + completedActivities.length}',
                          label: 'Activities',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _MiniStat(
                          value: '${progress.overallPercentage}%',
                          label: 'Progress',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Personal Details Card
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Personal Details',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openEditProfile(context, profile),
                        child: const Text('Edit'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Email'),
                          subtitle: Text(profile.email),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Phone'),
                          subtitle: Text(
                            profile.phone.isNotEmpty
                                ? profile.phone
                                : 'Not added',
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: const Text('Neighborhood'),
                          subtitle: Text(profile.location),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.eco_outlined),
                          title: const Text('Growing Focus'),
                          subtitle: Text(profile.favoriteFocus),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Joined Gardens History
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Joined Gardens (${joinedGardens.length})',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(RoutePaths.explore),
                        child: const Text('Explore'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (joinedGardens.isEmpty)
                    Card(
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Text(
                          'Join a neighborhood garden from Explore to see it listed here.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < joinedGardens.length; i++) ...[
                            ListTile(
                              leading: SizedBox(
                                width: 48,
                                height: 48,
                                child: EcoImage(
                                  source: joinedGardens[i].imageAsset,
                                  borderRadius: AppSpacing.borderRadiusSm,
                                  semanticLabel: joinedGardens[i].name,
                                ),
                              ),
                              title: Text(joinedGardens[i].name),
                              subtitle: Text(
                                '${joinedGardens[i].location} • ${joinedGardens[i].category.label}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.pushNamed(
                                RouteNames.gardenDetail,
                                pathParameters: {
                                  'gardenId': joinedGardens[i].id,
                                },
                              ),
                            ),
                            if (i != joinedGardens.length - 1) const Divider(),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),

                  // Learning History
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Learning History (${learningHistory.length})',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(RoutePaths.learn),
                        child: const Text('Learn Hub'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (learningHistory.isEmpty)
                    Card(
                      child: Padding(
                        padding: AppSpacing.cardInsets,
                        child: Text(
                          'Start or complete a lesson in the Learning Hub to build your history.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < learningHistory.length; i++) ...[
                            Builder(
                              builder: (context) {
                                final topic = learningHistory[i];
                                final isDone = completedTopicIds.contains(
                                  topic.id,
                                );
                                final checkedCount =
                                    stepMap[topic.id]?.length ?? 0;
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isDone
                                        ? eco.success.withValues(alpha: 0.16)
                                        : eco.sageSurface,
                                    child: Icon(
                                      isDone
                                          ? Icons.check_circle_rounded
                                          : Icons.menu_book_rounded,
                                      size: 20,
                                      color: isDone
                                          ? eco.success
                                          : colorScheme.primary,
                                    ),
                                  ),
                                  title: Text(topic.title),
                                  subtitle: Text(
                                    isDone
                                        ? '${topic.category.title} • Completed'
                                        : '${topic.category.title} • $checkedCount/${topic.steps.length} steps',
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () => context.pushNamed(
                                    RouteNames.topicDetail,
                                    pathParameters: {'topicId': topic.id},
                                  ),
                                );
                              },
                            ),
                            if (i != learningHistory.length - 1)
                              const Divider(),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),

                  // Activity History (Registered upcoming + completed community activities)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Activity History',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pushNamed(RouteNames.events),
                        child: const Text('All Events'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Card(
                    child: Column(
                      children: [
                        for (final event in registeredUpcoming) ...[
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: eco.sageSurface,
                              child: Icon(
                                Icons.event_available_rounded,
                                size: 20,
                                color: colorScheme.primary,
                              ),
                            ),
                            title: Text(event.title),
                            subtitle: Text(
                              'Registered • ${event.dateLabel}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.pushNamed(RouteNames.events),
                          ),
                          const Divider(),
                        ],
                        for (var i = 0; i < completedActivities.length; i++) ...[
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: eco.creamSurface,
                              child: Icon(
                                Icons.task_alt_rounded,
                                size: 20,
                                color: eco.success,
                              ),
                            ),
                            title: Text(completedActivities[i].title),
                            subtitle: Text(
                              'Completed • ${completedActivities[i].dateLabel}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.pushNamed(RouteNames.events),
                          ),
                          if (i != completedActivities.length - 1)
                            const Divider(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Shortcuts & Tools
                  Text('My Greenora Tools', style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.insights_rounded),
                          title: const Text('My Progress'),
                          subtitle: Text(
                            '${progress.completedTasks} tasks • ${progress.unlockedAchievements} badges',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.pushNamed(RouteNames.progress),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.checklist_rounded),
                          title: const Text('My Gardening Tasks'),
                          subtitle: const Text(
                            'Add, edit, and track personal tasks',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.pushNamed(RouteNames.tasks),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.event_available_rounded),
                          title: const Text('Activities & Events'),
                          subtitle: Text(
                            '${progress.registeredActivities} registered',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.pushNamed(RouteNames.events),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(color: colorScheme.primary),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
