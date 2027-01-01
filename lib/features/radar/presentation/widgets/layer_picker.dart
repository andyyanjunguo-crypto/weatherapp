import 'package:material_ui/material_ui.dart';

import '../../domain/entities/map_layer.dart';

/// Three round buttons in a pill: rain, temperature, clouds.
class LayerPicker extends StatelessWidget {
  const LayerPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final MapLayer selected;
  final ValueChanged<MapLayer> onSelected;

  static IconData iconFor(MapLayer layer) => switch (layer) {
        MapLayer.precipitation => Icons.water_drop_outlined,
        MapLayer.temperature => Icons.thermostat,
        MapLayer.cloudCover => Icons.cloud_outlined,
      };

  @override
  Widget build(BuildContext context) => MapPill(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final layer in MapLayer.values)
              IconButton(
                key: ValueKey('map-layer-${layer.name}'),
                tooltip: layer.label,
                isSelected: layer == selected,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFF37474F),
                ).copyWith(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? const Color(0xFFFFFFFF)
                        : null,
                  ),
                ),
                icon: Icon(iconFor(layer), size: 20),
                onPressed: () => onSelected(layer),
              ),
          ],
        ),
      );
}

/// The frosted light capsule that controls sit in on top of the map.
class MapPill extends StatelessWidget {
  const MapPill({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xD9ECEFF1),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(blurRadius: 6, color: Color(0x33000000)),
          ],
        ),
        child: Padding(padding: const EdgeInsets.all(3), child: child),
      );
}
