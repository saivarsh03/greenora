import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/features/explore/providers/map_providers.dart';
import 'package:greenora/features/explore/screens/garden_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_map_services.dart';

void main() {
  Widget buildScreen({String gardenId = 'garden-oakridge'}) {
    return ProviderScope(
      overrides: [
        mapTileProviderProvider.overrideWithValue(FakeTileProvider()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: GardenDetailScreen(gardenId: gardenId),
      ),
    );
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      target,
      260,
      scrollable: scrollable,
      maxScrolls: 20,
    );
    await tester.pumpAndSettle();
  }

  group('GardenDetailScreen', () {
    testWidgets(
      'displays cover, gallery, facilities, activities, members, and map',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        expect(find.text('Oakridge Organic Harvest Beds'), findsOneWidget);
        expect(find.text('214'), findsOneWidget);

        for (final heading in [
          'About this garden',
          'Image Gallery',
          'Garden Facilities',
          'Available Activities',
          'Community Members',
          'Location & Map',
          'Get Directions',
        ]) {
          await scrollTo(tester, find.text(heading));
          expect(find.text(heading), findsOneWidget);
        }

        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.text('Sample location'), findsOneWidget);
        expect(find.text('Raised Beds'), findsOneWidget);
        expect(find.text('Organic Harvest Mornings'), findsOneWidget);
      },
    );

    testWidgets('supports Join Garden and Leave Garden confirmation flow', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Join Garden'));
      await tester.pumpAndSettle();
      expect(find.text('Leave Garden'), findsOneWidget);
      expect(find.text('215'), findsOneWidget);

      await tester.tap(find.text('Leave Garden'));
      await tester.pumpAndSettle();
      expect(find.text('Leave garden?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Leave'));
      await tester.pumpAndSettle();
      expect(find.text('Join Garden'), findsOneWidget);
      expect(find.text('214'), findsOneWidget);
    });

    testWidgets('opens directions sheet and members sheet cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Get Directions'));
      await tester.tap(find.text('Get Directions'));
      await tester.pumpAndSettle();
      expect(find.text('Copy Maps Link'), findsOneWidget);
      await tester.tap(find.text('Copy Maps Link'));
      await tester.pumpAndSettle();

      final seeAll = find.text('See all');
      await tester.scrollUntilVisible(
        seeAll,
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(seeAll);
      await tester.pumpAndSettle();
      expect(find.text('Community Members (214)'), findsOneWidget);
      expect(find.text('Maya Lin'), findsOneWidget);
    });

    testWidgets('shows friendly fallback for unknown garden id', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen(gardenId: 'non-existent'));
      await tester.pumpAndSettle();
      expect(find.text('Garden not found'), findsOneWidget);
      expect(find.text('Back to Explore'), findsOneWidget);
    });
  });
}
