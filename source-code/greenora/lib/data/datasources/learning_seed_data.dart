import '../../core/constants/app_assets.dart';
import '../models/learning_topic.dart';

/// Curated offline curriculum for the Greenora Learning Hub.
final class LearningSeedData {
  const LearningSeedData._();

  static const List<LearningCategoryMeta> categories = [
    LearningCategoryMeta(
      category: LearningCategory.beginner,
      imageAsset: AppAssets.gardenPlanting,
    ),
    LearningCategoryMeta(
      category: LearningCategory.organic,
      imageAsset: AppAssets.gardenVegetables,
    ),
    LearningCategoryMeta(
      category: LearningCategory.composting,
      imageAsset: AppAssets.gardenComposting,
    ),
    LearningCategoryMeta(
      category: LearningCategory.plantCare,
      imageAsset: AppAssets.gardenBotanical,
    ),
    LearningCategoryMeta(
      category: LearningCategory.waterManagement,
      imageAsset: AppAssets.gardenWatering,
    ),
    LearningCategoryMeta(
      category: LearningCategory.sustainable,
      imageAsset: AppAssets.gardenFlowers,
    ),
  ];

  static const List<LearningTopic> topics = [
    // Beginner Gardening
    LearningTopic(
      id: 'topic-first-bed',
      category: LearningCategory.beginner,
      title: 'Starting Your First Raised Bed',
      summary: 'Pick a sunny spot, layer airy soil, and plant easy herbs.',
      overview:
          'You do not need a large backyard to grow fresh food. A single compact raised bed or two deep balcony planters can supply kitchen herbs and greens all season.',
      imageAsset: AppAssets.gardenPlanting,
      durationLabel: '5 min read',
      difficulty: 'Beginner',
      authorName: 'Samir Rao',
      takeaways: [
        'Aim for 6+ hours of direct morning sunlight.',
        'Fill beds with loose compost, cocopeat, and garden loam.',
        'Start with forgiving crops like basil, mint, radish, and lettuce.',
      ],
      steps: [
        LearningStep(
          title: 'Choose the right location',
          detail:
              'Observe your balcony or yard for a full day to find spots that stay bright without scorching afternoon heat.',
        ),
        LearningStep(
          title: 'Prepare well-draining soil',
          detail:
              'Blend equal parts garden soil, cured compost, and cocopeat so young roots breathe easily and avoid rot.',
        ),
        LearningStep(
          title: 'Plant at proper spacing',
          detail:
              'Give every seedling room to expand for airflow, reducing mildew and letting each plant capture light.',
        ),
      ],
      proTip:
          'Label every row on day one and note the planting date — it helps track germination and harvest windows.',
    ),
    LearningTopic(
      id: 'topic-essential-tools',
      category: LearningCategory.beginner,
      title: 'Essential Gardening Tools for Beginners',
      summary: 'Build a simple, durable toolkit without overspending.',
      overview:
          'Starting with just four reliable hand tools keeps gardening effortless and clutter-free, whether you care for windowsill herbs or a shared community plot.',
      imageAsset: AppAssets.heroGarden,
      durationLabel: '4 min read',
      difficulty: 'Beginner',
      authorName: 'Nadia Hassan',
      takeaways: [
        'A hand trowel, pruners, gloves, and a narrow-spout watering can cover 90% of tasks.',
        'Clean and dry metal blades after use to prevent rust and plant disease.',
        'Borrow larger items like shovels or shredders from a community tool shed.',
      ],
      steps: [
        LearningStep(
          title: 'Start with core hand tools',
          detail:
              'Choose ergonomic wooden-handled trowels and bypass pruners that feel comfortable in your grip.',
        ),
        LearningStep(
          title: 'Store tools dry and accessible',
          detail:
              'Brush off damp soil after watering and hang tools in a shaded corner or shared shed.',
        ),
      ],
      proTip:
          'Wipe pruning shears with diluted rubbing alcohol when moving between sick and healthy plants.',
    ),

    // Organic Gardening
    LearningTopic(
      id: 'topic-organic-veggies',
      category: LearningCategory.organic,
      title: 'Growing Organic Vegetables at Home',
      summary: 'Companion planting and healthy soil for pesticide-free harvests.',
      overview:
          'Healthy soil naturally grows resilient vegetables. By pairing mutually supportive plants and feeding beds with organic matter, you eliminate synthetic chemicals.',
      imageAsset: AppAssets.gardenVegetables,
      durationLabel: '7 min read',
      difficulty: 'Intermediate',
      authorName: 'Maya Lin',
      takeaways: [
        'Pair tomatoes with basil and marigolds to deter common pests.',
        'Rotate crop families each season to keep soil nutrients balanced.',
        'Feed beds every 3–4 weeks with cured compost or liquid seaweed.',
      ],
      steps: [
        LearningStep(
          title: 'Build living soil first',
          detail:
              'Top-dress beds with 2 inches of finished compost before planting to boost beneficial microbes.',
        ),
        LearningStep(
          title: 'Use companion planting',
          detail:
              'Cluster aromatic herbs and flowering marigolds around fruiting crops to confuse pests and invite pollinators.',
        ),
        LearningStep(
          title: 'Inspect leaves weekly',
          detail:
              'Catch aphids early by checking leaf undersides and rinsing gently with soapy water or neem oil.',
        ),
      ],
      proTip:
          'Harvest leafy greens in the cool morning for crisper texture and longer kitchen freshness.',
    ),
    LearningTopic(
      id: 'topic-rooftop-herbs',
      category: LearningCategory.organic,
      title: 'Urban Rooftop Herb & Salad Gardens',
      summary: 'Maximize sunny terraces with deep organic containers.',
      overview:
          'Rooftops get generous sunshine and breeze, making them ideal for Mediterranean herbs, cherry tomatoes, and cut-and-come-again salad bowls.',
      imageAsset: AppAssets.gardenRooftop,
      durationLabel: '6 min read',
      difficulty: 'Intermediate',
      authorName: 'Daniel Cho',
      takeaways: [
        'Group thirsty herbs separately from drought-loving rosemary and thyme.',
        'Use mulch over container soil to prevent fast wind evaporation.',
        'Pinch growing tips regularly to encourage lush, bushy growth.',
      ],
      steps: [
        LearningStep(
          title: 'Match container depth to roots',
          detail:
              'Give basil and coriander at least 8 inches of soil; cherry tomatoes thrive in 14+ inch pots.',
        ),
        LearningStep(
          title: 'Buffer intense midday wind',
          detail:
              'Position taller planters along the sunny edge to shelter delicate leafy seedlings behind them.',
        ),
      ],
      proTip:
          'Terracotta breathes well for herbs that prefer slightly drier roots between waterings.',
    ),

    // Composting
    LearningTopic(
      id: 'topic-home-composting',
      category: LearningCategory.composting,
      title: 'Beginner Guide to Home Composting',
      summary: 'Master the green-to-brown balance for odor-free dark compost.',
      overview:
          'Composting transforms everyday vegetable peels, coffee grounds, and dry leaves into crumbly black gold that dramatically enriches your garden soil.',
      imageAsset: AppAssets.gardenComposting,
      durationLabel: '5 min read',
      difficulty: 'Beginner',
      authorName: 'Arjun Patel',
      takeaways: [
        'Balance 1 part wet "greens" with 2–3 parts dry "browns".',
        'Keep the pile as damp as a wrung-out sponge and aerate weekly.',
        'Avoid meat, dairy, and oily scraps in home bins.',
      ],
      steps: [
        LearningStep(
          title: 'Layer browns on the bottom',
          detail:
              'Start with twigs, dry leaves, or shredded cardboard for natural airflow and drainage.',
        ),
        LearningStep(
          title: 'Add kitchen greens in thin layers',
          detail:
              'Cover fruit and vegetable scraps immediately with dry leaves to prevent odors and fruit flies.',
        ),
        LearningStep(
          title: 'Turn and harvest',
          detail:
              'Turn every 7–10 days to add oxygen; dark, earthy-smelling compost is ready in 8–12 weeks.',
        ),
      ],
      proTip:
          'If your bin smells sour, add extra shredded cardboard or dry leaves and stir well.',
    ),
    LearningTopic(
      id: 'topic-compost-soil',
      category: LearningCategory.composting,
      title: 'Using Finished Compost in Garden Beds',
      summary: 'How much compost to apply, when to mulch, and potting mixes.',
      overview:
          'Once cured, compost acts as a gentle slow-release fertilizer, water sponge, and microbial booster across vegetable beds and potted ornamentals.',
      imageAsset: AppAssets.gardenPlanting,
      durationLabel: '4 min read',
      difficulty: 'Beginner',
      authorName: 'Arjun Patel',
      takeaways: [
        'Spread a 1-inch top-dressing around established plants instead of digging deep.',
        'Mix 25–30% compost into refreshed potting soil for containers.',
        'Sift chunky bits back into your active pile for another cycle.',
      ],
      steps: [
        LearningStep(
          title: 'Check readiness',
          detail:
              'Finished compost looks dark brown, crumbles cleanly, and no longer shows recognizable scraps.',
        ),
        LearningStep(
          title: 'Top-dress before watering',
          detail:
              'Apply around the base of plants and water gently so nutrients soak straight into the root zone.',
        ),
      ],
      proTip:
          'Never pile compost directly against wooden stems — leave a tiny breathing collar around the trunk.',
    ),

    // Plant Care
    LearningTopic(
      id: 'topic-indoor-care',
      category: LearningCategory.plantCare,
      title: 'Caring for Indoor Foliage & Ferns',
      summary: 'Decode leaf signals, humidity needs, and gentle repotting.',
      overview:
          'Houseplants and conservatory ferns thrive when you match their native light and moisture rhythm instead of watering on a rigid calendar.',
      imageAsset: AppAssets.gardenBotanical,
      durationLabel: '6 min read',
      difficulty: 'Beginner',
      authorName: 'Elena Brooks',
      takeaways: [
        'Check the top 2 inches of soil with your finger before watering.',
        'Wipe dusty leaves monthly with a damp cloth to boost photosynthesis.',
        'Repot only when roots circle tightly or exit drainage holes.',
      ],
      steps: [
        LearningStep(
          title: 'Match plant to window light',
          detail:
              'Place bright-indirect lovers like monstera slightly back from harsh noon glass; keep ferns shaded.',
        ),
        LearningStep(
          title: 'Boost ambient humidity',
          detail:
              'Group leafy plants together on pebble trays to create a calm, moisture-rich microclimate.',
        ),
        LearningStep(
          title: 'Step up pot size gently',
          detail:
              'Choose a pot just 1–2 inches wider so excess wet soil does not suffocate roots.',
        ),
      ],
      proTip:
          'Yellowing lower leaves with soggy soil usually mean overwatering rather than thirst.',
    ),
    LearningTopic(
      id: 'topic-pruning-basics',
      category: LearningCategory.plantCare,
      title: 'Seasonal Pruning & Deadheading',
      summary: 'Encourage fuller blooms and stronger stems with clean cuts.',
      overview:
          'Light, regular pruning redirects a plant’s energy into healthy new shoots and longer flower displays rather than tired spent foliage.',
      imageAsset: AppAssets.gardenFlowers,
      durationLabel: '5 min read',
      difficulty: 'Intermediate',
      authorName: 'Clara Rivera',
      takeaways: [
        'Always cut just above an outward-facing leaf node at a slight angle.',
        'Remove spent blossoms to trigger continuous flowering.',
        'Avoid heavy pruning right before extreme summer heat.',
      ],
      steps: [
        LearningStep(
          title: 'Clear damaged growth first',
          detail:
              'Snip away any yellowing, broken, or crossing stems to open airflow through the center.',
        ),
        LearningStep(
          title: 'Pinch herbs from the top',
          detail:
              'Cut above a pair of side shoots on basil and mint so two new branches grow in its place.',
        ),
      ],
      proTip:
          'Compost clean pruned stems immediately, but discard diseased leaves separately.',
    ),

    // Water Management
    LearningTopic(
      id: 'topic-smart-watering',
      category: LearningCategory.waterManagement,
      title: 'Smart Morning Watering Habits',
      summary: 'Water deeply at the right hour to cut evaporation loss.',
      overview:
          'Timing and technique matter more than volume. Deep morning watering strengthens roots and prevents fungal leaf issues while conserving precious water.',
      imageAsset: AppAssets.gardenWatering,
      durationLabel: '5 min read',
      difficulty: 'Beginner',
      authorName: 'Daniel Cho',
      takeaways: [
        'Water between 6:00 AM and 8:00 AM before temperatures rise.',
        'Direct water to the soil line, keeping leaves dry.',
        'Deep, infrequent soakings train roots to grow deeper and tougher.',
      ],
      steps: [
        LearningStep(
          title: 'Test soil moisture first',
          detail:
              'Press a finger into the root zone; skip watering if soil still feels cool and damp underneath.',
        ),
        LearningStep(
          title: 'Soak slowly in two passes',
          detail:
              'Water once to soften dry soil, wait two minutes, then soak again so water absorbs deeply.',
        ),
      ],
      proTip:
          'Use a narrow-spout watering can or drip line to avoid splashing soil-borne spores onto lower leaves.',
    ),
    LearningTopic(
      id: 'topic-rainwater-mulch',
      category: LearningCategory.waterManagement,
      title: 'Mulching & Rainwater Harvesting',
      summary: 'Lock moisture into garden beds and reuse natural rainfall.',
      overview:
          'Covering bare soil with organic mulch slashes evaporation by up to half, while simple rainwater barrels supply soft, chlorine-free irrigation.',
      imageAsset: AppAssets.gardenCommunity,
      durationLabel: '6 min read',
      difficulty: 'Intermediate',
      authorName: 'Maya Lin',
      takeaways: [
        'Keep a 2–3 inch layer of straw, dry leaves, or bark mulch over soil.',
        'Screen rainwater barrel tops to keep leaves and mosquitoes out.',
        'Mulch moderates root temperature during hot afternoons.',
      ],
      steps: [
        LearningStep(
          title: 'Spread organic mulch evenly',
          detail:
              'Apply after watering so the mulch traps existing moisture directly beneath the surface.',
        ),
        LearningStep(
          title: 'Capture roof runoff safely',
          detail:
              'Position a covered food-grade barrel beneath a downspout with an overflow hose directed to trees.',
        ),
      ],
      proTip:
          'Rainwater is naturally slightly acidic and free of municipal chloramines — seedlings love it.',
    ),

    // Sustainable Gardening
    LearningTopic(
      id: 'topic-pollinator-garden',
      category: LearningCategory.sustainable,
      title: 'Building a Pollinator-Friendly Garden',
      summary: 'Welcome bees and butterflies with native blooming borders.',
      overview:
          'Even a narrow flower strip or cluster of blooming pots provides vital nectar corridors for neighborhood bees, hoverflies, and butterflies.',
      imageAsset: AppAssets.gardenFlowers,
      durationLabel: '5 min read',
      difficulty: 'Beginner',
      authorName: 'Clara Rivera',
      takeaways: [
        'Plant clusters of lavender, marigolds, and native herbs rather than single stems.',
        'Aim for continuous blooms across multiple seasons.',
        'Leave a shallow dish with pebbles and clean water for thirsty bees.',
      ],
      steps: [
        LearningStep(
          title: 'Select native nectar plants',
          detail:
              'Choose single-petal flowers whose pollen is easy for bees and butterflies to reach.',
        ),
        LearningStep(
          title: 'Skip synthetic sprays',
          detail:
              'Healthy pollinator gardens naturally attract ladybugs and birds that keep pests in balance.',
        ),
      ],
      proTip:
          'Keep a small quiet corner with dry twigs or bare soil for solitary native nesting bees.',
    ),
    LearningTopic(
      id: 'topic-community-stewardship',
      category: LearningCategory.sustainable,
      title: 'Low-Waste Community Gardening',
      summary: 'Share tools, swap seeds, and collaborate across plots.',
      overview:
          'Sustainable gardening shines brightest when neighbors share resources — reducing plastic waste, duplicate tools, and unused seeds.',
      imageAsset: AppAssets.communityActivity,
      durationLabel: '4 min read',
      difficulty: 'All levels',
      authorName: 'Nadia Hassan',
      takeaways: [
        'Reuse glass jars and cardboard tubes as biodegradable seed starters.',
        'Host seasonal seed swaps instead of buying fresh packets every month.',
        'Pool compost, mulch, and shared watering cans across nearby plots.',
      ],
      steps: [
        LearningStep(
          title: 'Start a shared seed box',
          detail:
              'Collect dry, labeled envelopes of extra herbs and heirloom vegetable seeds from your harvest.',
        ),
        LearningStep(
          title: 'Organize weekend care shifts',
          detail:
              'Rotating watering and mulching duties keeps gardens lush even when neighbors travel.',
        ),
      ],
      proTip:
          'Save dry paper bags from grocery trips to line compost caddies and collect autumn leaves.',
    ),
  ];

  static LearningTopic? findById(String id) {
    for (final topic in topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }

  static int countForCategory(LearningCategory category) =>
      topics.where((t) => t.category == category).length;
}
