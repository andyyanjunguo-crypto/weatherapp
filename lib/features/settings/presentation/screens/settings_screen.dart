import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../notifications/presentation/screens/notification_settings_screen.dart';
import '../../domain/entities/timezone_option.dart';
import '../../domain/entities/unit_preferences.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(timezoneProvider);
    final units = ref.watch(unitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            subtitle: const Text('Daily forecast and rain alerts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationSettingsScreen(),
              ),
            ),
          ),
          const Divider(),
          _Choice<TemperatureUnit>(
            title: 'Temperature',
            options: {
              for (final unit in TemperatureUnit.values) unit: unit.label,
            },
            selected: units.temperature,
            onSelected: (value) =>
                _setUnits(context, ref, units.copyWith(temperature: value)),
          ),
          _Choice<WindSpeedUnit>(
            title: 'Wind speed',
            options: {
              for (final unit in WindSpeedUnit.values) unit: unit.symbol,
            },
            selected: units.windSpeed,
            onSelected: (value) =>
                _setUnits(context, ref, units.copyWith(windSpeed: value)),
          ),
          _Choice<PrecipitationUnit>(
            title: 'Rain and snow',
            options: {
              for (final unit in PrecipitationUnit.values) unit: unit.label,
            },
            selected: units.precipitation,
            onSelected: (value) =>
                _setUnits(context, ref, units.copyWith(precipitation: value)),
          ),
          _Choice<PressureUnit>(
            title: 'Pressure',
            options: {
              for (final unit in PressureUnit.values) unit: unit.symbol,
            },
            selected: units.pressure,
            onSelected: (value) =>
                _setUnits(context, ref, units.copyWith(pressure: value)),
          ),
          _Choice<TimeFormat>(
            title: 'Time format',
            options: {
              for (final format in TimeFormat.values) format: format.label,
            },
            selected: units.timeFormat,
            onSelected: (value) =>
                _setUnits(context, ref, units.copyWith(timeFormat: value)),
          ),
          const Divider(),
          const ListTile(
            title: Text('Timezone'),
            subtitle: Text('Times in the forecast are shown in this timezone.'),
          ),
          for (final option in TimezoneOption.supported)
            ListTile(
              key: ValueKey('timezone-${option.id}'),
              title: Text(option.label),
              subtitle: option.id == TimezoneOption.autoId
                  ? null
                  : Text(option.id),
              selected: option.id == selected,
              trailing: option.id == selected ? const Icon(Icons.check) : null,
              onTap: () => _select(context, ref, option.id),
            ),
        ],
      ),
    );
  }

  Future<void> _select(BuildContext context, WidgetRef ref, String id) =>
      _save(context, () => ref.read(timezoneProvider.notifier).setTimezone(id));

  Future<void> _setUnits(
    BuildContext context,
    WidgetRef ref,
    UnitPreferences units,
  ) =>
      _save(context, () => ref.read(unitsProvider.notifier).setUnits(units));

  Future<void> _save(
    BuildContext context,
    Future<void> Function() save,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await save();
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessageFor(e))));
    }
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final MapEntry(key: value, value: label) in options.entries)
                ChoiceChip(
                  label: Text(label),
                  selected: value == selected,
                  onSelected: (_) => onSelected(value),
                ),
            ],
          ),
        ),
      );
}
