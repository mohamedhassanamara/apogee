import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/ui.dart';
import '../../data/commands/commands.dart';
import '../../domain/content/juno.dart';
import 'celebration_plan.dart';
import 'juno.dart';
import 'stage.dart';

/// Shows one celebration after the other, never two at once. A running routine or alarm is not interrupted.
final celebrationsProvider = NotifierProvider<Celebrations, Celebration?>(Celebrations.new);

class Celebrations extends Notifier<Celebration?> {
  final _events = <GameEvent>[];
  final _queue = <Celebration>[];
  Timer? _collect;
  static const _quiet = {'/player', '/wake', '/choose', '/close', '/overwhelmed', '/focus', '/welcome', '/review', '/changed'};

  @override
  Celebration? build() {
    final sub = ref.watch(appProvider).live.listen((u) {
      if (u.events.any((e) => const {'undone', 'restored', 'wiped'}.contains(e.kind))) {
        _events.clear();
        _queue.clear();
        return;
      }
      if (u.events.isEmpty) return;
      _events.addAll(u.events);
      _collect?.cancel();
      _collect = Timer(Motion.standard, _flush);
    });
    final routes = ref.watch(routerProvider).routerDelegate..addListener(_next);
    ref.onDispose(() {
      sub.cancel();
      _collect?.cancel();
      routes.removeListener(_next);
    });
    return null;
  }

  void _flush() {
    final s = ref.read(settingsProvider);
    // The station introduces itself from the second day on. The first one is about the first task.
    final c = Celebration.of(_events, full: s.fullGame && s.text('firstDay') != ref.read(todayProvider));
    _events.clear();
    if (c != null) add(c);
  }

  void add(Celebration c) {
    _queue.add(c);
    _next();
  }

  void _next() {
    if (_queue.isEmpty) return;
    scheduleMicrotask(() {
      if (!ref.mounted || state != null || _queue.isEmpty) return;
      final at = ref.read(routerProvider).routerDelegate.currentConfiguration;
      if (at.isNotEmpty && _quiet.contains(at.last.matchedLocation)) return;
      state = _queue.removeAt(0);
    });
  }

  /// The big sequence is over: its details stay for a moment as a banner.
  void finish(Celebration c) {
    if (!identical(state, c)) return;
    state = c.show != null && c.lines.isNotEmpty ? Celebration(lines: c.lines) : null;
    if (state == null) _next();
  }
}

class CelebrationLayer extends ConsumerWidget {
  const CelebrationLayer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(celebrationsProvider);
    void done() => ref.read(celebrationsProvider.notifier).finish(c!);
    return Stack(
      children: [
        child,
        if (c != null && c.show != null)
          Positioned.fill(
            child: _Stage(c, key: ObjectKey(c), onDone: done),
          ),
        if (c != null && c.show == null)
          Positioned(
            top: MediaQuery.paddingOf(context).top + Space.sm,
            left: Space.lg,
            right: Space.lg,
            child: _Banner(c, key: ObjectKey(c), onDone: done),
          ),
      ],
    );
  }
}

class _Stage extends ConsumerStatefulWidget {
  const _Stage(this.c, {super.key, required this.onDone});
  final Celebration c;
  final VoidCallback onDone;
  @override
  ConsumerState<_Stage> createState() => _StageState();
}

class _StageState extends ConsumerState<_Stage> with TickerProviderStateMixin {
  late final run = AnimationController(vsync: this, duration: Motion.celebration);
  late final leave = AnimationController(vsync: this, duration: Motion.standard);
  Timer? hold;

