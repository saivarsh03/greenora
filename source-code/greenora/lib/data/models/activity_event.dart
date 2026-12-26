import 'package:material_ui/material_ui.dart';

/// Category tag applied to Greenora gardening activities and events.
enum ActivityCategory {
  workshop('Workshop', Icons.handyman_outlined),
  volunteer('Volunteer', Icons.volunteer_activism_outlined),
  community('Community', Icons.groups_outlined),
  seedSwap('Seed Swap', Icons.swap_horiz_rounded);

  const ActivityCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Lifecycle status separating upcoming and completed events.
enum ActivityStatus {
  upcoming,
  completed,
}

/// Immutable gardening activity or community event displayed on EventsScreen.
final class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    required this.hostName,
    required this.category,
    required this.status,
    required this.attendeeCount,
    this.spotsLeft = 0,
    this.recapNote,
    this.whatToBring = const [],
  });

  final String id;
  final String title;
  final String description;
  final String imageAsset;
  final String dateLabel;
  final String timeLabel;
  final String location;
  final String hostName;
  final ActivityCategory category;
  final ActivityStatus status;
  final int attendeeCount;
  final int spotsLeft;
  final String? recapNote;
  final List<String> whatToBring;

  bool get isUpcoming => status == ActivityStatus.upcoming;
  bool get isCompleted => status == ActivityStatus.completed;
}
