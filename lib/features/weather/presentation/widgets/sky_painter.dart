import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_condition.dart';

/// Everything that sets the mood of the sky for one kind of weather: a moody,
/// cinematic palette, so that light text stays readable on top of it.
@immutable
class SkyPalette {
  const SkyPalette({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.cloudLight,
    required this.cloudDark,
    required this.cloudCover,
    this.glow = const Color(0xFFFFFFFF),
    this.glowStrength = 0,
    this.moon = 0,
    this.stars = 0,
    this.haze = 0,
    this.lightning = 0,
  });

  /// The sky gradient, from the top of the screen to the bottom.
  final Color top;
  final Color middle;
  final Color bottom;

  /// Sunlit cloud tops and shaded cloud bottoms.
  final Color cloudLight;
  final Color cloudDark;

  /// How much of the sky is cloud: 0–1.
  final double cloudCover;

  /// The sun's or moon's halo, and how bright it is: 0–1.
  final Color glow;
  final double glowStrength;

  /// How visible the moon's disc and the stars are: 0–1.
  final double moon;
  final double stars;

  /// Low-lying fog banks: 0–1.
  final double haze;

  /// Lightning flashes: 0–1.
  final double lightning;

  static SkyPalette of(WeatherCondition condition, {required bool isDay}) {
    if (isDay) return _day(condition);
    return switch (condition) {
      WeatherCondition.clear => _clearNight,
      WeatherCondition.mainlyClear => _clearNight.withCloudCover(0.28),
      WeatherCondition.partlyCloudy => _partlyCloudyNight,
      _ => _day(condition).atNight(),
    };
  }

  static SkyPalette _day(WeatherCondition condition) => switch (condition) {
    WeatherCondition.clear => _clearDay,
    WeatherCondition.mainlyClear => _clearDay.withCloudCover(0.3),
    WeatherCondition.partlyCloudy => _partlyCloudyDay,
    WeatherCondition.overcast || WeatherCondition.unknown => _overcast,
    WeatherCondition.fog => _fog,
    WeatherCondition.drizzle ||
    WeatherCondition.freezingDrizzle ||
    WeatherCondition.rain ||
    WeatherCondition.freezingRain ||
    WeatherCondition.rainShowers => _rain,
    WeatherCondition.snow ||
    WeatherCondition.snowGrains ||
    WeatherCondition.snowShowers => _snow,
    WeatherCondition.thunderstorm ||
    WeatherCondition.thunderstormWithHail => _storm,
  };

  static const _clearDay = SkyPalette(
    top: Color(0xFF0B2E57),
    middle: Color(0xFF2A5F96),
    bottom: Color(0xFF3F5B7C),
    cloudLight: Color(0xFFF6F2EA),
    cloudDark: Color(0xFF8DA3BC),
    cloudCover: 0.14,
    glow: Color(0xFFFFC46B),
    glowStrength: 1,
  );

  static const _partlyCloudyDay = SkyPalette(
    top: Color(0xFF1C3A5C),
    middle: Color(0xFF46688A),
    bottom: Color(0xFF5E6E7D),
    cloudLight: Color(0xFFEEF0F2),
    cloudDark: Color(0xFF6F7F8F),
    cloudCover: 0.55,
    glow: Color(0xFFFFD9A0),
    glowStrength: 0.6,
  );

  static const _overcast = SkyPalette(
    top: Color(0xFF2B3036),
    middle: Color(0xFF50575F),
    bottom: Color(0xFF363B41),
    cloudLight: Color(0xFFC9CDD1),
    cloudDark: Color(0xFF4A5058),
    cloudCover: 0.95,
    glow: Color(0xFFE6E0D2),
    glowStrength: 0.15,
  );

  static const _fog = SkyPalette(
    top: Color(0xFF41474D),
    middle: Color(0xFF656C72),
    bottom: Color(0xFF4E545A),
    cloudLight: Color(0xFFD7DADD),
    cloudDark: Color(0xFF6A7076),
    cloudCover: 0.45,
    haze: 1,
  );

  static const _rain = SkyPalette(
    top: Color(0xFF1B2530),
    middle: Color(0xFF3A4855),
    bottom: Color(0xFF232D37),
    cloudLight: Color(0xFF9AA6B2),
    cloudDark: Color(0xFF2A3440),
    cloudCover: 1,
    haze: 0.25,
  );

  static const _snow = SkyPalette(
    top: Color(0xFF34404E),
    middle: Color(0xFF5E6D7D),
    bottom: Color(0xFF424F5E),
    cloudLight: Color(0xFFE6ECF2),
    cloudDark: Color(0xFF6B7888),
    cloudCover: 0.85,
    haze: 0.35,
  );

