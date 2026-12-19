import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'common.dart';

/// A glowing ring around [child] while [active]: the thing to tap next. Taps go straight to the child.
/// It stays on for as long as the step lasts (no short blink); with reduced motion it does not pulse.
class CoachRing extends StatelessWidget {
  const CoachRing({
    super.key,
    required this.active,
    required this.child,
    this.radius = 20,
  });

  final bool active;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: -5,
          top: -5,
          right: -5,
          bottom: -5,
          child: IgnorePointer(
            child: CoachPulse(
              key: const ValueKey('coach-ring'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The ring itself, in any shape (an oval around a house on the map, a rounded box around a button).
class CoachPulse extends StatefulWidget {
  const CoachPulse({super.key, required this.shape, this.scale = 1});

  final ShapeBorder shape;

  /// Line and glow size (larger inside the zoomed-out map, whose world pixels are drawn small).
  final double scale;

  @override
  State<CoachPulse> createState() => _CoachPulseState();
}

class _CoachPulseState extends State<CoachPulse>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c
        ..stop()
        ..value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => CustomPaint(
      painter: _RingPainter(shape: widget.shape, t: _c.value, k: widget.scale),
    ),
  );
}

/// Strokes only (a blurred wide stroke for the glow, a crisp one on top): the inside stays clear, so the
/// button or house under the ring is seen as it is.
class _RingPainter extends CustomPainter {
  _RingPainter({required this.shape, required this.t, required this.k});
  final ShapeBorder shape;
  final double t;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getOuterPath(Offset.zero & size);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (6 + 6 * t) * k
        ..color = SvColors.glow.withValues(alpha: 0.3 + 0.4 * t)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, (3 + 4 * t) * k),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * k
        ..color = SvColors.glow,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.shape != shape;
}

/// One short line saying what to tap, with "skip" for people who want to look around on their own.
/// [arrowDown] points at a button below the bubble; null = no arrow (the ring alone shows the spot).
class CoachBubble extends StatelessWidget {
  const CoachBubble({
    super.key,
    required this.text,
    required this.onSkip,
    this.arrowDown,
    this.arrowAt = 0.25,
  });

  final String text;
  final VoidCallback onSkip;
  final bool? arrowDown;

  /// Where the arrow sits across the bubble: 0 = left edge, 1 = right edge.
  final double arrowAt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final box = Container(
      key: const ValueKey('coach-bubble'),
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      decoration: BoxDecoration(
        color: SvColors.night,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: const TextStyle(
                  color: SvColors.ivory,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('coach-skip'),
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: SvColors.ivory.withValues(alpha: 0.8),
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(l.coachSkip),
          ),
        ],
      ),
    );
    final arrow = arrowDown;
    if (arrow == null) return box;
    final tip = Align(
      alignment: Alignment(arrowAt * 2 - 1, 0),
      child: CustomPaint(
        size: const Size(20, 10),
        painter: _Tip(down: arrow),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: arrow ? [box, tip] : [tip, box],
    );
  }
}

class _Tip extends CustomPainter {
  _Tip({required this.down});
  final bool down;

  @override
  void paint(Canvas canvas, Size s) {
    final p = down
        ? (Path()
            ..moveTo(0, 0)
            ..lineTo(s.width, 0)
            ..lineTo(s.width / 2, s.height))
        : (Path()
            ..moveTo(0, s.height)
            ..lineTo(s.width, s.height)
            ..lineTo(s.width / 2, 0));
    canvas.drawPath(p..close(), Paint()..color = SvColors.night);
  }

  @override
  bool shouldRepaint(_Tip old) => old.down != down;
}
