import 'package:material_ui/material_ui.dart';

import '../../domain/entities/location.dart';

/// "Use my location", followed by the user's saved cities.
class SavedLocationsList extends StatelessWidget {
  const SavedLocationsList({
    super.key,
    required this.locations,
    required this.selected,
    required this.isLocating,
    required this.onUseDevicePosition,
    required this.onSelected,
    required this.onRemoved,
    this.onReordered,
  });

  final List<Location> locations;
  final Location selected;

  /// True while waiting for the device's position.
  final bool isLocating;
  final VoidCallback onUseDevicePosition;
  final ValueChanged<Location> onSelected;
  final ValueChanged<Location> onRemoved;

  /// Called with the old and new index when a city is dragged to a new
  /// place. Without it the list can't be rearranged.
  final void Function(int from, int to)? onReordered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onReordered = this.onReordered;
    final canReorder = onReordered != null && locations.length > 1;
    return ReorderableListView(
      buildDefaultDragHandles: false,
      // `to` is already adjusted for the slot the dragged city leaves.
      onReorderItem: (from, to) {
        if (to != from) onReordered?.call(from, to);
      },
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: isLocating
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            title: const Text('Use my location'),
            subtitle: selected.isDevicePosition ? Text(selected.name) : null,
            selected: selected.isDevicePosition,
            enabled: !isLocating,
            onTap: onUseDevicePosition,
          ),
          const Divider(height: 1),
          if (locations.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Cities you search for and pick are saved here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                canReorder
                    ? 'Saved cities · drag to reorder'
                    : 'Saved cities',
                style: theme.textTheme.titleSmall,
              ),
            ),
        ],
      ),
      children: [
        for (final (index, location) in locations.indexed)
          ListTile(
            key: ValueKey(location),
            leading: const Icon(Icons.location_city),
            title: Text(location.name),
            subtitle:
                location.subtitle.isEmpty ? null : Text(location.subtitle),
            selected: location == selected,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Remove ${location.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => onRemoved(location),
                ),
                if (canReorder)
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        Icons.drag_handle,
                        semanticLabel: 'Move ${location.name}',
                      ),
                    ),
                  ),
              ],
            ),
            onTap: () => onSelected(location),
          ),
      ],
    );
  }
}
