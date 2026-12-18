import '../entities/unit_preferences.dart';
import '../repositories/settings_repository.dart';

class GetUnits {
  const GetUnits(this._repository);

  final SettingsRepository _repository;

  UnitPreferences call() => _repository.getUnits();
}
