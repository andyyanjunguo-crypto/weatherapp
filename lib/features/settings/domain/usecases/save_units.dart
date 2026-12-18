import '../entities/unit_preferences.dart';
import '../repositories/settings_repository.dart';

class SaveUnits {
  const SaveUnits(this._repository);

  final SettingsRepository _repository;

  Future<void> call(UnitPreferences units) => _repository.saveUnits(units);
}
