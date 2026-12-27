import 'package:material_ui/material_ui.dart';

/// Category classification for items in Greenora's Notification Center.
enum NotificationCategory {
  announcement('Announcement', Icons.campaign_outlined),
  event('Event', Icons.event_available_outlined),
  reminder('Reminder', Icons.alarm_rounded);

  const NotificationCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Immutable in-app notification with typed deep-link routing target.
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeLabel,
    required this.targetRouteName,
    this.targetPathParams = const {},
    this.actionLabel = 'Open',
  });

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final String timeLabel;
  final String targetRouteName;
  final Map<String, String> targetPathParams;
  final String actionLabel;
}
