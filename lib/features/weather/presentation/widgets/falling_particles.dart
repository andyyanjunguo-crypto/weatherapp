import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// The kind of shower [FallingParticles] shows.
enum Shower {
  none,
  rain,
  snow;

  static Shower of({required bool isWet, required bool isSnowy}) =>
      !isWet ? none : (isSnowy ? snow : rain);
}

/// Cartoon rain or snow around [child]: outlined raindrops that splash when
/// they land and gather into a puddle, or outlined snowballs that bounce,
/// squash and slowly build a snowbank.
///
/// Particles fall behind [child], so they never cover text. Where they land,
/// a strip along the bottom of the screen ([groundClearance] high), is drawn
/// in front of it, or the landings and the pile would be hidden behind
/// whatever scrolls there. Scrolling content should end with that much
/// padding, so the last of it can be scrolled clear.
///
/// Shows nothing when the user asked the system for less motion.
class FallingParticles extends StatefulWidget {
  const FallingParticles({
    super.key,
    required this.shower,
    required this.child,
  });

  final Shower shower;
  final Widget child;

  /// The tallest the ground strip gets: the full snowbank.
  static double get groundClearance => _ShowerStyle.snow.groundHeight;

  @override
  State<FallingParticles> createState() => _FallingParticlesState();
}

class _FallingParticlesState extends State<FallingParticles>
    with SingleTickerProviderStateMixin {
  /// Seconds since the shower began. The puddle or snowbank grows with it.
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value = elapsed.inMicroseconds / 1e6,
  );
  bool _reduceMotion = false;

  bool get _showing => widget.shower != Shower.none && !_reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.disableAnimationsOf(context);
    _updateTicker(restart: false);
  }

  @override
  void didUpdateWidget(FallingParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A different shower starts from dry ground.
    _updateTicker(restart: oldWidget.shower != widget.shower);
  }

  void _updateTicker({required bool restart}) {
    if (restart || !_showing) _ticker.stop();
    if (_showing && !_ticker.isActive) {
      _seconds.value = 0;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = switch (widget.shower) {
      Shower.rain => _ShowerStyle.rain,
      Shower.snow => _ShowerStyle.snow,
      Shower.none => null,
    };
    // Always the same three children, so that [child] keeps its state (such
    // as its scroll position) when the weather changes.
    Widget layer({required bool front}) => IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: style == null || _reduceMotion
              ? null
              : _ShowerPainter(style: style, seconds: _seconds, front: front),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [layer(front: false), widget.child, layer(front: true)],
    );
  }
}

const _outline = Color(0xFF0E1824);
const _rainFill = Color(0xFFBFE4FF);
const _puddleFill = Color(0xFF7FBDEB);
const _snowTop = Color(0xFFFFFFFF);
const _snowShade = Color(0xFFD6E4F2);

/// How a shower looks and moves. Lengths are logical pixels.
@immutable
class _ShowerStyle {
  const _ShowerStyle({
    required this.isSnow,
    required this.count,
    required this.minRadius,
    required this.maxRadius,
    required this.minSpeed,
    required this.maxSpeed,
    required this.spawnTop,
    required this.pileMax,
    required this.pileSeconds,
    this.sway = 0,
    this.slant = 0,
  });

  final bool isSnow;
  final int count;

  /// Near particles are bigger and faster than far ones.
  final double minRadius;
  final double maxRadius;

  /// Falling speed, in pixels per second.
  final double minSpeed;
  final double maxSpeed;

  /// Where particles appear: just above the screen.
  final double spawnTop;

  /// The puddle's or snowbank's full height, and how many seconds it takes to
  /// get most of the way there.
  final double pileMax;
  final double pileSeconds;

  /// Side-to-side drift of snow, and wind-blown slant of rain (sideways
  /// pixels per pixel of fall).
  final double sway;
  final double slant;

  static const stroke = 1.4;

  /// The strip along the bottom that is drawn in front of the content: the
  /// full pile plus room for splashes and bounces.
  double get groundHeight => pileMax + (isSnow ? 14 : 16);

