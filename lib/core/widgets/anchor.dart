import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../motion/motion.dart';

/// Tells the anchors below it which ones a tutorial points at, separated by spaces. Outside a tutorial there is none and an anchor costs nothing.
class AnchorScope extends InheritedNotifier<ValueNotifier<String?>> {
  const AnchorScope({super.key, required ValueNotifier<String?> target, required super.child}) : super(notifier: target);
  static String? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AnchorScope>()?.notifier?.value;
}

/// A stable name for an interface element. Tutorials point at these names, never at positions.
class Anchor extends StatelessWidget {
  const Anchor(this.id, {super.key, required this.child, this.radius = Radii.lg});
  final String id;
  final Widget child;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final on = (AnchorScope.of(context)?.split(' ').contains(id) ?? false) && id.isNotEmpty;
    // The child keeps its place in the tree, so nothing it holds is lost when the ring appears.
    return CustomPaint(
      foregroundPainter: on ? _Ring(context.c.primary, radius) : null,
      child: _InView(on: on, child: child),
    );
  }
}

class _InView extends StatefulWidget {
  const _InView({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    if (widget.on) _show();
  }

  @override
  void didUpdateWidget(_InView old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on) _show();
  }

  void _show() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      final box = context.findRenderObject()! as RenderBox, view = Scrollable.of(context).context.findRenderObject()! as RenderBox;
      final top = box.localToGlobal(Offset.zero, ancestor: view).dy;
      // What can already be seen stays where it is.
      if (top >= 0 && top + box.size.height <= view.size.height) return;
      Scrollable.ensureVisible(context, alignment: 0.4, duration: Motion.of(context, Motion.standard));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Ring extends CustomPainter {
  const _Ring(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).inflate(5), Radius.circular(radius + 5));
    canvas
      ..drawRRect(r, Paint()..color = color.withValues(alpha: 0.14))
      ..drawRRect(
        r,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_Ring o) => o.color != color || o.radius != radius;
}
