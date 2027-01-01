import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';
import 'glass_panel.dart';

enum HourlyChartKind {
  temperature('Temperature', Icons.thermostat),
  rain('Rain', Icons.water_drop_outlined),
  wind('Wind', Icons.air);

  const HourlyChartKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Charts of temperature, chance of rain and wind for each hour, scrolling
/// sideways.
class HourlyChartCard extends StatefulWidget {
  const HourlyChartCard({
    super.key,
    required this.hours,
    required this.units,
    this.startsNow = false,
  });

  final List<HourlyForecast> hours;
  final UnitPreferences units;

  /// Labels the first hour "Now".
  final bool startsNow;

  /// Horizontal room for each hour.
  static const hourWidth = 52.0;
  static const chartHeight = 150.0;

  @override
  State<HourlyChartCard> createState() => _HourlyChartCardState();
}

class _HourlyChartCardState extends State<HourlyChartCard> {
  var _kind = HourlyChartKind.temperature;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = widget.hours;
    // Wind needs data that older saved forecasts lack.
    final kinds = [
      HourlyChartKind.temperature,
      HourlyChartKind.rain,
      if (hours.any((h) => h.windSpeed != null)) HourlyChartKind.wind,
    ];
    final kind = kinds.contains(_kind) ? _kind : HourlyChartKind.temperature;

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Charts', style: theme.textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Wrap(
              spacing: 6,
              children: [
                for (final k in kinds)
                  ChoiceChip(
                    key: ValueKey('chart-${k.name}'),
                    avatar: Icon(k.icon, size: 16),
                    label: Text(k.label),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    selected: k == kind,
                    onSelected: (_) => setState(() => _kind = k),
                  ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Semantics(
              container: true,
              label: _describe(kind),
              child: CustomPaint(
                size: Size(
                  hours.length * HourlyChartCard.hourWidth,
                  HourlyChartCard.chartHeight,
                ),
                painter: _HourlyChartPainter(
                  kind: kind,
                  hours: hours,
                  units: widget.units,
                  startsNow: widget.startsNow,
                  textStyle: theme.textTheme.bodySmall ?? const TextStyle(),
                  lineColor: theme.colorScheme.onSurface,
                  accent: switch (kind) {
                    HourlyChartKind.temperature => const Color(0xFFFFB74D),
                    HourlyChartKind.rain => const Color(0xFF4FC3F7),
                    HourlyChartKind.wind => const Color(0xFF80CBC4),
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A one-line summary for screen readers, which can't see the chart.
  String _describe(HourlyChartKind kind) {
    final hours = widget.hours;
    if (hours.isEmpty) return '';
    final units = widget.units;
    switch (kind) {
      case HourlyChartKind.temperature:
        final temps = hours.map((h) => h.temperature);
        return 'Temperature chart: from '
            '${formatTemperature(temps.reduce(math.min), units)} to '
            '${formatTemperature(temps.reduce(math.max), units)}';
      case HourlyChartKind.rain:
        final chances = hours.map((h) => h.precipitationProbability ?? 0);
        return 'Rain chart: chance of rain up to ${chances.reduce(math.max)}%';
      case HourlyChartKind.wind:
        final winds = hours.map((h) => h.windSpeed ?? 0);
        return 'Wind chart: up to '
            '${formatWindSpeed(winds.reduce(math.max), units)}';
    }
  }
}

class _HourlyChartPainter extends CustomPainter {
  _HourlyChartPainter({
    required this.kind,
    required this.hours,
    required this.units,
    required this.startsNow,
    required this.textStyle,
    required this.lineColor,
    required this.accent,
  });

  final HourlyChartKind kind;
  final List<HourlyForecast> hours;
  final UnitPreferences units;
  final bool startsNow;
  final TextStyle textStyle;
  final Color lineColor;
  final Color accent;

  static const _labelHeight = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (hours.isEmpty) return;
    const w = HourlyChartCard.hourWidth;
    // Time labels along the bottom.
    final bottom = size.height - _labelHeight;
    for (final (i, hour) in hours.indexed) {
      final label = startsNow && i == 0 ? 'Now' : formatHour(hour.time, units);
      _text(canvas, label, Offset(i * w + w / 2, bottom + 2), above: false);
    }
    // Room above the plot for value labels.
    final plot = Rect.fromLTRB(0, _labelHeight + 4, size.width, bottom - 22);
    switch (kind) {
      case HourlyChartKind.temperature:
        _paintLine(
          canvas,
          plot,
          [for (final h in hours) h.temperature],
          (v) => formatTemperature(v, units),
        );
      case HourlyChartKind.rain:
        _paintRain(canvas, plot, bottom);
      case HourlyChartKind.wind:
        _paintLine(
          canvas,
          plot,
          [for (final h in hours) h.windSpeed ?? 0],
          (v) => '${units.windSpeed.fromKilometres(v).round()}',
          minimumRange: 10,
          floorAtZero: true,
        );
        _paintWindArrows(canvas, bottom);
    }
  }

  void _paintLine(
    Canvas canvas,
    Rect plot,
    List<double> values,
    String Function(double) label, {
    double minimumRange = 4,
    bool floorAtZero = false,
  }) {
    const w = HourlyChartCard.hourWidth;
    var low = values.reduce(math.min);
    var high = values.reduce(math.max);
    if (floorAtZero) low = 0;
    // Keep small changes from looking dramatic.
    if (high - low < minimumRange) {
      final middle = (high + low) / 2;
      low = floorAtZero ? 0 : middle - minimumRange / 2;
      high = low + minimumRange;
    }
    Offset point(int i) => Offset(
          i * w + w / 2,
          plot.bottom - (values[i] - low) / (high - low) * plot.height,
        );

    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      // A gentle curve through each point.
      final previous = point(i - 1);
      final current = point(i);
      final midX = (previous.dx + current.dx) / 2;
      path.cubicTo(midX, previous.dy, midX, current.dy, current.dx, current.dy);
    }
    final fill = Path.from(path)
      ..lineTo(point(values.length - 1).dx, plot.bottom + 20)
      ..lineTo(point(0).dx, plot.bottom + 20)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accent.withValues(alpha: 0.35), accent.withValues(alpha: 0)],
        ).createShader(plot.inflate(20)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < values.length; i++) {
      final p = point(i);
      canvas.drawCircle(p, 3, Paint()..color = accent);
      _text(canvas, label(values[i]), p.translate(0, -6), above: true);
    }
  }

  void _paintRain(Canvas canvas, Rect plot, double bottom) {
    const w = HourlyChartCard.hourWidth;
    final barPaint = Paint()..color = accent;
    final trackPaint = Paint()..color = lineColor.withValues(alpha: 0.08);
    for (final (i, hour) in hours.indexed) {
      final chance = hour.precipitationProbability;
      final x = i * w + w / 2;
      final track = RRect.fromRectAndRadius(
        Rect.fromLTRB(x - 9, plot.top + 14, x + 9, plot.bottom),
        const Radius.circular(4),
      );
      canvas.drawRRect(track, trackPaint);
      if (chance == null) continue;
      final top = plot.bottom - (plot.bottom - plot.top - 14) * chance / 100;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 9, top, x + 9, plot.bottom),
          const Radius.circular(4),
        ),
        barPaint,
      );
      _text(canvas, '$chance%', Offset(x, plot.top + 12), above: true);
      final amount = hour.precipitation;
      if (amount != null && amount >= 0.1) {
        final shown = units.precipitation
            .fromMillimetres(amount)
            .toStringAsFixed(units.precipitation.decimals);
        _text(canvas, shown, Offset(x, plot.bottom + 4), above: false);
      }
    }
  }

  void _paintWindArrows(Canvas canvas, double bottom) {
    const w = HourlyChartCard.hourWidth;
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    for (final (i, hour) in hours.indexed) {
      final direction = hour.windDirection;
      if (direction == null) continue;
      final center = Offset(i * w + w / 2, bottom - 10);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      // Point the way the wind blows *to*.
      canvas.rotate((direction + 180) * math.pi / 180);
      canvas.drawPath(
        Path()
          ..moveTo(0, -7)
          ..lineTo(5, 6)
          ..lineTo(0, 3)
          ..lineTo(-5, 6)
          ..close(),
        paint,
      );
      canvas.restore();
    }
  }

  void _text(Canvas canvas, String text, Offset anchor, {required bool above}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: textStyle.copyWith(color: lineColor)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        anchor.dx - painter.width / 2,
        above ? anchor.dy - painter.height : anchor.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(_HourlyChartPainter old) =>
      old.kind != kind ||
      old.hours != hours ||
      old.units != units ||
      old.textStyle != textStyle ||
      old.lineColor != lineColor ||
      old.accent != accent;
}