  /// Up to this fraction of a fall's duration is spent waiting between falls,
  /// so that particles don't arrive in a steady stream.
  static const idle = 0.3;

  static const rain = _ShowerStyle(
    isSnow: false,
    count: 70,
    minRadius: 1.8,
    maxRadius: 3.6,
    minSpeed: 520,
    maxSpeed: 900,
    spawnTop: -30,
    pileMax: 7,
    pileSeconds: 60,
    slant: -0.12,
  );

  static const snow = _ShowerStyle(
    isSnow: true,
    count: 55,
    minRadius: 2.4,
    maxRadius: 5.5,
    minSpeed: 45,
    maxSpeed: 95,
    spawnTop: -20,
    // Kept low, so the bank stays along the bottom edge, mostly behind the
    // home indicator, and doesn't sit behind much text.
    pileMax: 30,
    pileSeconds: 120,
    sway: 14,
  );
}

/// Deterministic in time: each particle's whole life is worked out from the
/// clock, so the painter keeps no state between frames.
class _ShowerPainter extends CustomPainter {
  _ShowerPainter({
    required this.style,
    required this.seconds,
    required this.front,
  }) : super(repaint: seconds);

  final _ShowerStyle style;
  final ValueListenable<double> seconds;

  /// The ground strip, in front of the content, rather than the sky behind
  /// it.
  final bool front;

