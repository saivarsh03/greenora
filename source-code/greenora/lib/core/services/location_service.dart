import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Outcome status returned when requesting the user's current position.
enum LocationStatus {
  granted,
  serviceDisabled,
  denied,
  deniedForever,
  error,
}

/// Structured result of a current-location lookup with user-facing feedback.
final class LocationResult {
  const LocationResult({
    required this.status,
    this.position,
    this.message,
  });

  final LocationStatus status;
  final LatLng? position;
  final String? message;

  bool get isSuccess => status == LocationStatus.granted && position != null;
}

/// Abstraction over platform geolocation so map screens stay testable.
abstract interface class LocationService {
  Future<LocationResult> getCurrentLocation();
}

/// Production [LocationService] backed by `geolocator` with graceful handling
/// for disabled services, denied permissions, permanently denied states, and
/// lookup errors across Android and Web.
final class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services are turned off. Enable GPS to center on your position.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            status: LocationStatus.denied,
            message:
                'Location permission denied. Showing sample community garden area.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.deniedForever,
          message:
              'Location permission is permanently denied. Enable it in device or browser settings.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationResult(
        status: LocationStatus.granted,
        position: LatLng(pos.latitude, pos.longitude),
      );
    } catch (_) {
      return const LocationResult(
        status: LocationStatus.error,
        message: 'Unable to determine your location right now.',
      );
    }
  }
}

/// Riverpod provider supplying [LocationService]. Override in widget tests.
final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);
