import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/features/events/providers/events_providers.dart';
import 'package:greenora/features/events/screens/events_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildScreen({
    ThemeMode mode = ThemeMode.light,
    StorageService? storage,
  }) {
    return ProviderScope(
      overrides: [
        if (storage != null) storageServiceProvider.overrideWithValue(storage),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const EventsScreen(),
      ),
    );
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    double delta = 280,
  }) async {
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      target,
      delta,
      scrollable: list,
      maxScrolls: 30,
    );
    await tester.pumpAndSettle();
  }

  Finder segmented() => find.byWidgetPredicate((w) => w is SegmentedButton);

  group('EventsScreen Registration & Cancellation', () {
    testWidgets('displays both Upcoming and Completed event sections', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      expect(find.text('Activities & Events'), findsOneWidget);
      expect(find.text('Upcoming Events'), findsOneWidget);
      expect(find.text('Weekend Composting Workshop'), findsOneWidget);
      expect(find.text('Sat, Dec 26, 2026 • 9:00 AM – 11:00 AM'), findsOneWidget);

      await scrollTo(tester, find.text('Completed Events'));
      expect(find.text('Completed Events'), findsOneWidget);
      await scrollTo(tester, find.text('Corridor Tree Planting Drive'));
      expect(find.text('Corridor Tree Planting Drive'), findsOneWidget);
      expect(
        find.text('Planted 36 native saplings and spread 400 kg of mulch!'),
        findsOneWidget,
      );
    });

    testWidgets('switches between Upcoming and Completed segmented tabs', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      final completedSeg = find.descendant(
        of: segmented(),
        matching: find.text('Completed'),
      );
      await tester.ensureVisible(completedSeg);
      await tester.pumpAndSettle();
      await tester.tap(completedSeg);
      await tester.pumpAndSettle();
      expect(find.text('Completed Events'), findsOneWidget);
      expect(find.text('Upcoming Events'), findsNothing);
      expect(find.text('Corridor Tree Planting Drive'), findsOneWidget);

      final upcomingSeg = find.descendant(
        of: segmented(),
        matching: find.text('Upcoming'),
      );
      await tester.ensureVisible(upcomingSeg);
      await tester.pumpAndSettle();
      await tester.tap(upcomingSeg);
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Events'), findsOneWidget);
      expect(find.text('Completed Events'), findsNothing);
    });

    testWidgets(
      'registers event, views Registered tab, and cancels with confirmation',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        // Register for first upcoming event (18 going, 8 spots -> 19 going, 7 spots)
        final registerBtn = find.widgetWithText(FilledButton, 'Register').first;
        await scrollTo(tester, registerBtn);
        await tester.tap(registerBtn);
        await tester.pumpAndSettle();

        expect(find.text('Registered for Weekend Composting Workshop!'), findsOneWidget);
        expect(find.text('19 going • 7 spots left'), findsOneWidget);

        // Open My Registered Events via app bar icon button
        await tester.tap(find.byTooltip('My registered events'));
        await tester.pumpAndSettle();

        expect(find.text('My Registered Events'), findsOneWidget);
        expect(find.text('Weekend Composting Workshop'), findsOneWidget);
        expect(find.text('Winter Herb Seed Swap'), findsNothing);

        // Dismiss SnackBar so Cancel button is unobstructed in 800x600 test viewport.
        ScaffoldMessenger.of(
          tester.element(find.byType(Scaffold)),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        final cancelBtn = find.widgetWithText(OutlinedButton, 'Cancel');
        await scrollTo(tester, cancelBtn);
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();
        expect(find.text('Cancel registration?'), findsOneWidget);

        await tester.tap(find.text('Keep Spot'));
        await tester.pumpAndSettle();
        expect(find.text('Weekend Composting Workshop'), findsOneWidget);

        // Cancel -> Cancel Registration removes event and shows empty state
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(FilledButton, 'Cancel Registration'),
        );
        await tester.pumpAndSettle();

        expect(find.text('No registered events yet'), findsOneWidget);
        expect(
          find.text(
            'Registration cancelled for Weekend Composting Workshop',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('cancels registration from the event detail bottom sheet', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      final title = find.text('Weekend Composting Workshop');
      await scrollTo(tester, title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      final regSheetBtn = find.text('Register for Event');
      await tester.ensureVisible(regSheetBtn);
      await tester.pumpAndSettle();
      await tester.tap(regSheetBtn);
      await tester.pumpAndSettle();

      await scrollTo(tester, title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      final cancelSheetBtn = find.text('Cancel Registration');
      await tester.ensureVisible(cancelSheetBtn);
      await tester.pumpAndSettle();
      expect(cancelSheetBtn, findsOneWidget);

      await tester.tap(cancelSheetBtn);
      await tester.pumpAndSettle();
      expect(find.text('Cancel registration?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancel Registration'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Registration cancelled for Weekend Composting Workshop'),
        findsOneWidget,
      );
    });

    test('persists registrations & migrates legacy IDs with SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final c1 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c1.dispose);
      expect(
        c1
            .read(eventRegistrationsProvider.notifier)
            .register('evt-compost-workshop'),
        isTrue,
      );
      await Future<void>.delayed(Duration.zero);

      final c2 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c2.dispose);
      expect(c2.read(eventRsvpProvider), contains('evt-compost-workshop'));
      expect(
        c2.read(eventRegistrationsProvider)['evt-compost-workshop'],
        isNotNull,
      );

      c2.read(eventRegistrationsProvider.notifier).cancel('evt-compost-workshop');
      await Future<void>.delayed(Duration.zero);

      final c3 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c3.dispose);
      expect(c3.read(eventRsvpProvider), isEmpty);

      // Legacy migration test
      SharedPreferences.setMockInitialValues({
        AppConstants.keyEventsRsvpIds: '["evt-seed-swap"]',
      });
      final legacyPrefs = await SharedPreferences.getInstance();
      final c4 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(legacyPrefs),
          ),
        ],
      );
      addTearDown(c4.dispose);
      expect(c4.read(eventRsvpProvider), contains('evt-seed-swap'));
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
        await tester.pumpWidget(buildScreen(mode: config.mode));
        await tester.pumpAndSettle();
        expect(find.text('Activities & Events'), findsOneWidget);
        expect(find.text('Upcoming Events'), findsOneWidget);
      }
    });
  });
}
