import '../../core/ui.dart';
import '../../data/read/seasons.dart';
import '../../domain/goals/season.dart';

/// Twelve stops from the planet to the beacon. A strong week is a star, a finished one a dot, one ahead a ring.
class SeasonMap extends StatelessWidget {
  const SeasonMap(this.v, {super.key});
  final SeasonView v;
  @override
  Widget build(BuildContext context) => Semantics(
    label: v.week < 1
        ? tr('Season map, starts soon')
        : tr('Season map, week {a} of {b}, {c} strong', {'a': v.week.clamp(1, SeasonEngine.weeks), 'b': SeasonEngine.weeks, 'c': v.strong}),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(Radii.lg),
      child: SizedBox(
        height: 220,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: v.week.toDouble()),
          duration: Motion.of(context, Motion.count * 1.4),
          curve: Motion.curveEmphasized,
          builder: (_, w, _) =>
              CustomPaint(painter: _Painter(context.c, w, v, context.t.caption, Directionality.of(context)), size: Size.infinite),
        ),
      ),
    ),
  );
}

class _Painter extends CustomPainter {
  _Painter(this.c, this.week, this.v, this.style, this.dir);
  final AppColors c;
  final double week;
  final SeasonView v;
  final TextStyle style;
  final TextDirection dir;

  /// Three rows of four, right, left, right, so the numbers stay large enough to read.
  static Offset _at(int n, Size s) {
    final row = (n - 1) ~/ 4, i = (n - 1) % 4, col = row.isOdd ? 3 - i : i;
    return Offset(s.width * (0.16 + col * 0.2), s.height - 38 - row * (s.height - 80) / 2);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final all = Offset.zero & s;
    canvas.drawRect(
      all,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.skyTop, c.skyBottom],
        ).createShader(all),
    );
    for (var i = 0; i < 30; i++) {
      canvas.drawCircle(
        Offset((i * 137.5) % s.width, (i * 61.8) % s.height),
        0.7 + (i % 3) * 0.4,
        Paint()..color = c.star.withValues(alpha: 0.2 + (i % 5) * 0.1),
      );
    }
    canvas.drawCircle(Offset(-10, s.height + 40), 74, Paint()..color = c.planet);
    // The beacon: the light turns on when it is certain.
    final b = Offset(s.width - 26, 34), lit = v.strong >= SeasonEngine.strongNeeded;
    canvas
      ..drawCircle(b, 21, Paint()..color = (lit ? c.warning : c.lineStrong).withValues(alpha: lit ? 0.35 : 0.5))
      ..drawCircle(b, 11, Paint()..color = lit ? c.warning : c.hullShade);
    _star(canvas, b, 6, lit ? c.onWarning : c.hull);
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var n = 1; n <= SeasonEngine.weeks; n++) {
      final a = _at(n, s), z = n == SeasonEngine.weeks ? b - const Offset(24, 0) : _at(n + 1, s);
      canvas.drawLine(a, z, line..color = c.lineStrong);
      final part = (week - n).clamp(0.0, 1.0);
      if (part > 0) canvas.drawLine(a, Offset.lerp(a, z, part)!, line..color = c.primary);
    }
    for (var n = 1; n <= SeasonEngine.weeks; n++) {
      final o = _at(n, s), past = n < v.week, now = n == v.week, strong = v.scores[n]?.strong ?? false;
      if (now) canvas.drawCircle(o, 19, Paint()..color = c.primary.withValues(alpha: 0.35));
      canvas
        ..drawCircle(o, 13, Paint()..color = strong ? c.warning : (past || now ? c.primary : c.surface))
        ..drawCircle(
          o,
          13,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = past || now ? c.surface : c.lineStrong,
        );
      if (strong) {
        _star(canvas, o, 8, c.onWarning);
      } else {
        final t = TextPainter(
          text: TextSpan(
            text: '$n',
            style: style.copyWith(fontSize: 12, height: 1, color: past || now ? c.onPrimary : c.textMuted),
          ),
          textDirection: dir,
        )..layout();
        t.paint(canvas, o - Offset(t.width / 2, t.height / 2));
      }
    }
  }

  static void _star(Canvas canvas, Offset o, double r, Color color) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final q = o + Offset.fromDirection(i * 0.785398 - 1.570796, i.isEven ? r : r * 0.42);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(p..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Painter old) => old.week != week || old.v != v || old.c != c;
}
