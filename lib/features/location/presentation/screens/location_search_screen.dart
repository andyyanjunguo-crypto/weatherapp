import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../domain/entities/location.dart';
import '../../domain/usecases/search_locations.dart';
import '../providers/location_providers.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // Refresh the hint and clear button.
    ref.read(locationSearchProvider.notifier).onQueryChanged(value);
  }

  void _select(Location location) {
    ref.read(selectedLocationProvider.notifier).select(location);
    Navigator.of(context).pop();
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
          autofocus: true,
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
      body: switch (results) {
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
            onSelected: _select,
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
