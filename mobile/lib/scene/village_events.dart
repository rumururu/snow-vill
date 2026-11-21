import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Village event buttons on the map: make it snow, deep night, the Christmas bell, New Year fireworks,
/// knocking on a neighbor's door and the village snowman. Mirrors the web's village events.
///
/// Every effect here is local to this viewer except the snowman (shared, server). Under
/// MediaQuery.disableAnimations falling or moving effects are replaced by a soft flash or drawn still.

/// Which seasonal buttons today (the viewer's local date) shows.
({bool bell, bool fireworks}) seasonalEvents(DateTime today) => (
  bell: today.month == 12 && (today.day == 24 || today.day == 25),
  fireworks:
      (today.month == 12 && today.day == 31) ||
      (today.month == 1 && today.day == 1),
);

/// What the village map shows for the event buttons. Counters (`…Tick`, [snowTaps], [snowmanBump]) go up by
/// one per tap; each new value plays its effect once.
class MapEvents {
  const MapEvents({
    this.deepNight = false,
    this.snowTaps = 0,
    this.bellTick = 0,
    this.fireworksTick = 0,
    this.knockSlot,
    this.knockTick = 0,
    this.knockText = '',
    this.snowmanStage = 0,
    this.snowmanBump = 0,
    this.snowmanLabel,
    this.onSnowmanTap,
    this.onHouseLongPress,
    this.buttons = const [],
  });

  final bool deepNight;
  final int snowTaps;
  final int bellTick;
  final int fireworksTick;

  /// Lot of the house being knocked on (with [knockTick] as the play counter) and the bubble text.
  final int? knockSlot;
  final int knockTick;
  final String knockText;

  /// The village snowman (0 = small snowball … 5 = finished) and its grow-animation counter.
  final int snowmanStage;
  final int snowmanBump;

  /// Accessible label of the snowman on the map; null = no snowman drawn.
  final String? snowmanLabel;
  final VoidCallback? onSnowmanTap;

  /// Long-press on an occupied lot (the screen decides whether it is a neighbor's house).
  final void Function(int slot)? onHouseLongPress;

  /// Round 44 px buttons for the bottom-left of the map ([EventButton]).
  final List<Widget> buttons;
}

/// Round 44 px map button with an emoji, same look as the zoom buttons.
class EventButton extends StatelessWidget {
  const EventButton({
    super.key,
    required this.emoji,
    required this.label,
    required this.onTap,
  });
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: const Color(0xE6F6F0E4),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- snowman

/// The village snowman, drawn in vector. [unit] = px per ground tile; the base (ground point) is at the
/// bottom centre of the box minus [baseInset]. [squash] (0–1) squashes and stretches it while it grows.
class SnowmanPainter extends CustomPainter {
  SnowmanPainter({
    required this.stage,
    required this.unit,
    this.baseInset = 0,
    this.squash = 0,
  });
  final int stage;
  final double unit;
  final double baseInset;
  final double squash;

  static const _coal = Color(0xFF22232B);

