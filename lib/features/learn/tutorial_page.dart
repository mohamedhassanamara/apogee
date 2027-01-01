import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/app.dart' show localeProvider;
import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/screen_service.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../data/practice.dart';
import '../../domain/content/tutorial.dart';
import '../../domain/content/tutorials.gen.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/alarms.dart';
import '../../platform/alarms.dart';
import '../../platform/boot.dart';
import '../../platform/notifications.dart';
import '../../platform/screen_time.dart';
import '../../platform/wake_service.dart';
import 'practice_server.dart';

/// Says yes to everything and does nothing: no reminder, alarm or block ever leaves a practice.
class _NoNotes implements NoteGateway {
  @override
  Future<bool?> allowed() async => true;
  @override
  Future<void> init(void Function(String payload, String? action) onOpen) async {}
  @override
  Future<bool> request() async => true;
  @override
  Future<void> replaceAll(List<ScheduledNote> notes) async {}
  @override
  Future<void> add(ScheduledNote note) async {}
}

class _NoAlarms extends AlarmBridge {
  const _NoAlarms();
  @override
  Future<AlarmMode> mode() async => AlarmMode.notification;
  @override
  Future<AlarmAccess> access() async => AlarmAccess.granted;
  @override
  Future<AlarmAccess> request() async => AlarmAccess.granted;
  @override
  Future<bool> set(
    List<AlarmSpec> alarms, {
    required String title,
    required String stop,
    required bool wakeCheck,
    required String checkTitle,
  }) async => true;
  @override
  Future<int?> pendingCheck() async => null;
  @override
  Future<void> checkDone() async {}
}

/// The real pages on a database in memory.
class _Practice {
  _Practice(this.app, this.container, this.router);
  final PracticeApp app;
  final ProviderContainer container;
  final GoRouter router;

  static Future<_Practice> open(Tutorial t, WidgetRef ref) async {
    final real = ref.app, s = real.settings.current;
    final app = await PracticeApp.open(t, real.clock, look: {'theme': s['theme'], 'haptics': s['haptics'], 'sounds': s['sounds']});
    final container = ProviderContainer(
      overrides: [
        appProvider.overrideWithValue(app),
        practiceProvider.overrideWithValue(true),
        localeProvider.overrideWithValue(ref.read(localeProvider)),
        noteGatewayProvider.overrideWithValue(_NoNotes()),
        wakeServiceProvider.overrideWith((ref) {
          final w = WakeService(app, const _NoAlarms());
          ref.onDispose(w.dispose);
          return w;
        }),
        screenProviderChoice.overrideWithValue(const ManualScreenTime()),
        missionServerProvider.overrideWith((ref) {
          final m = PracticeServer(app, assets: BundleAssets());
          ref.onDispose(m.dispose);
          return m;
        }),
      ],
    );
    container.read(missionServerProvider);
    return _Practice(app, container, container.read(routerProvider));
  }

  String get path => router.state.uri.path;
  void go(String at) {
    final to = app.resolve(at)! as String, uri = Uri.parse(to);
    if (tabPaths.contains(uri.path)) return router.go(to);
    if (path == uri.path) return;
    router.go('/today');
    unawaited(router.push(to));
  }

  Future<void> close() async {
    container.dispose();
    await app.close();
  }
}

enum _Stage { intro, practice, done }

/// Learning by doing: what it is for, the real pages with sample data and one sentence at a time, then the way to the real thing.
class TutorialPage extends ConsumerStatefulWidget {
  const TutorialPage(this.id, {super.key, this.go = false});
  final String id;

  /// Skips the introduction, for somebody who just pressed "Show me".
  final bool go;
  @override
  ConsumerState<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends ConsumerState<TutorialPage> {
  late final t = tutorials.where((t) => t.phone && t.id == widget.id).firstOrNull;
  final target = ValueNotifier<String?>(null);
  var stage = _Stage.intro, step = 0, moving = false;
  _Practice? p;
  StreamSubscription<String>? _ran;

  @override
  void initState() {
    super.initState();
    if (widget.go && t != null) unawaited(_open(0));
  }

  @override
  void dispose() {
    _leave();
    target.dispose();
    super.dispose();
  }

  void _leave() {
    unawaited(_ran?.cancel());
    final old = p;
    p = null;
    old?.router.routerDelegate.removeListener(_moved);
    // The pages below still listen until the next frame.
    if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(old.close()));
  }

