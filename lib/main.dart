import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'background/background_refresh.dart';
import 'core/storage/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Lets the OS run the background refresh, once notifications are on.
  try {
    await Workmanager().initialize(backgroundDispatcher);
  } on Exception {
    // Not available on this platform: the app works the same without it.
  }

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      // Failures surface immediately with a Retry button instead of
      // Riverpod's silent automatic retries.
      retry: (_, _) => null,
      child: const WeatherApp(),
    ),
  );
}
