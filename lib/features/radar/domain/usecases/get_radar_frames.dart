import '../entities/radar_frame.dart';
import '../repositories/radar_repository.dart';

class GetRadarFrames {
  const GetRadarFrames(this._repository);

  final RadarRepository _repository;

  Future<List<RadarFrame>> call() => _repository.getRadarFrames();
}
