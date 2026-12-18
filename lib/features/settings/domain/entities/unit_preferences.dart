enum TemperatureUnit {
  celsius('Celsius (°C)'),
  fahrenheit('Fahrenheit (°F)');

  const TemperatureUnit(this.label);

  final String label;

  double fromCelsius(double value) => switch (this) {
        celsius => value,
        fahrenheit => value * 9 / 5 + 32,
      };
}

/// Also decides whether distances are shown in kilometres or miles.
enum WindSpeedUnit {
  kilometresPerHour('km/h', kmPerUnit: 1, distanceSymbol: 'km'),
  milesPerHour('mph', kmPerUnit: 1.609344, distanceSymbol: 'mi');

  const WindSpeedUnit(
    this.symbol, {
    required this.kmPerUnit,
    required this.distanceSymbol,
  });

  final String symbol;
  final double kmPerUnit;
  final String distanceSymbol;

  double fromKilometres(double kilometres) => kilometres / kmPerUnit;
}

enum TimeFormat {
  twentyFourHour('24-hour'),
  twelveHour('12-hour');

  const TimeFormat(this.label);

  final String label;
}

/// How values are displayed. Forecasts are always stored in metric units and
/// only converted for display.
class UnitPreferences {
  const UnitPreferences({
    this.temperature = TemperatureUnit.celsius,
    this.windSpeed = WindSpeedUnit.kilometresPerHour,
    this.timeFormat = TimeFormat.twentyFourHour,
  });

  final TemperatureUnit temperature;
  final WindSpeedUnit windSpeed;
  final TimeFormat timeFormat;

  UnitPreferences copyWith({
    TemperatureUnit? temperature,
    WindSpeedUnit? windSpeed,
    TimeFormat? timeFormat,
  }) =>
      UnitPreferences(
        temperature: temperature ?? this.temperature,
        windSpeed: windSpeed ?? this.windSpeed,
        timeFormat: timeFormat ?? this.timeFormat,
      );

  @override
  bool operator ==(Object other) =>
      other is UnitPreferences &&
      other.temperature == temperature &&
      other.windSpeed == windSpeed &&
      other.timeFormat == timeFormat;

  @override
  int get hashCode => Object.hash(temperature, windSpeed, timeFormat);
}