  void _ball(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.1,
          colors: const [
            Color(0xFFFFFFFF),
            Color(0xFFE9EEF7),
            Color(0xFFC3CCE0),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // A firm outline so the white ball reads on the snowy ground (~3 world units on the map).
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.022
        ..color = const Color(0xFF6F66A3),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final u = unit;
    final base = Offset(size.width / 2, size.height - baseInset);
    final bodyR = stage == 0 ? 0.16 * u : (stage == 1 ? 0.24 * u : 0.26 * u);

    // Soft shadow on the snow.
    canvas.drawOval(
      Rect.fromCenter(center: base, width: bodyR * 2.5, height: bodyR * 0.7),
      Paint()
        ..color = const Color(0x3A1C284A)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, u * 0.03),
    );

    canvas.save();
    // Squash: wider and lower, then back (about the ground point).
    final s = math.sin(squash * math.pi);
    canvas.translate(base.dx, base.dy);
    canvas.scale(1 + 0.16 * s, 1 - 0.14 * s);
    canvas.translate(-base.dx, -base.dy);

    final body = base.translate(0, -bodyR * 0.96);
    _ball(canvas, body, bodyR);
    if (stage < 2) {
      canvas.restore();
      return;
    }

    final headR = 0.17 * u;
    final head = body.translate(0, -bodyR - headR * 0.72);
    _ball(canvas, head, headR);

    // Scarf (finished): a red band at the neck and a hanging end.
    if (stage >= 5) {
      final neck = body.translate(0, -bodyR * 0.9);
      final scarf = Paint()..color = const Color(0xFFD23B3B);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: neck, width: headR * 2.05, height: u * 0.065),
          Radius.circular(u * 0.03),
        ),
        scarf,
      );
      canvas.save();
      canvas.translate(neck.dx + headR * 0.55, neck.dy);
      canvas.rotate(-0.18);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-u * 0.028, 0, u * 0.056, u * 0.15),
          Radius.circular(u * 0.02),
        ),
        scarf,
      );
      canvas.drawRect(
        Rect.fromLTWH(-u * 0.028, u * 0.13, u * 0.056, u * 0.012),
        Paint()..color = const Color(0xFFF6F0E4),
      );
      canvas.restore();
    }

    // Coal eyes.
    final eye = Paint()..color = _coal;
    canvas.drawCircle(
      head.translate(-headR * 0.34, -headR * 0.18),
      u * 0.022,
      eye,
    );
    canvas.drawCircle(
      head.translate(headR * 0.34, -headR * 0.18),
      u * 0.022,
      eye,
    );

    // Carrot nose, pointing to the front-right.
    if (stage >= 4) {
      final n = head.translate(0, headR * 0.08);
      canvas.drawPath(
        Path()
          ..moveTo(n.dx, n.dy - u * 0.026)
          ..lineTo(n.dx + u * 0.14, n.dy + u * 0.01)
          ..lineTo(n.dx, n.dy + u * 0.026)
          ..close(),
        Paint()..color = const Color(0xFFF08A24),
      );
    }

    // Black top hat.
    if (stage >= 3) {
      final hat = Paint()..color = const Color(0xFF1E1F27);
      final brimY = head.dy - headR * 0.78;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(head.dx, brimY),
            width: headR * 2.1,
            height: u * 0.04,
          ),
          Radius.circular(u * 0.02),
        ),
        hat,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            head.dx - headR * 0.68,
            brimY - u * 0.17,
            head.dx + headR * 0.68,
            brimY,
          ),
          Radius.circular(u * 0.015),
        ),
        hat,
      );
      canvas.drawRect(
        Rect.fromLTRB(
          head.dx - headR * 0.68,
          brimY - u * 0.05,
          head.dx + headR * 0.68,
          brimY - u * 0.025,
        ),
        Paint()..color = const Color(0xFFB3363A),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SnowmanPainter old) =>
      old.stage != stage ||
      old.unit != unit ||
      old.squash != squash ||
      old.baseInset != baseInset;
}

/// The snowman with its grow animation: a new [bump] squashes it and grows it back (~0.6 s; still under
/// reduced motion).
class SnowmanFigure extends StatelessWidget {
  const SnowmanFigure({
    super.key,
    required this.stage,
    required this.unit,
    this.bump = 0,
    this.baseInset = 0,
  });
  final int stage;
  final double unit;
  final int bump;
  final double baseInset;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still || bump == 0) {
      return CustomPaint(
        painter: SnowmanPainter(stage: stage, unit: unit, baseInset: baseInset),
      );
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey('snowman-bump-$bump'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (_, t, _) => Transform.scale(
        scale: 0.86 + 0.14 * Curves.easeOutBack.transform(t),
        alignment: Alignment.bottomCenter,
        child: CustomPaint(
          painter: SnowmanPainter(
            stage: stage,
            unit: unit,
            baseInset: baseInset,
            squash: t,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- one-shot effects

/// Plays [paint] once over [duration] (t: 0 → 1), then draws nothing.
class _OneShot extends StatefulWidget {
  const _OneShot({required this.duration, required this.paint});
  final Duration duration;
  final void Function(Canvas canvas, Size size, double t) paint;

  @override
  State<_OneShot> createState() => _OneShotState();
}

class _OneShotState extends State<_OneShot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => _c.isCompleted
          ? const SizedBox.shrink()
          : CustomPaint(
              size: Size.infinite,
              painter: _FnPainter(_c.value, widget.paint),
            ),
    ),
  );
}

class _FnPainter extends CustomPainter {
  _FnPainter(this.t, this.fn);
  final double t;
  final void Function(Canvas, Size, double) fn;
  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size, t);
  @override
  bool shouldRepaint(_FnPainter old) => old.t != t;
}

/// A single soft flash of warm light (what bell and fireworks show under reduced motion).
class WarmFlash extends StatelessWidget {
  const WarmFlash({super.key});

  @override
  Widget build(BuildContext context) => _OneShot(
    duration: const Duration(milliseconds: 1200),
    paint: (canvas, size, t) {
      final a = math.sin(t * math.pi) * 0.6;
      final c = size.center(Offset.zero);
      final r = size.shortestSide / 2;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFD98A).withValues(alpha: a),
              const Color(0xFFFFC870).withValues(alpha: a * 0.35),
              const Color(0x00FFC870),
            ],
            stops: const [0, 0.5, 1],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    },
  );
}

