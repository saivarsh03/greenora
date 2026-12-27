import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/services/location_service.dart';
import 'package:greenora/features/explore/providers/map_providers.dart';
import 'package:greenora/features/explore/screens/garden_map_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_map_services.dart';

void main() {
  Widget buildMapScreen({LocationResult? locationResult}) {
    return ProviderScope(
      overrides: [
        mapTileProviderProvider.overrideWithValue(FakeTileProvider()),
        locationServiceProvider.overrideWithValue(
          FakeLocationService(
            locationResult ??
                const LocationResult(
                  status: LocationStatus.granted,
                  position: LatLng(12.9750, 77.6000),
                ),
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const GardenMapScreen(),
      ),
    );
  }

  group('GardenMapScreen', () {
    testWidgets('renders OSM map, sample coordinates banner, and markers', (
      tester,
    ) async {
      await tester.pumpWidget(buildMapScreen());
      await tester.pumpAndSettle();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Community Garden Map'), findsOneWidget);
      expect(find.text('Sample coordinates • 7 gardens'), findsOneWidget);
      expect(find.text('Fernwood Plant Nursery'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
      expect(find.byTooltip('My current location'), findsOneWidget);
    });

    testWidgets('zoom controls adjust zoom without throwing', (tester) async {
      await tester.pumpWidget(buildMapScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pumpAndSettle();

      expect(find.byType(FlutterMap), findsOneWidget);
    });

    testWidgets('selecting a different marker updates the preview card', (
      tester,
    ) async {
      await tester.pumpWidget(buildMapScreen());
      await tester.pumpAndSettle();

      // Default selected marker is Fernwood Plant Nursery.
      expect(find.text('Fernwood Plant Nursery'), findsOneWidget);

      final lavenderMarker = find.bySemanticsLabel(
        'Pollinator Lavender Meadow marker',
      );
      expect(lavenderMarker, findsOneWidget);
      await tester.tap(lavenderMarker);
      await tester.pumpAndSettle();

      expect(find.text('Pollinator Lavender Meadow'), findsOneWidget);
    });

    testWidgets('category filter chips update visible garden count', (
      tester,
    ) async {
      await tester.pumpWidget(buildMapScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Flowers'));
      await tester.pumpAndSettle();
      expect(find.text('Sample coordinates • 1 garden'), findsOneWidget);
      expect(find.text('Pollinator Lavender Meadow'), findsOneWidget);
    });

    testWidgets('centers and shows user marker when location permission granted', (
      tester,
    ) async {
      await tester.pumpWidget(buildMapScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('My current location'));
      await tester.pumpAndSettle();

      expect(find.text('Centered on your current location'), findsOneWidget);
      expect(find.bySemanticsLabel('Your current location'), findsOneWidget);
    });

    testWidgets('shows helpful message when location permission is denied', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildMapScreen(
          locationResult: const LocationResult(
            status: LocationStatus.denied,
            message:
                'Location permission denied. Showing sample community garden area.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('My current location'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Location permission denied. Showing sample community garden area.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows guidance when location services are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildMapScreen(
          locationResult: const LocationResult(
            status: LocationStatus.serviceDisabled,
            message:
                'Location services are turned off. Enable GPS to center on your position.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('My current location'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Location services are turned off. Enable GPS to center on your position.',
        ),
        findsOneWidget,
      );
    });
  });
}
