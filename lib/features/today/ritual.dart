import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';

/// Instant of an offset from midnight of [day]. Negative offsets are the evening before.
int instantAt(LogicalClock c, String day, int offset) => offset < 0 ? c.at(Day.add(day, -1), offset + 1440) : c.at(day, offset);

/// Shared frame for everything that happens in a few short steps: one question a page, one main button.
class RitualPage extends StatelessWidget {
  const RitualPage({
    super.key,
    required this.step,
    required this.steps,
    required this.title,
    this.subtitle,
    required this.child,
    required this.actions,
    required this.onBack,
    this.trailing,
    this.close = true,
  });
  final Widget? trailing;

  /// False when there is nothing behind the first step.
  final bool close;
  final int step, steps;
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomActions(
      child: Row(
        children: [
          for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(width: Space.sm), Expanded(child: a)],
        ],
      ),
    ),
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.lg, 0),
            child: Row(
              children: [
                if (step > 0 || close)
                  AppIconButton(
                    step == 0 ? LucideIcons.x : LucideIcons.arrowLeft,
                    label: step == 0 ? tr('Close') : tr('Back'),
                    onTap: onBack,
                  ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: steps < 2
                      ? const SizedBox()
                      : ProgressLine(value: (step + 1) / steps, label: tr('Step {a} of {b}', {'a': step + 1, 'b': steps})),
                ),
                if (trailing != null) ...[const SizedBox(width: Space.sm), trailing!],
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.of(context, Motion.standard),
              switchInCurve: Motion.curveOut,
              switchOutCurve: Motion.curveIn,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: a.drive(Tween(begin: const Offset(0.06, 0), end: Offset.zero)),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(step),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl),
                children: [
                  Text(title, style: context.t.title),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.sm),
                      child: Text(subtitle!, style: context.t.secondary),
                    ),
                  const SizedBox(height: Space.xl),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class EnergyPicker extends StatelessWidget {
  const EnergyPicker({super.key, required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;
  static List<String> get names => [tr('Empty'), tr('Low'), tr('Okay'), tr('Good'), tr('Full')];
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 1; i <= 5; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Pressable(
              semanticLabel: tr('Energy {n} of 5, {name}', {'n': i, 'name': names[i - 1]}),
              excludeChildSemantics: true,
              selected: value == i,
              onTap: () {
                Feedbacks.select();
                onChanged(i);
              },
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: Motion.of(context, Motion.standard),
                    curve: Motion.curveOut,
                    height: 40.0 + i * 16,
                    decoration: BoxDecoration(
                      color: value != null && i <= value! ? context.c.primary : context.c.surface,
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$i',
                      style: context.t.number(20).copyWith(color: value != null && i <= value! ? context.c.onPrimary : context.c.textMuted),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Text(names[i - 1], style: context.t.caption.copyWith(color: value == i ? context.c.text : null), maxLines: 1),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// Two taps: correct the times if needed, then save.
class NightForm extends ConsumerStatefulWidget {
  const NightForm({super.key, required this.onChanged});
  final void Function(int bedAt, int wakeAt) onChanged;
  @override
  ConsumerState<NightForm> createState() => _NightFormState();
}

class _NightFormState extends ConsumerState<NightForm> {
  late int bed, wake;
  late final String today = ref.read(todayProvider);
  @override
  void initState() {
    super.initState();
    final c = ref.app.clock;
    final n = SleepEngine.nightFor(
      ref.read(sleepPlanProvider).value ?? const SleepPlan(id: 'x', freeDays: [6, 7]),
      today,
      ref.read(settingsProvider).age,
    );
    final now = c.nowMin;
    bed = n.bedMin;
    // Someone who opens the app before the planned time has clearly woken up.
    wake = now < n.wakeMin && now > 180 ? now : n.wakeMin;
    WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
  }

  int get asleep => (wake - bed) % 1440;
  void _tell() {
    final c = ref.app.clock, wakeAt = c.at(today, wake);
    widget.onChanged(instantAt(c, today, wake - asleep), wakeAt);
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData i, String label, int v, ValueChanged<int> set) => Expanded(
      child: AppCard(
        label: '$label ${hhmm(v)}',
        onTap: () async {
          final r = await pickTime(context, title: label, initial: v);
          if (r == null) return;
          setState(() => set(r));
          _tell();
        },
        child: Column(
          children: [
            Icon(i, color: context.c.calmText),
            const SizedBox(height: Space.sm),
            Text(hhmm(v), style: context.t.number(32)),
            const SizedBox(height: 2),
            Text(label, style: context.t.caption),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            tile(LucideIcons.moon, tr('Fell asleep'), bed, (v) => bed = v),
            const SizedBox(width: Space.md),
            tile(LucideIcons.sun, tr('Woke up'), wake, (v) => wake = v),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(tr('{time} of sleep', {'time': durationText(asleep)}), style: context.t.section),
      ],
    );
  }
}
