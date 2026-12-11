import 'dart:async';

import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';

WeatherForecast sampleForecast({
  String timezone = 'Europe/London',
  double temperature = 8.4,
}) =>
    WeatherForecast(
      timezone: timezone,
      timezoneAbbreviation: 'GMT',
      current: CurrentWeather(
        time: DateTime(2026, 12, 11, 14, 45),
        temperature: temperature,
        apparentTemperature: 5.9,
        relativeHumidity: 81,
        precipitation: 0.2,
        windSpeed: 14.8,
        windDirection: 225,
        isDay: true,
        condition: WeatherCondition.rain,
      ),
      daily: [
        for (var i = 0; i < 7; i++)
          DailyForecast(
            date: DateTime(2026, 12, 11 + i),
            maxTemperature: 9.0 + i,
            minTemperature: 3.0 + i,
            precipitationProbability: i * 10,
            condition: WeatherCondition.overcast,
          ),
      ],
    );

typedef ForecastRequest = ({double latitude, double longitude, String timezone});

class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.result, this.error});

  WeatherForecast? result;
  Object? error;
  final requests = <ForecastRequest>[];

  @override
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    requests.add((latitude: latitude, longitude: longitude, timezone: timezone));
    if (error != null) throw error!;
    return result ?? sampleForecast(timezone: timezone);
  }
}

class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({this.results = const [], this.error});

  List<Location> results;
  Object? error;
  final queries = <String>[];

  /// When set, `search` waits for these completers (in call order), letting
  /// tests control which response arrives first.
  final List<Completer<List<Location>>> pending = [];

  @override
  Future<List<Location>> search(String query) async {
    queries.add(query);
    if (pending.isNotEmpty) return pending.removeAt(0).future;
    if (error != null) throw error!;
    return results;
  }
}

const paris = Location(
  name: 'Paris',
  latitude: 48.85341,
  longitude: 2.3488,
  region: 'Île-de-France',
  country: 'France',
);