  static const _storm = SkyPalette(
    top: Color(0xFF0F1115),
    middle: Color(0xFF2A2E36),
    bottom: Color(0xFF16191E),
    cloudLight: Color(0xFF8D939C),
    cloudDark: Color(0xFF1D2026),
    cloudCover: 1,
    haze: 0.2,
    lightning: 1,
  );

  static const _clearNight = SkyPalette(
    top: Color(0xFF050914),
    middle: Color(0xFF0F1C3A),
    bottom: Color(0xFF1F2B52),
    cloudLight: Color(0xFF4A5878),
    cloudDark: Color(0xFF1A2440),
    cloudCover: 0.08,
    glow: Color(0xFFC9D6FF),
    glowStrength: 0.55,
    moon: 1,
    stars: 1,
  );

  static const _partlyCloudyNight = SkyPalette(
    top: Color(0xFF070C18),
    middle: Color(0xFF18233A),
    bottom: Color(0xFF263049),
    cloudLight: Color(0xFF5A6680),
    cloudDark: Color(0xFF1E273A),
    cloudCover: 0.5,
    glow: Color(0xFFC9D6FF),
    glowStrength: 0.35,
    moon: 1,
    stars: 0.6,
  );

  SkyPalette withCloudCover(double cover) => SkyPalette(
    top: top,
    middle: middle,
    bottom: bottom,
    cloudLight: cloudLight,
    cloudDark: cloudDark,
    cloudCover: cover,
    glow: glow,
    glowStrength: glowStrength,
    moon: moon,
    stars: stars,
    haze: haze,
    lightning: lightning,
  );

  /// The same weather after dark: no sun, and everything dimmer.
  SkyPalette atNight() {
    const night = Color(0xFF04060B);
    Color dim(Color c, double t) => Color.lerp(c, night, t)!;
    return SkyPalette(
      top: dim(top, 0.6),
      middle: dim(middle, 0.55),
      bottom: dim(bottom, 0.5),
      cloudLight: dim(cloudLight, 0.6),
      cloudDark: dim(cloudDark, 0.55),
      cloudCover: cloudCover,
      haze: haze * 0.6,
      lightning: lightning,
    );
  }

  static SkyPalette lerp(SkyPalette a, SkyPalette b, double t) => SkyPalette(
    top: Color.lerp(a.top, b.top, t)!,
    middle: Color.lerp(a.middle, b.middle, t)!,
    bottom: Color.lerp(a.bottom, b.bottom, t)!,
    cloudLight: Color.lerp(a.cloudLight, b.cloudLight, t)!,
    cloudDark: Color.lerp(a.cloudDark, b.cloudDark, t)!,
    cloudCover: lerpDouble(a.cloudCover, b.cloudCover, t)!,
    glow: Color.lerp(a.glow, b.glow, t)!,
    glowStrength: lerpDouble(a.glowStrength, b.glowStrength, t)!,
    moon: lerpDouble(a.moon, b.moon, t)!,
    stars: lerpDouble(a.stars, b.stars, t)!,
    haze: lerpDouble(a.haze, b.haze, t)!,
    lightning: lerpDouble(a.lightning, b.lightning, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is SkyPalette &&
      other.top == top &&
      other.middle == middle &&
      other.bottom == bottom &&
      other.cloudLight == cloudLight &&
      other.cloudDark == cloudDark &&
      other.cloudCover == cloudCover &&
      other.glow == glow &&
      other.glowStrength == glowStrength &&
      other.moon == moon &&
      other.stars == stars &&
      other.haze == haze &&
      other.lightning == lightning;

  @override
  int get hashCode => Object.hash(
    top,
    middle,
    bottom,
    cloudLight,
    cloudDark,
    cloudCover,
    glow,
    glowStrength,
    moon,
    stars,
    haze,
    lightning,
  );
}

class SkyPaletteTween extends Tween<SkyPalette> {
  SkyPaletteTween({super.begin, super.end});

  @override
  SkyPalette lerp(double t) => SkyPalette.lerp(begin!, end!, t);
}

/// Paints the whole sky: gradient, sun or moon and stars, drifting clouds,
/// fog banks, lightning and a vignette.
///
/// [drift] runs from 0 to 1 and loops; everything that moves makes a whole
/// number of trips per loop, so the loop is seamless. [flash] drives the
/// lightning.
class SkyPainter extends CustomPainter {
  SkyPainter({required this.palette, required this.drift, required this.flash})
    : super(repaint: Listenable.merge([drift, flash]));

  final SkyPalette palette;
  final Animation<double> drift;
  final Animation<double> flash;

  static final List<_Cloud> _clouds = _Cloud.generate(16);
  static final List<_Star> _stars = _Star.generate(90);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = drift.value;

    // Sky.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.top, palette.middle, palette.bottom],
          stops: const [0, 0.45, 1],
        ).createShader(rect),
    );

