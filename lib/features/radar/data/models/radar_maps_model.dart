import '../../domain/entities/radar_frame.dart';

/// RainViewer's `weather-maps.json`: an index of the latest radar images.
class RadarMapsModel {
  const RadarMapsModel(this.frames);

  factory RadarMapsModel.fromJson(Map<String, dynamic> json) {
    final host = json['host'] as String;
    final radar = json['radar'] as Map<String, dynamic>;
    final past = radar['past'] as List<dynamic>;
    return RadarMapsModel([
      for (final entry in past.cast<Map<String, dynamic>>())
        RadarFrame(
          time: DateTime.fromMillisecondsSinceEpoch(
            (entry['time'] as num).toInt() * 1000,
            isUtc: true,
          ),
          // 256-pixel tiles, colour scheme 2 ("Universal Blue", the one the
          // free service offers), smoothed, with snow shown.
          tileUrlTemplate: '$host${entry['path']}/256/{z}/{x}/{y}/2/1_1.png',
        ),
    ]..sort((a, b) => a.time.compareTo(b.time)));
  }

  final List<RadarFrame> frames;
}
