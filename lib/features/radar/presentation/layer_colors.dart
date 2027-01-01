import 'package:material_ui/material_ui.dart';

import '../domain/entities/map_layer.dart';

/// A value and the colour it is drawn in. Values between stops blend.
typedef ColorStop = (double value, Color color);

/// Colour scales for the forecast layers. Rain uses blues, like the radar
/// images, so the animation flows from past to forecast without a jump.
List<ColorStop> colorStopsFor(MapLayer layer) => switch (layer) {
      MapLayer.precipitation => const [
          (0.1, Color(0x0081D4FA)),
          (0.3, Color(0x9981D4FA)),
          (1, Color(0xCC29B6F6)),
          (3, Color(0xDD1E88E5)),
          (8, Color(0xEE3949AB)),
          (20, Color(0xFFAB47BC)),
        ],
      MapLayer.temperature => const [
          (-20, Color(0x997E57C2)),
          (-10, Color(0x993F51B5)),
          (0, Color(0x9929B6F6)),
          (10, Color(0x9966BB6A)),
          (20, Color(0x99FFEE58)),
          (30, Color(0x99FFA726)),
          (40, Color(0x99E53935)),
        ],
      MapLayer.cloudCover => const [
          (10, Color(0x00546E7A)),
          (50, Color(0x66546E7A)),
          (100, Color(0xAA455A64)),
        ],
    };

/// Transparent below the first stop, so dry or clear areas show the map.
Color colorFor(MapLayer layer, double value) {
  final stops = colorStopsFor(layer);
  if (value <= stops.first.$1) {
    return layer == MapLayer.temperature
        ? stops.first.$2
        : const Color(0x00000000);
  }
  for (var i = 1; i < stops.length; i++) {
    final (high, highColor) = stops[i];
    if (value <= high) {
      final (low, lowColor) = stops[i - 1];
      return Color.lerp(lowColor, highColor, (value - low) / (high - low))!;
    }
  }
  return stops.last.$2;
}
