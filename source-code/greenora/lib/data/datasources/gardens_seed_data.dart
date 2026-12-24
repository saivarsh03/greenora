import '../../core/constants/app_assets.dart';
import '../models/garden.dart';

/// Curated offline dataset of gardens displayed in Explore Gardens.
final class GardensSeedData {
  const GardensSeedData._();

  static const List<Garden> all = [
    Garden(
      id: 'garden-fernwood',
      name: 'Fernwood Plant Nursery',
      location: 'Willow Park',
      distanceKm: 1.4,
      description:
          'A calm glasshouse conservatory stocked with native ferns, indoor foliage, and weekly propagation sessions for beginners.',
      imageAsset: AppAssets.gardenBotanical,
      category: GardenCategory.nurseries,
      memberCount: 128,
      rating: 4.8,
      availablePlots: 4,
      openingHours: 'Daily • 7:00 AM – 6:30 PM',
      leadGardener: 'Elena Brooks',
      highlights: ['Native Plants', 'Glasshouse Tours', 'Seedling Trays'],
    ),
    Garden(
      id: 'garden-oakridge',
      name: 'Oakridge Organic Harvest Beds',
      location: 'Oakridge District',
      distanceKm: 0.9,
      description:
          'Community-tended raised beds producing heirloom tomatoes, crisp herbs, zucchini, and leafy greens with zero pesticides.',
      imageAsset: AppAssets.gardenVegetables,
      category: GardenCategory.vegetables,
      memberCount: 214,
      rating: 4.9,
      availablePlots: 2,
      openingHours: 'Daily • 6:30 AM – 7:00 PM',
      leadGardener: 'Maya Lin',
      highlights: ['Organic Soil', 'Heirloom Seeds', 'Tool Library'],
    ),
    Garden(
      id: 'garden-skyline',
      name: 'Skyline Herb Terrace',
      location: 'Cedar Heights',
      distanceKm: 1.1,
      description:
          'Sunlit rooftop planters overflowing with rosemary, basil, cherry tomatoes, and rainwater-fed drip irrigation.',
      imageAsset: AppAssets.gardenRooftop,
      category: GardenCategory.vegetables,
      memberCount: 96,
      rating: 4.9,
      availablePlots: 3,
      openingHours: 'Tue–Sun • 7:00 AM – 8:00 PM',
      leadGardener: 'Daniel Cho',
      highlights: ['Drip Irrigation', 'Rooftop Views', 'Herb Swaps'],
    ),
    Garden(
      id: 'garden-lavender',
      name: 'Pollinator Lavender Meadow',
      location: 'Southbank Terrace',
      distanceKm: 1.8,
      description:
          'Fragrant perennial borders of blooming lavender, marigolds, and wildflowers supporting neighborhood bees and butterflies.',
      imageAsset: AppAssets.gardenFlowers,
      category: GardenCategory.flowers,
      memberCount: 162,
      rating: 4.7,
      availablePlots: 6,
      openingHours: 'Daily • 6:00 AM – 7:30 PM',
      leadGardener: 'Clara Rivera',
      highlights: ['Bee Friendly', 'Native Blooms', 'Weekend Walks'],
    ),
    Garden(
      id: 'garden-greenloop',
      name: 'GreenLoop Compost Exchange',
      location: 'Riverbend Yard',
      distanceKm: 2.1,
      description:
          'Shared three-bay cedar composting hub turning kitchen scraps and dry leaves into rich organic soil for local growers.',
      imageAsset: AppAssets.gardenComposting,
      category: GardenCategory.composting,
      memberCount: 84,
      rating: 4.6,
      availablePlots: 0,
      openingHours: 'Mon–Sat • 8:00 AM – 5:30 PM',
      leadGardener: 'Arjun Patel',
      highlights: ['Free Compost', 'Drop-off Bins', 'Soil Clinics'],
    ),
    Garden(
      id: 'garden-meadowbrook',
      name: 'Meadowbrook Commons',
      location: 'Eastside Quarter',
      distanceKm: 2.4,
      description:
          'An inviting neighborhood garden with a vine-draped pergola, family plots, volunteer planting drives, and shared seating.',
      imageAsset: AppAssets.gardenCommunity,
      category: GardenCategory.community,
      memberCount: 256,
      rating: 4.8,
      availablePlots: 5,
      openingHours: 'Daily • 6:00 AM – 8:00 PM',
      leadGardener: 'Nadia Hassan',
      highlights: ['Family Plots', 'Volunteer Drives', 'Shaded Pergola'],
    ),
    Garden(
      id: 'garden-seedling',
      name: 'Sunrise Seedling Collective',
      location: 'Maple Grove',
      distanceKm: 0.6,
      description:
          'A hands-on starter nursery focused on germinating seasonal seedlings, soil mixing, and beginner mentoring.',
      imageAsset: AppAssets.gardenPlanting,
      category: GardenCategory.nurseries,
      memberCount: 73,
      rating: 4.5,
      availablePlots: 7,
      openingHours: 'Wed–Sun • 7:30 AM – 5:00 PM',
      leadGardener: 'Samir Rao',
      highlights: ['Beginner Friendly', 'Seed Swaps', 'Soil Mixes'],
    ),
  ];

  static Garden? findById(String id) {
    for (final garden in all) {
      if (garden.id == id) return garden;
    }
    return null;
  }
}
