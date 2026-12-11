import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

void main() {
  group('WeatherCondition.fromWmoCode', () {
    const cases = {
      0: WeatherCondition.clear,
      1: WeatherCondition.mainlyClear,
      2: WeatherCondition.partlyCloudy,
      3: WeatherCondition.overcast,
      45: WeatherCondition.fog,
      48: WeatherCondition.fog,
      53: WeatherCondition.drizzle,
      57: WeatherCondition.freezingDrizzle,
      63: WeatherCondition.rain,
      67: WeatherCondition.freezingRain,
      75: WeatherCondition.snow,
      77: WeatherCondition.snowGrains,
      82: WeatherCondition.rainShowers,
      86: WeatherCondition.snowShowers,
      95: WeatherCondition.thunderstorm,
      99: WeatherCondition.thunderstormWithHail,
    };

    cases.forEach((code, expected) {
      test('maps $code to ${expected.name}', () {
        expect(WeatherCondition.fromWmoCode(code), expected);
      });
    });

    test('maps undefined codes to unknown', () {
      expect(WeatherCondition.fromWmoCode(4), WeatherCondition.unknown);
      expect(WeatherCondition.fromWmoCode(-1), WeatherCondition.unknown);
    });
  });
}
