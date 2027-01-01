import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../weather/presentation/weather_formatters.dart';
import '../../domain/entities/notification_preferences.dart';
import '../providers/notification_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(notificationPreferencesProvider);
    final units = ref.watch(unitsProvider);
    final hour = DateTime(2000, 1, 1, preferences.summaryHour);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('daily-summary-switch'),
            secondary: const Icon(Icons.wb_sunny_outlined),
            title: const Text('Daily forecast'),
            subtitle: const Text('The day ahead, each morning'),
            value: preferences.dailySummary,
            onChanged: (on) => _set(
              context,
              ref,
              preferences.copyWith(dailySummary: on),
            ),
          ),
          ListTile(
            enabled: preferences.dailySummary,
            leading: const Icon(Icons.schedule),
            title: const Text('Send from'),
            trailing: Text(formatHour(hour, units)),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: preferences.summaryHour, minute: 0),
                helpText: 'Send the daily forecast from',
              );
              if (picked == null || !context.mounted) return;
              await _set(
                context,
                ref,
                preferences.copyWith(summaryHour: picked.hour),
              );
            },
          ),
          const Divider(),
          SwitchListTile(
            key: const Key('rain-alerts-switch'),
            secondary: const Icon(Icons.umbrella_outlined),
            title: const Text('Rain alerts'),
            subtitle: const Text('When rain is due within the hour'),
            value: preferences.rainAlerts,
            onChanged: (on) =>
                _set(context, ref, preferences.copyWith(rainAlerts: on)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Notifications are for the place shown in the app. They rely '
              'on background checks, which your phone may delay to save '
              'battery, so they can arrive late, especially on iPhone.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences preferences,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final allowed =
          await ref.read(notificationPreferencesProvider.notifier).set(preferences);
      if (!allowed) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are turned off for this app. You can allow them '
              'in your phone\'s settings.',
            ),
          ),
        );
      }
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessageFor(e))));
    }
  }
}
