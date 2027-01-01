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

/// How rain and snow amounts are shown.
enum PrecipitationUnit {
  millimetres('Millimetres (mm)', symbol: 'mm', mmPerUnit: 1, decimals: 1),
  inches('Inches (in)', symbol: 'in', mmPerUnit: 25.4, decimals: 2);

  const PrecipitationUnit(
    this.label, {
    required this.symbol,
    required this.mmPerUnit,
    required this.decimals,
  });

  final String label;
  final String symbol;
  final double mmPerUnit;

  /// Inches need more precision to be useful: 0.1 in is 2.5 mm.
  final int decimals;

  double fromMillimetres(double millimetres) => millimetres / mmPerUnit;
}

/// How air pressure is shown.
enum PressureUnit {
  hectopascals('hPa', hPaPerUnit: 1, decimals: 0),
  inchesOfMercury('inHg', hPaPerUnit: 33.8639, decimals: 2),
  millimetresOfMercury('mmHg', hPaPerUnit: 1.33322, decimals: 0);

  const PressureUnit(
    this.symbol, {
    required this.hPaPerUnit,
    required this.decimals,
  });

  final String symbol;
  final double hPaPerUnit;
  final int decimals;

  double fromHectopascals(double hPa) => hPa / hPaPerUnit;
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
    this.precipitation = PrecipitationUnit.millimetres,
    this.pressure = PressureUnit.hectopascals,
  });

  final TemperatureUnit temperature;
  final WindSpeedUnit windSpeed;
  final TimeFormat timeFormat;
  final PrecipitationUnit precipitation;
  final PressureUnit pressure;

  UnitPreferences copyWith({
    TemperatureUnit? temperature,
    WindSpeedUnit? windSpeed,
    TimeFormat? timeFormat,
    PrecipitationUnit? precipitation,
    PressureUnit? pressure,
  }) =>
      UnitPreferences(
        temperature: temperature ?? this.temperature,
        windSpeed: windSpeed ?? this.windSpeed,
        timeFormat: timeFormat ?? this.timeFormat,
        precipitation: precipitation ?? this.precipitation,
        pressure: pressure ?? this.pressure,
      );

  @override
  bool operator ==(Object other) =>
      other is UnitPreferences &&
      other.temperature == temperature &&
      other.windSpeed == windSpeed &&
      other.timeFormat == timeFormat &&
      other.precipitation == precipitation &&
      other.pressure == pressure;

  @override
  int get hashCode =>
      Object.hash(temperature, windSpeed, timeFormat, precipitation, pressure);
}