  /// A fresh practice, with everything before [at] already done.
  Future<void> _open(int at) async {
    moving = true;
    // A practice session must not get mixed up with a real one.
    if (stage != _Stage.practice && (await ref.app.store.list<FocusSession>(where: "status IN ('running','paused')")).isNotEmpty) {
      moving = false;
      return toastError(tr('Your session is still running. Finish it first, then try this.'));
    }
    if (!mounted) return;
    final n = await _Practice.open(t!, ref);
    for (final s in t!.steps.take(at)) {
      await n.app.all([...s.before, ...s.skip], strict: false);
    }
    await n.app.all(t!.steps[at].before, strict: false);
    if (!mounted) return n.close();
    setState(() {
      _leave();
      p = n;
      step = at;
      stage = _Stage.practice;
      target.value = t!.steps[at].ring.join(' ');
    });
    _ran = n.app.ran.listen(_event);
    n.router.routerDelegate.addListener(_moved);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (p == n) n.go(t!.steps[at].at!);
      moving = false;
      unawaited(_reveal(t!.steps[at].ring));
    });
  }

  void _moved() => _event('path:${p?.path}');
  void _event(String name) {
    if (moving || stage != _Stage.practice) return;
    if (!t!.steps[step].until.any((u) => u.startsWith('path:') ? name.startsWith(u) : u == name)) return;
    Feedbacks.light();
    unawaited(_next(wait: true));
  }

  Future<void> _next({bool wait = false}) async {
    if (moving) return;
    moving = true;
    // A moment to see what happened.
    if (wait) await Future<void>.delayed(Motion.emphasized * 2);
    if (!mounted || p == null) return;
    if (step + 1 == t!.steps.length) {
      _leave();
      setState(() => stage = _Stage.done);
      moving = false;
      await ref.app.run('learn.done', {'id': t!.id});
      return;
    }
    final next = t!.steps[step + 1];
    await p!.app.all(next.before, strict: false);
    if (!mounted || p == null) return;
    setState(() => step++);
    target.value = next.ring.join(' ');
    p!.go(next.at!);
    moving = false;
    unawaited(_reveal(next.ring));
  }

  /// Long pages only build what is near the screen. This turns the page until what the step points at is there.
  Future<void> _reveal(List<String> ring) async {
    if (ring.isEmpty) return;
    final now = (p, step);
    double? was;
    for (var i = 0; i < 16; i++) {
      await Future<void>.delayed(i < 4 ? Motion.standard : Motion.instant);
      final page = p?.container.read(rootKeyProvider).currentContext;
      if (!mounted || page == null || (p, step) != now || stage != _Stage.practice) return;
      final (there, list) = _look(page as Element, ring);
      if (there || list == null) return;
      // A page that is still loading gets a moment before anything moves.
      if (i < 3) continue;
      final at = list.position;
      if (was == null) {
        was = at.pixels;
        at.jumpTo(0);
      } else if (at.pixels < at.maxScrollExtent) {
        at.jumpTo((at.pixels + at.viewportDimension * 0.7).clamp(0, at.maxScrollExtent));
      } else {
        return at.jumpTo(was.clamp(0, at.maxScrollExtent));
      }
    }
  }

  /// Whether one of these names is on the page in front, and the list that page scrolls with.
  static (bool, ScrollableState?) _look(Element page, List<String> ring) {
    var there = false;
    ScrollableState? list;
    void look(Element e) {
      // Pages behind the visible one stand still.
      if (there || !TickerMode.getValuesNotifier(e).value.enabled) return;
      if (e.widget case Anchor(:final id) when ring.contains(id)) there = true;
      if (e case StatefulElement(state: final ScrollableState x) when list == null && x.axisDirection == AxisDirection.down) list = x;
      e.visitChildren(look);
    }

    page.visitChildren(look);
    return (there, list);
  }

  Future<void> _skip() async {
    if (moving) return;
    moving = true;
    await p!.app.all(t!.steps[step].skip, strict: false);
    moving = false;
    await _next();
  }

  void _exit() => context.canPop() ? context.pop() : context.go('/learn');

  @override
  Widget build(BuildContext context) {
    final t = this.t;
    if (t == null) return AppPage(title: tr('Learn'), children: const []);
    return switch (stage) {
      _Stage.intro => _intro(t),
      _Stage.practice => _practice(t),
      _Stage.done => _done(t),
    };
  }

  Widget _fact(IconData i, String title, String text) => Padding(
    padding: const EdgeInsets.only(bottom: Space.xl),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(i, size: 21, color: context.c.calmText),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.t.label.copyWith(color: context.c.textMuted)),
              Text(text, style: context.t.body),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _intro(Tutorial t) => AppPage(
    title: trMsg(t.title),
    subtitle: trMsg(t.what),
    bottom: AppButton(tr('Try it ({n} sec)', {'n': t.sec}), icon: LucideIcons.play, expand: true, onTap: () => _open(0)),
    children: [
      _fact(LucideIcons.clock, tr('When to use it'), trMsg(t.when)),
      _fact(LucideIcons.sprout, tr('How it helps you get things done'), trMsg(t.how)),
      Text(tr('You practise with sample data. Your tasks, streak and reminders stay as they are.'), style: context.t.secondary),
    ],
  );

  Widget _done(Tutorial t) {
    return AppPage(
      title: tr('That is all there is to it'),
      subtitle: trMsg(t.title),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            tr('Do it for real'),
            expand: true,
            onTap: () {
              final to = t.setup, r = GoRouter.of(context);
              tabPaths.contains(Uri.parse(to).path) ? r.go(to) : r.pushReplacement(to).ignore();
            },
          ),
          const SizedBox(height: Space.sm),
          AppButton(tr('Close'), kind: ButtonKind.ghost, onTap: _exit),
        ],
      ),
      children: [
        _fact(LucideIcons.sprout, tr('How it helps you get things done'), trMsg(t.how)),
        _fact(LucideIcons.triangleAlert, tr('One common mistake'), trMsg(t.mistake)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(tr('Try it again'), icon: LucideIcons.rotateCcw, kind: ButtonKind.tonal, onTap: () => _open(0)),
        ),
      ],
    );
  }

  Widget _practice(Tutorial t) {
    final p = this.p;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) => did ? null : _exit(),
      child: Scaffold(
        backgroundColor: context.c.surfaceRaised,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Space.lg, end: Space.xs),
                child: Row(
                  children: [
                    Icon(LucideIcons.flaskConical, size: 17, color: context.c.calmText),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        tr('Practice. Nothing here is real.'),
                        style: context.t.label.copyWith(color: context.c.calmText),
                        maxLines: 2,
                      ),
                    ),
                    AppIconButton(LucideIcons.x, label: tr('Leave the practice'), onTap: _exit),
                  ],
                ),
              ),
              Expanded(
                child: p == null
                    ? const SizedBox()
                    : MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        removeBottom: true,
                        // Its own group, so the pages inside cannot hide the way out from VoiceOver.
                        child: Semantics(
                          container: true,
                          explicitChildNodes: true,
                          child: ClipRect(
                            child: ScaffoldMessenger(
                              key: practiceMessengerKey,
                              child: UncontrolledProviderScope(
                                key: ValueKey(p),
                                container: p.container,
                                child: AppRoot(
                                  navigator: p.container.read(rootKeyProvider),
                                  child: AnchorScope(
                                    target: target,
                                    child: Router.withConfig(config: p.router),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              _Coach(
                index: step,
                count: t.steps.length,
                step: t.steps[step],
                onBack: step == 0 ? null : () => _open(step - 1),
                onNext: t.steps[step].until.isEmpty ? _next : _skip,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Coach extends StatelessWidget {
  const _Coach({required this.index, required this.count, required this.step, required this.onBack, required this.onNext});
  final int index, count;
  final TutorialStep step;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  @override
  Widget build(BuildContext context) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0 || MediaQuery.of(context).viewInsets.bottom > 0;
    final read = step.until.isEmpty, last = index + 1 == count;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!typing) ...[
              Text(tr('Step {a} of {b}', {'a': index + 1, 'b': count}), style: context.t.caption),
              const SizedBox(height: Space.xs),
            ],
            Semantics(
              liveRegion: true,
              child: Swap(
                child: Align(
                  key: ValueKey(index),
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(trMsg(step.text), style: context.t.bodyStrong),
                ),
              ),
            ),
            if (!typing) ...[
              const SizedBox(height: Space.sm),
              Row(
                children: [
                  if (onBack != null) AppButton(tr('Back'), kind: ButtonKind.ghost, compact: true, onTap: onBack),
                  const Spacer(),
                  AppButton(
                    read ? (last ? tr('Finish') : tr('Next')) : tr('Skip this step'),
                    kind: read ? ButtonKind.primary : ButtonKind.ghost,
                    compact: true,
                    onTap: onNext,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
