import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Durations;

import '../design/theme.dart';
import '../motion/motion.dart';
import '../sound/feedback.dart';

enum ButtonKind { primary, tonal, ghost, danger, calm }

class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    this.onTap,
    this.icon,
    this.kind = ButtonKind.primary,
    this.expand = false,
    this.compact = false,
    this.tight = false,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final ButtonKind kind;
  final bool expand, compact, busy;

  /// For buttons that share a row: less space at the sides, so words stay whole on small phones.
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onTap != null && !busy;
    final (bg, fg) = switch (kind) {
      ButtonKind.primary => (c.primary, c.onPrimary),
      ButtonKind.tonal => (c.primarySoft, c.primaryText),
      ButtonKind.ghost => (c.surfaceSunken.withValues(alpha: 0), c.textMuted),
      ButtonKind.danger => (c.dangerSoft, c.dangerText),
      ButtonKind.calm => (c.calm, c.onCalm),
    };
    final style = context.t.button.copyWith(color: enabled ? fg : c.textFaint, fontSize: compact ? 14 : 16);
    return Pressable(
      onTap: enabled
          ? () {
              Feedbacks.light();
              onTap!();
            }
          : null,
      semanticLabel: label,
      excludeChildSemantics: true,
      child: AnimatedContainer(
        duration: Motion.quick,
        constraints: BoxConstraints(minHeight: compact ? 44 : 54),
        width: expand ? double.infinity : null,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tight ? Space.xs : (compact ? Space.lg : Space.xl),
          vertical: compact ? 10 : 14,
        ),
        decoration: BoxDecoration(color: enabled ? bg : c.surfaceSunken, borderRadius: BorderRadius.circular(compact ? Radii.md : 18)),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSize(
              duration: Motion.quick,
              child: busy
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(end: Space.sm),
                      child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2.4, color: style.color)),
                    )
                  : icon == null
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(end: Space.sm),
                      child: Icon(icon, size: compact ? 17 : 20, color: style.color),
                    ),
            ),
            Flexible(
              child: Text(label, style: style, textAlign: TextAlign.center, maxLines: 2),
            ),
          ],
        ),
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton(this.icon, {super.key, required this.label, this.onTap, this.color, this.filled = false, this.size = 22});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap == null
        ? null
        : () {
            Feedbacks.select();
            onTap!();
          },
    semanticLabel: label,
    excludeChildSemantics: true,
    scale: 0.9,
    child: AnimatedContainer(
      duration: Motion.quick,
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: filled ? context.c.surfaceSunken : Colors.transparent, shape: BoxShape.circle),
      child: Icon(icon, size: size, color: onTap == null ? context.c.lineStrong : color ?? context.c.text),
    ),
  );
}

class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    this.icon,
    this.selected = false,
    this.onTap,
    this.onRemove,
    this.color,
    this.removeLabel,
    this.semanticLabel,
  });
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap, onRemove;
  final Color? color;
  final String? removeLabel, semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = selected ? c.primaryText : c.text;
    final chip = AnimatedContainer(
      duration: Motion.quick,
      curve: Motion.curveOut,
      constraints: const BoxConstraints(minHeight: 38),
      padding: EdgeInsetsDirectional.only(start: Space.md, end: onRemove == null ? Space.md : 0),
      decoration: BoxDecoration(
        color: selected ? c.primarySoft : c.surfaceSunken,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: selected ? c.primary : Colors.transparent, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: Motion.quick,
            child: selected && icon == null && onRemove == null
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Icon(LucideIcons.check, size: 15, color: fg),
                  )
                : const SizedBox(height: 15),
          ),
          if (icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Icon(icon, size: 16, color: color ?? fg),
            ),
          Flexible(
            child: Text(
              label,
              style: context.t.label.copyWith(color: fg),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onRemove != null)
            Pressable(
              onTap: onRemove,
              semanticLabel: removeLabel,
              child: SizedBox(width: 36, height: 36, child: Icon(LucideIcons.x, size: 15, color: c.textMuted)),
            ),
        ],
      ),
    );
    final padded = Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: chip);
    if (onTap == null) return padded;
    return Pressable(
      onTap: () {
        Feedbacks.select();
        onTap!();
      },
      selected: selected,
      semanticLabel: semanticLabel,
      excludeChildSemantics: semanticLabel != null,
      child: padded,
    );
  }
}

/// Two to four exclusive options with a thumb that slides between them.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({super.key, required this.options, required this.value, required this.onChanged});
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final keys = options.keys.toList();
    final i = keys.indexOf(value);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: Motion.of(context, Motion.standard),
              curve: Motion.curveEmphasized,
              alignment: AlignmentDirectional(keys.length == 1 ? 0 : -1 + 2 * i / (keys.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / keys.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceRaised,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.line),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final k in keys)
                Expanded(
                  child: Pressable(
                    selected: k == value,
                    onTap: () {
                      if (k == value) return;
                      Feedbacks.select();
                      onChanged(k);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.quick,
                          style: context.t.label.copyWith(color: k == value ? c.text : c.textMuted),
                          child: Text(options[k]!, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Round check that draws its stroke. The label is read by VoiceOver.
class CheckCircle extends StatefulWidget {
  const CheckCircle({super.key, required this.done, required this.label, this.onTap, this.color, this.size = 26, this.square = false});
  final bool done, square;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double size;
  @override
  State<CheckCircle> createState() => _CheckCircleState();
}

class _CheckCircleState extends State<CheckCircle> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.emphasized, reverseDuration: Motion.quick, value: widget.done ? 1 : 0);
  @override
  void didUpdateWidget(CheckCircle old) {
    super.didUpdateWidget(old);
    if (old.done != widget.done) widget.done ? _c.forward() : _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    checked: widget.done,
    enabled: widget.onTap != null, // iOS reads a check box without this as disabled.
    label: widget.label,
    button: true,
    excludeSemantics: true,
    onTap: widget.onTap,
    child: Pressable(
      scale: 0.85,
      onTap: widget.onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              size: Size.square(widget.size),
              painter: _CheckPainter(_c.value, widget.color ?? context.c.success, context.c.lineStrong, context.c.onSuccess, widget.square),
            ),
          ),
        ),
      ),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.fill, this.ring, this.mark, this.square);
  final double t;
  final Color fill, ring, mark;
  final bool square;
  @override
  void paint(Canvas canvas, Size s) {
    final center = s.center(Offset.zero);
    final r = s.width / 2;
    void shape(double radius, Paint p) => square
        ? canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: center, radius: radius), Radius.circular(radius * 0.55)), p)
        : canvas.drawCircle(center, radius, p);
    shape(
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(ring, fill, t)!,
    );
    final pop = Motion.livelyCurve.transform((t / 0.75).clamp(0, 1));
    if (t > 0) shape(r * pop, Paint()..color = fill);
    // A ring leaves the circle once the fill has landed.
    if (t > 0.35 && t < 1) {
      final w = (t - 0.35) / 0.65;
      canvas.drawCircle(
        center,
        r + 9 * w,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - w)
          ..color = fill.withValues(alpha: 0.7 * (1 - w)),
      );
    }
    final k = ((t - 0.3) / 0.6).clamp(0.0, 1.0);
    if (k > 0) {
      final path = Path()
        ..moveTo(s.width * 0.29, s.height * 0.52)
        ..lineTo(s.width * 0.44, s.height * 0.67)
        ..lineTo(s.width * 0.72, s.height * 0.36);
      final m = path.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(0, m.length * Curves.easeOut.transform(k)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * 0.115
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = mark,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter o) => o.t != t || o.fill != fill || o.ring != ring;
}
