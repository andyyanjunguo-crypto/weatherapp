import 'package:material_ui/material_ui.dart';

/// One value in a [DetailGrid], such as "Pressure: 1021 hPa".
typedef Detail = ({IconData icon, String label, String value, String? note});

/// Two columns of small cards.
class DetailGrid extends StatelessWidget {
  const DetailGrid({super.key, required this.details});

  final List<Detail> details;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < details.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _DetailCard(details[i])),
                // The last card spans the full width if it has no neighbour.
                if (i + 1 < details.length)
                  Expanded(child: _DetailCard(details[i + 1])),
              ],
            ),
          ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard(this.detail);

  final Detail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final note = detail.note;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(detail.icon, size: 18, color: colors.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      detail.label,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(detail.value, style: theme.textTheme.titleLarge),
              if (note != null) Text(note, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
