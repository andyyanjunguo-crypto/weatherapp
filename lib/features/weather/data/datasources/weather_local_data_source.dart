import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the last forecast response for recently viewed places, for use when
/// the network is unavailable.
///
/// This is a best-effort cache, so a failed read or write is never an error:
/// it only means there is nothing to fall back on.
class WeatherLocalDataSource {
  WeatherLocalDataSource(this._prefs, {this._now = DateTime.now});

  static const cacheKey = 'weather.forecastCache';
  static const maxEntries = 10;

  /// Older forecasts are too misleading to show.
  static const maxAge = Duration(hours: 24);

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  Map<String, dynamic>? read({
    required double latitude,
    required double longitude,
    required String timezone,
  }) {
    final entry = _readAll()[_id(latitude, longitude, timezone)];
    if (entry is! Map<String, dynamic>) return null;
    final savedAt = entry['savedAt'];
    final forecast = entry['forecast'];
    if (savedAt is! int || forecast is! Map<String, dynamic>) return null;

    final age = _now().millisecondsSinceEpoch - savedAt;
    return age > maxAge.inMilliseconds ? null : forecast;
  }

  Future<void> write(
    Map<String, dynamic> forecast, {
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    final id = _id(latitude, longitude, timezone);
    // Re-inserting moves the entry to the end, so the first is the oldest.
    final entries = _readAll()..remove(id);
    entries[id] = {
      'savedAt': _now().millisecondsSinceEpoch,
      'forecast': forecast,
    };
    while (entries.length > maxEntries) {
      entries.remove(entries.keys.first);
    }
    try {
      await _prefs.setString(cacheKey, jsonEncode(entries));
    } on Exception {
      // Best effort: see the class comment.
    }
  }

  Map<String, dynamic> _readAll() {
    final raw = _prefs.getString(cacheKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      return {};
    }
  }

  static String _id(double latitude, double longitude, String timezone) =>
      '$latitude,$longitude,$timezone';
}
