import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late List<Uri> requested;

  WeatherRemoteDataSource dataSourceReturning(Object body, {int status = 200}) {
    requested = [];
    return WeatherRemoteDataSource(
      ApiClient(MockClient((request) async {
        requested.add(request.url);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      })),
    );
  }

  group('WeatherRemoteDataSource', () {
    test('requests the forecast endpoint with all required parameters',
        () async {
      await dataSourceReturning(forecastJson()).getForecast(
        latitude: 51.5,
        longitude: -0.12,
        timezone: 'Europe/London',
      );

      final uri = requested.single;
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters, {
        'latitude': '51.5',
        'longitude': '-0.12',
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'is_day,precipitation,weather_code,wind_speed_10m,'
            'wind_direction_10m',
        'daily': 'temperature_2m_max,temperature_2m_min,'
            'precipitation_probability_max,weather_code',
        'timezone': 'Europe/London',
        'forecast_days': '7',
      });
    });

    test('parses current conditions', () async {
      final model = await dataSourceReturning(forecastJson())
          .getForecast(latitude: 0, longitude: 0, timezone: 'Europe/London');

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
    });

    test('parses all 7 daily entries, including null probabilities', () async {
      final model = await dataSourceReturning(forecastJson())
          .getForecast(latitude: 0, longitude: 0, timezone: 'Europe/London');

      expect(model.daily, hasLength(7));
      final first = model.daily.first;
      expect(first.date, DateTime(2026, 12, 11));
      expect(first.maxTemperature, 9.1);
      expect(first.minTemperature, 4.2);
      expect(first.precipitationProbability, 80);
      expect(first.condition, WeatherCondition.rain);
      expect(model.daily[3].minTemperature, -0.4);
      expect(model.daily.last.precipitationProbability, isNull);
      expect(model.daily.last.condition, WeatherCondition.snow);
    });

    test('throws ParseException when a required field is missing', () async {
      final json = forecastJson();
      (json['current'] as Map<String, dynamic>).remove('temperature_2m');

      await expectLater(
        dataSourceReturning(json)
            .getForecast(latitude: 0, longitude: 0, timezone: 'UTC'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when daily arrays differ in length', () async {
      final json = forecastJson();
      ((json['daily'] as Map<String, dynamic>)['temperature_2m_max'] as List)
          .removeLast();

      await expectLater(
        dataSourceReturning(json)
            .getForecast(latitude: 0, longitude: 0, timezone: 'UTC'),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ServerException on an API error', () async {
      await expectLater(
        dataSourceReturning({'error': true, 'reason': 'Bad'}, status: 400)
            .getForecast(latitude: 0, longitude: 0, timezone: 'Nope/Zone'),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('WeatherRepositoryImpl', () {
    test('maps the response model to a domain entity', () async {
      final repo = WeatherRepositoryImpl(dataSourceReturning(forecastJson()));
      final forecast = await repo.getForecast(
        latitude: 0,
        longitude: 0,
        timezone: 'Europe/London',
      );

      expect(forecast.timezone, 'Europe/London');
      expect(forecast.current.temperature, 8.4);
      expect(forecast.daily, hasLength(7));
    });
  });
}
