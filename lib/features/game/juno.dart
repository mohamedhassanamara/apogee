import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/juno.dart';
import '../../domain/entities/entities.dart';
import 'art.dart';
import 'art.gen.dart';

/// What Juno is wearing, as the name used in the drawing.
final outfitProvider = Provider<String?>(
  (ref) => ref.watch(shopProvider).value?.where((i) => i.kind == ShopKind.outfit && i.equipped).firstOrNull?.key.split('.').last,
);

/// The small maintenance robot, drawn in code. Floats, blinks and moves its arms by mood.
class JunoFigure extends ConsumerWidget {
  const JunoFigure(this.mood, {super.key, this.size = 88, this.outfit});
  final JunoMood mood;
  final double size;

  /// Try something on without buying it.
  final String? outfit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wear = outfit ?? ref.watch(outfitProvider);
    return ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: Motion.of(context, Motion.standard),
        child: Clockwork(
          key: ValueKey('$mood$wear'),
          builder: (context, t, _) => RepaintBoundary(
            child: CustomPaint(size: Size(size, size * 1.22), painter: _JunoPainter(mood, wear, inkOf(context.c), context.c, t)),
          ),
        ),
      ),
    );
  }
}

class _JunoPainter extends CustomPainter {
  _JunoPainter(this.mood, this.outfit, this.ink, this.c, this.time) : super(repaint: time);
  final JunoMood mood;
  final String? outfit;
  final Inks ink;
  final AppColors c;
  final Animation<double> time;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    paintJuno(canvas, mood, ink, time.value, outfit: outfit);
  }

  @override
  bool shouldRepaint(_JunoPainter o) => o.mood != mood || o.outfit != outfit || o.c != c;
}

void paintJuno(Canvas canvas, JunoMood mood, Inks ink, double t, {String? outfit}) {
  final slow = mood == JunoMood.sleepy ? 0.6 : 1.0;
  final bob = math.sin(t * 1.6 * slow) * 2.4;
  final (l, r) = switch (mood) {
    JunoMood.celebrating => (1.35 + math.sin(t * 7) * 0.22, -1.35 - math.sin(t * 7 + 0.6) * 0.22),
    // A short wave now and then.
    JunoMood.happy => (0.1, t % 6 < 1.6 ? -1.3 - math.sin(t * 9) * 0.25 : -0.1),
    JunoMood.worried => (-0.35, 0.35),
    JunoMood.focused => (-0.5, 0.5),
    _ => (math.sin(t * 1.6) * 0.08, -math.sin(t * 1.6) * 0.08),
  };
  final states = {mood.name, ?outfit};
  // The shadow stays, the body floats.
  paintShapes(canvas, junoArt.sublist(0, 1), ink, time: t);
  canvas
    ..save()
    ..translate(0, bob);
  paintShapes(canvas, junoArt.sublist(1), ink, time: t, states: states, turns: {'armL': l, 'armR': r});
  canvas.restore();
}

/// Juno speaks only about what to do next, what changed, or a real win.
const _helpful = {
  JunoTopic.dayComplete,
  JunoTopic.comeback,
  JunoTopic.lowPower,
  JunoTopic.overbooked,
  JunoTopic.budgetSpent,
  JunoTopic.shortSleep,
  JunoTopic.almostDone,
  JunoTopic.streakLong,
};

