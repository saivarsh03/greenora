import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Finder navTab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  group('Bottom NavigationBar (5 tabs)', () {
    testWidgets('renders all five tabs and switches screens with selected icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: GreenoraApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Home tab is selected initially.
      expect(navTab('Home'), findsOneWidget);
      expect(navTab('Explore'), findsOneWidget);
      expect(navTab('Community'), findsOneWidget);
      expect(navTab('Learn'), findsOneWidget);
      expect(navTab('Profile'), findsOneWidget);

      expect(find.text('Make today a little greener'), findsOneWidget);
      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);

      // Tap Explore
      await tester.tap(navTab('Explore'));
      await tester.pumpAndSettle();
      expect(
        find.text('Discover sustainable swaps and local eco hubs'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.explore_rounded), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);

      // Tap Community
      await tester.tap(navTab('Community'));
      await tester.pumpAndSettle();
      expect(
        find.text('Stories, swaps, and local green initiatives'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.groups_rounded), findsOneWidget);

      // Tap Learn
      await tester.tap(navTab('Learn'));
      await tester.pumpAndSettle();
      expect(
        find.text('Practical guides for everyday sustainable living'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.menu_book_rounded),
        ),
        findsOneWidget,
      );

      // Tap Profile
      await tester.tap(navTab('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Greenora Member'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.person_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('preserves tab UI state when switching between tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: GreenoraApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Select "Nurseries" filter on Explore.
      await tester.tap(navTab('Explore'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Nurseries'));
      await tester.pumpAndSettle();
      expect(find.text('Fernwood Plant Nursery'), findsOneWidget);
      expect(find.text('Oakridge Organic Harvest Beds'), findsNothing);

      // Like first post on Community.
      await tester.tap(navTab('Community'));
      await tester.pumpAndSettle();
      final likeBtn = find.text('Like').first;
      final communityScroll = find.descendant(
        of: find.byType(Scaffold).last,
        matching: find.byType(Scrollable),
      ).first;
      await tester.scrollUntilVisible(
        likeBtn,
        240,
        scrollable: communityScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(likeBtn);
      await tester.pumpAndSettle();
      expect(find.text('Liked'), findsOneWidget);

      // Bookmark first guide on Learn.
      await tester.tap(navTab('Learn'));
      await tester.pumpAndSettle();
      final learnScroll = find
          .descendant(
            of: find.byType(Scaffold).last,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Starting Your First Raised Bed'),
        320,
        scrollable: learnScroll,
        maxScrolls: 30,
      );
      await tester.pumpAndSettle();
      final bookmarkBtn = find.byTooltip('Bookmark guide').first;
      await tester.ensureVisible(bookmarkBtn);
      await tester.pumpAndSettle();
      await tester.tap(bookmarkBtn);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);

      // Switch to Profile, then back to each tab and confirm state persisted.
      await tester.tap(navTab('Profile'));
      await tester.pumpAndSettle();

      await tester.tap(navTab('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Fernwood Plant Nursery'), findsOneWidget);
      expect(find.text('Oakridge Organic Harvest Beds'), findsNothing);

      await tester.tap(navTab('Community'));
      await tester.pumpAndSettle();
      expect(find.text('Liked'), findsOneWidget);

      await tester.tap(navTab('Learn'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    });

    testWidgets('renders cleanly at 360px phone width in dark mode', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              return MaterialApp.router(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: ThemeMode.dark,
                routerConfig: ref.watch(appRouterProvider),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final tab in ['Explore', 'Community', 'Learn', 'Profile', 'Home']) {
        await tester.tap(navTab(tab));
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);
      }
    });
  });
}
