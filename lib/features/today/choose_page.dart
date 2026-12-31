import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/commands/task_commands.dart' show maxPriorities;
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import 'heavy_week.dart';
import 'ritual.dart';

/// Open tasks, the ones that belong to today first.
final candidatesProvider = FutureProvider.autoDispose((ref) {
  final d = ref.watch(todayProvider);
  return ref.listOf<Task>(
    'task',
    where: "status IN ('todo','inbox')",
    order:
        "focus_day IS NOT NULL AND focus_day <= '$d' DESC, scheduled_day IS NOT NULL AND scheduled_day <= '$d' DESC, due_day IS NOT NULL AND due_day <= '${Day.add(d, 2)}' DESC, priority DESC, status = 'todo' DESC, sort_order",
  );
});

/// "Choose your 3". One list, up to three taps, one sentence when the day is too small for them.
class ChoosePage extends ConsumerStatefulWidget {
  const ChoosePage({super.key});
  @override
  ConsumerState<ChoosePage> createState() => _ChoosePageState();
}

class _ChoosePageState extends ConsumerState<ChoosePage> {
  late var ids = [
    for (final t in ref.read(chosenProvider) ?? const <Task>[])
      if (t.status != TaskStatus.done) t.id,
  ];

  /// Moved to tomorrow by the one-tap fix.
  final later = <String>{};
  var all = false, more = false;
  int? energy;
  final text = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void flip(Task t) {
    if (!ids.contains(t.id) && ids.length >= maxPriorities) {
      Feedbacks.warn();
      return toast(tr('Three is the limit. Take one off first.'));
    }
    Feedbacks.select();
    setState(() => ids.contains(t.id) ? ids.remove(t.id) : ids.add(t.id));
  }

  Future<void> add() async {
    final v = text.text.trim();
    if (v.isEmpty) return;
    final r = await ref.act('task.capture', {'text': v}, true);
    if (r == null || !mounted) return;
    text.clear();
    setState(() {
      if (ids.length < maxPriorities) ids.add((r.value! as Map)['id']! as String);
    });
  }

  Future<void> save() async {
    final router = GoRouter.of(context), app = ref.app, tomorrow = Day.add(ref.read(todayProvider), 1);
    if (text.text.trim().isNotEmpty) await add();
    if (await act(app, 'checkin.morning', {'energy': ?energy, 'priorities': ids}, true) == null) return;
    final move = later.where((x) => !ids.contains(x)).toList();
    if (move.isNotEmpty) await act(app, 'task.schedule', {'ids': move, 'day': tomorrow}, true);
    router.canPop() ? router.pop() : router.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final tasks = (ref.watch(candidatesProvider).value ?? const <Task>[]).where((t) => !later.contains(t.id)).toList();
    final today = ref.watch(todayProvider), plan = ref.watch(dayPlanProvider(today)).value;
    final easy = ref.watch(summaryProvider).value?.lowPower ?? false;
    // Chosen ones never disappear behind "Show all".
    final shown = all || tasks.length <= 7
        ? tasks
        : [
            for (final (i, t) in tasks.indexed)
              if (i < 6 || ids.contains(t.id)) t,
          ];
    final picked = [for (final id in ids) ?tasks.where((t) => t.id == id).firstOrNull];
    int length(Task t) => t.estimateMin ?? ref.read(settingsProvider).integer('focusMin');
    final need = picked.fold(0, (s, t) => s + length(t)), free = plan?.capacity.freeMin;
    final over = free != null && picked.length > 1 && need > free;
    final biggest = !over ? null : ([...picked]..sort((a, b) => length(b).compareTo(length(a)))).first;

    return RitualPage(
      step: 0,
      steps: 1,
      title: tr('Choose your 3'),
      subtitle: tr('What would make today a good day? Pick up to 3.'),
      onBack: () => context.canPop() ? context.pop() : context.go('/today'),
      actions: [
        Anchor(
          'choose.save',
          child: AppButton(
            ids.isEmpty ? tr('Nothing today') : tr('{n, plural, one{This is my day} other{These # are my day}}', {'n': ids.length}),
            expand: true,
            kind: ids.isEmpty ? ButtonKind.tonal : ButtonKind.primary,
            onTap: save,
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Anchor(
            'choose.list',
            child: tasks.isEmpty
                ? Text(tr('Nothing written down yet. Add the first thing below.'), style: context.t.secondary)
                : RowGroup(
                    children: [
                      for (final t in shown)
                        ListRow(
                          leading: _Number(ids.indexOf(t.id) + 1, label: t.title, onTap: () => flip(t)),
                          title: t.title,
                          detail: [
                            if (t.dueDay != null) tr('Due {day}', {'day': dayName(t.dueDay!, today)}),
                            if (t.estimateMin != null) durationText(t.estimateMin!),
                          ].join('  ·  '),
                          onTap: () => flip(t),
                        ),
                    ],
                  ),
          ),
          if (shown.length < tasks.length)
            AppButton(tr('Show all {n}', {'n': tasks.length}), kind: ButtonKind.ghost, onTap: () => setState(() => all = true)),
          const SizedBox(height: Space.md),
          AppField(controller: text, hint: tr('Something new for today'), action: TextInputAction.done, onSubmitted: (_) => add()),
          Reveal(
            visible: over,
            child: Padding(
              padding: const EdgeInsets.only(top: Space.lg),
              child: Notice(
                over
                    ? tr('These need about {need}, and about {free} is free today.', {
                        'need': durationText(need),
                        'free': durationText(free),
                      })
                    : '',
                icon: LucideIcons.hourglass,
                action: biggest == null ? null : tr('Move "{title}" to tomorrow', {'title': biggest.title}),
                onAction: biggest == null
                    ? null
                    : () => setState(() {
                        ids.remove(biggest.id);
                        later.add(biggest.id);
                      }),
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          if (!more)
            AppButton(tr('Make it an easy day'), kind: ButtonKind.ghost, onTap: () => setState(() => more = true))
          else ...[
            EnergyPicker(value: energy, onChanged: (v) => setState(() => energy = v)),
            const HeavyWeekCard(),
            const SizedBox(height: Space.lg),
            SwitchRow(
              title: tr('Easy day'),
              detail: tr('Habits and routines count in their small version. Your streak is safe. Twice a week.'),
              value: easy,
              onChanged: (v) => ref.act('day.lowPower', {'on': v}, true),
            ),
          ],
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.n, {required this.label, required this.onTap});
  final int n;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final on = n > 0, c = context.c;
    return Semantics(
      checked: on,
      enabled: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: AnimatedContainer(
            duration: Motion.of(context, Motion.quick),
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? c.primary : c.primary.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(Radii.sm),
              border: Border.all(color: on ? c.primary : c.lineStrong, width: 2),
            ),
            child: on ? Text('$n', style: context.t.number(15).copyWith(color: c.onPrimary)) : null,
          ),
        ),
      ),
    );
  }
}
