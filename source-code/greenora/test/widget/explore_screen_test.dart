import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/features/explore/providers/map_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_map_services.dart';

void main() {
  Future<void> openExplore(WidgetTester tester) async {
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
  }

  group('Explore Gardens screen', () {
    testWidgets('renders garden cards with metadata and View Details buttons', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openExplore(tester);

      expect(find.text('Explore Gardens'), findsOneWidget);
      expect(find.text('7 gardens'), findsOneWidget);
      expect(find.text('Fernwood Plant Nursery'), findsOneWidget);
      expect(find.text('Willow Park • 1.4 km'), findsOneWidget);
      expect(find.text('128 members'), findsOneWidget);
      expect(find.text('View Details'), findsWidgets);
    });

    testWidgets('supports search filtering, empty state, and clear search', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openExplore(tester);

      final search = find.byType(TextField);
      await tester.enterText(search, 'lavender');
      await tester.pumpAndSettle();

      expect(find.text('1 garden'), findsOneWidget);
      expect(find.text('Pollinator Lavender Meadow'), findsOneWidget);
      expect(find.text('Fernwood Plant Nursery'), findsNothing);

      await tester.enterText(search, 'zzzzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching gardens found'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('7 gardens'), findsOneWidget);
    });

    testWidgets('supports category filter chips and favorites toggle', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openExplore(tester);

      // Initially 1 garden favorited (Oakridge Organic Harvest Beds).
      expect(find.text('Favorites (1)'), findsOneWidget);

      // Favorite Fernwood Plant Nursery.
      await tester.tap(find.byTooltip('Favorite Fernwood Plant Nursery'));
      await tester.pumpAndSettle();
      expect(find.text('Favorites (2)'), findsOneWidget);

      // Filter by Favorites only.
      await tester.tap(find.widgetWithText(FilterChip, 'Favorites (2)'));
      await tester.pumpAndSettle();
      expect(find.text('2 gardens'), findsOneWidget);

      // Reset to All and filter by Composting.
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();
      final compostingChip = find.widgetWithText(FilterChip, 'Composting');
      await tester.ensureVisible(compostingChip);
      await tester.pumpAndSettle();
      await tester.tap(compostingChip);
      await tester.pumpAndSettle();
      expect(find.text('GreenLoop Compost Exchange'), findsOneWidget);
    });

    testWidgets('sorts gardens by Most Members', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openExplore(tester);

      await tester.tap(find.byTooltip('Sort gardens'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Most Members'));
      await tester.pumpAndSettle();

      // Meadowbrook Commons has the highest member count (256).
      expect(find.text('Meadowbrook Commons'), findsOneWidget);
      expect(find.text('256 members'), findsOneWidget);
    });

    testWidgets('opens Garden Details and allows joining garden', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mapTileProviderProvider.overrideWithValue(FakeTileProvider()),
          ],
          child: const GreenoraApp(),
        ),
      );
      await tester.pumpAndSettle();
      await openExplore(tester);

      final viewDetails = find.widgetWithText(FilledButton, 'View Details');
      await tester.ensureVisible(viewDetails.first);
      await tester.pumpAndSettle();
      await tester.tap(viewDetails.first);
      await tester.pumpAndSettle();

      final listView = find
          .descendant(
            of: find.byType(Scaffold).last,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('About this garden'),
        220,
        scrollable: listView,
      );
      await tester.pumpAndSettle();
      expect(find.text('About this garden'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Community Members'),
        220,
        scrollable: listView,
      );
      await tester.pumpAndSettle();
      expect(find.text('Community Members'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('128'),
        -220,
        scrollable: listView,
      );
      await tester.pumpAndSettle();
      expect(find.text('128'), findsOneWidget);

      await tester.tap(find.text('Join Garden'));
      await tester.pumpAndSettle();
      expect(find.text('Leave Garden'), findsOneWidget);
      expect(find.text('129'), findsOneWidget);
    });

    testWidgets('renders cleanly at 360px light and 1280px dark', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      for (final config in [
        (size: const Size(360, 740), mode: ThemeMode.light),
        (size: const Size(1280, 800), mode: ThemeMode.dark),
      ]) {
        tester.view.physicalSize = config.size;
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(config.size),
            child: Consumer(
              builder: (context, ref, _) {
                return MaterialApp.router(
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: config.mode,
                  routerConfig: ref.watch(appRouterProvider),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        await openExplore(tester);
        expect(find.text('Explore Gardens'), findsOneWidget);
        expect(find.text('7 gardens'), findsOneWidget);
      }
    });
  });
}
