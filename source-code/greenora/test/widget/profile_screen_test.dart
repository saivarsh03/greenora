import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/image_picker_service.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/features/events/providers/events_providers.dart';
import 'package:greenora/features/explore/providers/explore_providers.dart';
import 'package:greenora/features/learn/providers/learn_providers.dart';
import 'package:greenora/features/profile/providers/profile_providers.dart';
import 'package:greenora/features/profile/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final Uint8List _avatarPng = Uint8List.fromList(const <int>[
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

final class _FakeImagePicker implements ImagePickerService {
  const _FakeImagePicker(this.image);

  final PickedImageData? image;

  @override
  Future<PickedImageData?> pickFromGallery() async => image;

  @override
  Future<PickedImageData?> pickFromCamera() async => image;
}

void main() {
  Widget buildScreen({
    ThemeMode mode = ThemeMode.light,
    StorageService? storage,
  }) {
    return ProviderScope(
      overrides: [
        if (storage != null) storageServiceProvider.overrideWithValue(storage),
        imagePickerServiceProvider.overrideWithValue(
          _FakeImagePicker(
            PickedImageData(bytes: _avatarPng, name: 'my_avatar.png'),
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const ProfileScreen(),
      ),
    );
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      260,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await tester.pumpAndSettle();
  }

  group('ProfileScreen', () {
    testWidgets(
      'displays profile header, personal details, gardens, learning & activity history',
      (tester) async {
        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Greenora Member'), findsOneWidget);
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Update Photo'), findsOneWidget);

        for (final section in [
          'Personal Details',
          'member@greenora.example',
          'Joined Gardens (0)',
          'Learning History (0)',
          'Activity History',
          'Corridor Tree Planting Drive',
          'My Gardening Tasks',
        ]) {
          await scrollTo(tester, find.text(section));
          expect(find.text(section), findsOneWidget);
        }
      },
    );

    testWidgets('edits personal details with validation and updates UI', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name *'),
        'Ananya Rao',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Neighborhood / Location *'),
        'Willow Park',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email *'),
        'not-an-email',
      );

      final saveBtn = find.text('Save Profile');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email *'),
        'ananya@greenora.app',
      );
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Ananya Rao'), findsOneWidget);
      expect(find.text('ananya@greenora.app'), findsOneWidget);
      expect(find.text('Profile updated successfully'), findsOneWidget);
    });

    testWidgets('picks and removes profile photograph', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Update Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from Gallery'));
      await tester.pumpAndSettle();

      expect(find.text('Profile photo updated'), findsOneWidget);
      expect(find.bySemanticsLabel('Profile picture'), findsOneWidget);

      await tester.tap(find.text('Update Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove Photo'));
      await tester.pumpAndSettle();
      expect(find.text('Remove profile photo?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(find.text('Profile photo removed'), findsOneWidget);
    });

    testWidgets('reflects joined gardens, learning history, and activities', (
      tester,
    ) async {
      final storage = InMemoryStorageService();
      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      container.read(joinedGardensProvider.notifier).toggle('garden-oakridge');
      container.read(completedTopicsProvider.notifier).toggle('topic-first-bed');
      container
          .read(eventRegistrationsProvider.notifier)
          .register('evt-compost-workshop');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Joined Gardens (1)'));
      expect(find.text('Oakridge Organic Harvest Beds'), findsOneWidget);

      await scrollTo(tester, find.text('Learning History (1)'));
      expect(find.text('Starting Your First Raised Bed'), findsOneWidget);

      await scrollTo(tester, find.text('Weekend Composting Workshop'));
      expect(find.text('Weekend Composting Workshop'), findsOneWidget);
    });

    test('persists edited profile details and avatar with SharedPreferences', () async {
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
      c1.read(userProfileProvider.notifier).updateDetails(
            name: 'Ananya Rao',
            bio: 'Balcony herb grower.',
            location: 'Willow Park',
            email: 'ananya@greenora.app',
            phone: '+91 90000 11111',
            favoriteFocus: 'Composting',
            avatarBytes: _avatarPng,
            avatarName: 'ananya.png',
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
      final loaded = c2.read(userProfileProvider);
      expect(loaded.name, 'Ananya Rao');
      expect(loaded.location, 'Willow Park');
      expect(loaded.email, 'ananya@greenora.app');
      expect(loaded.favoriteFocus, 'Composting');
      expect(loaded.avatarBytes, equals(_avatarPng));
      expect(loaded.avatarName, 'ananya.png');

      // Verify corrupt storage recovers safely
      final corrupt = InMemoryStorageService();
      await corrupt.setString(AppConstants.keyUserProfile, '{bad');
      final c3 = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(corrupt)],
      );
      addTearDown(c3.dispose);
      expect(c3.read(userProfileProvider).name, 'Greenora Member');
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
        expect(find.text('Greenora Member'), findsOneWidget);
        expect(find.text('Edit Profile'), findsOneWidget);
      }
    });
  });
}
