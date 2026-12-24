import 'package:material_ui/material_ui.dart';

/// Immutable metric card model shown in the Home garden statistics grid.
final class GardenStat {
  const GardenStat({
    required this.id,
    required this.label,
    required this.value,
    required this.delta,
    required this.icon,
  });

  final String id;
  final String label;
  final String value;
  final String delta;
  final IconData icon;
}

/// Immutable featured garden showcase item for the Home dashboard.
final class FeaturedGarden {
  const FeaturedGarden({
    required this.id,
    required this.name,
    required this.location,
    required this.distanceLabel,
    required this.imageAsset,
    required this.rating,
    required this.availablePlots,
    required this.tag,
    required this.description,
    required this.highlights,
  });

  final String id;
  final String name;
  final String location;
  final String distanceLabel;
  final String imageAsset;
  final double rating;
  final int availablePlots;
  final String tag;
  final String description;
  final List<String> highlights;
}

/// Immutable upcoming gardening event item.
final class GardenEvent {
  const GardenEvent({
    required this.id,
    required this.title,
    required this.monthLabel,
    required this.dayLabel,
    required this.timeLabel,
    required this.location,
    required this.spotsLeft,
    required this.category,
  });

  final String id;
  final String title;
  final String monthLabel;
  final String dayLabel;
  final String timeLabel;
  final String location;
  final int spotsLeft;
  final String category;
}

/// Category tone used to tint announcement badges semantically.
enum AnnouncementTone { seasonal, watering, workshop, community }

/// Immutable recent announcement item for the Home dashboard.
final class GardenAnnouncement {
  const GardenAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.timestampLabel,
    required this.tone,
    required this.icon,
  });

  final String id;
  final String title;
  final String message;
  final String category;
  final String timestampLabel;
  final AnnouncementTone tone;
  final IconData icon;
}