    _paintStars(canvas, size, t);
    _paintSunOrMoon(canvas, size);
    _paintClouds(canvas, size, t);
    _paintHaze(canvas, size, t);
    _paintLightning(canvas, size);
    _paintVignette(canvas, size);
  }

  void _paintStars(Canvas canvas, Size size, double t) {
    final visibility = palette.stars * (1 - palette.cloudCover * 0.7);
    if (visibility <= 0.01) return;
    final paint = Paint();
    for (final star in _stars) {
      final twinkle =
          0.55 +
          0.45 * math.sin(2 * math.pi * (t * star.twinkles + star.phase));
      paint.color = Colors.white.withValues(
        alpha: (visibility * star.brightness * twinkle).clamp(0, 1),
      );
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height * 0.65),
        star.radius,
        paint,
      );
    }
  }

  void _paintSunOrMoon(Canvas canvas, Size size) {
    final strength = palette.glowStrength;
    if (strength <= 0.01) return;
    final center = Offset(size.width * 0.78, size.height * 0.1);
    final haloRadius = size.width * 0.95;
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.glow.withValues(alpha: 0.6 * strength),
            palette.glow.withValues(alpha: 0.2 * strength),
            palette.glow.withValues(alpha: 0),
          ],
          stops: const [0, 0.3, 1],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );

    // A small, hot core inside a soft bloom, so it reads as light rather than
    // as a flat disc.
    final discRadius = size.width * (palette.moon > 0.5 ? 0.04 : 0.05);
    final core = Color.lerp(
      const Color(0xFFFFF4D6),
      const Color(0xFFEEF1FA),
      palette.moon,
    )!;
    final bloomRadius = discRadius * 4;
    // The moon's halo is faint, but its disc should still be bright.
    final disc = math.max(strength, palette.moon * 0.95);
    canvas.drawCircle(
      center,
      bloomRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: disc),
            core.withValues(alpha: disc),
            palette.glow.withValues(alpha: 0.45 * strength),
            palette.glow.withValues(alpha: 0),
          ],
          stops: const [0, 0.2, 0.32, 1],
        ).createShader(Rect.fromCircle(center: center, radius: bloomRadius)),
    );
  }

  void _paintClouds(Canvas canvas, Size size, double t) {
    final cover = palette.cloudCover;
    if (cover <= 0.01) return;
    // Back to front, so nearer clouds overlap farther ones.
    final visible = (_clouds.length * cover).ceil();
    final shaded = Color.lerp(palette.cloudLight, palette.cloudDark, 0.55)!;

    // One blur over the whole layer turns the puffs into soft, smoky volume.
    canvas.saveLayer(
      Offset.zero & size,
      Paint()
        ..imageFilter = ImageFilter.blur(
          sigmaX: 16,
          sigmaY: 16,
          tileMode: TileMode.decal,
        ),
    );
    for (final (i, cloud) in _clouds.take(visible).indexed) {
      // The last cloud fades in as cover rises, rather than popping in.
      final fade = math.min(1.0, _clouds.length * cover - i);
      final width = cloud.width * size.width;
      final travel = size.width + 2 * width;
      final x = ((cloud.x + t * cloud.laps) % 1) * travel - width;
      final y = cloud.y * size.height;
      final opacity = cloud.opacity * fade * (0.55 + 0.45 * cover);

      for (final puff in cloud.puffs) {
        final center = Offset(x + puff.dx * width, y + puff.dy * width);
        final radius = puff.radius * width;
        // Lit from above: the bright centre sits high in the puff, so its
        // underside is shaded. The circle is the gradient's own, so it fades
        // to nothing at its edge instead of being cut off.
        final light = center.translate(0, -radius * 0.35);
        final extent = radius * 1.15;
        canvas.drawCircle(
          light,
          extent,
          Paint()
            ..shader = RadialGradient(
              colors: [
                palette.cloudLight.withValues(alpha: opacity),
                shaded.withValues(alpha: opacity * 0.7),
                palette.cloudDark.withValues(alpha: opacity * 0.3),
                palette.cloudDark.withValues(alpha: 0),
              ],
              stops: const [0, 0.35, 0.7, 1],
            ).createShader(Rect.fromCircle(center: light, radius: extent)),
        );
      }
    }
    canvas.restore();

    // Under heavy cloud the whole sky takes on the clouds' colour.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = palette.cloudDark.withValues(alpha: 0.25 * cover * cover),
    );
  }

  void _paintHaze(Canvas canvas, Size size, double t) {
    final haze = palette.haze;
    if (haze <= 0.01) return;
    for (var i = 0; i < 5; i++) {
      final laps = i.isEven ? 1 : -1;
      final width = size.width * 1.8;
      final x = ((i * 0.23 + t * laps) % 1) * (size.width + width) - width / 2;
      final y = size.height * (0.3 + i * 0.15);
      final bank = Rect.fromCenter(
        center: Offset(x, y),
        width: width,
        height: size.height * 0.2,
      );
      canvas.drawOval(
        bank,
        Paint()
          ..shader = RadialGradient(
            colors: [
              palette.cloudLight.withValues(alpha: 0.32 * haze),
              palette.cloudLight.withValues(alpha: 0),
            ],
          ).createShader(bank),
      );
    }
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.cloudLight.withValues(alpha: 0),
            palette.cloudLight.withValues(alpha: 0.18 * haze),
          ],
        ).createShader(rect),
    );
  }

  void _paintLightning(Canvas canvas, Size size) {
    if (palette.lightning <= 0.01) return;
    final v = flash.value;
    double pulse(double at, double width) =>
        math.max(0, 1 - (v - at).abs() / width);
    final strength =
        palette.lightning *
        math.max(pulse(0.80, 0.012), 0.7 * pulse(0.835, 0.01));
    if (strength <= 0) return;

    final center = Offset(size.width * 0.3, size.height * 0.18);
    final radius = size.width * 1.1;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE8ECFF).withValues(alpha: 0.6 * strength),
            const Color(0xFFE8ECFF).withValues(alpha: 0.12 * strength),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Darker edges, like a photograph, and a darker top behind the app bar.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.2),
          radius: 1.2,
          colors: [Color(0x00000000), Color(0x59000000)],
          stops: [0.45, 1],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4D000000), Color(0x00000000)],
          stops: [0, 0.3],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.palette != palette || old.drift != drift || old.flash != flash;
}

