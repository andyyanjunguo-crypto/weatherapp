import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/features/weather/domain/usecases/get_weather_forecast.dart';

import '../../../helpers/fakes.dart';

void main() {
  test('passes coordinates and timezone to the repository', () async {
    final repo = FakeWeatherRepository();
    final forecast = await GetWeatherForecast(repo)(
      latitude: 1.5,
      longitude: -2.5,
      timezone: 'Asia/Tokyo',
    );

    expect(repo.requests.single,
        (latitude: 1.5, longitude: -2.5, timezone: 'Asia/Tokyo'));
    expect(forecast.timezone, 'Asia/Tokyo');
  });

  test('propagates AppExceptions from the repository', () async {
    final repo = FakeWeatherRepository(error: const NetworkException('down'));
    await expectLater(
      GetWeatherForecast(repo)(latitude: 0, longitude: 0, timezone: 'UTC'),
      throwsA(isA<NetworkException>()),
    );
  });
}
