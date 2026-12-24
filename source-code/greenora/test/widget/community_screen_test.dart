import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/features/community/screens/community_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildScreen({ThemeMode mode = ThemeMode.light}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const CommunityScreen(),
      ),
    );
  }

  Future<void> scrollFeedTo(
    WidgetTester tester,
    Finder target, {
    double delta = 260,
  }) async {
    final feed = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(target, delta, scrollable: feed);
    await tester.pumpAndSettle();
  }

  group('CommunityScreen', () {
    testWidgets(
      'renders social feed with avatars, author names, dates, likes, and comments',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        expect(find.text('Community'), findsOneWidget);
        expect(find.text('Arjun Patel'), findsOneWidget);
        expect(find.text('2 hours ago • Dec 24'), findsOneWidget);
        expect(find.text('42 likes'), findsOneWidget);
        expect(find.text('2 comments'), findsOneWidget);
        expect(find.text('Like'), findsWidgets);
        expect(find.text('Comment'), findsWidgets);
        expect(find.text('Share'), findsWidgets);
      },
    );

    testWidgets('toggles like count and filters by Announcements & Saved', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Scroll to Like button on first post: 42 -> 43
      await scrollFeedTo(tester, find.text('Like').first);
      await tester.tap(find.text('Like').first);
      await tester.pumpAndSettle();
      expect(find.text('43 likes'), findsOneWidget);
      expect(find.text('Liked'), findsOneWidget);

      // Scroll back to top, bookmark first post, then check Saved filter
      await scrollFeedTo(
        tester,
        find.byTooltip('Bookmark post').first,
        delta: -260,
      );
      await tester.tap(find.byTooltip('Bookmark post').first);
      await tester.pumpAndSettle();

      final savedChip = find.widgetWithText(FilterChip, 'Saved');
      await scrollFeedTo(tester, savedChip, delta: -260);
      await tester.ensureVisible(savedChip);
      await tester.pumpAndSettle();
      await tester.tap(savedChip);
      await tester.pumpAndSettle();
      expect(find.text('Arjun Patel'), findsOneWidget);
      expect(find.text('Greenora Stewards'), findsNothing);

      // Filter by Announcements
      final annChip = find.widgetWithText(FilterChip, 'Announcements');
      await tester.ensureVisible(annChip);
      await tester.pumpAndSettle();
      await tester.tap(annChip);
      await tester.pumpAndSettle();
      expect(
        find.text('Updated Morning Watering & Compost Pickup Hours'),
        findsOneWidget,
      );
    });

    testWidgets('opens comments sheet and adds a new comment', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await scrollFeedTo(tester, find.text('Comment').first);
      await tester.tap(find.text('Comment').first);
      await tester.pumpAndSettle();
      expect(find.text('Comments (2)'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'Love seeing the neighborhood come together!',
      );
      await tester.tap(find.byTooltip('Send comment'));
      await tester.pumpAndSettle();

      expect(find.text('Comments (3)'), findsOneWidget);
      expect(
        find.text('Love seeing the neighborhood come together!'),
        findsOneWidget,
      );
    });

    testWidgets('publishes a new post from the compose sheet', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'What’s growing?'),
        'Harvested fresh mint from my windowsill pot today!',
      );
      final publishButton = find.text('Publish Post');
      await tester.ensureVisible(publishButton);
      await tester.pumpAndSettle();
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Harvested fresh mint from my windowsill pot today!'),
        findsOneWidget,
      );
      expect(find.text('Shared to the Greenora community!'), findsOneWidget);
    });

    testWidgets('renders cleanly on 360px phone dark mode', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildScreen(mode: ThemeMode.dark));
      await tester.pumpAndSettle();
      expect(find.text('Arjun Patel'), findsOneWidget);
    });
  });
}
