import 'dart:math' as math;

import '../../core/ui.dart';
import '../../domain/content/juno.dart';
import 'art.dart';
import 'art.gen.dart';
import 'celebration_plan.dart';
import 'juno.dart';

/// All big sequences: [t] runs from 0 to 1. Every one has anticipation, an event, and something that follows through.
class StagePainter extends CustomPainter {
  StagePainter(this.show, this.t, this.args, this.c, this.text, {this.still = false, this.outfit});
  final Show show;
  final double t;
  final Map<String, Object?> args;
  final AppColors c;
  final AppText text;
  final bool still;
  final String? outfit;
  late final Inks ink = inkOf(c);
  double get sec => still ? 0 : t * 1.8;

  double seg(double a, double b, [Curve curve = Curves.linear]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  /// Rises and falls again between [a] and [b].
  double hump(double a, double b) => still ? 0 : math.sin(seg(a, b) * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    _stars(canvas, size);
    canvas
      ..save()
      ..translate(size.width / 2, size.height * 0.40);
    final k = math.min(1.25, size.width / 380);
    canvas.scale(k);
    switch (show) {
      case Show.day:
        _day(canvas);
      case Show.level:
        _level(canvas);
      case Show.rank:
        _rank(canvas);
      case Show.module:
        _module(canvas);
      case Show.boss:
        _boss(canvas);
      case Show.goal:
        _goal(canvas, size.width / k, size.height / k);
      case Show.dock:
        canvas.scale(0.86);
        _dock(canvas);
    }
    canvas.restore();
  }

  /// The whole picture climbs: stars fall past, fastest in the middle.
  void _stars(Canvas canvas, Size s) {
    final r = math.Random(11), travel = seg(0, 1, Curves.easeInOutCubic), speed = hump(0.05, 0.9);
    final p = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final depth = 0.3 + r.nextDouble() * 0.7, x = r.nextDouble() * s.width;
      final y = (r.nextDouble() * s.height + travel * s.height * 0.55 * depth) % s.height;
      p
        ..color = c.star.withValues(alpha: 0.25 + 0.5 * depth)
        ..strokeWidth = 1 + depth * 1.4;
      canvas.drawLine(Offset(x, y), Offset(x, y - 0.5 - 26 * speed * depth), p);
    }
  }

  void _ripple(Canvas canvas, double from, double radius, Color color, {double to = 0.3, double reach = 90}) {
    final k = seg(from, from + to, Curves.easeOutCubic);
    if (k <= 0 || k >= 1 || still) return;
    canvas.drawCircle(
      Offset.zero,
      radius + reach * k,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * (1 - k)
        ..color = color.withValues(alpha: 0.7 * (1 - k)),
    );
  }

  void _sparks(
    Canvas canvas,
    Offset at,
    double from, {
    int n = 14,
    double reach = 90,
    int seed = 3,
    double spread = math.pi * 2,
    double dir = 0,
  }) {
    final k = seg(from, from + 0.38);
    if (k <= 0 || k >= 1 || still) return;
    final r = math.Random(seed), p = Paint();
    final colors = [c.primary, c.windowLit, c.calm, c.success];
    for (var i = 0; i < n; i++) {
      final a = dir + (i / n - 0.5) * spread + r.nextDouble() * 0.3,
          d = reach * (0.5 + r.nextDouble() * 0.5) * Curves.easeOutCubic.transform(k);
      // Gravity takes over at the end.
      final o = at + Offset(math.cos(a) * d, math.sin(a) * d + 34 * k * k);
      p.color = colors[i % colors.length].withValues(alpha: 1 - k * k);
      canvas.drawCircle(o, (2 + r.nextDouble() * 3) * (1 - k * 0.6), p);
    }
  }

  void _glow(Canvas canvas, Offset at, double radius, Color color, double alpha) {
    if (alpha <= 0) return;
    for (final f in const [1.0, 0.72, 0.46]) {
      canvas.drawCircle(at, radius * f, Paint()..color = color.withValues(alpha: 0.13 * alpha));
    }
  }

  void _roll(Canvas canvas, int from, int to, double a, double b, double size) {
    final k = still ? 1.0 : Motion.livelyCurve.transform(seg(a, b)), style = text.number(size);
    if (k < 1) paintText(canvas, '$from', Offset(0, size * 0.75 * k), style, opacity: (1 - k * 1.6).clamp(0, 1));
    paintText(canvas, '$to', Offset(0, -size * 0.75 * (1 - k)), style, opacity: k.clamp(0, 1));
  }

