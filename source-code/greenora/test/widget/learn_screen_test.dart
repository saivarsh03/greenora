import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/features/learn/providers/learn_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> openLearn(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Learn'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollLearnTo(
    WidgetTester tester,
    Finder target, {
    double delta = 260,
  }) async {
    final list = find
        .descendant(
          of: find.byType(Scaffold).last,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(target, delta, scrollable: list);
    await tester.pumpAndSettle();
  }

  group('Learning Hub & Progress Tracking', () {
    testWidgets('displays all 6 categories and 0% progress ring initially', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openLearn(tester);

      expect(find.text('Your Learning Progress'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0/12 done • 0 steps checked'), findsOneWidget);
      expect(find.text('Browse Categories'), findsOneWidget);

      for (final category in [
        'Beginner Gardening',
        'Organic Gardening',
        'Composting',
        'Plant Care',
        'Water Management',
        'Sustainable Gardening',
      ]) {
        await scrollLearnTo(tester, find.text(category).first);
        expect(find.text(category), findsWidgets);
      }
    });

    testWidgets('tracks individual lesson steps and auto-completes topic', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openLearn(tester);

      final topic = find.text('Starting Your First Raised Bed');
      await scrollLearnTo(tester, topic);
      await tester.tap(topic);
      await tester.pumpAndSettle();

      await scrollLearnTo(tester, find.text('Step-by-Step Guide'));
      expect(find.text('0/3 steps • 0%'), findsOneWidget);

      // Tap step 1
      await scrollLearnTo(tester, find.text('Choose the right location'));
      await tester.tap(find.text('Choose the right location'));
      await tester.pumpAndSettle();
      expect(find.text('1/3 steps • 33%'), findsOneWidget);

      // Go back and verify in-progress badge on topic card & step count on hub
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await scrollLearnTo(
        tester,
        find.text('0/12 done • 1 steps checked'),
        delta: -260,
      );
      expect(find.text('0/12 done • 1 steps checked'), findsOneWidget);
      await scrollLearnTo(tester, find.text('1/3 steps'));
      expect(find.text('1/3 steps'), findsOneWidget);

      // Reopen lesson and complete remaining 2 steps
      await tester.tap(find.text('Starting Your First Raised Bed'));
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('Prepare well-draining soil'));
      await tester.tap(find.text('Prepare well-draining soil'));
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('Plant at proper spacing'));
      await tester.tap(find.text('Plant at proper spacing'));
      await tester.pumpAndSettle();

      expect(find.text('3/3 steps • 100%'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('8%'), delta: -260);
      expect(find.text('8%'), findsOneWidget);
      expect(find.text('1/12 done • 3 steps checked'), findsOneWidget);
    });

    testWidgets('opens Topic Details and uses Mark as Completed button', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openLearn(tester);

      final topic = find.text('Starting Your First Raised Bed');
      await scrollLearnTo(tester, topic);
      await tester.tap(topic);
      await tester.pumpAndSettle();

      expect(find.text('Key Takeaways'), findsOneWidget);
      await scrollLearnTo(tester, find.text('Gardener’s Pro Tip'));
      expect(find.text('Gardener’s Pro Tip'), findsOneWidget);

      await tester.tap(find.text('Mark as Completed'));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('8%'), delta: -260);
      expect(find.text('8%'), findsOneWidget);
    });

    testWidgets('filters by category card and search bar', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openLearn(tester);

      final composting = find.text('Composting').first;
      await scrollLearnTo(tester, composting);
      await tester.tap(composting);
      await tester.pumpAndSettle();

      await scrollLearnTo(tester, find.text('Beginner Guide to Home Composting'));
      expect(find.text('Beginner Guide to Home Composting'), findsOneWidget);

      await scrollLearnTo(tester, find.byType(TextField), delta: -260);
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('No guides match your filter'));
      expect(find.text('No guides match your filter'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('All Guides'), findsOneWidget);
    });

    test('persists bookmarks, topics, and steps with SharedPreferences', () async {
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
          .read(bookmarkedTopicsProvider.notifier)
          .toggle('topic-home-composting');
      c1
          .read(completedStepsProvider.notifier)
          .toggleStep(
            topicId: 'topic-home-composting',
            stepIndex: 0,
            totalSteps: 3,
          );
      c1
          .read(completedStepsProvider.notifier)
          .markAll('topic-first-bed', 3);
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
        c2.read(bookmarkedTopicsProvider),
        contains('topic-home-composting'),
      );
      expect(c2.read(completedStepsProvider)['topic-home-composting'], {0});
      expect(c2.read(completedTopicsProvider), contains('topic-first-bed'));
      expect(c2.read(learningProgressProvider).completedTopics, 1);
      expect(c2.read(learningProgressProvider).completedSteps, 4);
      expect(c2.read(learningProgressProvider).percentage, 8);
    });

    test('recovers cleanly from corrupted step-progress JSON', () async {
      final storage = InMemoryStorageService();
      await storage.setString(AppConstants.keyLearnCompletedSteps, '{oops');
      await storage.setString(AppConstants.keyLearnCompletedIds, 'invalid');

      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      expect(container.read(completedStepsProvider), isEmpty);
      expect(container.read(completedTopicsProvider), isEmpty);
      expect(container.read(learningProgressProvider).percentage, 0);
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
        await openLearn(tester);
        expect(find.text('Your Learning Progress'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
      }
    });
  });
}
