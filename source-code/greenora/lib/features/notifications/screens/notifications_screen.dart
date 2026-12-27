import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../data/datasources/notifications_seed_data.dart';
import '../../../data/models/app_notification.dart';
import '../providers/notification_providers.dart';

enum _NotificationFilter { all, unread, announcement, event, reminder }

/// In-app Notification Center displaying announcements, upcoming events, and
/// gardening reminders with persisted read/unread status and functional actions.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;

  Color _categoryColor(NotificationCategory category, GreenoraColors eco) {
    return switch (category) {
      NotificationCategory.announcement => eco.info,
      NotificationCategory.event => eco.ecoRefill,
      NotificationCategory.reminder => eco.ecoPickup,
    };
  }

  void _openNotification(AppNotification item) {
    ref.read(readNotificationsProvider.notifier).markRead(item.id);
    if (item.targetPathParams.isNotEmpty) {
      context.pushNamed(
        item.targetRouteName,
        pathParameters: item.targetPathParams,
      );
    } else {
      context.pushNamed(item.targetRouteName);
    }
  }

  void _dismissNotification(AppNotification item) {
    ref.read(dismissedNotificationsProvider.notifier).dismiss(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Dismissed "${item.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              ref.read(dismissedNotificationsProvider.notifier).restore(item.id);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final eco = context.ecoColors;
    final readIds = ref.watch(readNotificationsProvider);
    final dismissedIds = ref.watch(dismissedNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    final activeAll = NotificationsSeedData.all
        .where((n) => !dismissedIds.contains(n.id))
        .toList();

    final visible = switch (_filter) {
      _NotificationFilter.all => activeAll,
      _NotificationFilter.unread =>
        activeAll.where((n) => !readIds.contains(n.id)).toList(),
      _NotificationFilter.announcement =>
        activeAll
            .where((n) => n.category == NotificationCategory.announcement)
            .toList(),
      _NotificationFilter.event =>
        activeAll.where((n) => n.category == NotificationCategory.event).toList(),
      _NotificationFilter.reminder =>
        activeAll
            .where((n) => n.category == NotificationCategory.reminder)
            .toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              onPressed: () {
                ref
                    .read(readNotificationsProvider.notifier)
                    .markAllRead(activeAll.map((n) => n.id));
              },
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Mark all read'),
            ),
          const SizedBox(width: AppSpacing.xxs),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _filter == _NotificationFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _NotificationFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilterChip(
                      label: Text('Unread ($unreadCount)'),
                      selected: _filter == _NotificationFilter.unread,
                      onSelected: (_) =>
                          setState(() => _filter = _NotificationFilter.unread),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilterChip(
                      label: const Text('Announcements'),
                      selected: _filter == _NotificationFilter.announcement,
                      onSelected: (_) => setState(
                        () => _filter = _NotificationFilter.announcement,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilterChip(
                      label: const Text('Events'),
                      selected: _filter == _NotificationFilter.event,
                      onSelected: (_) =>
                          setState(() => _filter = _NotificationFilter.event),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilterChip(
                      label: const Text('Reminders'),
                      selected: _filter == _NotificationFilter.reminder,
                      onSelected: (_) => setState(
                        () => _filter = _NotificationFilter.reminder,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              if (visible.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _filter == _NotificationFilter.unread
                              ? 'You’re all caught up!'
                              : 'No notifications here',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _filter == _NotificationFilter.unread
                              ? 'Every announcement, event, and reminder has been read.'
                              : 'Restore dismissed sample notifications or try another filter.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (dismissedIds.isNotEmpty)
                          OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(dismissedNotificationsProvider.notifier)
                                  .restoreAll();
                            },
                            child: const Text('Restore notifications'),
                          )
                        else
                          OutlinedButton(
                            onPressed: () => setState(
                              () => _filter = _NotificationFilter.all,
                            ),
                            child: const Text('Show all'),
                          ),
                      ],
                    ),
                  ),
                )
              else
                for (var i = 0; i < visible.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final item = visible[i];
                      final isRead = readIds.contains(item.id);
                      final accent = _categoryColor(item.category, eco);

                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _dismissNotification(item),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: AppSpacing.borderRadiusLg,
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: colorScheme.error,
                          ),
                        ),
                        child: Card(
                          color: isRead
                              ? null
                              : eco.sageSurface.withValues(alpha: 0.7),
                          child: InkWell(
                            onTap: () => _openNotification(item),
                            child: Padding(
                              padding: AppSpacing.cardInsets,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      borderRadius: AppSpacing.borderRadiusMd,
                                    ),
                                    child: Icon(
                                      item.category.icon,
                                      color: accent,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm + 2),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSpacing.xs,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: accent.withValues(
                                                  alpha: 0.14,
                                                ),
                                                borderRadius:
                                                    AppSpacing.borderRadiusPill,
                                              ),
                                              child: Text(
                                                item.category.label,
                                                style: textTheme.labelSmall
                                                    ?.copyWith(color: accent),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.xs,
                                            ),
                                            Expanded(
                                              child: Text(
                                                item.timeLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodySmall,
                                              ),
                                            ),
                                            if (!isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          item.title,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: isRead
                                                    ? FontWeight.w600
                                                    : FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.body,
                                          style: textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Wrap(
                                          spacing: AppSpacing.xs,
                                          runSpacing: AppSpacing.xxs,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            TextButton.icon(
                                              onPressed: () =>
                                                  _openNotification(item),
                                              style: TextButton.styleFrom(
                                                minimumSize: const Size(0, 34),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: AppSpacing.xs,
                                                    ),
                                              ),
                                              icon: const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 15,
                                              ),
                                              label: Text(item.actionLabel),
                                            ),
                                            TextButton(
                                              onPressed: () => ref
                                                  .read(
                                                    readNotificationsProvider
                                                        .notifier,
                                                  )
                                                  .toggleRead(item.id),
                                              style: TextButton.styleFrom(
                                                minimumSize: const Size(0, 34),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: AppSpacing.xs,
                                                    ),
                                                foregroundColor:
                                                    colorScheme.onSurfaceVariant,
                                              ),
                                              child: Text(
                                                isRead
                                                    ? 'Mark unread'
                                                    : 'Mark read',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (i != visible.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
