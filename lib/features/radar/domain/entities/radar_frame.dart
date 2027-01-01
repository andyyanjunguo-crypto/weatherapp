/// One past radar image of rain and snow, served as map tiles.
class RadarFrame {
  const RadarFrame({required this.time, required this.tileUrlTemplate});

  /// When the radar scan was taken, in UTC.
  final DateTime time;

  /// A map tile URL with `{z}`, `{x}` and `{y}` placeholders.
  final String tileUrlTemplate;

  /// Radar images are only published down to this zoom level. Closer in,
  /// the map enlarges them.
  static const maxNativeZoom = 7;
}
