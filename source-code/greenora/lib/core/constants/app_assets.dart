/// Centralized, typed asset directory and file path constants for Greenora.
///
/// Matches the asset directories registered in `pubspec.yaml`.
/// All photography is bundled locally for fast, reliable offline rendering.
/// See `assets/images/CREDITS.md` for royalty-free source & license attribution.
final class AppAssets {
  const AppAssets._();

  // Base asset directories
  static const String imagesDir = 'assets/images';
  static const String iconsDir = 'assets/icons';
  static const String illustrationsDir = 'assets/illustrations';
  static const String animationsDir = 'assets/animations';
  static const String dataDir = 'assets/data';

  // Brand & placeholder helpers
  static const String appLogo = '$iconsDir/greenora_logo.svg';
  static const String defaultAvatar = '$imagesDir/avatar_default.png';

  // Organic gardens & hero showcases
  static const String heroGarden = '$imagesDir/hero_garden.jpg';
  static const String gardenRooftop = '$imagesDir/garden_rooftop.jpg';
  static const String gardenBotanical = '$imagesDir/garden_botanical.jpg';
  static const String gardenCommunity = '$imagesDir/garden_community.jpg';

  // Core gardening themes (vegetables, flowers, composting, planting, watering, community)
  static const String gardenVegetables = '$imagesDir/garden_vegetables.jpg';
  static const String gardenFlowers = '$imagesDir/garden_flowers.jpg';
  static const String gardenComposting = '$imagesDir/garden_composting.jpg';
  static const String gardenPlanting = '$imagesDir/garden_planting.jpg';
  static const String gardenWatering = '$imagesDir/garden_watering.jpg';
  static const String communityActivity = '$imagesDir/community_activity.jpg';
}