/// Three golden rings spreading from the centre of the box over ~1.5 s.
class BellRings extends StatelessWidget {
  const BellRings({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return const WarmFlash();
    }
    return _OneShot(
      duration: const Duration(milliseconds: 1500),
      paint: (canvas, size, t) {
        final c = size.center(Offset.zero);
        final maxR = size.shortestSide / 2;
        for (var k = 0; k < 3; k++) {
          final p = (t * 1.5 - k * 0.25) / 1.0;
          if (p <= 0 || p >= 1) continue;
          final fade = 1 - p;
          final r = maxR * (0.08 + 0.92 * Curves.easeOut.transform(p));
          canvas.drawCircle(
            c,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4 + 10 * fade
              ..color = const Color(0xFFFFE6A0).withValues(alpha: 0.35 * fade)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
          );
          canvas.drawCircle(
            c,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 + 4 * fade
              ..color = const Color(0xFFF2BE4E).withValues(alpha: 0.9 * fade),
          );
        }
      },
    );
  }
}

/// Three firework bursts over the visible map (the box), ~40 sparks each in gold, pink and cyan, spreading
/// outward and then drifting down while they fade. [seed] picks the spots. Sizes follow the box width so
/// they read at any zoom (same tuning as the web).
class Fireworks extends StatelessWidget {
  const Fireworks({super.key, required this.seed});
  final int seed;

  static const _colors = [
    Color(0xFFFFD36B),
    Color(0xFFFF8FC8),
    Color(0xFF7FE6FF),
  ];
  static const burstStart = [0.0, 0.5, 1.0];
  static const _burstLife = 1.6;

  /// World units each spark drifts down while it fades.
  static const _fall = 60.0;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return const WarmFlash();
    }
    final rnd = math.Random(seed);
    final bursts = [
      for (var b = 0; b < 3; b++)
        (
          at: Offset(
            0.22 + 0.28 * b + rnd.nextDouble() * 0.1,
            0.12 + rnd.nextDouble() * 0.2,
          ),
          sparks: [
            for (var k = 0; k < 40; k++)
              (
                angle: k / 40 * 2 * math.pi + rnd.nextDouble() * 0.15,
                reach: 0.10 + rnd.nextDouble() * 0.07,
                color: _colors[(b + k) % 3],
              ),
          ],
        ),
    ];
    final total = burstStart.last + _burstLife;
    return _OneShot(
      duration: Duration(milliseconds: (total * 1000).round()),
      paint: (canvas, size, t) {
        final seconds = t * total;
        final radius = size.width / 140;
        final paint = Paint();
        for (var b = 0; b < bursts.length; b++) {
          final local = (seconds - burstStart[b]) / _burstLife;
          if (local <= 0 || local >= 1) continue;
          final c = Offset(
            bursts[b].at.dx * size.width,
            bursts[b].at.dy * size.height,
          );
          // Out fast in the first ~40 %, then hang and drift down while fading.
          final spread = Curves.easeOutCubic.transform(
            (local / 0.4).clamp(0.0, 1.0),
          );
          final fall = _fall * Curves.easeIn.transform(local);
          final alpha = local < 0.5 ? 1.0 : 1 - (local - 0.5) / 0.5;
          for (final s in bursts[b].sparks) {
            final d = size.width * s.reach * spread;
            final p =
                c + Offset(math.cos(s.angle) * d, math.sin(s.angle) * d + fall);
            paint.color = s.color.withValues(alpha: alpha);
            canvas.drawCircle(p, radius * (1 - local * 0.35), paint);
          }
          if (local < 0.15) {
            paint.color = const Color(
              0xFFFFF4D6,
            ).withValues(alpha: (1 - local / 0.15) * 0.7);
            canvas.drawCircle(c, radius * 5, paint);
          }
        }
      },
    );
  }
}

