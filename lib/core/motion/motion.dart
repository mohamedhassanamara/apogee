import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';

/// The only place where animation timing lives.
abstract final class Motion {
  static const instant = TokenDurations.instant;
  static const quick = TokenDurations.quick;
  static const standard = TokenDurations.standard;
  static const emphasized = TokenDurations.emphasized;
  static const count = TokenDurations.count;
  static const celebration = TokenDurations.celebration;

  static const curveOut = Curves.easeOutCubic;
  static const curveIn = Curves.easeInCubic;
  static const curveInOut = Curves.easeInOutCubic;
  static const curveEmphasized = Cubic(0.2, 0, 0, 1);

  /// Settles without visible bounce. Lists, sheets, bars.
  static final settle = SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 1);

  /// Slight overshoot. Checkmarks, badges, companions.
  static final lively = SpringDescription.withDampingRatio(mass: 1, stiffness: 420, ratio: 0.62);

  static final Curve livelyCurve = SpringCurve(lively, 0.55);
  static final Curve settleCurve = SpringCurve(settle, 0.42);

  static Duration of(BuildContext context, Duration d) => context.reduceMotion ? TokenDurations.instant : d;
}

/// Samples a spring as a normal curve so implicit widgets can use it.
class SpringCurve extends Curve {
  SpringCurve(SpringDescription s, this.seconds) : _sim = SpringSimulation(s, 0, 1, 0);
  final SpringSimulation _sim;
  final double seconds;
  @override
  double transformInternal(double t) => _sim.x(t * seconds) + t * (1 - _sim.x(seconds));
}

/// Press feedback for every tappable surface.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.semanticLabel,
    this.selected,
    this.button = true,
    this.excludeChildSemantics = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final String? semanticLabel;
  final bool? selected;
  final bool button;
  final bool excludeChildSemantics;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: widget.button && enabled,
      enabled: widget.button ? enabled : null,
      label: widget.semanticLabel,
      selected: widget.selected,
      container: true,
      excludeSemantics: widget.excludeChildSemantics,
      onTap: widget.excludeChildSemantics ? widget.onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down && !context.reduceMotion ? widget.scale : 1,
          duration: _down ? Motion.instant : Motion.quick,
          curve: Motion.curveOut,
          child: AnimatedOpacity(opacity: _down ? 0.86 : 1, duration: Motion.quick, child: widget.child),
        ),
      ),
    );
  }
}

/// A number that counts to its new value.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber(this.value, {super.key, required this.style, this.format, this.duration, this.textAlign});
  final num value;
  final TextStyle style;
  final String Function(num v)? format;
  final Duration? duration;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final f = format ?? (v) => v.round().toString();
    return Semantics(
      label: f(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.toDouble()),
        duration: Motion.of(context, duration ?? Motion.count),
        curve: Motion.curveEmphasized,
        builder: (_, v, _) => Text(f(v), style: style, textAlign: textAlign),
      ),
    );
  }
}

/// Swaps content with a short fade and lift. Use whenever a widget is replaced by another.
class Swap extends StatelessWidget {
  const Swap({super.key, required this.child, this.alignment = AlignmentDirectional.topStart, this.duration, this.axis = Axis.vertical});
  final Widget child;
  final AlignmentGeometry alignment;
  final Duration? duration;
  final Axis axis;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: Motion.of(context, duration ?? Motion.standard),
    curve: Motion.curveEmphasized,
    alignment: alignment,
    child: AnimatedSwitcher(
      duration: Motion.of(context, duration ?? Motion.standard),
      switchInCurve: const Interval(0.25, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(0.6, 1, curve: Curves.easeInCubic),
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        clipBehavior: Clip.none,
        children: [
          for (final p in previous)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: ExcludeSemantics(child: IgnorePointer(child: p)),
            ),
          ?current,
        ],
      ),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: axis == Axis.vertical ? const Offset(0, 0.04) : const Offset(0.04, 0), end: Offset.zero).animate(a),
          child: child,
        ),
      ),
      child: child,
    ),
  );
}

/// Opens and closes its child with size and opacity.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.visible, required this.child});
  final bool visible;
  final Widget child;
  @override
  Widget build(BuildContext context) => Swap(
    child: visible ? KeyedSubtree(key: const ValueKey(true), child: child) : const SizedBox(key: ValueKey(false), width: double.infinity),
  );
}

