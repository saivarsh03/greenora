import 'package:material_ui/material_ui.dart';

/// Immutable recurring gardening task trackable on My Progress dashboard.
final class GardeningTask {
  const GardeningTask({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.co2ImpactKg,
  });

  final String id;
  final String title;
  final String category;
  final IconData icon;
  final double co2ImpactKg;
}

/// Curated offline list of everyday eco-gardening tasks.
final class GardeningTasksSeedData {
  const GardeningTasksSeedData._();

  static const List<GardeningTask> all = [
    GardeningTask(
      id: 'task-water-herbs',
      title: 'Water morning herbs & seedlings',
      category: 'Watering',
      icon: Icons.water_drop_outlined,
      co2ImpactKg: 0.4,
    ),
    GardeningTask(
      id: 'task-turn-compost',
      title: 'Turn compost bin & add dry leaves',
      category: 'Composting',
      icon: Icons.compost_rounded,
      co2ImpactKg: 1.2,
    ),
    GardeningTask(
      id: 'task-check-moisture',
      title: 'Check raised bed soil moisture',
      category: 'Plant Care',
      icon: Icons.thermostat_outlined,
      co2ImpactKg: 0.3,
    ),
    GardeningTask(
      id: 'task-add-mulch',
      title: 'Refresh organic mulch around beds',
      category: 'Water Saving',
      icon: Icons.layers_outlined,
      co2ImpactKg: 0.9,
    ),
    GardeningTask(
      id: 'task-harvest-greens',
      title: 'Harvest ripe herbs or greens',
      category: 'Organic Harvest',
      icon: Icons.eco_outlined,
      co2ImpactKg: 1.5,
    ),
    GardeningTask(
      id: 'task-log-community',
      title: 'Inspect leaves for natural pests',
      category: 'Organic Care',
      icon: Icons.bug_report_outlined,
      co2ImpactKg: 0.5,
    ),
  ];
}

/// Dynamic achievement badge computed from real Greenora user progress.
final class EcoAchievement {
  const EcoAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int current;
  final int target;

  bool get isUnlocked => current >= target;

  double get progress =>
      target == 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}