/// Three small chimney puffs rising from the bottom centre of the box (~1.6 s). Nothing under reduced motion.
class ChimneyPuffs extends StatelessWidget {
  const ChimneyPuffs({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return const SizedBox.shrink();
    }
    return _OneShot(
      duration: const Duration(milliseconds: 1600),
      paint: (canvas, size, t) {
        final base = Offset(size.width / 2, size.height);
        final paint = Paint();
        for (var k = 0; k < 3; k++) {
          final p = (t * 1.6 - k * 0.3) / 1.0;
          if (p <= 0 || p >= 1) continue;
          final r = size.width * (0.08 + 0.14 * p);
          final c = base.translate(
            math.sin(p * math.pi * 1.2 + k) * size.width * 0.08,
            -r - p * size.height * 0.75,
          );
          paint.color = const Color(
            0xFFEDEFF4,
          ).withValues(alpha: 0.85 * (p < 0.15 ? p / 0.15 : 1 - p));
          canvas.drawCircle(c, r, paint);
        }
      },
    );
  }
}

/// Speech bubble shown for ~1.4 s (fades in and out; just shown and hidden under reduced motion).
class KnockBubble extends StatefulWidget {
  const KnockBubble({super.key, required this.text});
  final String text;

  @override
  State<KnockBubble> createState() => _KnockBubbleState();
}

class _KnockBubbleState extends State<KnockBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bubble = Container(
      constraints: const BoxConstraints(minWidth: 156),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x401C284A),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        widget.text,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1C284A),
        ),
      ),
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          if (_c.isCompleted) return const SizedBox.shrink();
          if (still) return child!;
          final t = _c.value;
          final a = t < 0.12 ? t / 0.12 : (t > 0.8 ? (1 - t) / 0.2 : 1.0);
          return Opacity(
            opacity: a.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(0, (1 - a) * 10),
              child: child,
            ),
          );
        },
        // Bubble (~50 tall) with its tail tip at the bottom of the box.
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bubble,
              CustomPaint(size: const Size(18, 10), painter: _TailPainter()),
            ],
          ),
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, -1)
      ..lineTo(size.width, -1)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = const Color(0xFFFFFDF7),
  );

  @override
  bool shouldRepaint(_TailPainter old) => false;
}

// ---------------------------------------------------------------- deep night stars

/// 36 small stars in the upper part of the map, twinkling slowly (still under reduced motion).
class NightStars extends StatefulWidget {
  const NightStars({super.key});

  @override
  State<NightStars> createState() => _NightStarsState();
}