/// First appearance of a block: rises and fades in, staggered by [index].
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;
  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.emphasized + Motion.instant * (0.6 * math.min(widget.index, 8)));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    context.reduceMotion ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lead = (_c.duration! - Motion.emphasized).inMilliseconds / _c.duration!.inMilliseconds;
    final a = CurvedAnimation(
      parent: _c,
      curve: Interval(lead, 1, curve: Motion.curveEmphasized),
    );
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(a),
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------
// Animated lists: insertions grow, removals collapse, moved rows glide to their new position.
// ---------------------------------------------------------------------------------------------

class _Entry<T> {
  _Entry(this.id, this.item, {this.entering = false});
  final Object id;
  T item;
  bool entering;
  bool leaving = false;
}

mixin _ItemsState<T, W extends StatefulWidget> on State<W> {
  final List<_Entry<T>> entries = [];
  int moveGeneration = 0;

  /// Above this many simultaneous changes the list just swaps, animating hundreds of rows is noise.
  static const _bulk = 30;

  Object idOf(T item);
  List<T> itemsOf(W w);

  @override
  void initState() {
    super.initState();
    entries.addAll(itemsOf(widget).map((i) => _Entry(idOf(i), i)));
  }

  @override
  void didUpdateWidget(W old) {
    super.didUpdateWidget(old);
    sync(itemsOf(widget));
  }

  void sync(List<T> next) {
    final byId = {for (final e in entries) e.id: e};
    final nextIds = {for (final i in next) idOf(i)};
    final removed = entries.where((e) => !nextIds.contains(e.id)).toList();
    final added = nextIds.where((id) => !byId.containsKey(id)).length;
    final bulk = removed.where((e) => !e.leaving).length + added > _bulk;
    final before = [
      for (final e in entries)
        if (nextIds.contains(e.id)) e.id,
    ];
    final result = <_Entry<T>>[];
    for (final i in next) {
      final id = idOf(i);
      final e = byId[id];
      if (e == null) {
        result.add(_Entry(id, i, entering: !bulk));
      } else {
        e
          ..item = i
          ..leaving = false;
        result.add(e);
      }
    }
    final after = [
      for (final e in result)
        if (byId.containsKey(e.id)) e.id,
    ];
    var moved = false;
    for (var i = 0; i < after.length && !moved; i++) {
      moved = after[i] != before[i];
    }
    if (moved && !bulk) moveGeneration++;
    if (!bulk) {
      for (final r in removed) {
        r.leaving = true;
        final oldIndex = entries.indexOf(r);
        var at = 0;
        for (var k = oldIndex - 1; k >= 0; k--) {
          final j = result.indexOf(entries[k]);
          if (j >= 0) {
            at = j + 1;
            break;
          }
        }
        result.insert(at, r);
      }
    }
    entries
      ..clear()
      ..addAll(result);
  }

  Widget wrap(BuildContext context, _Entry<T> e, Widget child) => _ItemShell(
    key: ValueKey(e.id),
    entering: e.entering,
    leaving: e.leaving,
    generation: moveGeneration,
    onEntered: () => e.entering = false,
    onLeft: () {
      if (mounted) setState(() => entries.remove(e));
    },
    child: child,
  );
}

/// Lazy version, for long lists inside a CustomScrollView.
class SliverAnimatedItems<T> extends StatefulWidget {
  const SliverAnimatedItems({super.key, required this.items, required this.idOf, required this.builder});
  final List<T> items;
  final Object Function(T) idOf;
  final Widget Function(BuildContext, T, int) builder;
  @override
  State<SliverAnimatedItems<T>> createState() => _SliverAnimatedItemsState<T>();
}

class _SliverAnimatedItemsState<T> extends State<SliverAnimatedItems<T>> with _ItemsState<T, SliverAnimatedItems<T>> {
  @override
  Object idOf(T item) => widget.idOf(item);
  @override
  List<T> itemsOf(SliverAnimatedItems<T> w) => w.items;

  @override
  Widget build(BuildContext context) {
    final index = {for (var i = 0; i < entries.length; i++) entries[i].id: i};
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => wrap(context, entries[i], widget.builder(context, entries[i].item, i)),
        childCount: entries.length,
        findChildIndexCallback: (k) => index[(k as ValueKey).value],
      ),
    );
  }
}

