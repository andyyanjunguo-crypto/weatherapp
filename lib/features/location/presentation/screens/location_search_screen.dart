import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../domain/entities/location.dart';
import '../../domain/usecases/search_locations.dart';
import '../providers/location_providers.dart';
import '../widgets/saved_locations_list.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  final _controller = TextEditingController();
  bool _isLocating = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // Refresh the hint and clear button.
    ref.read(locationSearchProvider.notifier).onQueryChanged(value);
  }

  /// Picking a search result also adds it to the saved cities.
  Future<void> _selectResult(Location location) => _run(() async {
        Navigator.of(context).pop();
        final saved = ref.read(savedLocationsProvider.notifier);
        await ref.read(selectedLocationProvider.notifier).select(location);
        await saved.add(location);
      });

  Future<void> _selectSaved(Location location) => _run(() async {
        Navigator.of(context).pop();
        await ref.read(selectedLocationProvider.notifier).select(location);
      });

  Future<void> _useDevicePosition() async {
    setState(() => _isLocating = true);
    await _run(() async {
      await ref.read(selectedLocationProvider.notifier).selectDevicePosition();
      if (mounted) Navigator.of(context).pop();
    });
    if (mounted) setState(() => _isLocating = false);
  }

  /// Runs [action], showing any failure in a snack bar.
  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessageFor(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(locationSearchProvider);
    final query = _controller.text;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('search-field'),
          controller: _controller,
          // With saved cities to pick from, the keyboard would be in the way.
          autofocus: ref.read(savedLocationsProvider).isEmpty,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search for a city',
            border: InputBorder.none,
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _controller.clear();
                      _onChanged('');
                    },
                  ),
          ),
          onChanged: _onChanged,
        ),
      ),
      body: query.isEmpty
          ? SavedLocationsList(
              locations: ref.watch(savedLocationsProvider),
              selected: ref.watch(selectedLocationProvider),
              isLocating: _isLocating,
              onUseDevicePosition: _useDevicePosition,
              onSelected: _selectSaved,
              onRemoved: (location) => _run(
                () => ref.read(savedLocationsProvider.notifier).remove(location),
              ),
              onReordered: (from, to) => _run(
                () => ref
                    .read(savedLocationsProvider.notifier)
                    .reorder(from: from, to: to),
              ),
            )
          : switch (results) {
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        AsyncError(:final error) => ErrorView(
            error: error,
            onRetry: () => ref
                .read(locationSearchProvider.notifier)
                .onQueryChanged(_controller.text),
          ),
        AsyncData(:final value) => _Results(
            query: query,
            locations: value,
            onSelected: _selectResult,
          ),
      },
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.locations,
    required this.onSelected,
  });

  final String query;
  final List<Location> locations;
  final ValueChanged<Location> onSelected;

  @override
  Widget build(BuildContext context) {
    if (!SearchLocations.isSearchable(query)) {
      return const _Hint(
        'Type at least ${SearchLocations.minQueryLength} characters to search.',
      );
    }
    if (locations.isEmpty) return _Hint('No places found for "${query.trim()}".');

    return ListView.separated(
      itemCount: locations.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final location = locations[i];
        return ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: Text(location.name),
          subtitle: location.subtitle.isEmpty ? null : Text(location.subtitle),
          onTap: () => onSelected(location),
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
}
