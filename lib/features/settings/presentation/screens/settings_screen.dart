import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../domain/entities/timezone_option.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(timezoneProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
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

  Future<void> _select(BuildContext context, WidgetRef ref, String id) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(timezoneProvider.notifier).setTimezone(id);
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessageFor(e))));
    }
  }
}
