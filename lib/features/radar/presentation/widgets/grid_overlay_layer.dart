import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/map_layer.dart';
import '../../domain/entities/weather_grid.dart';
import '../layer_colors.dart';

/// Paints one forecast hour of a [WeatherGrid] over the map, blending
/// smoothly between grid points. A flutter_map layer: put it in
/// `FlutterMap.children`. Expects a map that can't be rotated.
class GridOverlayLayer extends StatelessWidget {
  const GridOverlayLayer({
    super.key,
    required this.grid,
    required this.layer,
    required this.hour,
  });

  final WeatherGrid grid;
  final MapLayer layer;
  final int hour;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GridPainter(
          grid: grid,
          layer: layer,
          hour: hour,
          camera: camera,
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.grid,
    required this.layer,
    required this.hour,
    required this.camera,
  });

  final WeatherGrid grid;
  final MapLayer layer;
  final int hour;
  final MapCamera camera;

  /// Each cell between four grid points is split this many times each way.
  static const _subdivisions = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final area = grid.area;
    final rows = (area.rows - 1) * _subdivisions;
    final columns = (area.columns - 1) * _subdivisions;
    double lat(int i) => area.south + (area.north - area.south) * i / rows;
    double lon(int j) => area.west + (area.east - area.west) * j / columns;

    // Project each line once, snapped to whole pixels so neighbouring cells
    // meet exactly: overlapping see-through cells would draw darker seams.
    final ys = [
      for (var i = 0; i <= rows; i++)
        camera
            .latLngToScreenOffset(LatLng(lat(i), area.west))
            .dy
            .roundToDouble(),
    ];
    final xs = [
      for (var j = 0; j <= columns; j++)
        camera
            .latLngToScreenOffset(LatLng(area.south, lon(j)))
            .dx
            .roundToDouble(),
    ];

    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < rows; i++) {
      final top = ys[i + 1];
      final bottom = ys[i];
      if (bottom < 0 || top > size.height) continue;
      final cellLat = (lat(i) + lat(i + 1)) / 2;
      for (var j = 0; j < columns; j++) {
        final left = xs[j];
        final right = xs[j + 1];
        if (right < 0 || left > size.width) continue;
        final value =
            grid.valueAt(layer, hour, cellLat, (lon(j) + lon(j + 1)) / 2);
        if (value == null) continue;
        final color = colorFor(layer, value);
        if (color.a == 0) continue;
        paint.color = color;
        canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.grid != grid ||
      old.layer != layer ||
      old.hour != hour ||
      old.camera != camera;
}
