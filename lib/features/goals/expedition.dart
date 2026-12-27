import 'dart:math' as math;

import '../../core/ui.dart';
import '../../data/read/views.dart';

/// Every goal is a journey: a path from here to the target, with milestones as stops and a small ship at the current place.
class Expedition extends StatelessWidget {
  const Expedition(this.g, {super.key});
  final GoalView g;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final stops = [for (final m in g.milestones) m.doneAt != null];
    return Semantics(
      label: tr('Journey map, {n}% of the way', {'n': (g.pace.progress * 100).round()}),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: SizedBox(
          height: 170,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: g.pace.progress),
            duration: Motion.of(context, Motion.count * 1.4),
            curve: Motion.curveEmphasized,
            builder: (_, p, _) => CustomPaint(painter: _MapPainter(c, p, stops), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.c, this.progress, this.stops);
  final AppColors c;
  final double progress;
  final List<bool> stops;

  @override
  void paint(Canvas canvas, Size s) {
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [c.skyTop, c.skyBottom],
      ).createShader(Offset.zero & s);
    canvas.drawRect(Offset.zero & s, sky);
    final rnd = math.Random(5);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height * 0.8),
        0.7 + rnd.nextDouble() * 0.9,
        Paint()..color = c.star.withValues(alpha: 0.25 + rnd.nextDouble() * 0.5),
      );
    }
    // Home on the left, the destination top right.
    canvas
      ..drawCircle(Offset(-6, s.height + 34), 78, Paint()..color = c.planet)
      ..drawCircle(Offset(s.width - 34, 36), 19, Paint()..color = c.primary)
      ..drawArc(Rect.fromCircle(center: Offset(s.width - 34, 36), radius: 19), 0.5, math.pi, true, Paint()..color = c.primaryPressed)
      ..drawOval(
        Rect.fromCenter(center: Offset(s.width - 34, 36), width: 58, height: 13),
        Paint()
          ..color = c.warning
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    final path = Path()
      ..moveTo(48, s.height - 28)
      ..cubicTo(s.width * 0.3, s.height - 6, s.width * 0.3, s.height * 0.3, s.width * 0.52, s.height * 0.46)
      ..cubicTo(s.width * 0.7, s.height * 0.62, s.width * 0.74, 44, s.width - 66, 40);
    final m = path.computeMetrics().single;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var d = 0.0; d < m.length; d += 11) {
      canvas.drawPath(m.extractPath(d, d + 4), line..color = c.star.withValues(alpha: 0.4));
    }
    canvas.drawPath(
      m.extractPath(0, m.length * progress),
      line
        ..color = c.primary
        ..strokeWidth = 4,
    );
    for (final (i, done) in stops.indexed) {
      final p = m.getTangentForOffset(m.length * (i + 1) / (stops.length + (stops.length < 8 ? 0.6 : 0)).clamp(1, 99))?.position;
      if (p == null) continue;
      canvas
        ..drawCircle(p, 9, Paint()..color = c.skyBottom)
        ..drawCircle(p, 6.5, Paint()..color = done ? c.success : c.star.withValues(alpha: 0.85));
      if (done) {
        canvas.drawPath(
          Path()
            ..moveTo(p.dx - 2.8, p.dy)
            ..lineTo(p.dx - 0.6, p.dy + 2.4)
            ..lineTo(p.dx + 3, p.dy - 2.2),
          Paint()
            ..color = c.onSuccess
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    final t = m.getTangentForOffset(m.length * progress.clamp(0.001, 0.999));
    if (t == null) return;
    canvas
      ..save()
      ..translate(t.position.dx, t.position.dy)
      ..rotate(-t.angle);
    final ship = Path()
      ..moveTo(15, 0)
      ..quadraticBezierTo(7, -8, -8, -7)
      ..lineTo(-8, 7)
      ..quadraticBezierTo(7, 8, 15, 0);
    canvas
      ..drawPath(
        Path()
          ..moveTo(-8, -7)
          ..lineTo(-14, -11)
          ..lineTo(-11, 0)
          ..lineTo(-14, 11)
          ..lineTo(-8, 7)
          ..close(),
        Paint()..color = c.hullDark,
      )
      ..drawPath(ship, Paint()..color = c.hull)
      ..drawCircle(const Offset(4, 0), 3, Paint()..color = c.calm)
      ..restore();
  }

  @override
  bool shouldRepaint(_MapPainter o) =>
      o.progress != progress || o.c != c || o.stops.length != stops.length || o.stops.join() != stops.join();
}
