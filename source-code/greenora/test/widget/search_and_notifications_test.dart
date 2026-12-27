import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/features/notifications/providers/notification_providers.dart';
import 'package:greenora/features/notifications/screens/notifications_screen.dart';
import 'package:greenora/features/search/providers/search_providers.dart';
import 'package:greenora/features/search/screens/unified_search_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('UnifiedSearchScreen', () {
    testWidgets('searches gardens, learning topics, and community posts together', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const UnifiedSearchScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Suggestions appear before typing
      expect(find.text('Popular Topics'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'compost');
      await tester.pumpAndSettle();

      expect(find.text('Gardens'), findsOneWidget);
      expect(find.text('GreenLoop Compost Exchange'), findsOneWidget);
      expect(find.text('Gardening Topics'), findsOneWidget);
      expect(find.text('Beginner Guide to Home Composting'), findsOneWidget);

      final postsHeader = find.text('Community Posts');
      await tester.scrollUntilVisible(
        postsHeader,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(postsHeader, findsOneWidget);

      // Filter by Topics only
      await tester.scrollUntilVisible(
        find.widgetWithText(FilterChip, 'Topics (2)'),
        -240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Topics (2)'));
      await tester.pumpAndSettle();
      expect(find.text('GreenLoop Compost Exchange'), findsNothing);
      expect(find.text('Beginner Guide to Home Composting'), findsOneWidget);
    });

    testWidgets('shows empty state when nothing matches and clears search', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const UnifiedSearchScreen(initialQuery: 'zzzzzz'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No results for "zzzzzz"'), findsOneWidget);
      await tester.tap(find.text('Clear search').first);
      await tester.pumpAndSettle();
      expect(find.text('Popular Topics'), findsOneWidget);
    });

    test('persists recent searches locally with SharedPreferences', () async {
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
      c1.read(recentSearchesProvider.notifier).record('compost');
      c1.read(recentSearchesProvider.notifier).record('lavender');
      await Future<void>.delayed(Duration.zero);

      final c2 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c2.dispose);
      expect(c2.read(recentSearchesProvider), ['lavender', 'compost']);
    });
  });

  group('NotificationsScreen', () {
    testWidgets('displays categories, toggles read/unread, and marks all read', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Unread (6)'), findsOneWidget);
      expect(find.text('Morning Watering Reminder'), findsOneWidget);

      // Mark first notification read
      await tester.tap(find.text('Mark read').first);
      await tester.pumpAndSettle();
      expect(find.text('Unread (5)'), findsOneWidget);
      expect(find.text('Mark unread'), findsOneWidget);

      // Filter by Reminders
      await tester.tap(find.widgetWithText(FilterChip, 'Reminders'));
      await tester.pumpAndSettle();
      expect(find.text('Morning Watering Reminder'), findsOneWidget);
      expect(find.text('Fresh Compost Ready for Pickup'), findsNothing);

      // Mark all read
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('Unread (0)'), findsOneWidget);
    });

    test('persists read, unread, and dismissed status across restarts', () async {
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
      c1
          .read(readNotificationsProvider.notifier)
          .markRead('notif-watering-reminder');
      c1
          .read(dismissedNotificationsProvider.notifier)
          .dismiss('notif-volunteer-kits');
      await Future<void>.delayed(Duration.zero);

      final c2 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c2.dispose);
      expect(
        c2.read(readNotificationsProvider),
        contains('notif-watering-reminder'),
      );
      expect(
        c2.read(dismissedNotificationsProvider),
        contains('notif-volunteer-kits'),
      );
      expect(c2.read(unreadNotificationCountProvider), 4);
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
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
    });
  });
}