final junoSaysProvider = Provider<JunoSays?>((ref) {
  final settings = ref.watch(settingsProvider), today = ref.watch(todayProvider);
  final plan = ref.watch(dayPlanProvider(today)).value, station = ref.watch(stationProvider).value;
  final pr = ref.watch(prioritiesProvider).value, logs = ref.watch(habitLogsProvider).value;
  final sum = ref.watch(summaryProvider), sleep = ref.watch(sleepPlanProvider).value;
  if (settings.flag('junoMuted') || plan == null || station == null || pr == null || logs == null || !sum.hasValue || sleep == null)
    return null;
  final night = ref.watch(sleepLogsProvider).value?.where((l) => l.logicalDay == today).firstOrNull;
  final open = pr.where((t) => t.status == TaskStatus.todo).length;
  final use = ref.watch(screenProvider).value ?? const <GroupUse>[];
  final facts = JunoFacts(
    day: today,
    minute: ref.watch(minuteProvider),
    wake: plan.night.wakeMin,
    bed: plan.night.bedMin < 720 ? plan.night.bedMin + 1440 : plan.night.bedMin,
    focusing: ref.watch(activeFocusProvider).value != null,
    dayComplete: (sum.value?.qualified ?? false) && open == 0,
    comeback: station.streak.comebackActive,
    lowPower: sum.value?.lowPower ?? false,
    overbooked: plan.capacity.overMin > 0,
    budgetSpent: use.any((g) => g.group.limitMin != null && (g.used ?? 0) >= g.group.limitMin!),
    asleepMin: night?.asleepMin,
    targetMin: sleep.targetMin,
    workout: ref.watch(workoutsProvider).value?.any((w) => w.logicalDay == today) ?? false,
    streak: station.streak.current,
    openPriorities: open,
    donePriorities: pr.length - open,
    openHabits: ref.watch(dueHabitsProvider).where((h) => logs[h.id]?[today] == null).length,
    openTasks: plan.slots.length,
  );
  final says = Juno.say(facts, settings.map('juno').cast<String, String>());
  return says != null && _helpful.contains(says.topic) ? says : null;
});

/// Juno with one sentence. Tapping mutes or wakes the companion.
class JunoCard extends ConsumerWidget {
  const JunoCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final says = ref.watch(junoSaysProvider), today = ref.watch(todayProvider), c = context.c;
    void remember(JunoSays? s) {
      final shown = ref.read(settingsProvider).map('juno').cast<String, String>();
      if (s != null && shown[s.key] != today) ref.set('juno', Juno.remember(shown, s.key, today));
    }

    ref.listen(junoSaysProvider, (_, s) => remember(s));
    if (says != null) WidgetsBinding.instance.addPostFrameCallback((_) => context.mounted ? remember(says) : null);
    return Reveal(
      visible: says != null,
      child: says == null
          ? const SizedBox(height: 1)
          : Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: Pressable(
                semanticLabel: '${tr('Juno')}: ${trMsg(says.line)}',
                excludeChildSemantics: true,
                scale: 0.985,
                onTap: () => junoSheet(context),
                child: Row(
                  children: [
                    JunoFigure(says.topic.mood, size: 62),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                        decoration: BoxDecoration(
                          color: c.calmSoft,
                          borderRadius: const BorderRadiusDirectional.only(
                            topStart: Radius.circular(Radii.md),
                            topEnd: Radius.circular(Radii.md),
                            bottomEnd: Radius.circular(Radii.md),
                            bottomStart: Radius.circular(4),
                          ),
                        ),
                        child: AnimatedSize(
                          duration: Motion.of(context, Motion.standard),
                          curve: Motion.curveOut,
                          alignment: AlignmentDirectional.topStart,
                          child: AnimatedSwitcher(
                            duration: Motion.of(context, Motion.standard),
                            child: SizedBox(
                              key: ValueKey(says.key),
                              width: double.infinity,
                              child: Text(trMsg(says.line), style: context.t.body.copyWith(fontSize: 15)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

void junoSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: tr('Juno'),
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final muted = ref.watch(settingsProvider).flag('junoMuted');
      return Column(
        children: [
          JunoFigure(muted ? JunoMood.sleepy : JunoMood.happy, size: 120),
          const SizedBox(height: Space.md),
          Text(
            tr('Juno looks after the station and says one short thing about your day. Nothing Juno says leaves this phone.'),
            style: context.t.secondary,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.lg),
          SwitchRow(title: tr('Comments from Juno'), value: !muted, onChanged: (v) => ref.set('junoMuted', !v)),
        ],
      );
    },
  ),
);
