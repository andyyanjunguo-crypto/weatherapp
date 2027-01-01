import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/datasources/radar_remote_data_source.dart';
import '../../data/repositories/radar_repository_impl.dart';
import '../../domain/entities/grid_area.dart';
import '../../domain/entities/radar_frame.dart';
import '../../domain/entities/weather_grid.dart';
import '../../domain/repositories/radar_repository.dart';
import '../../domain/usecases/get_radar_frames.dart';
import '../../domain/usecases/get_weather_grid.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final radarRemoteDataSourceProvider = Provider<RadarRemoteDataSource>(
  (ref) => RadarRemoteDataSource(ref.watch(apiClientProvider)),
);

final radarRepositoryProvider = Provider<RadarRepository>(
  (ref) => RadarRepositoryImpl(ref.watch(radarRemoteDataSourceProvider)),
);

final getRadarFramesProvider = Provider<GetRadarFrames>(
  (ref) => GetRadarFrames(ref.watch(radarRepositoryProvider)),
);

final getWeatherGridProvider = Provider<GetWeatherGrid>(
  (ref) => GetWeatherGrid(ref.watch(radarRepositoryProvider)),
);

/// Makes the source of map images. A function, because each map layer
/// disposes its own. Tests swap it for one that never touches the network.
final mapTileProviderFactory = Provider<TileProvider Function()>(
  (ref) => () => NetworkTileProvider(silenceExceptions: true),
);

// --- State ------------------------------------------------------------------

/// The latest radar images. Kept while a map is on screen.
final radarFramesProvider = FutureProvider.autoDispose<List<RadarFrame>>(
  (ref) => ref.watch(getRadarFramesProvider)(),
);

/// Forecasts across [GridArea] for the map's layers.
final weatherGridProvider =
    FutureProvider.autoDispose.family<WeatherGrid, GridArea>(
  (ref, area) => ref.watch(getWeatherGridProvider)(area),
);
