import '../domain/entities/map_layer.dart';
import '../domain/entities/radar_frame.dart';
import '../domain/entities/weather_grid.dart';

/// One step of the map animation: a past radar image or a forecast hour.
class TimelineFrame {
  TimelineFrame.radar(RadarFrame this.radar)
      : time = radar.time,
        gridHour = null;

  const TimelineFrame.forecast(this.time, int this.gridHour) : radar = null;

  /// UTC.
  final DateTime time;
  final RadarFrame? radar;

  /// Index into [WeatherGrid.times] when this is a forecast.
  final int? gridHour;

  bool get isForecast => gridHour != null;
}

/// The frames to animate for [layer], and which one is "now".
///
/// Rain shows the latest [pastFrames] radar images, then the forecast hours
/// after the last image. Temperature and clouds have no radar, so they show
/// only the forecast, starting with the current hour.
({List<TimelineFrame> frames, int nowIndex}) buildTimeline({
  required MapLayer layer,
  required List<RadarFrame> radar,
  required WeatherGrid? grid,
  int pastFrames = 1,
}) {
  final frames = <TimelineFrame>[];
  if (layer == MapLayer.precipitation && radar.isNotEmpty) {
    final recent = radar.sublist(
      (radar.length - pastFrames).clamp(0, radar.length),
    );
    frames.addAll(recent.map(TimelineFrame.radar));
  }
  final nowIndex = frames.isEmpty ? 0 : frames.length - 1;
  final latestRadar = frames.isEmpty ? null : frames.last.time;
  if (grid != null) {
    for (final (hour, time) in grid.times.indexed) {
      // Radar already covers the present.
      if (latestRadar != null && !time.isAfter(latestRadar)) continue;
      frames.add(TimelineFrame.forecast(time, hour));
    }
  }
  return (frames: frames, nowIndex: nowIndex);
}
