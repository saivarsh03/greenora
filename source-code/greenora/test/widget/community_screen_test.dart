import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/services/image_picker_service.dart';
import 'package:greenora/features/community/screens/community_screen.dart';
import 'package:material_ui/material_ui.dart';

final Uint8List _samplePng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

final class _FakeImagePickerService implements ImagePickerService {
  const _FakeImagePickerService(this.image);

  final PickedImageData? image;

  @override
  Future<PickedImageData?> pickFromGallery() async => image;

  @override
  Future<PickedImageData?> pickFromCamera() async => image;
}

void main() {
  Widget buildScreen({
    ThemeMode mode = ThemeMode.light,
    PickedImageData? pickedImage,
  }) {
    return ProviderScope(
      overrides: [
        imagePickerServiceProvider.overrideWithValue(
          _FakeImagePickerService(
            pickedImage ??
                PickedImageData(
                  bytes: _samplePng,
                  name: 'balcony_mint.png',
                ),
          ),
        ),
      ],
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

      await scrollFeedTo(tester, find.text('Like').first);
      await tester.tap(find.text('Like').first);
      await tester.pumpAndSettle();
      expect(find.text('43 likes'), findsOneWidget);
      expect(find.text('Liked'), findsOneWidget);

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

    testWidgets('validates title & description before publishing', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      final publishBtn = find.text('Publish Post');
      await tester.ensureVisible(publishBtn);
      await tester.pumpAndSettle();
      await tester.tap(publishBtn);
      await tester.pumpAndSettle();

      expect(find.text('Title is required'), findsOneWidget);
      expect(find.text('Description is required'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title *'),
        'Hi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description *'),
        'Too short',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Title must be at least 4 characters'),
        findsOneWidget,
      );
      expect(
        find.text('Description must be at least 12 characters'),
        findsOneWidget,
      );
    });

    testWidgets(
      'selects device photo, previews it, removes it, and publishes to feed',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Title *'),
          'Balcony Mint Harvest',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Description *'),
          'Harvested fresh mint from my windowsill pot today!',
        );

        final galleryBtn = find.text('From Gallery');
        await tester.ensureVisible(galleryBtn);
        await tester.pumpAndSettle();
        await tester.tap(galleryBtn);
        await tester.pumpAndSettle();

        expect(find.text('balcony_mint.png'), findsOneWidget);

        // Remove and re-select to verify preview remove control.
        await tester.tap(find.byTooltip('Remove photo'));
        await tester.pumpAndSettle();
        expect(find.text('balcony_mint.png'), findsNothing);

        await tester.tap(galleryBtn);
        await tester.pumpAndSettle();
        expect(find.text('balcony_mint.png'), findsOneWidget);

        final publishBtn = find.text('Publish Post');
        await tester.ensureVisible(publishBtn);
        await tester.pumpAndSettle();
        await tester.tap(publishBtn);
        await tester.pumpAndSettle();

        expect(find.text('Balcony Mint Harvest'), findsOneWidget);
        expect(
          find.text('Harvested fresh mint from my windowsill pot today!'),
          findsOneWidget,
        );
        expect(find.text('Shared to the Greenora community!'), findsOneWidget);
      },
    );

    testWidgets('cancels draft creation cleanly with discard confirmation', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title *'),
        'Unfinished Draft',
      );
      final cancelBtn = find.text('Cancel');
      await tester.ensureVisible(cancelBtn);
      await tester.pumpAndSettle();
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      expect(find.text('Discard draft?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
      await tester.pumpAndSettle();

      expect(find.text('Unfinished Draft'), findsNothing);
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
