import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/features/events/providers/events_providers.dart';
import 'package:greenora/features/explore/providers/explore_providers.dart';
import 'package:greenora/features/learn/providers/learn_providers.dart';
import 'package:greenora/features/progress/providers/progress_providers.dart';
import 'package:greenora/features/progress/screens/my_progress_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildScreen({ThemeMode mode = ThemeMode.light}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const MyProgressScreen(),
      ),
    );
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    double delta = 280,
  }) async {
    await tester.scrollUntilVisible(
      target,
      delta,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await tester.pumpAndSettle();
  }

  group('MyProgressScreen', () {
    testWidgets(
      'displays overview ring, stat cards, charts, tasks, and achievements',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        expect(find.text('My Progress'), findsOneWidget);
        expect(find.text('Your Eco Journey'), findsOneWidget);
        expect(find.text('Joined Gardens'), findsWidgets);
        expect(find.text('Topics Completed'), findsOneWidget);
        expect(find.text('Registered Events'), findsOneWidget);
        expect(find.text('Gardening Tasks'), findsWidgets);

        for (final section in [
          'Weekly Green Activity',
          'Goal Progress Breakdown',
          'Turn compost bin & add dry leaves',
          'Joined Gardens (0)',
          'Completed Learning Topics (0)',
          'Registered Activities (0)',
          'Achievements',
          'First Garden',
          'Task Champion',
        ]) {
          await scrollTo(tester, find.text(section));
          expect(find.text(section), findsOneWidget);
        }
      },
    );

    testWidgets('checking gardening tasks updates progress & unlocks badge', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // 1 task starts checked; check 2 more to unlock Task Champion (3/3)
      final compost = find.text('Turn compost bin & add dry leaves');
      await scrollTo(tester, compost);
      await tester.tap(compost);
      await tester.pumpAndSettle();

      final moisture = find.text('Check raised bed soil moisture');
      await scrollTo(tester, moisture);
      await tester.tap(moisture);
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('1 unlocked'));
      expect(find.text('1 unlocked'), findsOneWidget);
    });

    test('computes live stats & persists completed tasks with SharedPreferences', () async {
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

      c1.read(joinedGardensProvider.notifier).toggle('garden-oakridge');
      c1.read(completedTopicsProvider.notifier).toggle('topic-first-bed');
      c1
          .read(eventRegistrationsProvider.notifier)
          .register('evt-compost-workshop');
      c1
          .read(completedGardeningTasksProvider.notifier)
          .toggle('task-turn-compost');
      c1
          .read(completedGardeningTasksProvider.notifier)
          .toggle('task-add-mulch');
      await Future<void>.delayed(Duration.zero);

      final snap = c1.read(myProgressProvider);
      expect(snap.joinedGardens, 1);
      expect(snap.completedTopics, 1);
      expect(snap.registeredActivities, 1);
      expect(snap.completedTasks, 3); // 1 starter + 2 toggled
      expect(snap.unlockedAchievements, greaterThanOrEqualTo(3));

      // Verify tasks persist across restart
      final c2 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c2.dispose);
      expect(
        c2.read(completedGardeningTasksProvider),
        containsAll(['task-water-herbs', 'task-turn-compost', 'task-add-mulch']),
      );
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
        expect(find.text('Your Eco Journey'), findsOneWidget);
        expect(find.text('Topics Completed'), findsOneWidget);
      }
    });
  });
}
