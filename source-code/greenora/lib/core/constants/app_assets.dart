/// Centralized, typed asset directory and file path constants for Greenora.
///
/// Matches the asset directories registered in `pubspec.yaml`.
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

  // Home & gardening showcase images
  static const String heroGarden = '$imagesDir/hero_garden.jpg';
  static const String gardenRooftop = '$imagesDir/garden_rooftop.jpg';
  static const String gardenBotanical = '$imagesDir/garden_botanical.jpg';
  static const String gardenCommunity = '$imagesDir/garden_community.jpg';
}
