import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/constants/app_assets.dart';
import 'package:greenora/core/widgets/eco_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('EcoImage', () {
    testWidgets('renders valid local bundled asset', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 240,
            height: 160,
            child: EcoImage(
              source: AppAssets.gardenVegetables,
              semanticLabel: 'Organic vegetables',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Image unavailable'), findsNothing);
    });

    testWidgets('renders icon fallback when source is empty', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 240,
            height: 160,
            child: EcoImage(
              source: '',
              fallbackIcon: Icons.local_florist_outlined,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.local_florist_outlined), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
    });

    testWidgets('renders fallback when asset path does not exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 240,
            height: 160,
            child: EcoImage(
              source: 'assets/images/does_not_exist.jpg',
              fallbackIcon: Icons.compost_rounded,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.compost_rounded), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
    });

    testWidgets('applies rounded clipping when borderRadius is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 200,
            height: 120,
            child: EcoImage(
              source: AppAssets.gardenFlowers,
              borderRadius: AppSpacing.borderRadiusLg,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ClipRRect), findsOneWidget);
    });
  });
}
