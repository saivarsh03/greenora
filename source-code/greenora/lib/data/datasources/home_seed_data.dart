import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../models/garden_dashboard_models.dart';
import '../../features/home/widgets/home_hero_banner.dart';

/// Curated local seed data powering the Greenora Home dashboard offline.
final class HomeSeedData {
  const HomeSeedData._();

  static const List<HeroSlide> heroSlides = [
    HeroSlide(
      badge: 'Morning Harvest Season',
      title: 'Grow calm, green spaces right where you live',
      subtitle:
          'Explore neighborhood gardens, join weekend planting drives, and track your eco progress.',
      imageAsset: AppAssets.heroGarden,
      ctaLabel: 'Explore Gardens',
    ),
    HeroSlide(
      badge: 'Featured Rooftop',
      title: 'Turn sunlit terraces into thriving herb beds',
      subtitle:
          'See how community rooftop growers harvest fresh greens all year.',
      imageAsset: AppAssets.gardenRooftop,
      ctaLabel: 'View Guides',
    ),
    HeroSlide(
      badge: 'Botanical Sanctuary',
      title: 'Find peaceful glasshouses and native flora',
      subtitle:
          'Discover pollinator-friendly plants and local conservatory workshops.',
      imageAsset: AppAssets.gardenBotanical,
      ctaLabel: 'Join Community',
    ),
  ];

  static const List<GardenStat> stats = [
    GardenStat(
      id: 'gardens',
      label: 'Active Gardens',
      value: '14',
      delta: '+2 new',
      icon: Icons.park_outlined,
    ),
    GardenStat(
      id: 'beds',
      label: 'Planted Beds',
      value: '38',
      delta: '+6%',
      icon: Icons.yard_outlined,
    ),
    GardenStat(
      id: 'harvest',
      label: 'CO₂ Saved',
      value: '24.6 kg',
      delta: '+4.2 kg',
      icon: Icons.energy_savings_leaf_outlined,
    ),
    GardenStat(
      id: 'events',
      label: 'Upcoming Events',
      value: '6',
      delta: 'This week',
      icon: Icons.event_available_outlined,
    ),
  ];

  static const List<FeaturedGarden> featuredGardens = [
    FeaturedGarden(
      id: 'g-rooftop',
      name: 'Skyline Herb Terrace',
      location: 'Oakridge District',
      distanceLabel: '0.9 km',
      imageAsset: AppAssets.gardenRooftop,
      rating: 4.9,
      availablePlots: 3,
      tag: 'Rooftop',
      description:
          'A sunlit communal terrace stocked with organic rosemary, basil, cherry tomatoes, and rainwater drip lines.',
      highlights: ['Drip Irrigation', 'Organic Soil', 'Tool Shed'],
    ),
    FeaturedGarden(
      id: 'g-botanical',
      name: 'Fernhaven Glasshouse',
      location: 'Willow Park',
      distanceLabel: '1.6 km',
      imageAsset: AppAssets.gardenBotanical,
      rating: 4.8,
      availablePlots: 0,
      tag: 'Conservatory',
      description:
          'A peaceful glasshouse sanctuary showcasing ferns, tropicals, and weekly propagation workshops.',
      highlights: ['Shade Plants', 'Seed Swap', 'Guided Tours'],
    ),
    FeaturedGarden(
      id: 'g-community',
      name: 'Meadowbrook Commons',
      location: 'Eastside Quarter',
      distanceLabel: '2.1 km',
      imageAsset: AppAssets.gardenCommunity,
      rating: 4.7,
      availablePlots: 5,
      tag: 'Community',
      description:
          'Raised cedar beds shaded by a flowering pergola, surrounded by marigolds and pollinator corridors.',
      highlights: ['Compost Bins', 'Pollinator Zone', 'Family Friendly'],
    ),
  ];

  static const List<GardenEvent> upcomingEvents = [
    GardenEvent(
      id: 'e-compost',
      title: 'Weekend Composting Workshop',
      monthLabel: 'SAT',
      dayLabel: '26',
      timeLabel: '9:00 AM – 11:00 AM',
      location: 'Meadowbrook Commons',
      spotsLeft: 8,
      category: 'Workshop',
    ),
    GardenEvent(
      id: 'e-seedswap',
      title: 'Winter Herb Seed Swap',
      monthLabel: 'SUN',
      dayLabel: '27',
      timeLabel: '10:30 AM – 12:30 PM',
      location: 'Fernhaven Glasshouse',
      spotsLeft: 14,
      category: 'Community',
    ),
    GardenEvent(
      id: 'e-cleanup',
      title: 'Morning Mulching & Bed Prep',
      monthLabel: 'WED',
      dayLabel: '30',
      timeLabel: '7:30 AM – 9:30 AM',
      location: 'Skyline Herb Terrace',
      spotsLeft: 5,
      category: 'Volunteer',
    ),
  ];

  static const List<GardenAnnouncement> announcements = [
    GardenAnnouncement(
      id: 'a-water',
      title: 'Updated Morning Watering Hours',
      message:
          'Automated drip irrigation now runs from 6:00 AM to 7:15 AM to minimize evaporation.',
      category: 'Watering',
      timestampLabel: '2h ago',
      tone: AnnouncementTone.watering,
      icon: Icons.water_drop_outlined,
    ),
    GardenAnnouncement(
      id: 'a-season',
      title: 'Fresh Organic Compost Available',
      message:
          'Batch #14 has finished curing and is ready for free pickup at Meadowbrook Bin B.',
      category: 'Seasonal',
      timestampLabel: 'Yesterday',
      tone: AnnouncementTone.seasonal,
      icon: Icons.compost_rounded,
    ),
    GardenAnnouncement(
      id: 'a-workshop',
      title: 'Volunteer Kits Restocked',
      message:
          'New gloves, hand trowels, and burlap sacks have been added to the Oakridge shed.',
      category: 'Community',
      timestampLabel: '2d ago',
      tone: AnnouncementTone.community,
      icon: Icons.volunteer_activism_outlined,
    ),
  ];
}
