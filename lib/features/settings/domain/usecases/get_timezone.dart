import '../repositories/settings_repository.dart';

class GetTimezone {
  const GetTimezone(this._repository);

  final SettingsRepository _repository;

  String call() => _repository.getTimezone();
}