class _Puff {
  const _Puff(this.dx, this.dy, this.radius);

  /// Offset from the cloud's centre and radius, as fractions of its width.
  final double dx;
  final double dy;
  final double radius;
}

class _Cloud {
  const _Cloud(this.x, this.y, this.width, this.opacity, this.laps, this.puffs);

  /// Starting position: [x] along its path, [y] as a fraction of the height.
  final double x;
  final double y;

  /// As a fraction of the screen width.
  final double width;
  final double opacity;

  /// Trips across the screen per loop.
  final int laps;
  final List<_Puff> puffs;

  /// Ordered far to near: farther clouds are higher, smaller, fainter and
  /// slower.
  static List<_Cloud> generate(int count) {
    final random = math.Random(11);
    return List.generate(count, (i) {
      final depth = i / (count - 1);
      final puffs = List.generate(7 + random.nextInt(5), (_) {
        final dx = (random.nextDouble() - 0.5) * 0.9;
        // Puffs near the middle are bigger and sit higher: a cumulus shape.
        final middle = 1 - (dx.abs() / 0.45);
        return _Puff(
          dx,
          (random.nextDouble() - 0.5) * 0.12 - 0.08 * middle,
          0.14 + 0.16 * middle + random.nextDouble() * 0.06,
        );
      });
      return _Cloud(
        random.nextDouble(),
        lerpDouble(0.02, 0.6, depth)! + random.nextDouble() * 0.25,
        lerpDouble(0.6, 1.3, depth)! + random.nextDouble() * 0.2,
        lerpDouble(0.35, 0.8, depth)!,
        depth > 0.5 ? 2 : 1,
        puffs,
      );
    });
  }
}

class _Star {
  const _Star(
    this.x,
    this.y,
    this.radius,
    this.brightness,
    this.twinkles,
    this.phase,
  );

  /// As fractions of the area the stars fill.
  final double x;
  final double y;
  final double radius;
  final double brightness;

  /// Twinkles per loop: a whole number, so the loop is seamless.
  final int twinkles;
  final double phase;

  static List<_Star> generate(int count) {
    final random = math.Random(3);
    return List.generate(count, (_) {
      final size = random.nextDouble();
      return _Star(
        random.nextDouble(),
        random.nextDouble(),
        0.5 + 1.1 * size * size,
        0.4 + 0.6 * random.nextDouble(),
        30 + random.nextInt(60),
        random.nextDouble(),
      );
    });
  }
}
