import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';
import 'package:weather_app/features/radar/data/datasources/radar_remote_data_source.dart';
import 'package:weather_app/features/radar/data/models/radar_maps_model.dart';
import 'package:weather_app/features/radar/domain/entities/grid_area.dart';
import 'package:weather_app/features/radar/domain/entities/map_layer.dart';
import 'package:weather_app/features/radar/domain/entities/radar_frame.dart';
import 'package:weather_app/features/radar/domain/entities/weather_grid.dart';
import 'package:weather_app/features/radar/presentation/layer_colors.dart';
import 'package:weather_app/features/radar/presentation/radar_timeline.dart';

void main() {
  const small = GridArea(
    south: 50,
    north: 52,
    west: -1,
    east: 1,
    rows: 2,
    columns: 2,
  );

  /// Per hour: values at SW, SE, NW, NE.
  WeatherGrid gridOf(List<List<double?>> hours) => WeatherGrid(
        area: small,
        times: [
          for (var h = 0; h < hours.length; h++) DateTime.utc(2026, 12, 11, 14 + h),
        ],
        values: {for (final layer in MapLayer.values) layer: hours},
      );

  group('GridArea', () {
    test('centres on the place, rounded to half a degree', () {
      final area = GridArea.around(53.53, -2.24);
      expect(area.centerLatitude, 53.5);
      expect(area.centerLongitude, -2.0);
      expect(area.north - area.south, GridArea.latitudeSpan);
      // Wider in longitude away from the equator.
      expect(area.east - area.west, greaterThan(GridArea.latitudeSpan));
    });

    test('nearby places share a grid', () {
      expect(GridArea.around(53.53, -2.24), GridArea.around(53.6, -2.1));
    });

    test('knows when the view has drifted to its edge', () {
      final area = GridArea.around(50, 0);
      expect(area.isWellInside(50, 0), isTrue);
      expect(area.isWellInside(52.8, 0), isFalse);
    });
  });

  group('WeatherGrid', () {
    final grid = gridOf([
      [0, 10, 20, 30],
    ]);

    test('returns exact values at the grid points', () {
      expect(grid.valueAt(MapLayer.temperature, 0, 50, -1), 0);
      expect(grid.valueAt(MapLayer.temperature, 0, 52, 1), 30);
    });

    test('blends between points', () {
      expect(grid.valueAt(MapLayer.temperature, 0, 51, 0), 15);
      expect(grid.valueAt(MapLayer.temperature, 0, 50, 0), 5);
    });

    test('has nothing outside the area or next to a missing value', () {
      expect(grid.valueAt(MapLayer.temperature, 0, 49, 0), isNull);
      final gappy = gridOf([
        [0, null, 20, 30],
      ]);
      expect(gappy.valueAt(MapLayer.temperature, 0, 51, 0), isNull);
    });

    test('rejects values that do not fit the grid', () {
      expect(
        () => gridOf([
          [0, 1, 2],
        ]),
        throwsArgumentError,
      );
    });
  });

  group('RadarRemoteDataSource', () {
    late List<Uri> requested;

    ApiClient apiReturning(Object body) {
      requested = [];
      return ApiClient(MockClient((request) async {
        requested.add(request.url);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }));
    }

    test('builds tile URLs from the radar index, oldest first', () async {
      final model = await RadarRemoteDataSource(apiReturning({
        'version': '2.0',
        'host': 'https://tilecache.rainviewer.com',
        'radar': {
          'past': [
            {'time': 1798663800, 'path': '/v2/radar/b'},
            {'time': 1798663200, 'path': '/v2/radar/a'},
          ],
          'nowcast': [],
        },
      })).getRadarMaps();

      expect(requested.single.host, 'api.rainviewer.com');
      expect(model.frames.map((f) => f.tileUrlTemplate), [
        'https://tilecache.rainviewer.com/v2/radar/a/256/{z}/{x}/{y}/2/1_1.png',
        'https://tilecache.rainviewer.com/v2/radar/b/256/{z}/{x}/{y}/2/1_1.png',
      ]);
      expect(model.frames.first.time, DateTime.utc(2026, 12, 30, 20, 40));
    });

    test('asks for every grid point in one request and parses the answer',
        () async {
      Map<String, dynamic> point(double base) => {
            'hourly': {
              'time': ['2026-12-11T14:00', '2026-12-11T15:00'],
              'precipitation': [base, base + 1],
              'temperature_2m': [base * 10, base * 10 + 1],
              'cloud_cover': [50, 60],
            },
          };
      final model = await RadarRemoteDataSource(
        apiReturning([point(0), point(1), point(2), point(3)]),
      ).getWeatherGrid(small, hours: 1);

      final query = requested.single.queryParameters;
      expect(query['latitude'], '50.000,50.000,52.000,52.000');
      expect(query['longitude'], '-1.000,1.000,-1.000,1.000');
      expect(query['hourly'], 'precipitation,temperature_2m,cloud_cover');
      expect(query['forecast_hours'], '2');
      expect(query['timezone'], 'GMT');

      final grid = model.grid;
      expect(grid.times, [
        DateTime.utc(2026, 12, 11, 14),
        DateTime.utc(2026, 12, 11, 15),
      ]);
      expect(grid.valueAtPoint(MapLayer.temperature, 0, 1, 0), 20);
      expect(grid.valueAtPoint(MapLayer.precipitation, 1, 1, 1), 4);
    });

    test('rejects an answer with the wrong number of points', () async {
      await expectLater(
        RadarRemoteDataSource(apiReturning([])).getWeatherGrid(small, hours: 1),
        throwsA(isA<ParseException>()),
      );
    });

    test('rejects a radar index without frames', () {
      expect(
        () => RadarMapsModel.fromJson({'host': 'x'}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('buildTimeline', () {
    final radar = [
      for (var m = 0; m < 3; m++)
        RadarFrame(
          time: DateTime.utc(2026, 12, 11, 14, 20 + m * 10),
          tileUrlTemplate: 'r$m',
        ),
    ];
    final grid = gridOf([
      for (var h = 0; h < 3; h++) [0, 0, 0, 0],
    ]);

    test('rain: latest radar as now, then forecast hours after it', () {
      final t = buildTimeline(
        layer: MapLayer.precipitation,
        radar: radar,
        grid: grid,
        pastFrames: 2,
      );
      expect(t.frames.map((f) => f.radar?.tileUrlTemplate ?? f.gridHour), [
        'r1',
        'r2',
        1, // 15:00; 14:00 is older than the 14:40 radar image.
        2,
      ]);
      expect(t.nowIndex, 1);
    });

    test('temperature: forecast hours only, starting now', () {
      final t = buildTimeline(
        layer: MapLayer.temperature,
        radar: radar,
        grid: grid,
      );
      expect(t.frames.map((f) => f.gridHour), [0, 1, 2]);
      expect(t.nowIndex, 0);
    });

    test('rain without radar falls back to the forecast', () {
      final t = buildTimeline(
        layer: MapLayer.precipitation,
        radar: const [],
        grid: grid,
      );
      expect(t.frames.map((f) => f.gridHour), [0, 1, 2]);
    });
  });

  group('colorFor', () {
    test('dry and clear areas are transparent', () {
      expect(colorFor(MapLayer.precipitation, 0).a, 0);
      expect(colorFor(MapLayer.cloudCover, 5).a, 0);
    });

    test('heavier rain is more opaque', () {
      expect(
        colorFor(MapLayer.precipitation, 5).a,
        greaterThan(colorFor(MapLayer.precipitation, 0.5).a),
      );
    });

    test('temperature always has a colour', () {
      expect(colorFor(MapLayer.temperature, -40).a, greaterThan(0));
      expect(colorFor(MapLayer.temperature, 50).a, greaterThan(0));
    });
  });
}
