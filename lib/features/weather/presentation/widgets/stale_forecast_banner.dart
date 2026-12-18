import 'package:material_ui/material_ui.dart';

/// Explains that a saved forecast is shown because updating failed.
class StaleForecastBanner extends StatelessWidget {
  const StaleForecastBanner({super.key, required this.updatedAt});

  /// When the saved forecast was current, e.g. "Fri 14:45".
  final String updatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colors.errorContainer,
      child: ListTile(
        leading: Icon(Icons.cloud_off, color: colors.onErrorContainer),
        title: Text(
          'Couldn\'t update. Showing the saved forecast from $updatedAt. '
          'Pull down to try again.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: colors.onErrorContainer),
        ),
      ),
    );
  }
}
