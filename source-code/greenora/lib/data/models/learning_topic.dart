import 'package:material_ui/material_ui.dart';

/// Six core curriculum categories in the Greenora Learning Hub.
enum LearningCategory {
  beginner(
    'Beginner Gardening',
    'Start small with soil, sunlight, and easy-to-grow plants.',
    Icons.spa_outlined,
  ),
  organic(
    'Organic Gardening',
    'Grow chemical-free vegetables and herbs using natural methods.',
    Icons.eco_outlined,
  ),
  composting(
    'Composting',
    'Turn kitchen scraps and yard waste into nutrient-rich soil.',
    Icons.compost_rounded,
  ),
  plantCare(
    'Plant Care',
    'Understand pruning, repotting, light, and healthy foliage.',
    Icons.local_florist_outlined,
  ),
  waterManagement(
    'Water Management',
    'Keep beds thriving while saving water with smart irrigation.',
    Icons.water_drop_outlined,
  ),
  sustainable(
    'Sustainable Gardening',
    'Build pollinator habitats and low-waste green ecosystems.',
    Icons.public_rounded,
  );

  const LearningCategory(this.title, this.description, this.icon);

  final String title;
  final String description;
  final IconData icon;
}

/// Visual metadata card for a [LearningCategory].
final class LearningCategoryMeta {
  const LearningCategoryMeta({
    required this.category,
    required this.imageAsset,
  });

  final LearningCategory category;
  final String imageAsset;
}

/// Individual step inside a [LearningTopic] guide.
final class LearningStep {
  const LearningStep({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

/// Immutable guide / lesson displayed as a learning card and detail page.
final class LearningTopic {
  const LearningTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.overview,
    required this.imageAsset,
    required this.durationLabel,
    required this.difficulty,
    required this.authorName,
    required this.takeaways,
    required this.steps,
    required this.proTip,
  });

  final String id;
  final LearningCategory category;
  final String title;
  final String summary;
  final String overview;
  final String imageAsset;
  final String durationLabel;
  final String difficulty;
  final String authorName;
  final List<String> takeaways;
  final List<LearningStep> steps;
  final String proTip;
}