/// Eager version, for short lists inside a column.
class AnimatedItems<T> extends StatefulWidget {
  const AnimatedItems({super.key, required this.items, required this.idOf, required this.builder});
  final List<T> items;
  final Object Function(T) idOf;
  final Widget Function(BuildContext, T, int) builder;
  @override
  State<AnimatedItems<T>> createState() => _AnimatedItemsState<T>();
}

class _AnimatedItemsState<T> extends State<AnimatedItems<T>> with _ItemsState<T, AnimatedItems<T>> {
  @override
  Object idOf(T item) => widget.idOf(item);
  @override
  List<T> itemsOf(AnimatedItems<T> w) => w.items;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (var i = 0; i < entries.length; i++) wrap(context, entries[i], widget.builder(context, entries[i].item, i))],
  );
}

class _ItemShell extends StatefulWidget {
  const _ItemShell({
    super.key,
    required this.entering,
    required this.leaving,
    required this.generation,
    required this.onEntered,
    required this.onLeft,
    required this.child,
  });
  final bool entering, leaving;
  final int generation;
  final VoidCallback onEntered, onLeft;
  final Widget child;
  @override
  State<_ItemShell> createState() => _ItemShellState();
}

class _ItemShellState extends State<_ItemShell> with TickerProviderStateMixin {
  late final _size = AnimationController(vsync: this, duration: Motion.standard, value: widget.entering ? 0 : 1);
  late final _move = AnimationController(vsync: this, duration: Motion.emphasized, value: 1);

  @override
  void initState() {
    super.initState();
    if (widget.entering) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (context.reduceMotion) {
          _size.value = 1;
          widget.onEntered();
        } else {
          _size.forward().whenComplete(widget.onEntered);
        }
      });
    }
  }

  @override
  void didUpdateWidget(_ItemShell old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) {
      _size.reverse().whenComplete(() {
        if (mounted && widget.leaving) widget.onLeft();
      });
    } else if (!widget.leaving && old.leaving) {
      _size.forward();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Flip(
    controller: _move,
    generation: widget.generation,
    enabled: !context.reduceMotion,
    child: SizeTransition(
      sizeFactor: CurvedAnimation(parent: _size, curve: Motion.curveEmphasized, reverseCurve: Curves.easeInOutCubic),
      alignment: AlignmentDirectional.topStart,
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _size, curve: const Interval(0.2, 1)),
        child: IgnorePointer(ignoring: widget.leaving, child: widget.child),
      ),
    ),
  );
}

class _Flip extends SingleChildRenderObjectWidget {
  const _Flip({required this.controller, required this.generation, required this.enabled, super.child});
  final AnimationController controller;
  final int generation;
  final bool enabled;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFlip(controller, generation, enabled);
  @override
  void updateRenderObject(BuildContext context, _RenderFlip r) {
    r.enabled = enabled;
    if (r.generation != generation) {
      r
        ..generation = generation
        ..armed = true
        ..markNeedsPaint();
    }
  }
}

/// Paints its child at the old position first, then lets it glide to where layout put it.
class _RenderFlip extends RenderProxyBox {
  _RenderFlip(this.controller, this.generation, this.enabled);
  final AnimationController controller;
  int generation;
  bool enabled;
  bool armed = false;
  double? _last;
  double _from = 0;
  bool _pending = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    controller.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    controller.removeListener(markNeedsPaint);
    super.detach();
  }

  double? _position() {
    RenderObject? node = this;
    while (node != null) {
      final d = node.parentData;
      if (d is SliverMultiBoxAdaptorParentData) return d.layoutOffset;
      if (d is FlexParentData) return d.offset.dy;
      node = node.parent;
    }
    return null;
  }

  double get _shift => _pending ? _from : _from * (1 - Motion.curveEmphasized.transform(controller.value));

  @override
  void paint(PaintingContext context, Offset offset) {
    final p = _position();
    if (armed && enabled && p != null && _last != null && (p - _last!).abs() > 0.5) {
      _from = _last! - p + _shift;
      _pending = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _pending = false;
        if (attached) controller.forward(from: 0);
      });
    }
    armed = false;
    _last = p;
    final s = controller.isAnimating || _pending ? _shift : 0.0;
    super.paint(context, offset.translate(0, s));
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    if (controller.isAnimating) transform.translateByDouble(0, _shift, 0, 1);
    super.applyPaintTransform(child, transform);
  }
}
