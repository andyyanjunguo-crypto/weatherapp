import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../location/domain/entities/location.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/grid_area.dart';
import '../../domain/entities/map_layer.dart';
import '../map_time.dart';
import '../providers/radar_providers.dart';
import '../radar_timeline.dart';
import '../widgets/layer_picker.dart';
import '../widgets/map_legend.dart';
import '../widgets/weather_map.dart';

/// A full-screen weather map that can be moved and zoomed, with a timeline
/// from the last hour of radar to six hours of forecast.
class RadarScreen extends ConsumerStatefulWidget {
  const RadarScreen({
    super.key,
    required this.location,
    this.utcOffset,
    this.initialLayer = MapLayer.precipitation,
  });

  final Location location;
  final Duration? utcOffset;
  final MapLayer initialLayer;

  /// Radar images are every 10 minutes: six make the last hour.
  static const pastRadarFrames = 6;

  @override
  ConsumerState<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends ConsumerState<RadarScreen> {
  late var _layer = widget.initialLayer;
  late var _area = GridArea.around(
    widget.location.latitude,
    widget.location.longitude,
  );

  /// The frame shown, or null for "now".
  int? _index;
  Timer? _timer;

  static const _frameDuration = Duration(milliseconds: 800);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Follows the map: once the view leaves the middle of the forecast area,
  /// loads the area around the new centre.
  void _onMapEvent(MapEvent event) {
    if (event is! MapEventMoveEnd &&
        event is! MapEventFlingAnimationEnd &&
        event is! MapEventDoubleTapZoomEnd &&
        event is! MapEventScrollWheelZoom) {
      return;
    }
    final center = event.camera.center;
    if (!_area.isWellInside(center.latitude, center.longitude)) {
      setState(() => _area = GridArea.around(center.latitude, center.longitude));
    }
  }

  void _togglePlay(int start, int frameCount) {
    if (_timer != null) {
      _timer!.cancel();
      setState(() => _timer = null);
      return;
    }
    // From the start, unless paused part-way through.
    final from = _index == null || _index! >= frameCount - 1 ? start : _index!;
    setState(() => _index = from);
    _timer = Timer.periodic(_frameDuration, (_) {
      final next = (_index ?? start) + 1;
      if (next >= frameCount) {
        _timer?.cancel();
        setState(() => _timer = null);
      } else {
        setState(() => _index = next);
      }
    });
  }

  void _select(int index) {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final units = ref.watch(unitsProvider);
    final location = widget.location;
    final radar = ref.watch(radarFramesProvider);
    final grid = ref.watch(weatherGridProvider(_area));

    final timeline = buildTimeline(
      layer: _layer,
      radar: radar.value ?? const [],
      grid: grid.value,
      pastFrames: RadarScreen.pastRadarFrames,
    );
    final frames = timeline.frames;
    final index = (_index ?? timeline.nowIndex).clamp(0, frames.length);
    final frame = index < frames.length ? frames[index] : null;

    return Scaffold(
      appBar: AppBar(title: Text('Weather map · ${location.name}')),
      body: Stack(
        children: [
          Positioned.fill(
            child: WeatherMap(
              center: LatLng(location.latitude, location.longitude),
              zoom: 7,
              layer: _layer,
              frame: frame,
              grid: grid.value,
              interactive: true,
              onMapEvent: _onMapEvent,
            ),
          ),
          if (grid.isLoading)
            const Positioned(
              top: 8,
              right: 8,
              child: MapPill(
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: MapPill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 12, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          LayerPicker(
                            selected: _layer,
                            onSelected: (layer) {
                              _timer?.cancel();
                              setState(() {
                                _timer = null;
                                _index = null;
                                _layer = layer;
                              });
                            },
                          ),
                          const Spacer(),
                          if (frame != null)
                            Text(
                              '${frame.isForecast ? 'Forecast' : 'Radar'} · '
                              '${formatMapTime(frame.time, widget.utcOffset, units)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: const Color(0xFF263238),
                              ),
                            ),
                        ],
                      ),
                      if (frames.length > 1)
                        Row(
                          children: [
                            IconButton(
                              tooltip: _timer == null ? 'Play' : 'Pause',
                              color: const Color(0xFF263238),
                              icon: Icon(
                                _timer == null
                                    ? Icons.play_arrow
                                    : Icons.pause,
                              ),
                              onPressed: () =>
                                  _togglePlay(0, frames.length),
                            ),
                            Expanded(
                              child: Slider(
                                value: index.toDouble(),
                                max: (frames.length - 1).toDouble(),
                                divisions: frames.length - 1,
                                label: frame == null
                                    ? null
                                    : formatMapTime(
                                        frame.time,
                                        widget.utcOffset,
                                        units,
                                      ),
                                onChanged: (v) => _select(v.round()),
                              ),
                            ),
                          ],
                        ),
                      MapLegend(layer: _layer, units: units),
                      if (radar.hasError || grid.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            radar.hasError
                                ? 'Radar images aren\'t available right now.'
                                : 'Forecast layers aren\'t available right now.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF37474F),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
