import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../location/domain/entities/location.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../weather/presentation/widgets/glass_panel.dart';
import '../../domain/entities/grid_area.dart';
import '../../domain/entities/map_layer.dart';
import '../map_time.dart';
import '../providers/radar_providers.dart';
import '../radar_timeline.dart';
import '../screens/radar_screen.dart';
import 'layer_picker.dart';
import 'weather_map.dart';

/// A small weather map of the area around [location], with rain,
/// temperature and cloud layers and a six-hour forecast animation. Tap the
/// map for a full-screen version.
class RadarCard extends ConsumerStatefulWidget {
  const RadarCard({
    super.key,
    required this.location,
    this.utcOffset,
    this.footer,
  });

  final Location location;

  /// The forecast's offset from UTC, to show map times in local time.
  final Duration? utcOffset;

  /// Shown under the map, such as a summary of the next two hours.
  final Widget? footer;

  /// Regional: a few hundred kilometres across.
  static const zoom = 6.5;

  @override
  ConsumerState<RadarCard> createState() => _RadarCardState();
}

class _RadarCardState extends ConsumerState<RadarCard> {
  var _layer = MapLayer.precipitation;

  /// The frame shown, or null for "now".
  int? _index;
  Timer? _timer;

  static const _frameDuration = Duration(milliseconds: 900);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay(int nowIndex, int frameCount) {
    if (_timer != null) {
      _stop();
      return;
    }
    setState(() => _index = nowIndex);
    _timer = Timer.periodic(_frameDuration, (timer) {
      final next = (_index ?? nowIndex) + 1;
      if (next >= frameCount) {
        _stop();
      } else {
        setState(() => _index = next);
      }
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _index = null;
    });
  }

  void _openFullScreen() {
    _stop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RadarScreen(
          location: widget.location,
          utcOffset: widget.utcOffset,
          initialLayer: _layer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final units = ref.watch(unitsProvider);
    final location = widget.location;
    final radar = ref.watch(radarFramesProvider);
    final area = GridArea.around(location.latitude, location.longitude);
    final grid = ref.watch(weatherGridProvider(area));

    final timeline = buildTimeline(
      layer: _layer,
      radar: radar.value ?? const [],
      grid: grid.value,
    );
    final frames = timeline.frames;
    final index = (_index ?? timeline.nowIndex).clamp(0, frames.length);
    final frame = index < frames.length ? frames[index] : null;
    final isPlaying = _timer != null;
    final failed = radar.hasError && grid.hasError;

    return GlassPanel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.satellite_alt, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Radar', style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: 'Full-screen map',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.open_in_full, size: 20),
                  onPressed: _openFullScreen,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: WeatherMap(
                        key: ValueKey(location),
                        center: LatLng(location.latitude, location.longitude),
                        zoom: RadarCard.zoom,
                        layer: _layer,
                        frame: frame,
                        grid: grid.value,
                        onTap: _openFullScreen,
                      ),
                    ),
                    if (failed)
                      const Center(
                        child: MapPill(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              'Weather layers aren\'t available right now',
                              style: TextStyle(color: Color(0xFF37474F)),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: LayerPicker(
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
                    ),
                    if (frames.length > 1)
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: _PlayButton(
                          label: isPlaying && frame != null
                              ? '${frame.isForecast ? 'Forecast' : 'Radar'} '
                                  '${formatMapTime(frame.time, widget.utcOffset, units)}'
                              : '6-hour forecast',
                          isPlaying: isPlaying,
                          onPressed: () =>
                              _togglePlay(timeline.nowIndex, frames.length),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (widget.footer case final footer?) ...[
              const SizedBox(height: 12),
              footer,
            ],
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.label,
    required this.isPlaying,
    required this.onPressed,
  });

  final String label;
  final bool isPlaying;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MapPill(
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF263238),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  isPlaying ? Icons.pause_circle : Icons.play_circle,
                  color: const Color(0xFF263238),
                  semanticLabel: isPlaying ? 'Pause' : 'Play forecast',
                ),
              ],
            ),
          ),
        ),
      );
}