class _NightStarsState extends State<NightStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  static final _stars = () {
    final rnd = math.Random(0x57a2);
    return [
      for (var k = 0; k < 36; k++)
        (
          x: rnd.nextDouble(),
          y: math.pow(rnd.nextDouble(), 1.4) * 0.42,
          r: 0.8 + rnd.nextDouble() * 1.3,
          phase: rnd.nextDouble() * 2 * math.pi,
          period: 3 + rnd.nextDouble() * 4,
        ),
    ];
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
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
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _StarPainter(_clock)),
    ),
  );
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.clock) : super(repaint: clock);
  final AnimationController clock;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = clock.value * 60;
    final still = !clock.isAnimating;
    final paint = Paint();
    for (final s in _NightStarsState._stars) {
      final tw = still
          ? 0.8
          : 0.55 + 0.45 * math.sin(seconds * 2 * math.pi / s.period + s.phase);
      // Fainter lower down, where the village is.
      final a = tw * (1 - s.y / 0.5);
      final c = Offset(s.x * size.width, s.y * size.height);
      paint
        ..color = const Color(0xFFFFF6D8).withValues(alpha: a * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(c, s.r * 2.2, paint);
      paint
        ..color = const Color(0xFFFFFBEE).withValues(alpha: a)
        ..maskFilter = null;
      canvas.drawCircle(c, s.r, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}

// ---------------------------------------------------------------- make it snow

/// Extra heavy snowfall over the map for 10 s after each tap ([taps] goes up by one per tap). Tapping
/// again restarts the 10 s; the 3rd tap within one burst turns it into a blizzard (twice the flakes and a
/// diagonal wind) for the rest of the burst. Fades out at the end. Under reduced motion: one soft white
/// flash per tap instead of falling flakes.
class SnowBurst extends StatefulWidget {
  const SnowBurst({super.key, required this.taps});
  final int taps;

  static const burst = Duration(seconds: 10);

  @override
  State<SnowBurst> createState() => _SnowBurstState();
}

class _SnowBurstState extends State<SnowBurst> with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  );
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    reverseDuration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _wind = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  Timer? _end;
  int _count = 0;

  static final _flakes = () {
    final rnd = math.Random(0xb1155);
    return [
      for (var k = 0; k < 440; k++)
        (
          x: rnd.nextDouble(),
          size: 3 + rnd.nextDouble() * 5.5,
          fall: 2.6 + rnd.nextDouble() * 2.6,
          phase: rnd.nextDouble(),
          sway: 6 + rnd.nextDouble() * 12,
          swayPeriod: 1.5 + rnd.nextDouble() * 2,
          opacity: 0.55 + rnd.nextDouble() * 0.45,
        ),
    ];
  }();

  @override
  void didUpdateWidget(SnowBurst old) {
    super.didUpdateWidget(old);
    if (widget.taps > old.taps) _tap();
  }

  void _tap() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _flash.forward(from: 0);
      return;
    }
    final inBurst = _end != null || _fade.value > 0;
    _count = inBurst ? _count + 1 : 1;
    if (_count >= 3) _wind.forward();
    if (!_clock.isAnimating) _clock.repeat();
    _fade.forward();
    _end?.cancel();
    _end = Timer(SnowBurst.burst, () {
      _end = null;
      _fade.reverse().whenCompleteOrCancel(() {
        if (_end != null || !mounted) return;
        _clock.stop();
        _wind.value = 0;
        _count = 0;
      });
    });
  }

  @override
  void dispose() {
    _end?.cancel();
    _clock.dispose();
    _fade.dispose();
    _wind.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BurstPainter(_clock, _fade, _wind, _flash),
      ),
    ),
  );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.clock, this.fade, this.wind, this.flash)
    : super(repaint: Listenable.merge([clock, fade, wind, flash]));
  final AnimationController clock, fade, wind, flash;
  final _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (flash.value > 0 && flash.value < 1) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.45 * math.sin(flash.value * math.pi),
          ),
      );
    }
    final f = fade.value;
    if (f <= 0) return;
    final seconds = clock.value * 3600;
    final w = Curves.easeInOut.transform(wind.value);
    final flakes = _SnowBurstState._flakes;
    final width = size.width + 20;
    for (var k = 0; k < flakes.length; k++) {
      final fl = flakes[k];
      // The second half of the flakes only joins in the blizzard.
      final extra = k >= flakes.length ~/ 2;
      if (extra && w <= 0) continue;
      final fall = fl.fall * (1 - 0.3 * w);
      final p = (seconds / fall + fl.phase) % 1;
      final edge = p < 0.06 ? p / 0.06 : (p > 0.9 ? (1 - p) / 0.1 : 1.0);
      final x0 =
          fl.x * width +
          math.sin(seconds / fl.swayPeriod * math.pi + fl.phase * 6.283) *
              fl.sway /
              2 +
          w * p * size.height * 0.6;
      final x = x0 % width - 10;
      final y = -10 + p * (size.height + 20);
      final a = f * edge * (extra ? w : 1);
      _paint.color = const Color(0xFF343A6E).withValues(alpha: 0.25 * a);
      canvas.drawCircle(Offset(x, y), fl.size / 2 + 0.8, _paint);
      _paint.color = Colors.white.withValues(alpha: fl.opacity * a);
      canvas.drawCircle(Offset(x, y), fl.size / 2, _paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => false;
}