  void _at(Canvas canvas, Offset o, double scale, void Function() draw, {double sx = 1, double sy = 1, double turn = 0}) {
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(turn)
      ..scale(scale * sx, scale * sy);
    draw();
    canvas.restore();
  }

  void _miniStation(Canvas canvas, Offset at, double turn) => _at(canvas, at, 0.2, () {
    canvas
      ..scale(1.25, 0.62)
      ..translate(-20, -165);
    _at(canvas, const Offset(-145, 130), 1, sy: 2, () => paintShapes(canvas, solarArt, ink, still: true));
    paintShapes(canvas, coreArt, ink, time: sec, still: still);
  }, turn: turn);

  /// The station closes one more orbit around the number of days.
  void _day(Canvas canvas) {
    const r = 112.0;
    final days = (args['days'] as num?)?.toInt() ?? 1;
    final draw = still ? 1.0 : seg(0.06, 0.52, Curves.easeInOutCubic), hit = hump(0.5, 0.66);
    _glow(canvas, Offset.zero, r + 34, c.primary, seg(0.48, 0.66));
    final ring = Rect.fromCircle(center: Offset.zero, radius: r + hit * 6);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = c.star.withValues(alpha: 0.2);
    canvas.drawOval(ring, p);
    canvas.drawArc(
      ring,
      -math.pi / 2,
      math.pi * 2 * draw,
      false,
      p
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7 + hit * 4
        ..color = c.primary,
    );
    _ripple(canvas, 0.52, r, c.primary);
    _roll(canvas, days - 1, days, 0.42, 0.66, 84);
    final a = -math.pi / 2 + math.pi * 2 * draw;
    _miniStation(canvas, Offset(math.cos(a), math.sin(a)) * (r + hit * 6), a + math.pi / 2 + math.sin(sec * 6) * 0.03);
    _sparks(canvas, const Offset(0, -r), 0.52, n: 18);
    final up = still ? 1.0 : Motion.livelyCurve.transform(seg(0.5, 0.8));
    if (up > 0)
      _at(
        canvas,
        Offset(66, 150 - 76 * up),
        0.78 * up.clamp(0.0, 1.0),
        () => paintJuno(canvas, JunoMood.celebrating, ink, sec, outfit: outfit),
      );
  }

