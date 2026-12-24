import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material 3 and forest/sage/cream/white palette', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.scaffoldBackgroundColor, AppColors.cream);
      expect(theme.colorScheme.surface, AppColors.white);
      expect(theme.cardTheme.color, AppColors.white);

      final eco = theme.extension<GreenoraColors>();
      expect(eco, isNotNull);
      expect(eco!.sageSurface, AppColors.secondaryContainerLight);
    });

    test('dark theme uses Material 3 deep forest and warm cream ink', () {
      final theme = AppTheme.dark;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.backgroundDark);
      expect(theme.colorScheme.surface, AppColors.surfaceDark);
      expect(theme.colorScheme.onSurface, AppColors.textPrimaryDark);

      final eco = theme.extension<GreenoraColors>();
      expect(eco, isNotNull);
      expect(eco!.cardBorder, AppColors.borderDark);
    });

    test('GreenoraColors lerps cleanly between light and dark', () {
      final mid = GreenoraColors.light.lerp(GreenoraColors.dark, 0.5);
      expect(
        mid.cardBorder,
        Color.lerp(AppColors.borderLight, AppColors.borderDark, 0.5),
      );
      expect(
        GreenoraColors.light.lerp(GreenoraColors.dark, 0),
        equals(GreenoraColors.light),
      );
    });

    test('rounded cards and pill buttons are configured consistently', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
        expect(cardShape.borderRadius, AppSpacing.borderRadiusLg);

        final filledShape = theme.filledButtonTheme.style!.shape!.resolve({});
        expect(filledShape, isA<RoundedRectangleBorder>());
        expect(
          (filledShape as RoundedRectangleBorder).borderRadius,
          AppSpacing.borderRadiusPill,
        );

        expect(theme.textTheme.displayLarge, isNotNull);
        expect(theme.textTheme.bodyMedium, isNotNull);
        expect(theme.textTheme.labelSmall, isNotNull);
      }
    });

    testWidgets('renders Material components cleanly in light and dark mode', (
      tester,
    ) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: Scaffold(
              body: Column(
                children: [
                  const Card(
                    child: Padding(
                      padding: AppSpacing.cardInsets,
                      child: Text('Eco Card'),
                    ),
                  ),
                  FilledButton(
                    onPressed: () {},
                    child: const Text('Shop Now'),
                  ),
                  const Chip(label: Text('Zero Waste')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Eco Card'), findsOneWidget);
        expect(find.text('Shop Now'), findsOneWidget);
        expect(find.text('Zero Waste'), findsOneWidget);
      }
    });
  });
}
