import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pollen.dart';
import 'glass_panel.dart';

/// Pollen levels by type. Only shown where pollen data exists (Europe).
class PollenCard extends StatelessWidget {
  const PollenCard({super.key, required this.pollen});

  final Pollen pollen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overall = pollen.overallLevel;
    final active = [
      for (final MapEntry(key: type, value: count) in pollen.counts.entries)
        if (type.levelFor(count) != PollenLevel.none) (type, count),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    return GlassPanel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.local_florist_outlined, size: 20),
                const SizedBox(width: 8),
                Text('Pollen', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              overall == PollenLevel.none
                  ? 'No pollen in the air right now'
                  : '${overall.description} overall',
              style: theme.textTheme.titleLarge,
            ),
            for (final (type, count) in active) ...[
              const SizedBox(height: 10),
              _PollenRow(type: type, count: count),
            ],
          ],
        ),
      ),
    );
  }
}

class _PollenRow extends StatelessWidget {
  const _PollenRow({required this.type, required this.count});

  final PollenType type;
  final double count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = type.levelFor(count);
    return MergeSemantics(
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(type.label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: level.index / PollenLevel.veryHigh.index,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: _colorFor(level),
                backgroundColor: theme.colorScheme.surfaceContainerLow,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 76,
            child: Text(
              level.description,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  static Color _colorFor(PollenLevel level) => switch (level) {
        PollenLevel.none => const Color(0xFF26A69A),
        PollenLevel.low => const Color(0xFF66BB6A),
        PollenLevel.moderate => const Color(0xFFFFB300),
        PollenLevel.high => const Color(0xFFEF5350),
        PollenLevel.veryHigh => const Color(0xFFAD1457),
      };
}
