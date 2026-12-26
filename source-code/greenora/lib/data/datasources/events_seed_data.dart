import '../../core/constants/app_assets.dart';
import '../models/activity_event.dart';

/// Curated offline dataset of upcoming and completed gardening events.
final class EventsSeedData {
  const EventsSeedData._();

  static const List<ActivityEvent> all = [
    // Upcoming events
    ActivityEvent(
      id: 'evt-compost-workshop',
      title: 'Weekend Composting Workshop',
      description:
          'Learn how to layer kitchen greens and dry leaves for odor-free, rich dark compost inside a compact wooden bin.',
      imageAsset: AppAssets.gardenComposting,
      dateLabel: 'Sat, Dec 26, 2026',
      timeLabel: '9:00 AM – 11:00 AM',
      location: 'Meadowbrook Commons',
      hostName: 'Arjun Patel',
      category: ActivityCategory.workshop,
      status: ActivityStatus.upcoming,
      attendeeCount: 18,
      spotsLeft: 8,
      whatToBring: ['Reusable jar or bucket', 'Gardening gloves', 'Water bottle'],
    ),
    ActivityEvent(
      id: 'evt-seed-swap',
      title: 'Winter Herb Seed Swap',
      description:
          'Trade heirloom basil, rosemary, marigold, and coriander seed packets with fellow neighborhood growers inside the glasshouse.',
      imageAsset: AppAssets.gardenBotanical,
      dateLabel: 'Sun, Dec 27, 2026',
      timeLabel: '10:30 AM – 12:30 PM',
      location: 'Fernhaven Glasshouse',
      hostName: 'Nadia Hassan',
      category: ActivityCategory.seedSwap,
      status: ActivityStatus.upcoming,
      attendeeCount: 24,
      spotsLeft: 14,
      whatToBring: ['Extra labeled seed packets', 'Small paper envelopes'],
    ),
    ActivityEvent(
      id: 'evt-mulching-prep',
      title: 'Morning Mulching & Bed Prep',
      description:
          'Help refresh raised cedar beds with cured compost and rainwater-friendly organic mulch ahead of January planting.',
      imageAsset: AppAssets.gardenRooftop,
      dateLabel: 'Wed, Dec 30, 2026',
      timeLabel: '7:30 AM – 9:30 AM',
      location: 'Skyline Herb Terrace',
      hostName: 'Daniel Cho',
      category: ActivityCategory.volunteer,
      status: ActivityStatus.upcoming,
      attendeeCount: 12,
      spotsLeft: 5,
      whatToBring: ['Sun hat', 'Comfortable shoes', 'Refillable bottle'],
    ),
    ActivityEvent(
      id: 'evt-pollinator-walk',
      title: 'Pollinator Garden Morning Walk',
      description:
          'Guided stroll through blooming lavender and native wildflower borders exploring bee habitats and water-wise planting.',
      imageAsset: AppAssets.gardenFlowers,
      dateLabel: 'Sat, Jan 2, 2027',
      timeLabel: '8:00 AM – 9:30 AM',
      location: 'Pollinator Lavender Meadow',
      hostName: 'Clara Rivera',
      category: ActivityCategory.community,
      status: ActivityStatus.upcoming,
      attendeeCount: 15,
      spotsLeft: 10,
      whatToBring: ['Notebook or camera', 'Light jacket'],
    ),

    // Completed events
    ActivityEvent(
      id: 'evt-corridor-planting',
      title: 'Corridor Tree Planting Drive',
      description:
          'Neighbors gathered along the park edge to plant native saplings, lay protective mulch rings, and water newly dug pits.',
      imageAsset: AppAssets.communityActivity,
      dateLabel: 'Sat, Dec 19, 2026',
      timeLabel: '7:30 AM – 10:30 AM',
      location: 'Eastside Park Corridor',
      hostName: 'Arjun Patel',
      category: ActivityCategory.volunteer,
      status: ActivityStatus.completed,
      attendeeCount: 28,
      recapNote: 'Planted 36 native saplings and spread 400 kg of mulch!',
    ),
    ActivityEvent(
      id: 'evt-organic-harvest-day',
      title: 'Autumn Organic Harvest Celebration',
      description:
          'Shared heirloom tomatoes, zucchini, and fragrant herbs picked straight from Oakridge raised beds with zero pesticides.',
      imageAsset: AppAssets.gardenVegetables,
      dateLabel: 'Sun, Dec 13, 2026',
      timeLabel: '9:30 AM – 12:00 PM',
      location: 'Oakridge Organic Harvest Beds',
      hostName: 'Maya Lin',
      category: ActivityCategory.community,
      status: ActivityStatus.completed,
      attendeeCount: 34,
      recapNote: 'Harvested 42 kg of fresh produce shared across 19 households.',
    ),
    ActivityEvent(
      id: 'evt-watering-clinic',
      title: 'Smart Watering & Drip Line Clinic',
      description:
          'Hands-on session calibrating morning drip schedules and maintaining metal watering cans for even root-zone soaking.',
      imageAsset: AppAssets.gardenWatering,
      dateLabel: 'Wed, Dec 9, 2026',
      timeLabel: '5:00 PM – 6:30 PM',
      location: 'Sunrise Seedling Collective',
      hostName: 'Samir Rao',
      category: ActivityCategory.workshop,
      status: ActivityStatus.completed,
      attendeeCount: 16,
      recapNote: 'Reduced weekly water usage across beds by roughly 22%.',
    ),
  ];

  static List<ActivityEvent> get upcoming =>
      all.where((e) => e.isUpcoming).toList();

  static List<ActivityEvent> get completed =>
      all.where((e) => e.isCompleted).toList();
}
