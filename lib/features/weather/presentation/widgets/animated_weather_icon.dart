import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_condition.dart';
import '../weather_formatters.dart';

/// A weather icon with a 3D look: gradient-filled glyph, soft glow halo and
/// drop shadow, all gently floating up and down.
class AnimatedWeatherIcon extends StatefulWidget {
  const AnimatedWeatherIcon({
    super.key,
    required this.condition,
    required this.isDay,
    this.size = 84,
  });

  final WeatherCondition condition;
  final bool isDay;
  final double size;

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Float forever, unless the user asked the system for less motion.
    final reduceMotion =
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (:glow, :top, :bottom) = iconPalette(widget.condition, widget.isDay);
    final iconData = iconFor(widget.condition, isDay: widget.isDay);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        // 0 = resting, 1 = floating up.
        final floatOffset = -8 * t;
        return SizedBox(
          width: widget.size,
          height: widget.size + 16,
          child: Stack(
            alignment: Alignment.center,
            // The halo is larger than the icon's layout box.
            clipBehavior: Clip.none,
            children: [
              // Soft glow halo behind the icon.
              Positioned(
                width: widget.size * 1.5,
                height: widget.size * 1.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        glow.withValues(alpha: 0.5),
                        glow.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              // Ground shadow: shrinks and fades as the icon lifts off.
              Positioned(
                bottom: 0,
                width: widget.size * (0.75 - 0.2 * t),
                height: widget.size * 0.16,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const OvalBorder(),
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3 - 0.15 * t),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              // The floating, gradient-filled glyph.
              Transform.translate(
                offset: Offset(0, floatOffset),
                child: Stack(
                  children: [
                    // The shadow is a separate layer because the mask below
                    // would tint it with the gradient.
                    Icon(
                      iconData,
                      size: widget.size,
                      color: Colors.transparent,
                      shadows: const [
                        Shadow(
                          color: Colors.black38,
                          offset: Offset(0, 4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [top, bottom],
                      ).createShader(bounds),
                      child: Icon(
                        iconData,
                        size: widget.size,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Colours shared by [AnimatedWeatherIcon] and the weather background.
({Color glow, Color top, Color bottom}) iconPalette(
  WeatherCondition condition,
  bool isDay,
) => switch (condition) {
  WeatherCondition.clear || WeatherCondition.mainlyClear =>
    isDay
        ? (
            glow: const Color(0xFFFFC107),
            top: const Color(0xFFFFF3B0),
            bottom: const Color(0xFFFB8C00),
          )
        : (
            glow: const Color(0xFF5C6BC0),
            top: const Color(0xFFB39DDB),
            bottom: const Color(0xFF283593),
          ),
  WeatherCondition.partlyCloudy =>
    isDay
        ? (
            glow: const Color(0xFF64B5F6),
            top: const Color(0xFFFDF6E3),
            bottom: const Color(0xFF5C9CE6),
          )
        : (
            glow: const Color(0xFF7986CB),
            top: const Color(0xFFB0BEC5),
            bottom: const Color(0xFF37474F),
          ),
  WeatherCondition.overcast => (
    glow: const Color(0xFF90A4AE),
    top: const Color(0xFFCFD8DC),
    bottom: const Color(0xFF546E7A),
  ),
  WeatherCondition.fog => (
    glow: const Color(0xFFB0BEC5),
    top: const Color(0xFFECEFF1),
    bottom: const Color(0xFF78909C),
  ),
  WeatherCondition.drizzle ||
  WeatherCondition.freezingDrizzle ||
  WeatherCondition.rain ||
  WeatherCondition.freezingRain ||
  WeatherCondition.rainShowers => (
    glow: const Color(0xFF42A5F5),
    top: const Color(0xFFB3E5FC),
    bottom: const Color(0xFF1976D2),
  ),
  WeatherCondition.snow ||
  WeatherCondition.snowGrains ||
  WeatherCondition.snowShowers => (
    glow: const Color(0xFF81D4FA),
    top: Colors.white,
    bottom: const Color(0xFF4FC3F7),
  ),
  WeatherCondition.thunderstorm || WeatherCondition.thunderstormWithHail => (
    glow: const Color(0xFF7C4DFF),
    top: const Color(0xFFFFD54F),
    bottom: const Color(0xFF311B92),
  ),
  WeatherCondition.unknown => (
    glow: const Color(0xFF9E9E9E),
    top: const Color(0xFFFAFAFA),
    bottom: const Color(0xFF616161),
  ),
};
