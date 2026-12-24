import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../models/garden.dart';

/// Curated offline dataset of gardens displayed in Explore & Garden Details.
final class GardensSeedData {
  const GardensSeedData._();

  static const List<Garden> all = [
    Garden(
      id: 'garden-fernwood',
      name: 'Fernwood Plant Nursery',
      location: 'Willow Park',
      address: '42 Willow Park Lane, Greenhaven District',
      latitude: 12.9716,
      longitude: 77.5946,
      distanceKm: 1.4,
      description:
          'A calm glasshouse conservatory stocked with native ferns, indoor foliage, and weekly propagation sessions for beginners.',
      imageAsset: AppAssets.gardenBotanical,
      galleryAssets: [
        AppAssets.gardenBotanical,
        AppAssets.gardenPlanting,
        AppAssets.gardenWatering,
        AppAssets.gardenFlowers,
      ],
      category: GardenCategory.nurseries,
      memberCount: 128,
      rating: 4.8,
      availablePlots: 4,
      openingHours: 'Daily • 7:00 AM – 6:30 PM',
      leadGardener: 'Elena Brooks',
      highlights: ['Native Plants', 'Glasshouse Tours', 'Seedling Trays'],
      facilities: [
        GardenFacility(label: 'Glasshouse', icon: Icons.domain_outlined),
        GardenFacility(label: 'Rainwater Tank', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Tool Shed', icon: Icons.handyman_outlined),
        GardenFacility(label: 'Shaded Bench', icon: Icons.chair_outlined),
        GardenFacility(label: 'Soil Mixing Bay', icon: Icons.layers_outlined),
        GardenFacility(label: 'Step-Free Path', icon: Icons.accessible_rounded),
      ],
      activities: [
        GardenActivity(
          title: 'Indoor Plant Propagation',
          schedule: 'Saturdays • 9:30 AM',
          level: 'Beginner',
          icon: Icons.spa_outlined,
        ),
        GardenActivity(
          title: 'Glasshouse Morning Walk',
          schedule: 'Sundays • 8:00 AM',
          level: 'All levels',
          icon: Icons.directions_walk_rounded,
        ),
        GardenActivity(
          title: 'Seasonal Seedling Swap',
          schedule: 'Wednesdays • 5:00 PM',
          level: 'Community',
          icon: Icons.swap_horiz_rounded,
        ),
      ],
      members: [
        GardenMember(
          name: 'Elena Brooks',
          role: 'Lead Botanist',
          joinedSince: '2022',
          isLead: true,
        ),
        GardenMember(
          name: 'Rohan Mehta',
          role: 'Fern Caretaker',
          joinedSince: '2023',
        ),
        GardenMember(
          name: 'Sofia Alvarez',
          role: 'Seed Coordinator',
          joinedSince: '2024',
        ),
        GardenMember(
          name: 'Liam O’Connor',
          role: 'Volunteer',
          joinedSince: '2025',
        ),
      ],
    ),
    Garden(
      id: 'garden-oakridge',
      name: 'Oakridge Organic Harvest Beds',
      location: 'Oakridge District',
      address: '118 Oakridge Terrace, North Sector',
      latitude: 12.9784,
      longitude: 77.6032,
      distanceKm: 0.9,
      description:
          'Community-tended raised beds producing heirloom tomatoes, crisp herbs, zucchini, and leafy greens with zero pesticides.',
      imageAsset: AppAssets.gardenVegetables,
      galleryAssets: [
        AppAssets.gardenVegetables,
        AppAssets.heroGarden,
        AppAssets.gardenComposting,
        AppAssets.gardenWatering,
      ],
      category: GardenCategory.vegetables,
      memberCount: 214,
      rating: 4.9,
      availablePlots: 2,
      openingHours: 'Daily • 6:30 AM – 7:00 PM',
      leadGardener: 'Maya Lin',
      highlights: ['Organic Soil', 'Heirloom Seeds', 'Tool Library'],
      facilities: [
        GardenFacility(label: 'Raised Beds', icon: Icons.grid_view_rounded),
        GardenFacility(label: 'Drip Irrigation', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Compost Bays', icon: Icons.compost_rounded),
        GardenFacility(label: 'Tool Library', icon: Icons.handyman_outlined),
        GardenFacility(label: 'Harvest Table', icon: Icons.table_restaurant_outlined),
        GardenFacility(label: 'Bike Rack', icon: Icons.pedal_bike_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Organic Harvest Mornings',
          schedule: 'Saturdays • 7:00 AM',
          level: 'All levels',
          icon: Icons.eco_outlined,
        ),
        GardenActivity(
          title: 'Natural Pest Control Clinic',
          schedule: 'Tuesdays • 5:30 PM',
          level: 'Intermediate',
          icon: Icons.science_outlined,
        ),
        GardenActivity(
          title: 'Kitchen Garden Planning',
          schedule: 'Sundays • 10:00 AM',
          level: 'Beginner',
          icon: Icons.menu_book_outlined,
        ),
      ],
      members: [
        GardenMember(
          name: 'Maya Lin',
          role: 'Lead Grower',
          joinedSince: '2021',
          isLead: true,
        ),
        GardenMember(
          name: 'Ananya Nair',
          role: 'Soil Steward',
          joinedSince: '2023',
        ),
        GardenMember(
          name: 'David Kim',
          role: 'Irrigation Lead',
          joinedSince: '2024',
        ),
        GardenMember(
          name: 'Grace Turner',
          role: 'Harvest Host',
          joinedSince: '2024',
        ),
      ],
    ),
    Garden(
      id: 'garden-skyline',
      name: 'Skyline Herb Terrace',
      location: 'Cedar Heights',
      address: '9 Cedar Heights Rooftop, West Ave',
      latitude: 12.9652,
      longitude: 77.5878,
      distanceKm: 1.1,
      description:
          'Sunlit rooftop planters overflowing with rosemary, basil, cherry tomatoes, and rainwater-fed drip irrigation.',
      imageAsset: AppAssets.gardenRooftop,
      galleryAssets: [
        AppAssets.gardenRooftop,
        AppAssets.gardenVegetables,
        AppAssets.gardenPlanting,
        AppAssets.heroGarden,
      ],
      category: GardenCategory.vegetables,
      memberCount: 96,
      rating: 4.9,
      availablePlots: 3,
      openingHours: 'Tue–Sun • 7:00 AM – 8:00 PM',
      leadGardener: 'Daniel Cho',
      highlights: ['Drip Irrigation', 'Rooftop Views', 'Herb Swaps'],
      facilities: [
        GardenFacility(label: 'Rooftop Deck', icon: Icons.roofing_rounded),
        GardenFacility(label: 'Drip Lines', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Herb Lockers', icon: Icons.inventory_2_outlined),
        GardenFacility(label: 'Seating Area', icon: Icons.chair_outlined),
        GardenFacility(label: 'Solar Lights', icon: Icons.wb_sunny_outlined),
        GardenFacility(label: 'Elevator Access', icon: Icons.elevator_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Sunset Herb Pruning',
          schedule: 'Thursdays • 6:00 PM',
          level: 'All levels',
          icon: Icons.content_cut_rounded,
        ),
        GardenActivity(
          title: 'Container Gardening 101',
          schedule: 'Saturdays • 11:00 AM',
          level: 'Beginner',
          icon: Icons.yard_outlined,
        ),
      ],
      members: [
        GardenMember(
          name: 'Daniel Cho',
          role: 'Terrace Lead',
          joinedSince: '2022',
          isLead: true,
        ),
        GardenMember(
          name: 'Priya Menon',
          role: 'Herb Curator',
          joinedSince: '2023',
        ),
        GardenMember(
          name: 'Noah Grant',
          role: 'Member',
          joinedSince: '2025',
        ),
      ],
    ),
    Garden(
      id: 'garden-lavender',
      name: 'Pollinator Lavender Meadow',
      location: 'Southbank Terrace',
      address: '74 Southbank Promenade, Meadows Edge',
      latitude: 12.9598,
      longitude: 77.6104,
      distanceKm: 1.8,
      description:
          'Fragrant perennial borders of blooming lavender, marigolds, and wildflowers supporting neighborhood bees and butterflies.',
      imageAsset: AppAssets.gardenFlowers,
      galleryAssets: [
        AppAssets.gardenFlowers,
        AppAssets.gardenCommunity,
        AppAssets.gardenBotanical,
        AppAssets.gardenWatering,
      ],
      category: GardenCategory.flowers,
      memberCount: 162,
      rating: 4.7,
      availablePlots: 6,
      openingHours: 'Daily • 6:00 AM – 7:30 PM',
      leadGardener: 'Clara Rivera',
      highlights: ['Bee Friendly', 'Native Blooms', 'Weekend Walks'],
      facilities: [
        GardenFacility(label: 'Pollinator Zone', icon: Icons.local_florist_outlined),
        GardenFacility(label: 'Water Station', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Bee Hotels', icon: Icons.hive_outlined),
        GardenFacility(label: 'Walking Path', icon: Icons.directions_walk_rounded),
      ],
      activities: [
        GardenActivity(
          title: 'Pollinator Count Morning',
          schedule: 'Sundays • 7:30 AM',
          level: 'All levels',
          icon: Icons.emoji_nature_outlined,
        ),
        GardenActivity(
          title: 'Lavender Bundle Workshop',
          schedule: 'Fridays • 4:30 PM',
          level: 'Beginner',
          icon: Icons.local_florist_outlined,
        ),
      ],
      members: [
        GardenMember(
          name: 'Clara Rivera',
          role: 'Floral Lead',
          joinedSince: '2021',
          isLead: true,
        ),
        GardenMember(
          name: 'Kavya Sharma',
          role: 'Beekeeper',
          joinedSince: '2023',
        ),
        GardenMember(
          name: 'Hannah Bell',
          role: 'Botanical Artist',
          joinedSince: '2024',
        ),
      ],
    ),
    Garden(
      id: 'garden-greenloop',
      name: 'GreenLoop Compost Exchange',
      location: 'Riverbend Yard',
      address: '15 Riverbend Service Road, East Dock',
      latitude: 12.9825,
      longitude: 77.6198,
      distanceKm: 2.1,
      description:
          'Shared three-bay cedar composting hub turning kitchen scraps and dry leaves into rich organic soil for local growers.',
      imageAsset: AppAssets.gardenComposting,
      galleryAssets: [
        AppAssets.gardenComposting,
        AppAssets.gardenPlanting,
        AppAssets.gardenVegetables,
      ],
      category: GardenCategory.composting,
      memberCount: 84,
      rating: 4.6,
      availablePlots: 0,
      openingHours: 'Mon–Sat • 8:00 AM – 5:30 PM',
      leadGardener: 'Arjun Patel',
      highlights: ['Free Compost', 'Drop-off Bins', 'Soil Clinics'],
      facilities: [
        GardenFacility(label: '3-Bay Compost', icon: Icons.compost_rounded),
        GardenFacility(label: 'Leaf Shredder', icon: Icons.recycling_rounded),
        GardenFacility(label: 'Sifting Screen', icon: Icons.grid_on_rounded),
        GardenFacility(label: 'Hand Wash', icon: Icons.clean_hands_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Compost Turning Crew',
          schedule: 'Saturdays • 8:30 AM',
          level: 'Active',
          icon: Icons.compost_rounded,
        ),
        GardenActivity(
          title: 'Zero-Waste Kitchen Scraps',
          schedule: 'Wednesdays • 6:00 PM',
          level: 'Beginner',
          icon: Icons.recycling_rounded,
        ),
      ],
      members: [
        GardenMember(
          name: 'Arjun Patel',
          role: 'Compost Master',
          joinedSince: '2022',
          isLead: true,
        ),
        GardenMember(
          name: 'Meera Iyer',
          role: 'Soil Tester',
          joinedSince: '2024',
        ),
      ],
    ),
    Garden(
      id: 'garden-meadowbrook',
      name: 'Meadowbrook Commons',
      location: 'Eastside Quarter',
      address: '201 Meadowbrook Way, Eastside',
      latitude: 12.9689,
      longitude: 77.6251,
      distanceKm: 2.4,
      description:
          'An inviting neighborhood garden with a vine-draped pergola, family plots, volunteer planting drives, and shared seating.',
      imageAsset: AppAssets.gardenCommunity,
      galleryAssets: [
        AppAssets.gardenCommunity,
        AppAssets.communityActivity,
        AppAssets.heroGarden,
        AppAssets.gardenFlowers,
      ],
      category: GardenCategory.community,
      memberCount: 256,
      rating: 4.8,
      availablePlots: 5,
      openingHours: 'Daily • 6:00 AM – 8:00 PM',
      leadGardener: 'Nadia Hassan',
      highlights: ['Family Plots', 'Volunteer Drives', 'Shaded Pergola'],
      facilities: [
        GardenFacility(label: 'Shaded Pergola', icon: Icons.deck_outlined),
        GardenFacility(label: 'Kids Corner', icon: Icons.family_restroom_outlined),
        GardenFacility(label: 'Compost Station', icon: Icons.compost_rounded),
        GardenFacility(label: 'Tool Shed', icon: Icons.handyman_outlined),
        GardenFacility(label: 'Drinking Water', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Parking', icon: Icons.local_parking_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Weekend Planting Drive',
          schedule: 'Saturdays • 8:00 AM',
          level: 'Community',
          icon: Icons.groups_outlined,
        ),
        GardenActivity(
          title: 'Family Story & Seed Hour',
          schedule: 'Sundays • 4:00 PM',
          level: 'Family',
          icon: Icons.menu_book_outlined,
        ),
      ],
      members: [
        GardenMember(
          name: 'Nadia Hassan',
          role: 'Community Host',
          joinedSince: '2020',
          isLead: true,
        ),
        GardenMember(
          name: 'Vikram Joshi',
          role: 'Event Lead',
          joinedSince: '2022',
        ),
        GardenMember(
          name: 'Zoe Carter',
          role: 'Kids Program',
          joinedSince: '2023',
        ),
        GardenMember(
          name: 'Omar Farooq',
          role: 'Tool Steward',
          joinedSince: '2024',
        ),
      ],
    ),
    Garden(
      id: 'garden-seedling',
      name: 'Sunrise Seedling Collective',
      location: 'Maple Grove',
      address: '63 Maple Grove Road, Central Park',
      latitude: 12.9742,
      longitude: 77.5815,
      distanceKm: 0.6,
      description:
          'A hands-on starter nursery focused on germinating seasonal seedlings, soil mixing, and beginner mentoring.',
      imageAsset: AppAssets.gardenPlanting,
      galleryAssets: [
        AppAssets.gardenPlanting,
        AppAssets.gardenBotanical,
        AppAssets.gardenWatering,
      ],
      category: GardenCategory.nurseries,
      memberCount: 73,
      rating: 4.5,
      availablePlots: 7,
      openingHours: 'Wed–Sun • 7:30 AM – 5:00 PM',
      leadGardener: 'Samir Rao',
      highlights: ['Beginner Friendly', 'Seed Swaps', 'Soil Mixes'],
      facilities: [
        GardenFacility(label: 'Seedling Racks', icon: Icons.spa_outlined),
        GardenFacility(label: 'Watering Station', icon: Icons.water_drop_outlined),
        GardenFacility(label: 'Potting Bench', icon: Icons.handyman_outlined),
        GardenFacility(label: 'Shade Net', icon: Icons.wb_cloudy_outlined),
      ],
      activities: [
        GardenActivity(
          title: 'Starting Seeds Indoors',
          schedule: 'Saturdays • 10:00 AM',
          level: 'Beginner',
          icon: Icons.spa_outlined,
        ),
        GardenActivity(
          title: 'Soil Health Check-in',
          schedule: 'Fridays • 5:00 PM',
          level: 'All levels',
          icon: Icons.layers_outlined,
        ),
      ],
      members: [
        GardenMember(
          name: 'Samir Rao',
          role: 'Nursery Lead',
          joinedSince: '2023',
          isLead: true,
        ),
        GardenMember(
          name: 'Tessa Moore',
          role: 'Mentor',
          joinedSince: '2024',
        ),
      ],
    ),
  ];

  static Garden? findById(String id) {
    for (final garden in all) {
      if (garden.id == id) return garden;
    }
    return null;
  }
}
