import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/services/hive_storage_service.dart';
import 'core/services/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Open Hive CE offline-first boxes and migrate any legacy SharedPreferences.
  final legacyPrefs = await SharedPreferences.getInstance();
  final storage = await HiveStorageService.open(legacyPrefs: legacyPrefs);

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
      ],
      child: const GreenoraApp(),
    ),
  );
}
