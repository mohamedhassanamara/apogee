import 'dart:math' as math;
import 'dart:ui' as ui;

import '../../core/ui.dart';

/// One flat shape of the generated drawings.
class Shape {
  const Shape(
    this.kind,
    this.n,
    this.color, {
    this.path,
    this.from = 1,
    this.to = 99,
    this.opacity = 1,
    this.anim,
    this.ox = 0,
    this.oy = 0,
    this.states,
    this.hideWith,
    this.group,
  });
  final String kind, color;
  final List<num> n;
  final String? path, anim, hideWith, group;
  final int from, to;
  final num opacity, ox, oy;
  final List<String>? states;
}

final _paths = <String, Path>{};

/// Absolute M L H V Q C T A Z, which is all the drawings use.
Path svgPath(String d) => _paths[d] ??= _parse(d);

Path _parse(String d) {
  final p = Path(), tokens = RegExp(r'[A-Za-z]|-?\d*\.?\d+').allMatches(d).map((m) => m[0]!).toList();
  var i = 0, cmd = '', x = 0.0, y = 0.0, cx = 0.0, cy = 0.0, sx = 0.0, sy = 0.0;
  double v() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        p.moveTo(x = v(), y = v());
        (sx, sy, cmd) = (x, y, 'L');
      case 'L':
        p.lineTo(x = v(), y = v());
      case 'H':
        p.lineTo(x = v(), y);
      case 'V':
        p.lineTo(x, y = v());
      case 'Q':
        p.quadraticBezierTo(cx = v(), cy = v(), x = v(), y = v());
      case 'T':
        (cx, cy) = (2 * x - cx, 2 * y - cy);
        p.quadraticBezierTo(cx, cy, x = v(), y = v());
      case 'C':
        p.cubicTo(v(), v(), v(), v(), x = v(), y = v());
      case 'A':
        final rx = v(), ry = v(), rot = v(), large = v() == 1, sweep = v() == 1;
        p.arcToPoint(Offset(x = v(), y = v()), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
      case 'Z':
        p.close();
        (x, y) = (sx, sy);
      default:
        throw FormatException('Path command $cmd');
    }
    if (cmd != 'Q' && cmd != 'T') (cx, cy) = (x, y);
  }
  return p;
}

typedef Inks = Color Function(String token);

Inks inkOf(AppColors c) {
  final m = <String, Color>{
    'hull': c.hull,
    'hullShade': c.hullShade,
    'hullDark': c.hullDark,
    'windowLit': c.windowLit,
    'windowDim': c.windowDim,
    'panel': c.panel, //
    'star': c.star, 'primary': c.primary, 'calm': c.calm, 'success': c.success, 'successSoft': c.successSoft, 'warning': c.warning,
    'area1': c.area1,
    'area2': c.area2,
    'area3': c.area3,
    'area4': c.area4,
    'area5': c.area5,
    'area6': c.area6,
    'area7': c.area7,
    'area8': c.area8,
    'visor': const Color(0xFF0F1422),
  };
  return (t) => m[t]!;
}

/// Lights off and colours tired, but still there.
Inks dimmed(Inks ink, AppColors c) =>
    (t) => t == 'windowLit' ? c.windowDim : Color.lerp(ink(t), c.hullDark, 0.5)!;

