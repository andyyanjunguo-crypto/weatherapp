import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_condition.dart';
import 'animated_weather_icon.dart';
import 'falling_particles.dart';

/// Full-screen gradient that reflects the current weather and cross-fades
/// smoothly when conditions change, with falling rain or snow.
class WeatherBackground extends StatelessWidget {
  const WeatherBackground({
    super.key,
    required this.condition,
    required this.isDay,
    required this.child,
  });

  final WeatherCondition condition;
  final bool isDay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (:glow, :top, :bottom) = iconPalette(condition, isDay);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            top.withValues(alpha: 0.92),
            glow.withValues(alpha: 0.85),
            bottom.withValues(alpha: 0.9),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (condition.isWet)
            FallingParticles(
              key: ValueKey(condition.isSnowy),
              isSnow: condition.isSnowy,
            ),
          child,
        ],
      ),
    );
  }
}
