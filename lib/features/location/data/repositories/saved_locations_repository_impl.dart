import '../../domain/entities/location.dart';
import '../../domain/repositories/saved_locations_repository.dart';
import '../datasources/location_local_data_source.dart';
import '../models/location_model.dart';

class SavedLocationsRepositoryImpl implements SavedLocationsRepository {
  const SavedLocationsRepositoryImpl(this._local);

  final LocationLocalDataSource _local;

  @override
  Location? getSelected() => _local.readSelected()?.toEntity();

  @override
  Future<void> saveSelected(Location location) =>
      _local.writeSelected(LocationModel.fromEntity(location));

  @override
  List<Location> getSaved() =>
      _local.readSaved().map((m) => m.toEntity()).toList();

  @override
  Future<void> saveSaved(List<Location> locations) =>
      _local.writeSaved(locations.map(LocationModel.fromEntity).toList());
}
