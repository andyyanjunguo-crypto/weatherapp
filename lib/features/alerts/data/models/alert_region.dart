/// A rough bounding box around a country, used to pick which warning
/// services to ask. Exact matching happens afterwards, by the service itself
/// or against the warning's own area.
class AlertRegion {
  const AlertRegion(this.south, this.north, this.west, this.east);

  final double south;
  final double north;
  final double west;
  final double east;

  bool contains(double latitude, double longitude) =>
      latitude >= south &&
      latitude <= north &&
      longitude >= west &&
      longitude <= east;
}

/// Where the US National Weather Service issues warnings.
const nwsRegions = [
  AlertRegion(24.4, 49.5, -125.0, -66.9), // Contiguous states
  AlertRegion(51.0, 71.5, -170.0, -129.9), // Alaska
  AlertRegion(18.8, 22.4, -160.4, -154.7), // Hawaii
  AlertRegion(17.8, 18.6, -67.4, -65.2), // Puerto Rico
];

/// Germany, covered by the Deutscher Wetterdienst through Bright Sky.
const germanyRegion = AlertRegion(47.2, 55.1, 5.8, 15.1);

/// MeteoAlarm country feeds that draw each warning's area, so a place can
/// be matched exactly, and are small enough to download on a phone. Other
/// countries' feeds name areas only by code, or run to many megabytes.
const meteoAlarmRegions = {
  'united-kingdom': AlertRegion(49.8, 60.9, -8.7, 1.8),
  'norway': AlertRegion(57.9, 71.2, 4.5, 31.2),
  'sweden': AlertRegion(55.3, 69.1, 11.0, 24.2),
  'iceland': AlertRegion(63.2, 66.6, -24.6, -13.4),
  'estonia': AlertRegion(57.5, 59.7, 21.7, 28.3),
  'latvia': AlertRegion(55.6, 58.1, 20.9, 28.3),
  'slovenia': AlertRegion(45.4, 46.9, 13.3, 16.6),
  'ukraine': AlertRegion(44.3, 52.4, 22.1, 40.3),
};
