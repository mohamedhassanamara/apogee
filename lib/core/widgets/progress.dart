import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Durations;

import '../design/theme.dart';
import '../motion/motion.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 7,
    this.color,
    this.child,
    this.duration,
    this.track,
    this.label,
  });
  final double value;
  final double size, stroke;
  final Color? color, track;
  final Widget? child;
  final Duration? duration;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${(value.clamp(0, 1) * 100).round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: Motion.of(context, duration ?? Motion.count),
      curve: Motion.curveEmphasized,
      builder: (_, v, child) => CustomPaint(
        painter: RingPainter(v, color ?? context.c.primary, track ?? context.c.surfaceSunken, stroke),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
      child: child,
    ),
  );
}

class RingPainter extends CustomPainter {
  RingPainter(this.v, this.color, this.track, this.stroke);
  final double v, stroke;
  final Color color, track;
  @override
  void paint(Canvas canvas, Size s) {
    final rect = (Offset.zero & s).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    if (v > 0.002) canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(RingPainter o) => o.v != v || o.color != color || o.track != track;
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.color, this.height = 8, this.marker, this.label, this.track});
  final double value, height;
  final double? marker;
  final Color? color, track;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${(value.clamp(0, 1) * 100).round()}%',
    child: SizedBox(
      height: math.max(height, marker == null ? 0 : height + 6),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(color: track ?? context.c.surfaceSunken, borderRadius: BorderRadius.circular(height)),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: Motion.of(context, Motion.count),
              curve: Motion.curveEmphasized,
              builder: (_, v, _) => AnimatedContainer(
                duration: Motion.standard,
                height: height,
                width: v <= 0 ? 0 : math.max(height, box.maxWidth * v),
                decoration: BoxDecoration(color: color ?? context.c.primary, borderRadius: BorderRadius.circular(height)),
              ),
            ),
            if (marker != null)
              PositionedDirectional(
                start: (box.maxWidth * marker!.clamp(0, 1) - 1.5).clamp(0, box.maxWidth - 3),
                top: 0,
                bottom: 0,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(color: context.c.text, borderRadius: BorderRadius.circular(2)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Label over a big animated number.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.format, this.detail, this.color, this.icon});
  final String label;
  final num value;
  final String Function(num)? format;
  final String? detail;
  final Color? color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Icon(icon, size: 15, color: color ?? context.c.textMuted),
            ),
          Flexible(child: Text(label, style: context.t.caption)),
        ],
      ),
      const SizedBox(height: 6),
      FittedBox(
        alignment: AlignmentDirectional.centerStart,
        fit: BoxFit.scaleDown,
        child: AnimatedNumber(value, format: format, style: context.t.number(26)),
      ),
      if (detail != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(detail!, style: context.t.caption),
        ),
    ],
  );
}
