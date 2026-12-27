import '../../app/router/route_names.dart';
import '../models/app_notification.dart';

/// Curated sample notifications covering announcements, upcoming events,
/// and practical gardening reminders.
final class NotificationsSeedData {
  const NotificationsSeedData._();

  static const List<AppNotification> all = [
    AppNotification(
      id: 'notif-watering-reminder',
      title: 'Morning Watering Reminder',
      body:
          'Drip lines run at 6:00 AM. Check balcony herbs and seedlings for dry top soil before the afternoon sun.',
      category: NotificationCategory.reminder,
      timeLabel: '25m ago',
      targetRouteName: RouteNames.tasks,
      actionLabel: 'View Tasks',
    ),
    AppNotification(
      id: 'notif-compost-announcement',
      title: 'Fresh Compost Ready for Pickup',
      body:
          'Batch #14 has finished curing at Meadowbrook Bin B. Bring a reusable bucket Wed–Sun to collect free organic compost.',
      category: NotificationCategory.announcement,
      timeLabel: '2h ago',
      targetRouteName: RouteNames.gardenDetail,
      targetPathParams: {'gardenId': 'garden-meadowbrook'},
      actionLabel: 'View Garden',
    ),
    AppNotification(
      id: 'notif-compost-workshop',
      title: 'Upcoming: Weekend Composting Workshop',
      body:
          'Starts Saturday at 9:00 AM at Meadowbrook Commons. Only 8 spots remaining — reserve yours early!',
      category: NotificationCategory.event,
      timeLabel: '4h ago',
      targetRouteName: RouteNames.events,
      actionLabel: 'View Event',
    ),
    AppNotification(
      id: 'notif-seed-swap',
      title: 'Upcoming: Winter Herb Seed Swap',
      body:
          'Join fellow growers Sunday at 10:30 AM inside Fernhaven Glasshouse. Bring labeled seed packets to trade.',
      category: NotificationCategory.event,
      timeLabel: 'Yesterday',
      targetRouteName: RouteNames.events,
      actionLabel: 'View Event',
    ),
    AppNotification(
      id: 'notif-turn-compost',
      title: 'Weekly Compost Turning Reminder',
      body:
          'Give your pile a quick turn this week to boost airflow and keep decomposition fresh and odor-free.',
      category: NotificationCategory.reminder,
      timeLabel: 'Yesterday',
      targetRouteName: RouteNames.topicDetail,
      targetPathParams: {'topicId': 'topic-home-composting'},
      actionLabel: 'Read Guide',
    ),
    AppNotification(
      id: 'notif-volunteer-kits',
      title: 'Community Tool Shed Restocked',
      body:
          'New gloves, bypass pruners, and hand trowels are available at the Oakridge Organic Harvest Beds shed.',
      category: NotificationCategory.announcement,
      timeLabel: '2 days ago',
      targetRouteName: RouteNames.community,
      actionLabel: 'Open Feed',
    ),
  ];
}
