import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/map_layer.dart';
import '../../domain/entities/radar_frame.dart';
import '../../domain/entities/weather_grid.dart';
import '../providers/radar_providers.dart';
import '../radar_timeline.dart';
import 'grid_overlay_layer.dart';

/// A street map with one frame of weather on top, and a pin on the place.
class WeatherMap extends ConsumerWidget {
  const WeatherMap({
    super.key,
    required this.center,
    required this.zoom,
    required this.layer,
    required this.frame,
    required this.grid,
    this.interactive = false,
    this.controller,
    this.onTap,
    this.onMapEvent,
  });

  final LatLng center;
  final double zoom;
  final MapLayer layer;

  /// What to draw: a radar image or a forecast hour. Null draws nothing.
  final TimelineFrame? frame;
  final WeatherGrid? grid;

  /// False for the preview card, so it doesn't steal the page's scrolling.
  final bool interactive;
  final MapController? controller;
  final VoidCallback? onTap;
  final void Function(MapEvent event)? onMapEvent;

  /// The tile servers ask apps to identify themselves.
  static const userAgentPackageName = 'com.example.weather_app';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newTileProvider = ref.watch(mapTileProviderFactory);
    final frame = this.frame;
    final grid = this.grid;
    final radar = frame?.radar;
    final gridHour = frame?.gridHour;

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 12,
        backgroundColor: const Color(0xFFE6E4E0),
        interactionOptions: InteractionOptions(
          // The grid layer is drawn for an unrotated map.
          flags: interactive
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
        onTap: onTap == null ? null : (_, _) => onTap!(),
        onMapEvent: onMapEvent,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: userAgentPackageName,
          tileProvider: newTileProvider(),
        ),
        if (radar != null)
          TileLayer(
            // A new layer per image, so old tiles never show under new ones.
            key: ValueKey(radar.tileUrlTemplate),
            urlTemplate: radar.tileUrlTemplate,
            userAgentPackageName: userAgentPackageName,
            maxNativeZoom: RadarFrame.maxNativeZoom,
            tileDisplay: const TileDisplay.instantaneous(opacity: 0.8),
            tileProvider: newTileProvider(),
          )
        else if (grid != null && gridHour != null)
          GridOverlayLayer(grid: grid, layer: layer, hour: gridHour),
        MarkerLayer(
          markers: [
            Marker(
              point: center,
              width: 36,
              height: 36,
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.location_on,
                size: 36,
                color: Color(0xFFD32F2F),
                shadows: [Shadow(blurRadius: 4, color: Color(0x66000000))],
              ),
            ),
          ],
        ),
        const _Attribution(),
      ],
    );
  }
}

/// The map and data sources must be credited wherever the map is shown.
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xB3FFFFFF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                '© OpenStreetMap contributors · RainViewer · Open-Meteo',
                style: TextStyle(fontSize: 9, color: Color(0xFF37474F)),
              ),
            ),
          ),
        ),
      );
}
