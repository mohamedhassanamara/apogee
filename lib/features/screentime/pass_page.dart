import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../app/screen_service.dart';
import '../../core/ui.dart';
import '../../domain/screentime/screentime.dart';
import '../../domain/screentime/urges.dart';
import 'urge.dart';

final swapProvider = FutureProvider.autoDispose((ref) => SwapIdea.of(ref.watch(appProvider)));

/// Ten quiet seconds between wanting and opening. Then a free choice.
/// Without a group it is only the urge check, for a phone where Apogee closes nothing.
class PassPage extends ConsumerStatefulWidget {
  const PassPage(this.groupId, {super.key});
  final String? groupId;
  @override
  ConsumerState<PassPage> createState() => _PassPageState();
}

class _PassPageState extends ConsumerState<PassPage> with SingleTickerProviderStateMixin {
  static const pause = 10;
  late final breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: pause),
  );
  final reason = TextEditingController();
  var busy = false;
  Feeling? feeling;

  @override
  void initState() {
    super.initState();
    breath
      ..addStatusListener((s) {
        if (s.isCompleted) setState(() {});
      })
      ..forward();
  }

  @override
  void dispose() {
    breath.dispose();
    reason.dispose();
    super.dispose();
  }

  /// An answer is optional, and leaving without one records nothing.
  Future<void> leave({bool opened = false}) async {
    if (busy) return;
    busy = true;
    final nav = GoRouter.of(context);
    if (feeling != null) {
      await ref.act('screen.urge', {'feeling': feeling!.name, 'groupId': ?widget.groupId, 'opened': opened}, true);
      if (!opened) toast(tr('It stayed closed. Noted.'));
    }
    nav.canPop() ? nav.pop() : nav.go('/today');
  }

  Future<void> open(int minutes) async {
    setState(() => busy = true);
    final service = ref.read(screenServiceProvider), nav = GoRouter.of(context);
    final ok = await ref.act('screen.pass', {
      'groupId': widget.groupId,
      'minutes': minutes,
      'reason': reason.text.trim(),
      'feeling': ?feeling?.name,
    }, true);
    if (ok == null) return mounted ? setState(() => busy = false) : null;
    await service.provider.pass(widget.groupId!, minutes);
    toast(tr('Open for {n} minutes of use. It closes by itself.', {'n': minutes}));
    nav.canPop() ? nav.pop() : nav.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final group = ref.watch(screenProvider).value?.where((g) => g.group.id == widget.groupId).firstOrNull?.group;
    final used = ref.watch(passesTodayProvider).value?.length ?? 0, left = ScreenTimeEngine.passesPerDay - used;
    final swap = ref.watch(swapProvider).value, c = context.c, t = context.t;
    return AppPage(
      title: group?.name ?? (widget.groupId == null ? tr('Urge check') : tr('A short pause')),
      bottom: Anchor('pass.leave', child: AppButton(tr('Leave it closed'), expand: true, onTap: leave)),
      children: [
        Swap(
          child: !breath.isCompleted
              ? Padding(
                  key: const ValueKey('breath'),
                  padding: const EdgeInsets.symmetric(vertical: Space.xxl),
                  child: Anchor(
                    'pass.breathe',
                    child: Center(
                      child: AnimatedBuilder(
                        animation: breath,
                        builder: (context, _) {
                          final s = breath.value * pause, inhale = s < 4.5;
                          // In for four and a half seconds, out for five and a half.
                          final k = inhale ? Motion.curveInOut.transform(s / 4.5) : 1 - Motion.curveInOut.transform((s - 4.5) / 5.5);
                          final size = context.reduceMotion ? 170.0 : 120 + 100 * k;
                          return Semantics(
                            liveRegion: true,
                            label: inhale ? tr('Breathe in') : tr('Breathe out'),
                            excludeSemantics: true,
                            child: SizedBox(
                              height: 260,
                              child: Center(
                                child: Container(
                                  width: size,
                                  height: size,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: c.calmSoft, shape: BoxShape.circle),
                                  child: Container(
                                    width: size * 0.72,
                                    height: size * 0.72,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: c.calm, shape: BoxShape.circle),
                                    child: Text(
                                      inhale ? tr('Breathe in') : tr('Breathe out'),
                                      textAlign: TextAlign.center,
                                      style: t.label.copyWith(color: c.onCalm),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                )
              : Column(
                  key: const ValueKey('choice'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FeelingPicker(value: feeling, onChanged: (f) => setState(() => feeling = f)),
                    const SizedBox(height: Space.lg),
                    if (swap != null)
                      AppCard(
                        color: c.successSoft,
                        borderColor: c.successSoft,
                        onTap: swap.path == null ? null : () => context.go(swap.path!),
                        child: Row(
                          children: [
                            Icon(LucideIcons.leaf, color: c.successText),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('Instead'), style: t.secondary),
                                  Text(swap.text, style: t.bodyStrong),
                                ],
                              ),
                            ),
                            if (swap.path != null) Icon(LucideIcons.chevronRight, color: c.textFaint),
                          ],
                        ),
                      ),
                    if (widget.groupId == null) ...[
                      const SizedBox(height: Space.lg),
                      if (feeling != null) AppButton(tr('I open it anyway'), kind: ButtonKind.ghost, onTap: () => leave(opened: true)),
                    ] else ...[
                      SectionHeader(tr('Or open it for a moment')),
                      if (left <= 0)
                        Notice(tr('All 3 passes of today are used. Tomorrow there are new ones.'), icon: LucideIcons.clock)
                      else ...[
                        AppField(controller: reason, label: tr('What do you need it for?'), hint: tr('Answer a message'), maxLength: 200),
                        const SizedBox(height: Space.md),
                        Row(
                          children: [
                            for (final (i, m) in ScreenTimeEngine.passMinutes.indexed) ...[
                              if (i > 0) const SizedBox(width: Space.sm),
                              Expanded(
                                child: Anchor(
                                  'pass.choose',
                                  child: AppButton(tr('{n} min', {'n': m}), kind: ButtonKind.tonal, onTap: busy ? null : () => open(m)),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          tr('{n, plural, one{# pass} other{# passes}} left today. Only time in the app counts.', {'n': left}),
                          style: t.secondary,
                        ),
                      ],
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
