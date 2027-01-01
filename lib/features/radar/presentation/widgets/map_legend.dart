import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../../weather/presentation/weather_formatters.dart';
import '../../domain/entities/map_layer.dart';
import '../layer_colors.dart';

/// A colour bar explaining the current layer.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key, required this.layer, required this.units});

  final MapLayer layer;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final stops = colorStopsFor(layer);
    final (start, end) = switch (layer) {
      MapLayer.precipitation => ('Light', 'Heavy'),
      MapLayer.temperature => (
          formatTemperature(stops.first.$1, units),
          formatTemperature(stops.last.$1, units),
        ),
      MapLayer.cloudCover => ('Clear', 'Overcast'),
    };
    const style = TextStyle(fontSize: 11, color: Color(0xFF37474F));
    return ExcludeSemantics(
      child: Row(
        children: [
          Text(start, style: style),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    for (final (_, color) in stops) color.withValues(alpha: 1),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(end, style: style),
        ],
      ),
    );
  }
}
