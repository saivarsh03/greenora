import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Optional [TileProvider] override used in widget tests to avoid HTTP requests.
///
/// Defaults to `null`, instructing `flutter_map` to use its standard
/// OpenStreetMap [NetworkTileProvider].
final mapTileProviderProvider = Provider<TileProvider?>((ref) => null);