  /// Ticks light up one by one, pull together, and let the new number out.
  void _level(Canvas canvas) {
    final level = (args['level'] as num?)?.toInt() ?? 2;
    final fill = still ? 1.0 : seg(0.04, 0.4, Curves.easeInCubic),
        pull = hump(0.34, 0.5),
        out = still ? 1.0 : Motion.livelyCurve.transform(seg(0.46, 0.78));
    _glow(canvas, Offset.zero, 140, c.windowLit, seg(0.44, 0.6));
    const n = 30;
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i / n * math.pi * 2, on = fill * n > i;
      final lag = 1 + 0.05 * math.sin(i * 1.9), r0 = 104 - 12 * pull + 10 * out * lag, len = on ? 20 + 6 * out : 10.0;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        d * r0,
        d * (r0 + len),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 6
          ..color = on ? Color.lerp(c.primary, c.windowLit, i / n)! : c.star.withValues(alpha: 0.25),
      );
    }
    _ripple(canvas, 0.47, 100, c.windowLit);
    _ripple(canvas, 0.54, 90, c.primary);
    _at(canvas, Offset.zero, 1 - 0.1 * pull, () => _roll(canvas, level - 1, level, 0.42, 0.68, 96));
    _sparks(canvas, Offset.zero, 0.47, n: 20, reach: 175);
  }

  /// The old badge spins up and comes round as the new one.
  void _rank(Canvas canvas) {
    final rank = (args['rank'] as num?)?.toInt() ?? 1;
    final spin = still ? 1.0 : seg(0.14, 0.56, Curves.easeInOutCubic), angle = spin * math.pi * 5;
    final land = still ? 1.0 : Motion.livelyCurve.transform(seg(0.52, 0.8));
    final face = math.cos(angle).abs().clamp(0.04, 1.0), fresh = spin > 0.5;
    final crouch = hump(0.02, 0.2);
    _glow(canvas, Offset.zero, 170, c.windowLit, seg(0.5, 0.7));
    // Light turns slowly behind the badge.
    if (land > 0) {
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5 + sec * 0.25;
        final ray = Path()
          ..moveTo(0, 0)
          ..lineTo(math.cos(a - 0.09) * 210, math.sin(a - 0.09) * 210)
          ..lineTo(math.cos(a + 0.09) * 210, math.sin(a + 0.09) * 210)
          ..close();
        canvas.drawPath(ray, Paint()..color = c.windowLit.withValues(alpha: 0.10 * seg(0.52, 0.72)));
      }
    }
    final scale = 2.0 - 0.22 * crouch - 0.3 * hump(0.14, 0.56) + 0.25 * land;
    _at(
      canvas,
      Offset(0, 10 * crouch),
      scale,
      () {
        canvas.translate(-50, -50);
        paintShapes(canvas, badgeArt, ink, level: fresh ? rank + 1 : rank);
        final shine = seg(0.64, 0.84, Curves.easeInOutCubic);
        if (shine > 0 && shine < 1 && !still) {
          canvas
            ..clipPath(svgPath('M50 12 L80 23 V50 Q80 74 50 88 Q20 74 20 50 V23 Z'))
            ..drawPath(
              Path()
                ..moveTo(shine * 130 - 40, 0)
                ..relativeLineTo(16, 0)
                ..relativeLineTo(-26, 100)
                ..relativeLineTo(-16, 0)
                ..close(),
              Paint()..color = c.hull.withValues(alpha: 0.5),
            );
        }
      },
      sx: face,
      sy: 1 - 0.08 * crouch,
    );
    _ripple(canvas, 0.53, 80, c.windowLit, reach: 130);
    _sparks(canvas, Offset.zero, 0.53, n: 22, reach: 190, seed: 9);
  }

  /// The module braces itself, new parts arrive from above, then the lights go on.
  void _module(Canvas canvas) {
    final key = '${args['module']}', level = (args['level'] as num?)?.toInt() ?? 2, art = modulesArt[key] ?? modulesArt.values.first;
    final brace = hump(0.1, 0.32), jolt = hump(0.56, 0.68), lit = still ? 1.0 : seg(0.6, 0.72);
    _glow(canvas, const Offset(0, 10), 165, c.windowLit, lit);
    _at(
      canvas,
      Offset(0, 100 + jolt * 5),
      2.5,
      () {
        canvas.translate(-50, -80);
        Inks dimWindows(Inks i) =>
            (n) => n == 'windowLit' ? Color.lerp(c.windowDim, i(n), lit)! : i(n);
        final fresh = <Shape>[], old = <Shape>[];
        for (final s in art) {
          if (s.from <= level && s.to >= level) (s.from == level ? fresh : old).add(s);
        }
        // Drawing order matters, so old and new are painted in their original order.
        for (final s in art) {
          if (old.contains(s)) {
            paintShapes(canvas, [s], dimWindows(ink), level: level, time: sec, still: still);
          } else if (fresh.contains(s)) {
            final i = fresh.indexOf(s) / math.max(1, fresh.length), from = 0.26 + i * 0.14;
            final k = still ? 1.0 : Motion.settleCurve.transform(seg(from, from + 0.2));
            canvas
              ..save()
              ..translate(0, -90 * (1 - k));
            paintShapes(canvas, [s], dimWindows(ink), level: level, opacity: (k * 1.6).clamp(0, 1), time: sec, still: still);
            canvas.restore();
          }
        }
      },
      sx: 1 + 0.03 * brace + 0.02 * jolt,
      sy: 1 - 0.06 * brace - 0.03 * jolt,
    );
    _sparks(canvas, const Offset(-70, 60), 0.5, n: 9, reach: 70, spread: math.pi, dir: math.pi);
    _sparks(canvas, const Offset(70, 60), 0.54, n: 9, reach: 70, spread: math.pi, seed: 8);
    for (var i = 0; i < 5; i++) {
      final on = still || t > 0.62 + i * 0.04, x = (i - 2) * 22.0;
      canvas.drawCircle(
        Offset(x, 142),
        on && i < level ? 6 : 5,
        Paint()..color = i < level ? (on ? c.primary : c.hullDark) : c.hullDark.withValues(alpha: 0.45),
      );
    }
  }

  /// Light breaks through, the cloud shakes and comes apart.
  void _boss(Canvas canvas) {
    final drift = '${args['id'] ?? ''}${args['title'] ?? ''}'.contains('Backlog') ? backlogArt : driftArt;
    final shake = still ? 0.0 : seg(0.05, 0.34) * (t < 0.4 ? 1 : 0), burst = still ? 1.0 : seg(0.36, 0.8, Curves.easeOutCubic);
    _glow(canvas, const Offset(0, -10), 190, c.windowLit, seg(0.3, 0.6));
    if (t < 0.4 && !still) {
      final beam = seg(0.1, 0.36, Curves.easeInCubic);
      canvas.drawPath(
        Path()
          ..moveTo(-26 * beam, -330)
          ..lineTo(26 * beam, -330)
          ..lineTo(74 * beam, 40)
          ..lineTo(-74 * beam, 40)
          ..close(),
        Paint()..color = c.windowLit.withValues(alpha: 0.28 * beam),
      );
      _at(canvas, Offset(math.sin(sec * 70) * 5 * shake, 0), 2 - 0.12 * seg(0.28, 0.38), () {
        canvas.translate(-70, -56);
        paintShapes(canvas, drift, ink, level: t < 0.22 ? 3 : 1, time: sec);
      });
    }
    if (t >= 0.36 && burst < 1) {
      final r = math.Random(21);
      for (var i = 0; i < 18; i++) {
        final a = i / 18 * math.pi * 2 + r.nextDouble(), d = (70 + r.nextDouble() * 150) * burst;
        final q = (16 + r.nextDouble() * 22) * (1 - burst * 0.75);
        canvas.drawCircle(
          Offset(math.cos(a) * d, math.sin(a) * d * 0.75 - 30 * burst),
          q,
          Paint()..color = (i.isEven ? c.area6 : c.hullDark).withValues(alpha: 0.75 * (1 - burst)),
        );
      }
    }
    _ripple(canvas, 0.36, 40, c.windowLit, reach: 190, to: 0.36);
    final up = still ? 1.0 : Motion.livelyCurve.transform(seg(0.46, 0.78));
    if (up > 0) {
      _at(canvas, Offset(-80, 120 - 210 * up), 1.6, () => paintJuno(canvas, JunoMood.celebrating, ink, sec, outfit: outfit));
    }
    _sparks(canvas, const Offset(0, -20), 0.5, n: 16, reach: 200, seed: 5);
  }

  /// The last steps of the journey, then the flag goes up.
  void _goal(Canvas canvas, double w, double h) {
    final planet = Offset(0, 460), hill = Paint()..color = c.planet;
    canvas
      ..drawCircle(planet, 392, Paint()..color = c.planet.withValues(alpha: 0.18))
      ..drawCircle(planet, 374, hill);
    canvas.drawPath(
      Path()..addOval(Rect.fromCenter(center: const Offset(-70, 170), width: 150, height: 30)),
      Paint()..color = c.planetLand,
    );
    for (var i = 0; i < 9; i++) {
      final on = still ? 1.0 : seg(0.02 + i * 0.03, 0.06 + i * 0.03, Curves.easeOutCubic);
      final x = -150.0 + i * 17, y = 460 - math.sqrt(374 * 374 - x * x) + 10;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y + (i.isEven ? 0 : 7)), width: 11 * on, height: 5 * on),
        Paint()..color = c.hull.withValues(alpha: 0.85),
      );
    }
    final pole = still ? 1.0 : Motion.settleCurve.transform(seg(0.26, 0.46)),
        open = still ? 1.0 : Motion.livelyCurve.transform(seg(0.42, 0.72));
    const foot = Offset(12, 88);
    canvas.drawLine(
      foot,
      foot - Offset(0, 190 * pole),
      Paint()
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = c.hull,
    );
    if (pole > 0) canvas.drawCircle(foot - Offset(0, 194 * pole), 7, Paint()..color = c.warning);
    if (open > 0) {
      final top = foot.dy - 184 * pole, len = 118 * open, flag = Path()..moveTo(foot.dx + 3, top);
      double wave(double x) => math.sin(x / 24 - sec * 7) * 7 * (x / 118);
      for (var x = 0.0; x <= len; x += 4) {
        flag.lineTo(foot.dx + 3 + x, top + wave(x));
      }
      for (var x = len; x >= 0; x -= 4) {
        flag.lineTo(foot.dx + 3 + x, top + 70 + wave(x));
      }
      canvas.drawPath(flag..close(), Paint()..color = c.primary);
      _at(canvas, Offset(foot.dx + 3 + len * 0.5, top + 35 + wave(len * 0.5)), 1.1 * open, () {
        canvas.translate(-50, -48);
        canvas.drawPath(
          svgPath('M50 28 L54.7 41.5 L69 41.8 L57.6 50.5 L61.8 64.2 L50 56 L38.2 64.2 L42.4 50.5 L31 41.8 L45.3 41.5 Z'),
          Paint()..color = c.hull,
        );
      });
    }
    final fly = seg(0.6, 0.86, Curves.easeInOutCubic);
    if (fly > 0 && fly < 1 && !still) {
      final from = Offset(-w * 0.55, -190), at = from + Offset(w * 1.1 * fly, 70 * fly);
      canvas.drawLine(
        at,
        at - Offset(70 * math.sin(fly * math.pi), 6),
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = c.star.withValues(alpha: 0.9),
      );
    }
    _sparks(canvas, Offset(foot.dx + 60, foot.dy - 150), 0.5, n: 18, reach: 130, seed: 14);
  }

  /// Laptop and station find each other, latch, and the line comes alive.
  void _dock(Canvas canvas) {
    final near = still ? 1.0 : seg(0.04, 0.46, Curves.easeOutCubic),
        knock = hump(0.46, 0.6),
        clamp = still ? 1.0 : Motion.livelyCurve.transform(seg(0.5, 0.7));
    final gap = 70 * (1 - near) + 5 * knock, live = still ? 1.0 : seg(0.62, 0.74);
    _glow(canvas, Offset.zero, 110, c.success, live);
    final hull = Paint()..color = c.hull, shade = Paint()..color = c.hullShade, dark = Paint()..color = c.hullDark;
    canvas
      ..save()
      ..translate(-gap, 0);
    canvas
      ..drawRRect(RRect.fromLTRBR(-172, -58, -44, 32, const Radius.circular(9)), dark)
      ..drawRRect(
        RRect.fromLTRBR(-165, -51, -51, 25, const Radius.circular(5)),
        Paint()..color = Color.lerp(c.windowDim, c.windowLit, live)!,
      )
      ..drawRRect(RRect.fromLTRBR(-186, 32, -30, 44, const Radius.circular(6)), hull)
      ..drawRRect(RRect.fromLTRBR(-46, -14, -8, 14, const Radius.circular(4)), shade)
      ..drawRRect(RRect.fromLTRBR(-14, -20, 0, 20, const Radius.circular(4)), dark);
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          -154,
          -40.0 + i * 20,
          -154 + 88.0 * (still ? 1 : seg(0.68 + i * 0.05, 0.84 + i * 0.05, Curves.easeOutCubic)),
          -30.0 + i * 20,
          const Radius.circular(5),
        ),
        Paint()..color = [c.primary, c.calm, c.success][i],
      );
    }
    canvas
      ..restore()
      ..save()
      ..translate(gap, 0)
      ..drawRRect(RRect.fromLTRBR(8, -14, 60, 14, const Radius.circular(4)), shade)
      ..drawRRect(RRect.fromLTRBR(0, -20, 14, 20, const Radius.circular(4)), dark);
    _at(canvas, const Offset(108, 6), 1.35, () {
      canvas.translate(-50, -56);
      paintShapes(canvas, modulesArt['commsTower']!, ink, level: 3, time: sec, still: still);
    });
    canvas.restore();
    for (final s in const [-1.0, 1.0]) {
      _at(canvas, Offset(0, s * (44 - 22 * clamp)), 1, () {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 40, height: 9), const Radius.circular(4)),
          Paint()..color = Color.lerp(c.warning, c.success, live)!,
        );
      });
    }
    _ripple(canvas, 0.62, 24, c.success, reach: 120);
    _sparks(canvas, Offset.zero, 0.47, n: 12, reach: 70, seed: 2);
  }

  @override
  bool shouldRepaint(StagePainter o) => o.t != t || o.c != c || o.show != show;
}