  @override
  void initState() {
    super.initState();
    leave.addStatusListener((s) {
      if (s.isCompleted) widget.onDone();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(View.of(context), [widget.c.title, ...widget.c.lines].join('. '), Directionality.of(context));
      Feedbacks.play(switch (widget.c.show!) {
        Show.day => Sfx.streak,
        Show.dock => Sfx.dock,
        _ => Sfx.levelUp,
      });
      if (context.reduceMotion) {
        run.value = 1;
        Feedbacks.light();
        hold = Timer(Motion.celebration, close);
      } else {
        unawaited(Future<void>.delayed(Motion.count, Feedbacks.celebrate));
        // The way out overlaps the end of the sequence, so the whole thing stays within its time.
        run.forward();
        hold = Timer(Motion.celebration - Motion.quick, close);
      }
    });
  }

  void close() {
    if (mounted && !leave.isAnimating && !leave.isCompleted) leave.forward();
  }

  @override
  void dispose() {
    hold?.cancel();
    run.dispose();
    leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, still = context.reduceMotion;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: close,
      child: Semantics(
        button: true,
        label: '${widget.c.title}. ${tr('Tap to continue')}',
        excludeSemantics: true,
        onTap: close,
        child: AnimatedBuilder(
          animation: Listenable.merge([run, leave]),
          builder: (context, _) {
            final t = run.value, k = still ? 1.0 : Motion.curveOut.transform((t / 0.12).clamp(0, 1));
            double seg(double a, double b, [Curve? curve]) =>
                still ? 1 : (curve ?? Motion.curveOut).transform(((t - a) / (b - a)).clamp(0, 1));
            return Opacity(
              opacity: k * (1 - Motion.curveIn.transform(leave.value)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.skyTop, c.skyBottom]),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: StagePainter(
                          widget.c.show!,
                          still ? 1 : t,
                          widget.c.args,
                          c,
                          context.t,
                          still: still,
                          outfit: ref.watch(outfitProvider),
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.52),
                      child: Opacity(
                        opacity: seg(0.34, 0.5),
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - seg(0.34, 0.58, Motion.settleCurve))),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(widget.c.title, style: context.t.title, textAlign: TextAlign.center),
                                if (widget.c.show == Show.day) ...[
                                  const SizedBox(height: Space.xs),
                                  Text(
                                    tr('{n, plural, one{First day of a new streak} other{# days in a row}}', {'n': widget.c.args['days']!}),
                                    style: context.t.body.copyWith(color: c.textMuted),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Banner extends StatefulWidget {
  const _Banner(this.c, {super.key, required this.onDone});
  final Celebration c;
  final VoidCallback onDone;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: Motion.emphasized);
  Timer? hold;
  @override
  void initState() {
    super.initState();
    a
      ..forward()
      ..addStatusListener((s) {
        if (s.isDismissed) widget.onDone();
      });
    Feedbacks.play(Sfx.coin);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) SemanticsService.sendAnnouncement(View.of(context), widget.c.lines.join('. '), Directionality.of(context));
    });
    // Time to read: a little more for every line.
    hold = Timer(Motion.celebration + Motion.count * widget.c.lines.length, close);
  }

  void close() {
    if (mounted) a.reverse();
  }

  @override
  void dispose() {
    hold?.cancel();
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, move = !context.reduceMotion;
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, move ? -70 * (1 - (a.status == AnimationStatus.reverse ? a.value : Motion.livelyCurve.transform(a.value))) : 0),
          child: child,
        ),
      ),
      child: GestureDetector(
        onVerticalDragEnd: (d) => (d.primaryVelocity ?? 0) < 0 ? close() : null,
        child: Pressable(
          semanticLabel: widget.c.lines.join('. '),
          excludeChildSemantics: true,
          onTap: close,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.lg, Space.sm),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: c.line),
                boxShadow: [BoxShadow(color: c.scrim.withValues(alpha: 0.3), blurRadius: 22, offset: const Offset(0, 8))],
              ),
              child: Row(
                children: [
                  const JunoFigure(JunoMood.happy, size: 46),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, l) in widget.c.lines.indexed)
                          Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : 3),
                            child: Text(
                              l,
                              style: i == 0 ? context.t.label : context.t.secondary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
