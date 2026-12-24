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

/// Immutable garden domain model used by Explore Gardens and Garden Details.
final class Garden {
  const Garden({
    required this.id,
    required this.name,
    required this.location,
    required this.distanceKm,
    required this.description,
    required this.imageAsset,
    required this.category,
    required this.memberCount,
    required this.rating,
    required this.availablePlots,
    required this.openingHours,
    required this.leadGardener,
    required this.highlights,
  });

  final String id;
  final String name;
  final String location;
  final double distanceKm;
  final String description;
  final String imageAsset;
  final GardenCategory category;
  final int memberCount;
  final double rating;
  final int availablePlots;
  final String openingHours;
  final String leadGardener;
  final List<String> highlights;

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';
}
