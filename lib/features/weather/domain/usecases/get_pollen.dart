import '../entities/pollen.dart';
import '../repositories/pollen_repository.dart';

class GetPollen {
  const GetPollen(this._repository);

  final PollenRepository _repository;

  Future<Pollen> call({required double latitude, required double longitude}) =>
      _repository.getCurrent(latitude: latitude, longitude: longitude);
}
