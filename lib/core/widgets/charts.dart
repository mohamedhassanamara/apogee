import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Durations;

import '../design/theme.dart';
import '../motion/motion.dart';

class BarDatum {
  const BarDatum(this.label, this.value, {this.highlight = false, this.semantic});
  final String label;
  final double value;
  final bool highlight;
  final String? semantic;
}

/// Small bar chart whose bars grow and re-size.
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.data, this.height = 120, this.color, this.target, this.format});
  final List<BarDatum> data;
  final double height;
  final Color? color;
  final double? target;
  final String Function(double)? format;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = math.max(data.fold<double>(0, (m, d) => math.max(m, d.value)), target ?? 0) * 1.08;
    const labelH = 22.0;
    return SizedBox(
      height: height + labelH,
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in data)
                Expanded(
                  child: Semantics(
                    label: d.semantic ?? '${d.label} ${format?.call(d.value) ?? d.value.round()}',
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: top <= 0 ? 0 : d.value / top),
                          duration: Motion.of(context, Motion.count),
                          curve: Motion.curveEmphasized,
                          builder: (_, v, _) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            constraints: const BoxConstraints(maxWidth: 30),
                            height: math.max(3, height * v),
                            decoration: BoxDecoration(
                              color: d.value <= 0
                                  ? c.line
                                  : (d.highlight ? color ?? c.primary : (color ?? c.primary).withValues(alpha: 0.5)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: labelH,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Text(
                              d.label,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              softWrap: false,
                              style: context.t.caption.copyWith(fontSize: 11, color: d.highlight ? c.text : c.textFaint),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (target != null && top > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: labelH + height * target! / top,
              child: CustomPaint(size: const Size.fromHeight(1), painter: _Dash(c.textMuted)),
            ),
        ],
      ),
    );
  }
}

class _Dash extends CustomPainter {
  _Dash(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    for (double x = 0; x < s.width; x += 8) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + 4, s.width), 0),
        Paint()
          ..color = color
          ..strokeWidth = 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.color != color;
}

/// Grid of days, newest at the end. Values from 0 to 1.
class HeatStrip extends StatelessWidget {
  const HeatStrip({super.key, required this.values, this.color, this.semantic, this.rows = 7});
  final List<double?> values;
  final Color? color;
  final String? semantic;
  final int rows;
  @override
  Widget build(BuildContext context) => Semantics(
    label: semantic,
    child: LayoutBuilder(
      builder: (context, box) {
        final cols = (values.length / rows).ceil();
        final cell = math.min(20.0, (box.maxWidth + 4) / cols);
        return SizedBox(
          height: cell * rows,
          width: cell * cols,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Motion.of(context, Motion.count),
            builder: (context, t, _) => CustomPaint(
              painter: _Heat(
                values,
                rows,
                cell,
                color ?? context.c.success,
                context.c.surfaceSunken,
                t,
                Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _Heat extends CustomPainter {
  _Heat(this.values, this.rows, this.cell, this.color, this.empty, this.t, this.rtl);
  final List<double?> values;
  final int rows;
  final double cell, t;
  final Color color, empty;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size s) {
    final cols = (values.length / rows).ceil();
    for (var i = 0; i < values.length; i++) {
      final col = i ~/ rows, row = i % rows;
      final local = ((t * 1.6) - col / cols * 0.6).clamp(0.0, 1.0);
      final v = values[i];
      final x = (rtl ? cols - 1 - col : col) * cell;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, row * cell, cell - 4, cell - 4), const Radius.circular(4)),
        Paint()..color = v == null || v <= 0 ? empty : Color.lerp(empty, color, (0.3 + 0.7 * v.clamp(0, 1)) * local)!,
      );
    }
  }

  @override
  bool shouldRepaint(_Heat o) => o.t != t || o.values != values || o.color != color || o.empty != empty;
}

/// Line with a soft fill. Null values leave a gap.
class TrendLine extends StatelessWidget {
  const TrendLine({super.key, required this.values, this.height = 90, this.color, this.min, this.max, this.semantic});
  final List<double?> values;
  final double height;
  final Color? color;
  final double? min, max;
  final String? semantic;
  @override
  Widget build(BuildContext context) => Semantics(
    label: semantic,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(context, Motion.count),
      curve: Motion.curveInOut,
      builder: (context, t, _) =>
          CustomPaint(size: Size(double.infinity, height), painter: _Line(values, color ?? context.c.primary, t, min, max)),
    ),
  );
}

class _Line extends CustomPainter {
  _Line(this.values, this.color, this.t, this.min, this.max);
  final List<double?> values;
  final Color color;
  final double t;
  final double? min, max;
  @override
  void paint(Canvas canvas, Size s) {
    final present = values.whereType<double>().toList();
    if (present.isEmpty) return;
    final lo = min ?? present.reduce(math.min), hi = max ?? present.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(
      values.length == 1 ? s.width / 2 : s.width * i / (values.length - 1),
      6 + (s.height - 12) * (1 - ((values[i]! - lo) / span).clamp(0, 1)),
    );
    canvas.clipRect(Rect.fromLTWH(-6, -6, (s.width + 12) * t, s.height + 12));
    Path? line;
    Offset? start, last;
    void flush() {
      final path = line;
      if (path == null) return;
      canvas.drawPath(
        Path.from(path)
          ..lineTo(last!.dx, s.height)
          ..lineTo(start!.dx, s.height)
          ..close(),
        Paint()..color = color.withValues(alpha: 0.12),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
      line = null;
    }

    for (var i = 0; i < values.length; i++) {
      if (values[i] == null) {
        flush();
        continue;
      }
      final p = at(i);
      if (line == null) {
        line = Path()..moveTo(p.dx, p.dy);
        start = p;
      } else {
        final m = (last!.dx + p.dx) / 2;
        line!.cubicTo(m, last.dy, m, p.dy, p.dx, p.dy);
      }
      last = p;
    }
    flush();
    if (last != null) canvas.drawCircle(last, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Line o) => o.t != t || o.values != values || o.color != color;
}
