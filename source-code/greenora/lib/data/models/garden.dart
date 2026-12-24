import 'package:material_ui/material_ui.dart';

/// Categories used to filter gardens on the Explore Gardens screen.
enum GardenCategory {
  nurseries('Nurseries', Icons.yard_outlined),
  vegetables('Vegetables', Icons.eco_outlined),
  flowers('Flowers', Icons.local_florist_outlined),
  composting('Composting', Icons.compost_rounded),
  community('Community', Icons.groups_outlined);

  const GardenCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Sorting modes supported on the Explore Gardens screen.
enum GardenSortOption {
  recommended('Recommended', Icons.auto_awesome_outlined),
  ratingHigh('Top Rated', Icons.star_outline_rounded),
  membersHigh('Most Members', Icons.groups_outlined),
  nearest('Nearest First', Icons.near_me_outlined);

  const GardenSortOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Facility available inside a community garden.
final class GardenFacility {
  const GardenFacility({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Recurring or bookable activity hosted at a garden.
final class GardenActivity {
  const GardenActivity({
    required this.title,
    required this.schedule,
    required this.level,
    required this.icon,
  });

  final String title;
  final String schedule;
  final String level;
  final IconData icon;
}

/// Community member profile summary displayed on Garden Details.
final class GardenMember {
  const GardenMember({
    required this.name,
    required this.role,
    required this.joinedSince,
    this.isLead = false,
  });

  final String name;
  final String role;
  final String joinedSince;
  final bool isLead;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isEmpty ? 'G' : name[0].toUpperCase();
  }
}

/// Immutable garden domain model used by Explore Gardens and Garden Details.
final class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.description,
    required this.imageAsset,
    required this.galleryAssets,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.availablePlots,
    required this.openingHours,
    required this.leadGardener,
    required this.highlights,
    required this.facilities,
    required this.activities,
    required this.members,
  });

  final String id;
  final String name;
  final String location;
  final String address;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final String description;
  final String imageAsset;
  final List<String> galleryAssets;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final int availablePlots;
  final String openingHours;
  final String leadGardener;
  final List<String> highlights;
  final List<GardenFacility> facilities;
  final List<GardenActivity> activities;
  final List<GardenMember> members;

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  String get directionsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
}
