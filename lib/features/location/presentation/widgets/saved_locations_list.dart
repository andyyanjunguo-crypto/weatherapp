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
  });

  final List<Location> locations;
  final Location selected;

  /// True while waiting for the device's position.
  final bool isLocating;
  final VoidCallback onUseDevicePosition;
  final ValueChanged<Location> onSelected;
  final ValueChanged<Location> onRemoved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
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
            child: Text('Saved cities', style: theme.textTheme.titleSmall),
          ),
        for (final location in locations)
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(location.name),
            subtitle:
                location.subtitle.isEmpty ? null : Text(location.subtitle),
            selected: location == selected,
            trailing: IconButton(
              tooltip: 'Remove ${location.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => onRemoved(location),
            ),
            onTap: () => onSelected(location),
          ),
      ],
    );
  }
}
