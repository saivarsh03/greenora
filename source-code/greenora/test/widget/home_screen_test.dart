import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    double delta = 260,
  }) async {
    final verticalList = find
        .descendant(
          of: find.byType(Scaffold).first,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      target,
      delta,
      scrollable: verticalList,
      maxScrolls: 25,
    );
    await tester.pumpAndSettle();
  }

  group('HomeScreen dashboard', () {
    testWidgets('renders all core dashboard sections', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();

      expect(find.text('Greenora'), findsOneWidget);
      expect(find.text('Make today a little greener'), findsOneWidget);
      expect(
        find.text('Search gardens, events, announcements...'),
        findsOneWidget,
      );
      expect(
        find.text('Grow calm, green spaces right where you live'),
        findsOneWidget,
      );

      for (final label in [
        'Garden Statistics',
        'Active Gardens',
        'Quick Actions',
        'Log Care',
        'Featured Gardens',
        'Skyline Herb Terrace',
        'Upcoming Events',
        'Weekend Composting Workshop',
        'Recent Announcements',
        'Updated Morning Watering Hours',
      ]) {
        await scrollTo(tester, find.text(label));
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('search filters sections and shows empty state when unmatched', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'rooftop');
      await tester.pumpAndSettle();

      expect(find.text('Skyline Herb Terrace'), findsOneWidget);
      expect(find.text('Fernhaven Glasshouse'), findsNothing);

      await tester.enterText(searchField, 'zzzzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matches for "zzzzzz"'), findsOneWidget);

      await tester.tap(find.text('Clear search').first);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Garden Statistics'));
      expect(find.text('Garden Statistics'), findsOneWidget);
    });

    testWidgets('supports interactive RSVP toggle and quick action navigation', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Weekend Composting Workshop'));
      final rsvpButton = find.widgetWithText(OutlinedButton, 'RSVP').first;
      await tester.tap(rsvpButton);
      await tester.pumpAndSettle();

      expect(find.text('Going'), findsOneWidget);
      expect(
        find.text('RSVP confirmed for Weekend Composting Workshop'),
        findsOneWidget,
      );

      // Scroll back up to Quick Actions and navigate to Explore.
      final gardensAction = find.text('Gardens');
      await scrollTo(tester, gardensAction, delta: -260);
      await tester.tap(gardensAction);
      await tester.pumpAndSettle();
      expect(
        find.text('Discover sustainable swaps and local eco hubs'),
        findsOneWidget,
      );
    });

    testWidgets('renders cleanly on mobile 360px light mode', (tester) async {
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
                themeMode: ThemeMode.light,
                routerConfig: ref.watch(appRouterProvider),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Garden Statistics'));
      expect(find.text('Garden Statistics'), findsOneWidget);
      await scrollTo(tester, find.text('Featured Gardens'));
      expect(find.text('Featured Gardens'), findsOneWidget);
    });

    testWidgets('renders cleanly on desktop 1280px dark mode', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
      await scrollTo(tester, find.text('Garden Statistics'));
      expect(find.text('Garden Statistics'), findsOneWidget);
      await scrollTo(tester, find.text('Featured Gardens'));
      expect(find.text('Featured Gardens'), findsOneWidget);
    });
  });
}
