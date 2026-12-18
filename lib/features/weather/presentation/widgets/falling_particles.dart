import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Looping rain or snow, for use behind other content. Shows nothing when the
/// user asked the system for less motion.
class FallingParticles extends StatefulWidget {
  const FallingParticles({super.key, required this.isSnow});

  final bool isSnow;

  @override
  State<FallingParticles> createState() => _FallingParticlesState();
}

class _FallingParticlesState extends State<FallingParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.isSnow ? 12 : 2),
  );
  late final List<_Particle> _particles = _Particle.generate(
    widget.isSnow ? 60 : 90,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.reduceMotionOf(context) ||
        MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            animation: _controller,
            particles: _particles,
            isSnow: widget.isSnow,
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle(this.x, this.y, this.depth, this.laps);

  /// Starting position, as a fraction of the screen.
  final double x;
  final double y;

  /// 0 = far away (small and faint), 1 = close.
  final double depth;

  /// Trips down the screen per loop. A whole number, so that the loop is
  /// seamless.
  final int laps;

  static List<_Particle> generate(int count) {
    final random = math.Random(7);
    return List.generate(count, (_) {
      final depth = random.nextDouble();
      return _Particle(
        random.nextDouble(),
        random.nextDouble(),
        depth,
        depth > 0.5 ? 2 : 1,
      );
    });
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({
    required this.animation,
    required this.particles,
    required this.isSnow,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Particle> particles;
  final bool isSnow;

  @override
  void paint(Canvas canvas, Size size) {
    // Lets particles enter and leave fully off-screen.
    const margin = 30.0;
    final paint = Paint()..strokeCap = StrokeCap.round;

    for (final p in particles) {
      final progress = (p.y + animation.value * p.laps) % 1;
      final y = progress * (size.height + 2 * margin) - margin;
      paint.color = Colors.white.withValues(alpha: 0.25 + 0.45 * p.depth);

      if (isSnow) {
        final sway = math.sin((progress + p.x) * 2 * math.pi) * 14;
        canvas.drawCircle(
          Offset(p.x * size.width + sway, y),
          1.5 + 2.5 * p.depth,
          paint,
        );
      } else {
        final length = 10 + 14 * p.depth;
        final start = Offset(p.x * size.width, y);
        paint.strokeWidth = 1 + p.depth;
        canvas.drawLine(start, start + Offset(-length * 0.15, length), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) =>
      old.isSnow != isSnow || old.particles != particles;
}
