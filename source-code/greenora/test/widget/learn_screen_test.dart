import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/router/app_router.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/features/learn/providers/learn_providers.dart';
import 'package:material_ui/material_ui.dart';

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

  group('Learning Hub screen', () {
    testWidgets('displays all 6 categories and learning progress card', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
      await tester.pumpAndSettle();
      await openLearn(tester);

      expect(find.text('Your Learning Progress'), findsOneWidget);
      expect(find.text('0/12 done'), findsOneWidget);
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

      // Search with unmatched query
      await scrollLearnTo(tester, find.byType(TextField), delta: -260);
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pumpAndSettle();
      await scrollLearnTo(tester, find.text('No guides match your filter'));
      expect(find.text('No guides match your filter'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('All Guides'), findsOneWidget);
    });

    testWidgets('opens Topic Details, completes guide, and updates progress', (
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
      await scrollLearnTo(tester, find.text('Step-by-Step Guide'));
      expect(find.text('Step-by-Step Guide'), findsOneWidget);
      await scrollLearnTo(tester, find.text('Gardener’s Pro Tip'));
      expect(find.text('Gardener’s Pro Tip'), findsOneWidget);

      await tester.tap(find.text('Mark as Completed'));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await scrollLearnTo(
        tester,
        find.text('1/12 done'),
        delta: -260,
      );
      expect(find.text('1/12 done'), findsOneWidget);
    });

    testWidgets('persists bookmarks and completions across container restarts', (
      tester,
    ) async {
      final storage = InMemoryStorageService();
      final container1 = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container1.dispose);

      container1
          .read(bookmarkedTopicsProvider.notifier)
          .toggle('topic-home-composting');
      container1
          .read(completedTopicsProvider.notifier)
          .toggle('topic-home-composting');

      final container2 = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container2.dispose);

      expect(
        container2.read(bookmarkedTopicsProvider),
        contains('topic-home-composting'),
      );
      expect(
        container2.read(completedTopicsProvider),
        contains('topic-home-composting'),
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
        expect(find.text('Browse Categories'), findsOneWidget);
      }
    });
  });
}
