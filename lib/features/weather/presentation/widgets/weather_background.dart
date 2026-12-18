import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_condition.dart';
import 'falling_particles.dart';
import 'sky_painter.dart';

/// A full-screen, atmospheric sky that matches the current weather: drifting
/// clouds, sun or moon and stars, fog, lightning, rain and snow. It
/// cross-fades when conditions change.
///
/// [child] is drawn on the sky with [weatherSkyTheme], so put the whole
/// [Scaffold] inside: its background and app bar become transparent.
class WeatherBackground extends StatefulWidget {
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
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with TickerProviderStateMixin {
  /// One loop of the clouds, stars and fog: slow, like a real sky.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 4),
  );

  /// Time between lightning strikes.
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  bool _reduceMotion = false;

  bool get _stormy => switch (widget.condition) {
    WeatherCondition.thunderstorm ||
    WeatherCondition.thunderstormWithHail => true,
    _ => false,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.disableAnimationsOf(context);
    _updateAnimations();
  }

  @override
  void didUpdateWidget(WeatherBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimations();
  }

  /// Everything holds still when the user asked the system for less motion,
  /// and there is no lightning at all: it would be a flash.
  void _updateAnimations() {
    if (_reduceMotion) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
    if (_reduceMotion || !_stormy) {
      _flash
        ..stop()
        ..value = 0;
    } else if (!_flash.isAnimating) {
      _flash.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SkyPalette.of(widget.condition, isDay: widget.isDay);
    return Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<SkyPalette>(
          tween: SkyPaletteTween(end: palette),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (context, palette, _) => IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: SkyPainter(
                  palette: palette,
                  drift: _drift,
                  flash: _flash,
                ),
              ),
            ),
          ),
        ),
        FallingParticles(
          shower: Shower.of(
            isWet: widget.condition.isWet,
            isSnowy: widget.condition.isSnowy,
          ),
          child: Theme(data: weatherSkyTheme(), child: widget.child),
        ),
      ],
    );
  }
}

/// A soft shadow for text and icons drawn straight on the sky, with no panel
/// behind them, so they stay readable over bright clouds.
const skyTextShadows = [
  Shadow(color: Color(0x66000000), blurRadius: 12),
  Shadow(color: Color(0x33000000), offset: Offset(0, 1), blurRadius: 3),
];

/// Light text and translucent surfaces, for anything drawn on the sky.
ThemeData weatherSkyTheme() {
  const white = Colors.white;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Colors.lightBlue,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFFA8D8FF),
        onSurface: white,
        onSurfaceVariant: white.withValues(alpha: 0.78),
        primaryContainer: white.withValues(alpha: 0.16),
        onPrimaryContainer: white,
        outlineVariant: white.withValues(alpha: 0.2),
        surfaceContainerLow: white.withValues(alpha: 0.16),
      );
  final base = ThemeData(colorScheme: scheme);
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    dividerTheme: DividerThemeData(color: white.withValues(alpha: 0.14)),
    // Thin, airy numbers and headings.
    textTheme: text.copyWith(
      displayLarge: text.displayLarge?.copyWith(
        fontSize: 88,
        fontWeight: FontWeight.w200,
        letterSpacing: -2,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w300),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w300),
    ),
  );
}
