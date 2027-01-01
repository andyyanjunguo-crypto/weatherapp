import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';
import 'package:weather_app/features/weather/data/datasources/air_quality_remote_data_source.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_model.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/daylight.dart';
import 'package:weather_app/features/weather/domain/entities/precipitation_nowcast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late List<Uri> requested;

  ApiClient apiReturning(Object body, {int status = 200}) {
    requested = [];
    return ApiClient(MockClient((request) async {
      requested.add(request.url);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    }));
  }

  final offline = ApiClient(
    MockClient((_) async => throw http.ClientException('offline')),
  );

  group('WeatherRemoteDataSource', () {
    test('requests the forecast endpoint with all required parameters',
        () async {
      await WeatherRemoteDataSource(apiReturning(forecastJson()))
          .getForecastJson(latitude: 51.5, longitude: -0.12, timezone: 'auto');

      final uri = requested.single;
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters, {
        'latitude': '51.5',
        'longitude': '-0.12',
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'is_day,precipitation,weather_code,wind_speed_10m,'
            'wind_direction_10m,pressure_msl,visibility,dew_point_2m,uv_index,'
            'wind_gusts_10m',
        'hourly': 'temperature_2m,precipitation_probability,weather_code,'
            'is_day,precipitation,wind_speed_10m,wind_direction_10m,'
            'wind_gusts_10m',
        'daily': 'temperature_2m_max,temperature_2m_min,'
            'precipitation_probability_max,weather_code,sunrise,sunset,'
            'uv_index_max,precipitation_sum,wind_speed_10m_max,'
            'wind_gusts_10m_max,wind_direction_10m_dominant',
        'minutely_15': 'precipitation',
        'forecast_minutely_15': '12',
        'timezone': 'auto',
        'forecast_days': '7',
        'past_days': '1',
      });
    });

    test('throws ServerException on an API error', () async {
      await expectLater(
        WeatherRemoteDataSource(
          apiReturning({'error': true, 'reason': 'Bad'}, status: 400),
        ).getForecastJson(latitude: 0, longitude: 0, timezone: 'Nope/Zone'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('ForecastResponseModel', () {
    test('parses current conditions', () {
      final model = ForecastResponseModel.fromJson(forecastJson());

      final current = model.current;
      expect(model.timezone, 'Europe/London');
      expect(model.timezoneAbbreviation, 'GMT');
      expect(current.time, DateTime(2026, 12, 11, 14, 45));
      expect(current.temperature, 8.4);
      expect(current.apparentTemperature, 5.9);
      expect(current.relativeHumidity, 81);
      expect(current.precipitation, 0.2);
      expect(current.windSpeed, 14.8);
      expect(current.windDirection, 225);
      expect(current.isDay, isTrue);
      expect(current.condition, WeatherCondition.rain);
      expect(current.pressure, 1020.7);
      expect(current.visibility, 10620);
      expect(current.dewPoint, 5.7);
      expect(current.uvIndex, 0.4);
    });

    test('tolerates a null UV index, as sent during the polar night', () {
      final json = forecastJson();
      (json['current'] as Map<String, dynamic>)['uv_index'] = null;
      expect(ForecastResponseModel.fromJson(json).current.uvIndex, isNull);
    });

    test('parses all 7 days, including null probabilities', () {
      final model = ForecastResponseModel.fromJson(forecastJson());

      expect(model.daily, hasLength(7));
      final first = model.daily.first;
      expect(first.date, DateTime(2026, 12, 11));
      expect(first.maxTemperature, 9.1);
      expect(first.minTemperature, 4.2);
      expect(first.precipitationProbability, 80);
      expect(first.condition, WeatherCondition.rain);
      expect(first.precipitationSum, 4.2);
      expect(first.windSpeedMax, 21.5);
      expect(
        first.daylight,
        isA<SunTimes>()
            .having((d) => d.sunrise, 'sunrise', DateTime(2026, 12, 11, 7, 58))
            .having((d) => d.sunset, 'sunset', DateTime(2026, 12, 11, 15, 51)),
      );
      expect(model.daily[3].minTemperature, -0.4);
      expect(model.daily.last.precipitationProbability, isNull);
      expect(model.daily.last.uvIndexMax, isNull);
      expect(model.daily.last.condition, WeatherCondition.snow);
    });

    test('parses wind gusts and directions', () {
      final model = ForecastResponseModel.fromJson(forecastJson());

      expect(model.current.windGusts, 31.3);
      expect(model.daily.first.windGustsMax, 44.6);
      expect(model.daily.first.windDirectionDominant, 225);
      expect(model.daily.last.windGustsMax, isNull);
      final firstHour = model.hourly.first; // 00:00 on the 11th.
      expect(firstHour.windSpeed, 14);
      expect(firstHour.windGusts, 24);
      expect(firstHour.windDirection, 0);
      expect(firstHour.precipitation, closeTo(0.0, 1e-9));
      expect(model.hourly.last.windDirection, isNull);
    });

    test('parses 15-minute precipitation, skipping missing steps', () {
      final model = ForecastResponseModel.fromJson(forecastJson());

      expect(model.minutely, hasLength(11));
      expect(model.minutely.first.time, DateTime(2026, 12, 11, 14, 45));
      expect(model.minutely[2].time, DateTime(2026, 12, 11, 15, 15));
      expect(model.minutely[2].precipitation, 0.3);
    });

    test('still parses a forecast saved before the wind and 15-minute fields',
        () {
      final json = forecastJson();
      json.remove('minutely_15');
      (json['current'] as Map).remove('wind_gusts_10m');
      final hourly = json['hourly'] as Map;
      for (final key in [
        'precipitation',
        'wind_speed_10m',
        'wind_direction_10m',
        'wind_gusts_10m',
      ]) {
        hourly.remove(key);
      }
      final daily = json['daily'] as Map;
      daily.remove('wind_gusts_10m_max');
      daily.remove('wind_direction_10m_dominant');

      final model = ForecastResponseModel.fromJson(json);
      expect(model.current.windGusts, isNull);
      expect(model.hourly.first.windSpeed, isNull);
      expect(model.daily.first.windGustsMax, isNull);
      expect(model.minutely, isEmpty);
      expect(model.toEntity().nowcast, isA<NowcastUnavailable>());
    });

    test('splits yesterday off from the forecast', () {
      final model = ForecastResponseModel.fromJson(forecastJson());

      expect(model.yesterday?.date, DateTime(2026, 12, 10));
      expect(model.yesterday?.maxTemperature, 7.2);
      expect(model.hourly, hasLength(7 * 24));
      expect(model.hourly.first.time, DateTime(2026, 12, 11));
      expect(model.hourly.first.temperature, 2.4);
      expect(model.hourly.first.isDay, isFalse);
      expect(model.hourly.last.precipitationProbability, isNull);
    });
  });

  group('WeatherRepositoryImpl', () {
    late SharedPreferences prefs;
    late DateTime now;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime(2026, 12, 11, 15);
    });

    WeatherRepositoryImpl repository(ApiClient api) => WeatherRepositoryImpl(
          WeatherRemoteDataSource(api),
          WeatherLocalDataSource(prefs, now: () => now),
        );

    Future<WeatherForecast> load(ApiClient api, {double latitude = 0}) =>
        repository(api)
            .getForecast(latitude: latitude, longitude: 0, timezone: 'auto');

    test('maps the response model to a domain entity', () async {
      final forecast = await load(apiReturning(forecastJson()));

      expect(forecast.timezone, 'Europe/London');
      expect(forecast.current.temperature, 8.4);
      expect(forecast.daily, hasLength(7));
      expect(forecast.isStale, isFalse);
    });

    for (final (name, breakIt) in <(String, void Function(Map<String, dynamic>))>[
      (
        'a required field is missing',
        (json) => (json['current'] as Map).remove('temperature_2m'),
      ),
      (
        'daily arrays differ in length',
        (json) =>
            ((json['daily'] as Map)['temperature_2m_max'] as List).removeLast(),
      ),
      (
        'hourly arrays differ in length',
        (json) => ((json['hourly'] as Map)['is_day'] as List).removeLast(),
      ),
      (
        'there is no forecast for today',
        (json) => (json['current'] as Map)['time'] = '2027-01-01T00:00',
      ),
    ]) {
      test('throws ParseException when $name', () async {
        final json = forecastJson();
        breakIt(json);
        await expectLater(
          load(apiReturning(json)),
          throwsA(isA<ParseException>()),
        );
      });
    }

    test('falls back to the saved forecast when offline', () async {
      await load(apiReturning(forecastJson()));
      now = now.add(const Duration(hours: 3));

      final forecast = await load(offline);
      expect(forecast.isStale, isTrue);
      expect(forecast.current.temperature, 8.4);
      expect(forecast.hourly, hasLength(7 * 24));
    });

    test('falls back to the saved forecast on a server error', () async {
      await load(apiReturning(forecastJson()));
      final forecast = await load(apiReturning({}, status: 503));
      expect(forecast.isStale, isTrue);
    });

    test('never shows one place\'s saved forecast for another', () async {
      await load(apiReturning(forecastJson()), latitude: 1);
      await expectLater(
        load(offline, latitude: 2),
        throwsA(isA<NetworkException>()),
      );
    });

    test('does not use a saved forecast older than a day', () async {
      await load(apiReturning(forecastJson()));
      now = now.add(const Duration(hours: 25));
      await expectLater(load(offline), throwsA(isA<NetworkException>()));
    });

    test('ignores a corrupt cache', () async {
      for (final raw in ['not json', '[]', '{"0.0,0.0,auto": 3}']) {
        await prefs.setString(WeatherLocalDataSource.cacheKey, raw);
        await expectLater(load(offline), throwsA(isA<NetworkException>()));
      }
    });

    test('keeps only the most recent places', () async {
      const max = WeatherLocalDataSource.maxEntries;
      for (var i = 0; i <= max; i++) {
        await load(apiReturning(forecastJson()), latitude: i.toDouble());
      }
      await expectLater(
        load(offline, latitude: 0),
        throwsA(isA<NetworkException>()),
      );
      expect((await load(offline, latitude: 1)).isStale, isTrue);
    });
  });

  group('AirQualityRemoteDataSource', () {
    Future<AirQuality> load(Object body) async =>
        (await AirQualityRemoteDataSource(apiReturning(body))
                .getCurrent(latitude: 51.5, longitude: -0.12))
            .toEntity();

    test('requests the global model and parses the response', () async {
      final airQuality = await load(airQualityJson());

      final uri = requested.single;
      expect(uri.host, 'air-quality-api.open-meteo.com');
      expect(uri.path, '/v1/air-quality');
      expect(uri.queryParameters, {
        'latitude': '51.5',
        'longitude': '-0.12',
        'current': 'european_aqi,pm2_5,pm10,ozone,nitrogen_dioxide',
        'domains': 'cams_global',
      });
      expect(airQuality.europeanAqi, 24);
      expect(airQuality.level, AirQualityLevel.fair);
      expect(airQuality.pm25, 6.5);
      expect(airQuality.nitrogenDioxide, 18.2);
    });

    test('rejects all-zero readings instead of reporting clean air', () async {
      await expectLater(
        load({
          'current': {
            'european_aqi': 0,
            'pm2_5': 0.0,
            'pm10': 0.0,
            'ozone': 0.0,
            'nitrogen_dioxide': 0.0,
          },
        }),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when a reading is null', () async {
      final json = airQualityJson();
      (json['current'] as Map<String, dynamic>)['european_aqi'] = null;
      await expectLater(load(json), throwsA(isA<ParseException>()));
    });
  });
}
