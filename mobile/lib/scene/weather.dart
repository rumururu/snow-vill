import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Today's snow over the village. Every viewer sees the same weather on the same calendar day (their local
/// date): 0 light flurry, 1 steady snow, 2 heavy snow. Mirrors src/lib/weather.ts.
int snowLevel(DateTime date) {
  final day =
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      86400000;
  final r = (day * 37) % 10;
  return r < 3 ? 0 : (r < 7 ? 1 : 2);
}

/// Flakes on screen per level (light, steady, heavy).
const flakeCount = [50, 90, 150];

class Flake {
  const Flake(
    this.left,
    this.size,
    this.duration,
    this.phase,
    this.sway,
    this.swayPeriod,
    this.opacity,
  );

  /// Start across the box (0–1), diameter in logical px, seconds to fall the whole height, start offset (0–1),
  /// side-to-side sway (px) and its period (s), and how bright it is.
  final double left, size, duration, phase, sway, swayPeriod, opacity;
}

/// Deterministic flakes: far ones small, faint and slow; near ones big and quick.
List<Flake> makeFlakes(int count, {bool heavy = false}) {
  final rnd = math.Random(0x5eed);
  return List.generate(count, (_) {
    final near = rnd.nextDouble();
    return Flake(
      rnd.nextDouble(),
      2.5 + near * (heavy ? 6 : 4.5),
      14 - near * 7 + rnd.nextDouble() * 2,
      rnd.nextDouble(),
      6 + rnd.nextDouble() * 14,
      2.5 + rnd.nextDouble() * 2.5,
      0.45 + near * 0.5,
    );
  });
}

/// Screen-fixed snowfall layer. Draws nothing when the system asks for reduced motion.
class Snowfall extends StatefulWidget {
  const Snowfall({super.key, this.level});

  /// Override today's level (tests, previews).
  final int? level;

  @override
  State<Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<Snowfall>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  );
  late int _level;
  late List<Flake> _flakes;

  @override
  void initState() {
    super.initState();
    _level = widget.level ?? snowLevel(DateTime.now());
    _flakes = makeFlakes(flakeCount[_level], heavy: _level == 2);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: ValueKey('snowfall-$_level'),
          size: Size.infinite,
          painter: _SnowPainter(_flakes, _clock),
        ),
      ),
    );
  }
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.flakes, this.clock) : super(repaint: clock);

  final List<Flake> flakes;
  final AnimationController clock;
  final _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = clock.value * 3600;
    for (final f in flakes) {
      final p = (seconds / f.duration + f.phase) % 1;
      final fade = p < 0.08 ? p / 0.08 : (p > 0.88 ? (1 - p) / 0.12 : 1.0);
      final x =
          f.left * size.width +
          p * 10 +
          math.sin(seconds / f.swayPeriod * math.pi + f.phase * 6.283) *
              f.sway /
              2;
      final y = -12 + p * (size.height * 1.02 + 12);
      // A faint dark rim (the web's box-shadow) keeps white flakes visible over the snowy ground.
      _paint.color = const Color(0xFF343A6E).withValues(alpha: 0.3 * fade);
      canvas.drawCircle(Offset(x, y), f.size / 2 + 0.8, _paint);
      _paint.color = Colors.white.withValues(alpha: f.opacity * fade);
      canvas.drawCircle(Offset(x, y), f.size / 2, _paint);
    }
  }

  @override
  bool shouldRepaint(_SnowPainter old) => old.flakes != flakes;
}