/// Draws shapes in their own coordinates. [time] in seconds drives the small idle movements.
void paintShapes(
  Canvas canvas,
  List<Shape> shapes,
  Inks ink, {
  int level = 9,
  double time = 0,
  bool still = false,
  Set<String> states = const {},
  Map<String, double> turns = const {},
  double opacity = 1,
}) {
  final paint = Paint()..isAntiAlias = true;
  for (final s in shapes) {
    if (level < s.from || level > s.to) continue;
    if (s.states != null && !s.states!.any(states.contains)) continue;
    if (s.hideWith != null && states.contains(s.hideWith)) continue;
    var alpha = s.opacity.toDouble() * opacity;
    final phase = (s.ox + s.oy + (s.n.isEmpty ? 0 : s.n.first)) * 0.7;
    final turn = s.group == null ? 0.0 : turns[s.group] ?? 0;
    final moves = turn != 0 || (!still && s.anim != null);
    if (moves) canvas.save();
    if (turn != 0) {
      final pivot = s.group == 'armL' ? const Offset(33, 74) : const Offset(67, 74);
      canvas
        ..translate(pivot.dx, pivot.dy)
        ..rotate(turn)
        ..translate(-pivot.dx, -pivot.dy);
    }
    if (!still) {
      final ox = s.ox.toDouble(), oy = s.oy.toDouble();
      switch (s.anim) {
        case 'blink':
          alpha *= 0.55 + 0.45 * math.sin(time * 2.2 + phase).abs();
        case 'pulse':
          alpha *= 0.75 + 0.25 * math.sin(time * 1.7 + phase);
        case 'float':
          canvas.translate(math.sin(time * 0.8 + phase) * 1.6, math.cos(time * 0.65 + phase) * 1.8);
        case 'drift':
          final k = (time * 0.35 + phase) % 1;
          canvas.translate(k * 4, -k * 7);
          alpha *= math.sin(k * math.pi);
        case 'sway':
          canvas
            ..translate(ox, oy)
            ..rotate(math.sin(time * 1.3 + phase) * 0.06)
            ..translate(-ox, -oy);
        case 'flame':
          canvas
            ..translate(ox, oy)
            ..scale(1, 0.85 + 0.12 * math.sin(time * 11 + phase) + 0.06 * math.sin(time * 17))
            ..translate(-ox, -oy);
        case 'eye':
          // A blink about every four seconds.
          final k = time % 4.1;
          final open = k < 0.16 ? (k / 0.08 - 1).abs().clamp(0.08, 1.0) : 1.0;
          canvas
            ..translate(ox, oy)
            ..scale(1, open)
            ..translate(-ox, -oy);
        case 'orbit':
          final a = time * 0.9;
          canvas.translate(math.cos(a) * 46, math.sin(a) * 11 - 11);
          if (math.sin(a) < 0) alpha *= 0.35;
      }
    }
    paint
      ..color = ink(s.color).withValues(alpha: (ink(s.color).a * alpha).clamp(0, 1))
      ..style = s.kind == 's' ? PaintingStyle.stroke : PaintingStyle.fill;
    final n = s.n;
    switch (s.kind) {
      case 'r':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(n[0].toDouble(), n[1].toDouble(), n[2].toDouble(), n[3].toDouble()),
            Radius.circular(math.min(n[4].toDouble(), math.min(n[2], n[3]) / 2)),
          ),
          paint,
        );
      case 'c':
        canvas.drawCircle(Offset(n[0].toDouble(), n[1].toDouble()), n[2].toDouble(), paint);
      case 'e':
        canvas.drawOval(Rect.fromCenter(center: Offset(n[0].toDouble(), n[1].toDouble()), width: n[2] * 2.0, height: n[3] * 2.0), paint);
      case 'p':
        canvas.drawPath(svgPath(s.path!), paint);
      case 's':
        paint
          ..strokeWidth = n[0].toDouble()
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(svgPath(s.path!), paint);
    }
    if (moves) canvas.restore();
  }
}

/// Seconds since this widget appeared. Stands still with Reduce Motion and while hidden.
class Clockwork extends StatefulWidget {
  const Clockwork({super.key, required this.builder, this.child});

  /// Tests switch the endless movement off.
  static bool running = true;
  final Widget Function(BuildContext context, Animation<double> time, Widget? child) builder;
  final Widget? child;
  @override
  State<Clockwork> createState() => _ClockworkState();
}

class _ClockworkState extends State<Clockwork> with SingleTickerProviderStateMixin {
  late final c = AnimationController.unbounded(vsync: this);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion || !Clockwork.running) {
      c.stop();
    } else if (!c.isAnimating) {
      c.animateWith(_Linear());
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, c, widget.child);
}

class _Linear extends Simulation {
  @override
  double x(double time) => time;
  @override
  double dx(double time) => 1;
  @override
  bool isDone(double time) => false;
}

/// A single drawing, scaled to [size] by its own [box].
class Art extends StatelessWidget {
  const Art(
    this.shapes, {
    super.key,
    this.size = 64,
    this.box = const Size(100, 100),
    this.level = 9,
    this.states = const {},
    this.dim = false,
    this.live = false,
  });
  final List<Shape> shapes;
  final double size;
  final Size box;
  final int level;
  final Set<String> states;
  final bool dim, live;
  @override
  Widget build(BuildContext context) {
    final c = context.c, ink = dim ? dimmed(inkOf(c), c) : inkOf(c);
    Widget paint(Animation<double>? t) =>
        CustomPaint(size: Size(size * box.width / box.height, size), painter: _ArtPainter(shapes, ink, box, level, states, t, c));
    return ExcludeSemantics(
      child: live ? Clockwork(builder: (_, t, _) => RepaintBoundary(child: paint(t))) : paint(null),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.shapes, this.ink, this.box, this.level, this.states, this.time, this.theme) : super(repaint: time);
  final List<Shape> shapes;
  final Inks ink;
  final Size box;
  final int level;
  final Set<String> states;
  final Animation<double>? time;
  final AppColors theme;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / box.height);
    paintShapes(canvas, shapes, ink, level: level, states: states, time: time?.value ?? 0, still: time == null);
  }

  @override
  bool shouldRepaint(_ArtPainter o) => o.shapes != shapes || o.level != level || o.theme != theme || !setEquals(o.states, states);
}

bool setEquals(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

void paintText(Canvas canvas, String text, Offset center, TextStyle style, {double opacity = 1}) {
  final p = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: style.color?.withValues(alpha: opacity)),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout();
  p.paint(canvas, center - Offset(p.width / 2, p.height / 2));
  p.dispose();
}
