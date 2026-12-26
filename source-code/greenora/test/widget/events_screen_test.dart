import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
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

  group('EventsScreen', () {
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

      final segmented = find.byWidgetPredicate((w) => w is SegmentedButton);
      await tester.tap(
        find.descendant(
          of: segmented,
          matching: find.text('Completed'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Completed Events'), findsOneWidget);
      expect(find.text('Upcoming Events'), findsNothing);
      expect(find.text('Corridor Tree Planting Drive'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: segmented,
          matching: find.text('Upcoming'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Events'), findsOneWidget);
      expect(find.text('Completed Events'), findsNothing);
    });

    testWidgets('toggles RSVP on upcoming event and opens detail sheet', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      final rsvp = find.widgetWithText(FilledButton, 'RSVP').first;
      await scrollTo(tester, rsvp);
      await tester.tap(rsvp);
      await tester.pumpAndSettle();

      expect(find.text('Going'), findsOneWidget);
      expect(
        find.text('RSVP confirmed for Weekend Composting Workshop'),
        findsOneWidget,
      );

      // Scroll back up slightly and tap card to open event details bottom sheet
      final title = find.text('Weekend Composting Workshop');
      await scrollTo(tester, title, delta: -200);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(find.text('What to bring'), findsOneWidget);
      expect(find.text('Cancel RSVP'), findsOneWidget);
    });

    test('persists RSVP selections locally with SharedPreferences', () async {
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
        c1.read(eventRsvpProvider.notifier).toggle('evt-compost-workshop'),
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