  final Paint _fill = Paint();
  final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = seconds.value;
    final groundTop = size.height - style.groundHeight;
    // The pile first, so landing snow sits on top of it.
    if (front) _paintPile(canvas, size, t);
    for (var i = 0; i < style.count; i++) {
      _paintParticle(canvas, size, t, i, groundTop);
    }
  }

  // --- The puddle or snowbank -------------------------------------------------

  double _grown(double t) => 1 - math.exp(-t / style.pileSeconds);

  /// The pile's height at [x]: a bumpy snowbank, or a gently rippling puddle.
  double _pileHeight(double x, Size size, double t) {
    final u = x / (size.width / 2.5);
    const tau = 2 * math.pi;
    final shape = style.isSnow
        ? 0.7 +
              0.3 *
                  (0.55 * math.sin(tau * (u * 0.9 + 0.13)) +
                      0.3 * math.sin(tau * (u * 2.3 + 0.61)) +
                      0.15 * math.sin(tau * (u * 5.1 + 0.37)))
        : 1 + 0.12 * math.sin(tau * (u * 1.5 + t * 0.35));
    return style.pileMax * _grown(t) * shape;
  }

  void _paintPile(Canvas canvas, Size size, double t) {
    final height = style.pileMax * _grown(t);
    if (height < 0.3) return;

    const step = 4.0;
    final surface = Path();
    for (var x = 0.0; x < size.width + step; x += step) {
      final clamped = math.min(x, size.width);
      final y = size.height - _pileHeight(clamped, size, t);
      x == 0 ? surface.moveTo(clamped, y) : surface.lineTo(clamped, y);
    }
    final body = Path.from(surface)
      ..lineTo(size.width, size.height + 2)
      ..lineTo(0, size.height + 2)
      ..close();

    if (style.isSnow) {
      // Opaque white, or the shader is dimmed by the last particle's alpha.
      _fill.color = const Color(0xFFFFFFFF);
      _fill.shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_snowTop, _snowShade],
          ).createShader(
            Rect.fromLTRB(0, size.height - height, size.width, size.height),
          );
    } else {
      _fill.color = _puddleFill.withValues(alpha: 0.6);
    }
    canvas.drawPath(body, _fill);
    _fill.shader = null;

    _line
      ..strokeWidth = _ShowerStyle.stroke * 1.1
      ..color = _outline.withValues(alpha: 0.85);
    canvas.drawPath(surface, _line);
    if (!style.isSnow) {
      // A glint on the water, just under its surface.
      _line
        ..strokeWidth = _ShowerStyle.stroke * 0.8
        ..color = Colors.white.withValues(alpha: 0.35);
      canvas.drawPath(surface.shift(const Offset(0, 2.5)), _line);
    }
  }

  // --- Particles ---------------------------------------------------------------

  /// Each particle falls, lands, waits, and falls again somewhere new.
  void _paintParticle(
    Canvas canvas,
    Size size,
    double t,
    int i,
    double groundTop,
  ) {
    final s = style;
    final depth = _rand(i, 0, 1);
    final radius = lerpDouble(s.minRadius, s.maxRadius, depth)!;
    final speed = lerpDouble(s.minSpeed, s.maxSpeed, depth)!;
    final alpha = 0.6 + 0.4 * depth;
    final landing = s.isSnow ? 1.3 : 0.45;

    final nominal = (size.height - s.spawnTop) / speed;
    final period =
        nominal + landing + _rand(i, 0, 2) * nominal * _ShowerStyle.idle;
    final u = t + _rand(i, 0, 3) * period;
    final trip = (u / period).floor();
    final local = u - trip * period;

    // Picked where it lands, so the ground is evenly covered whatever the
    // wind.
    final landX = _rand(i, trip, 4) * size.width;
    final ground = size.height - _pileHeight(landX, size, t);
    final fall = (ground - s.spawnTop) / speed;
    if (fall <= 0) return;

    if (local < fall) {
      final y = s.spawnTop + speed * local;
      // Each layer draws only its own part of the fall.
      if ((y >= groundTop) != front) return;
      var x = landX - s.slant * (ground - y);
      if (s.sway > 0) {
        // Measured from the landing spot, so the drift ends exactly there.
        const wobble = 1.6;
        final phase = _rand(i, trip, 5) * 2 * math.pi;
        x +=
            s.sway *
            (math.sin(phase + wobble * local) -
                math.sin(phase + wobble * fall));
      }
      if (s.isSnow) {
        _snowball(canvas, Offset(x, y), radius, 1, 1, alpha);
      } else {
        _raindrop(canvas, Offset(x, y), radius, alpha);
      }
    } else if (front && local < fall + landing) {
      final p = (local - fall) / landing;
      if (s.isSnow) {
        _snowLanding(canvas, landX, ground, radius, p, alpha);
      } else {
        _splash(canvas, landX, ground, radius, p, alpha, i, trip, landing);
      }
    }
  }

  /// Filled, then outlined with a line that suits its size: small shapes get
  /// a thinner line, so they don't turn into dark dots.
  void _outlined(
    Canvas canvas,
    Path path,
    Color fill,
    double alpha,
    double radius,
  ) {
    _fill.color = fill.withValues(alpha: alpha);
    canvas.drawPath(path, _fill);
    _line
      ..strokeWidth = (radius * 0.45).clamp(0.6, _ShowerStyle.stroke)
      ..color = _outline.withValues(alpha: 0.9 * alpha);
    canvas.drawPath(path, _line);
  }

  /// A teardrop, round end first, tilted to follow the wind.
  void _raindrop(Canvas canvas, Offset center, double r, double alpha) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-math.atan(style.slant));
    final drop = Path()
      ..moveTo(0, -2.3 * r)
      ..cubicTo(0.35 * r, -1.4 * r, r, -0.75 * r, r, 0)
      ..arcToPoint(Offset(-r, 0), radius: Radius.circular(r))
      ..cubicTo(-r, -0.75 * r, -0.35 * r, -1.4 * r, 0, -2.3 * r)
      ..close();
    _outlined(canvas, drop, _rainFill, alpha, r);
    if (r >= 2.5) _highlight(canvas, Offset(-0.38 * r, -0.15 * r), r, alpha);
    canvas.restore();
  }

  /// A round puff of snow, stretched by [sx] and [sy].
  void _snowball(
    Canvas canvas,
    Offset center,
    double r,
    double sx,
    double sy,
    double alpha,
  ) {
    final ball = Path()
      ..addOval(
        Rect.fromCenter(center: center, width: 2 * r * sx, height: 2 * r * sy),
      );
    _outlined(canvas, ball, _snowTop, alpha, r);
    if (r >= 3) {
      _highlight(
        canvas,
        center.translate(-0.35 * r * sx, -0.35 * r * sy),
        r * 0.8,
        alpha,
      );
    }
  }

  void _highlight(Canvas canvas, Offset at, double r, double alpha) {
    _fill.color = Colors.white.withValues(alpha: 0.85 * alpha);
    canvas.drawCircle(at, r * 0.28, _fill);
  }

  /// Squash on contact, a little bounce, then a flat landing that melts into
  /// the snowbank.
  void _snowLanding(
    Canvas canvas,
    double x,
    double ground,
    double r,
    double p,
    double alpha,
  ) {
    var lift = 0.0, sx = 1.0, sy = 1.0, fade = 1.0;
    if (p < 0.08) {
      final q = Curves.easeOut.transform(p / 0.08);
      sy = 1 - 0.3 * q;
      sx = 1 + 0.25 * q;
    } else if (p < 0.33) {
      final q = (p - 0.08) / 0.25;
      lift = r * 2.4 * 4 * q * (1 - q);
      // Springs back from the squash, stretching a little in the air.
      final spring = math.min(1.0, q * 5);
      final stretch = math.sin(q * math.pi);
      sy = lerpDouble(0.7, 1, spring)! + 0.15 * stretch;
      sx = lerpDouble(1.25, 1, spring)! - 0.1 * stretch;
    } else if (p < 0.45) {
      final q = Curves.easeOut.transform((p - 0.33) / 0.12);
      sy = 1 - 0.5 * q;
      sx = 1 + 0.4 * q;
    } else {
      sy = 0.5;
      sx = 1.4;
      fade = 1 - (p - 0.45) / 0.55;
    }
    // Sits on the ground: its bottom stays at ground level as it squashes.
    _snowball(
      canvas,
      Offset(x, ground - lift - r * sy),
      r,
      sx,
      sy,
      alpha * fade,
    );
  }

  /// A ring spreading over the water and droplets thrown out of it.
  void _splash(
    Canvas canvas,
    double x,
    double ground,
    double r,
    double p,
    double alpha,
    int i,
    int trip,
    double duration,
  ) {
    final fade = alpha * (1 - p);
    final width = r * (2 + 7 * Curves.easeOut.transform(p));
    final ring = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(x, ground),
          width: width,
          height: width * 0.3,
        ),
      );
    _fill.color = _rainFill.withValues(alpha: 0.25 * fade);
    canvas.drawPath(ring, _fill);
    _line
      ..strokeWidth = _ShowerStyle.stroke * 0.8
      ..color = _outline.withValues(alpha: 0.85 * fade);
    canvas.drawPath(ring, _line);

    final seconds = p * duration;
    final gravity = r * 260;
    const directions = [-1.0, 0.25, 0.95];
    for (final (k, direction) in directions.indexed) {
      final vx = direction * r * 22 * (0.8 + 0.4 * _rand(i, trip, 6 + k));
      final vy = r * 45 * (0.8 + 0.4 * _rand(i, trip, 9 + k));
      final rise = vy * seconds - 0.5 * gravity * seconds * seconds;
      if (rise < 0) continue;
      final droplet = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(x + vx * seconds, ground - rise),
            radius: r * 0.5,
          ),
        );
      _outlined(canvas, droplet, _rainFill, fade, r * 0.5);
    }
  }

  /// A repeatable pseudo-random number in [0, 1).
  static double _rand(int a, int b, int c) {
    var h = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791);
    h = (h ^ (h >> 13)) * 1274126177;
    h ^= h >> 16;
    return (h & 0xFFFFFF) / 0x1000000;
  }

  @override
  bool shouldRepaint(_ShowerPainter old) =>
      old.style != style || old.seconds != seconds || old.front != front;
}
