import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/location_model.dart';

class LocationLocalDataSource {
  const LocationLocalDataSource(this._prefs);

  static const selectedKey = 'location.selected';
  static const savedKey = 'location.saved';

  final SharedPreferences _prefs;

  /// Unreadable data counts as nothing saved, so it can't lock the user out.
  LocationModel? readSelected() => _read(
        selectedKey,
        (json) => LocationModel.fromJson(json as Map<String, dynamic>),
      );

  List<LocationModel> readSaved() =>
      _read(
        savedKey,
        (json) => (json as List<dynamic>)
            .map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      ) ??
      const [];

  Future<void> writeSelected(LocationModel location) =>
      _write(selectedKey, location.toJson());

  Future<void> writeSaved(List<LocationModel> locations) =>
      _write(savedKey, locations.map((l) => l.toJson()).toList());

  T? _read<T>(String key, T Function(Object? json) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return parseOrThrow(what: key, () => parse(jsonDecode(raw)));
    } on ParseException {
      return null;
    }
  }

  Future<void> _write(String key, Object json) async {
    final bool ok;
    try {
      ok = await _prefs.setString(key, jsonEncode(json));
    } on Exception catch (e) {
      throw StorageException('Failed to save $key', cause: e);
    }
    if (!ok) throw StorageException('Failed to save $key');
  }
}
