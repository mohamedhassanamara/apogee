import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show StandardMessageCodec;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/screen_service.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../data/commands/commands.dart' show AppCommands;
import '../../domain/entities/entities.dart';
import '../../domain/reading/reading.dart';
import '../../domain/screentime/screentime.dart';
import '../../domain/screentime/shield_plan.dart';
import '../../domain/time/day.dart';
import '../../platform/device.dart';
import '../../platform/screen_time.dart';
import 'urge.dart';

class ScreenTimePage extends ConsumerWidget {
  const ScreenTimePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(screenProvider).value, st = ref.watch(screenStatusProvider), today = ref.watch(todayProvider);
    if (groups == null) return AppPage(title: tr('Screen time'), children: const [Skeleton(height: 200)]);
    final manual = !st.measuring, series = ref.watch(screenSeriesProvider).value;
    final observing = groups.where((g) => g.observing).toList();
    return AppPage(
      title: tr('Screen time'),
      subtitle: manual
          ? tr('Enter your minutes once a day. You find them in iOS Settings, under Screen Time. This version does not block apps.')
          : null,
      actions: [AppIconButton(LucideIcons.info, label: tr('How it works'), onTap: () => _about(context, st.mode))],
      bottomPadding: Space.xxxl,
      children: [
        if (st.mode != ScreenMode.manual && !st.allowed) _Permission(android: st.mode == ScreenMode.android),
        if (st.failed.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Notice(
              tr('iOS did not accept every limit. Apogee tries again the next time you open it.'),
              icon: LucideIcons.triangleAlert,
              tone: NoticeTone.warning,
            ),
          ),
        if (groups.isEmpty)
          Anchor(
            'limits.add',
            child: EmptyState(
              icon: LucideIcons.smartphone,
              title: tr('Which apps take more time than you like?'),
              body: tr('Make a group, for example "Short videos". The first seven days Apogee only watches. No limits, no judgement.'),
              action: tr('Create a group'),
              onAction: () => editGroup(context, null),
            ),
          )
        else ...[
          for (final (i, g) in groups.indexed) ...[
            if (i > 0) const SizedBox(height: Space.md),
            Anchor('limits.list', child: GroupCard(g, manual: manual)),
          ],
          if (groups.length < maxScreenGroups)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Anchor(
                'limits.add',
                child: AppButton(tr('Add a group'), icon: LucideIcons.plus, kind: ButtonKind.ghost, onTap: () => editGroup(context, null)),
              ),
            ),
          if (observing.isEmpty && series != null) ReclaimedCard(series.reclaimed),
          if (series != null && series.social.isNotEmpty) ...[
            SectionHeader(tr('Last two weeks')),
            AppCard(
              child: BarChart(
                data: [
                  for (var i = 13; i >= 0; i--)
                    if (Day.add(today, -i) case final d)
                      BarDatum(
                        weekdayLetter(Day.weekday(d)),
                        series.social[d] ?? 0,
                        highlight: i == 0,
                        semantic:
                            '${dayShort(d)}: ${series.social[d] == null ? tr('not measured') : '≈ ${durationText(series.social[d]!)}'}',
                      ),
                ],
                target: groups.any((g) => g.group.limitMin == null) ? null : groups.fold<double>(0, (s, g) => s + g.group.limitMin!),
                format: durationText,
              ),
            ),
          ],
          if (st.mode == ScreenMode.ios && st.allowed) const _Exact(),
          if (st.closes) const _Blocks(),
        ],
        const UrgeCard(),
        if (kDebugMode && st.mode == ScreenMode.fake && groups.isNotEmpty) _Simulate(groups),
      ],
    );
  }
}

void _about(BuildContext context, ScreenMode mode) => showAppSheet<void>(
  context,
  title: tr('How it works'),
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (icon, text)
          in mode == ScreenMode.android
              ? [
                  (
                    LucideIcons.eye,
                    tr('Android notes when each app is open. Apogee reads that only for the apps you choose, never what you do in them.'),
                  ),
                  (LucideIcons.gauge, tr('The minutes are brought in whenever you open Apogee.')),
                  (LucideIcons.hand, tr('A limit here shows how much of today is left. Apogee does not close apps.')),
                  (LucideIcons.laptop, tr('Which apps are in a group stays on this phone. Mission Control only gets the minutes.')),
                ]
              : mode == ScreenMode.manual
              ? [
                  (
                    LucideIcons.pencil,
                    tr(
                      'This version cannot measure by itself. Copy the minutes once a day from iOS Settings, Screen Time, See All App Activity.',
                    ),
                  ),
                  (LucideIcons.eye, tr('Seven days show what is normal for you. After that Apogee proposes small steps down.')),
                ]
              : [
                  (LucideIcons.eyeOff, tr('iOS never tells Apogee which apps you chose. It only sees the name you give the group.')),
                  (
                    LucideIcons.gauge,
                    tr(
                      'Minutes marked with ≈ are estimates in steps of five minutes. The exact panel is drawn by iOS and cannot be stored or sent.',
                    ),
                  ),
                  (
                    LucideIcons.shield,
                    tr('Every block has a fixed end, even if you never open Apogee again. You can remove all of them with one tap.'),
                  ),
                  (LucideIcons.laptop, tr('Mission Control only gets the estimates.')),
                ])
        Padding(
          padding: const EdgeInsets.only(bottom: Space.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: context.c.calmText),
              const SizedBox(width: Space.md),
              Expanded(child: Text(text, style: context.t.body)),
            ],
          ),
        ),
    ],
  ),
);

class _Permission extends ConsumerWidget {
  const _Permission({required this.android});
  final bool android;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: Space.lg),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(android ? tr('Let Android do the counting') : tr('Let iOS do the counting'), style: context.t.section),
          const SizedBox(height: Space.sm),
          Text(
            android
                ? tr(
                    'Android already knows how long each app is open. With usage access, Apogee reads it for the apps you choose. It stays on this phone, and you can take the access back at any time.',
                  )
                : tr(
                    'With Screen Time, iOS counts the minutes and closes the apps you choose when your limit is reached. Apogee never learns which apps they are. You can take the permission back in iOS Settings at any time.',
                  ),
            style: context.t.secondary,
          ),
          const SizedBox(height: Space.lg),
          AppButton(
            android ? tr('Allow usage access') : tr('Turn on Screen Time'),
            onTap: () async {
              final e = await ref.read(screenServiceProvider).request();
              if (e == null) {
                toast(android ? tr('Usage access is on') : tr('Screen Time is on'));
              } else if (e != 'canceled') {
                toastError(switch (e) {
                  'passcode' => tr('Set a passcode on this iPhone first. iOS asks for it.'),
                  'restricted' => tr('This Apple Account does not allow it, for example because of Family Sharing.'),
                  'conflict' => tr('Another app already controls Screen Time on this iPhone.'),
                  'network' => tr('iOS needs an internet connection for this one step.'),
                  _ => tr('iOS did not turn Screen Time on. You can still log minutes by hand.'),
                });
              }
            },
          ),
          const SizedBox(height: Space.xs),
          Text(
            android
                ? tr('Android opens its settings. Switch on Apogee there. Without it, you can enter minutes by hand.')
                : tr('Without it, you can enter minutes by hand.'),
            style: context.t.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

/// A duration inside a sentence stays on one line.
String _tight(num min) => durationText(min).replaceAll(' ', '\u00a0');

class GroupCard extends ConsumerWidget {
  const GroupCard(this.g, {super.key, required this.manual});
  final GroupUse g;
  final bool manual;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final x = g.group, c = context.c, t = context.t, today = ref.watch(todayProvider), limit = x.limitMin, used = g.used;
    final step = ref.watch(settingsProvider).map('limitSteps')[x.id] as String?;
    final next = ScreenTimeEngine.proposal(
      baseline: x.baselineMin,
      limit: limit,
      goal: x.goalMin,
      daysSinceStep: step == null ? null : Day.diff(step, today),
    );
    final over = limit != null && (used ?? 0) >= limit;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: areaColor(context, x.color), shape: BoxShape.circle),
              ),
              const SizedBox(width: Space.sm),
              Expanded(child: Text(x.name, style: t.section)),
              AppIconButton(LucideIcons.slidersHorizontal, label: tr('Edit {name}', {'name': x.name}), onTap: () => editGroup(context, x)),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: Space.sm,
            children: [
              if (used == null)
                Text(manual ? tr('Today is not entered yet') : tr('Nothing yet today'), style: t.bodyStrong.copyWith(color: c.textMuted))
              else
                AnimatedNumber(used, format: (v) => '≈ ${durationText(v.round())}', style: t.number(28)),
              if (limit != null)
                Text(
                  used == null
                      ? tr('Your limit: {time} a day', {'time': durationText(limit)})
                      : tr('of {time}', {'time': durationText(limit)}),
                  style: t.secondary,
                ),
            ],
          ),
          const SizedBox(height: Space.md),
          if (limit != null) ...[
            ProgressLine(value: (used ?? 0) / limit, color: over ? c.warning : c.calm, label: x.name),
            if (over)
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Text(tr('Today\'s time is used. Tomorrow starts fresh.'), style: t.secondary),
              ),
          ] else if (g.observing) ...[
            ProgressLine(value: Day.diff(x.baselineStart, today) / ScreenTimeEngine.baselineDays, color: c.calm, label: tr('First week')),
            const SizedBox(height: Space.sm),
            Text(
              tr('Day {n} of 7. Apogee is getting to know your normal week.', {
                'n': (Day.diff(x.baselineStart, today) + 1).clamp(1, ScreenTimeEngine.baselineDays),
              }),
              style: t.secondary,
            ),
          ],
          // First today's number, then the question about the next week.
          if (next != null && (limit == null || !manual || used != null)) ...[
            const SizedBox(height: Space.md),
            Container(
              padding: const EdgeInsets.all(Space.md),
              decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: BorderRadius.circular(Radii.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    limit == null
                        ? tr('Your normal is ≈ {a} a day. A gentle first step is {b}.', {
                            'a': _tight(x.baselineMin!.round()),
                            'b': _tight(next),
                          })
                        : tr('A week with a limit of {a} went by. Ready for a little less?', {'a': _tight(limit), 'b': _tight(next)}),
                    style: t.body,
                  ),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.sm,
                    children: [
                      AppButton(
                        limit == null
                            ? tr('Set the limit to {time}', {'time': durationText(next)})
                            : tr('Lower it to {time}', {'time': durationText(next)}),
                        compact: true,
                        kind: manual ? ButtonKind.tonal : ButtonKind.primary,
                        onTap: () => ref.act('screen.group', {'id': x.id, 'limitMin': next}),
                      ),
                      if (limit != null)
                        AppButton(
                          tr('Keep {time}', {'time': durationText(limit)}),
                          compact: true,
                          kind: ButtonKind.ghost,
                          onTap: () => ref.act('screen.group', {'id': x.id, 'limitMin': limit}, true),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (manual) ...[
            const SizedBox(height: Space.md),
            AppButton(tr('Enter minutes'), icon: LucideIcons.pencil, compact: true, onTap: () => enterMinutes(context, x, today)),
          ] else if (!x.hasSelection)
            Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: AppButton(tr('Choose apps'), kind: ButtonKind.tonal, compact: true, onTap: () => chooseApps(context, ref, x.id)),
            ),
        ],
      ),
    );
  }
}

Future<void> chooseApps(BuildContext context, WidgetRef ref, String id) => _choose(context, ref.app, ref.read(screenServiceProvider), id);

Future<void> _choose(BuildContext context, AppCommands app, ScreenService service, String id) async {
  if (service.provider case final AndroidScreenTime android) {
    final now = (await android.chosen())[id]?.apps ?? const {};
    if (!context.mounted) return;
    final apps = await showAppSheet<Set<String>>(context, title: tr('Choose apps'), builder: (_) => _AppList(android.apps(), now));
    if (apps != null) await service.choose(id, apps);
    return;
  }
  final n = await service.provider.pick(id);
  if (n == null) return;
  await act(app, 'screen.group', {'id': id, 'hasSelection': n > 0}, true);
  await service.sync();
}

/// The apps of this phone, the most used first.
class _AppList extends StatefulWidget {
  const _AppList(this.apps, this.chosen);
  final Future<List<PhoneApp>> apps;
  final Set<String> chosen;
  @override
  State<_AppList> createState() => _AppListState();
}

class _AppListState extends State<_AppList> {
  final search = TextEditingController();
  late final chosen = {...widget.chosen};

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), wanted = search.text.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(controller: search, hint: tr('Search'), onChanged: (_) => setState(() {})),
        const SizedBox(height: Space.sm),
        SizedBox(
          // What is left above the keyboard.
          height: ((media.size.height - media.viewInsets.bottom) * 0.5).clamp(160, 520),
          child: FutureBuilder(
            future: widget.apps,
            builder: (context, all) {
              if (all.data == null) return const Skeleton(height: 160);
              final shown = [
                for (final a in all.data!)
                  if (a.name.toLowerCase().contains(wanted)) a,
              ];
              if (shown.isEmpty) return Center(child: Text(tr('No app with this name'), style: context.t.secondary));
              return ListView.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final a = shown[i], on = chosen.contains(a.id);
                  return Semantics(
                    container: true,
                    excludeSemantics: true,
                    checked: on,
                    enabled: true,
                    label: a.name,
                    onTap: () => _flip(a.id),
                    child: ListRow(
                      leading: Padding(
                        padding: const EdgeInsetsDirectional.only(end: Space.md),
                        child: Image.memory(a.icon, width: 36, height: 36, gaplessPlayback: true),
                      ),
                      title: a.name,
                      trailing: CheckCircle(done: on, square: true, label: a.name, onTap: () => _flip(a.id)),
                      onTap: () => _flip(a.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: Space.md),
        AppButton(
          chosen.isEmpty ? tr('Done') : tr('Use {n, plural, one{# app} other{# apps}}', {'n': chosen.length}),
          onTap: () => Navigator.of(context).pop(chosen),
        ),
      ],
    );
  }

  void _flip(String id) => setState(() => chosen.contains(id) ? chosen.remove(id) : chosen.add(id));
}

/// Starts on yesterday: only a finished day has its real number.
Future<void> enterMinutes(BuildContext context, ScreenGroup g, String today) {
  var day = Day.add(today, -1);
  num v = g.limitMin ?? g.baselineMin?.round() ?? 60;
  v = (v / 5).round() * 5;
  return showAppSheet<void>(
    context,
    title: g.name,
    builder: (_) => Consumer(
      builder: (context, ref, _) => StatefulBuilder(
        builder: (context, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedTabs<String>(
              options: {Day.add(today, -1): tr('Yesterday'), today: tr('Today')},
              value: day,
              onChanged: (d) => set(() => day = d),
            ),
            const SizedBox(height: Space.lg),
            NumberStepper(
              value: v,
              min: 0,
              max: 1440,
              step: 5,
              format: durationText,
              label: tr('Time that day'),
              onChanged: (x) => set(() => v = x),
            ),
            const SizedBox(height: Space.md),
            Text(tr('You find it in iOS Settings under Screen Time, See All App Activity.'), style: context.t.secondary),
            const SizedBox(height: Space.lg),
            AppButton(
              tr('Save'),
              onTap: () async {
                final nav = Navigator.of(context);
                if (await ref.act('screen.manual', {'groupId': g.id, 'day': day, 'minutes': v.round()}) != null) nav.pop();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> editGroup(BuildContext context, ScreenGroup? g) =>
    showAppSheet<void>(context, title: g == null ? tr('New group') : tr('Edit group'), builder: (_) => _GroupForm(g));

class _GroupForm extends ConsumerStatefulWidget {
  const _GroupForm(this.g);
  final ScreenGroup? g;
  @override
  ConsumerState<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends ConsumerState<_GroupForm> {
  late final name = TextEditingController(text: widget.g?.name);
  late num goal = widget.g?.goalMin ?? 30, limit = widget.g?.limitMin ?? 60;
  late bool shield = widget.g?.shieldOn ?? true, limited = widget.g?.limitMin != null;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final nav = Navigator.of(context), g = widget.g, app = ref.app, service = ref.read(screenServiceProvider);
    final measuring = ref.read(screenStatusProvider).measuring;
    final r = await ref.act('screen.group', {
      'id': ?g?.id,
      'name': name.text.trim(),
      'goalMin': goal.round(),
      'shieldOn': shield,
      if (g?.baselineMin != null && (limited ? limit.round() : null) != g!.limitMin) 'limitMin': limited ? limit.round() : null,
    });
    if (r == null) return;
    nav.pop();
    if (g == null && measuring) {
      if (nav.mounted) await _choose(nav.context, app, service, (r.value! as Map)['id']! as String);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g, status = ref.watch(screenStatusProvider), measuring = status.measuring;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: name,
          label: tr('Name'),
          hint: tr('Short videos'),
          maxLength: 60,
          autofocus: g == null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Space.lg),
        _Labeled(
          tr('Where you want to end up, per day'),
          NumberStepper(
            value: goal,
            min: 0,
            max: 240,
            step: 5,
            format: durationText,
            label: tr('Where you want to end up, per day'),
            onChanged: (v) => setState(() => goal = v),
          ),
        ),
        if (g?.baselineMin != null) ...[
          const SizedBox(height: Space.md),
          SwitchRow(title: tr('Daily limit'), value: limited, onChanged: (v) => setState(() => limited = v)),
          Reveal(
            visible: limited,
            child: _Labeled(
              tr('Limit per day'),
              NumberStepper(
                value: limit,
                min: 5,
                max: 600,
                step: 5,
                format: durationText,
                label: tr('Limit per day'),
                onChanged: (v) => setState(() => limit = v),
              ),
            ),
          ),
        ],
        if (measuring) ...[
          const SizedBox(height: Space.md),
          if (status.closes)
            SwitchRow(
              title: tr('Close the apps at the limit'),
              detail: tr('You can still open them for a few minutes, three times a day.'),
              value: shield,
              onChanged: (v) => setState(() => shield = v),
            ),
          if (g != null)
            AppButton(tr('Change apps'), kind: ButtonKind.tonal, icon: LucideIcons.layoutGrid, onTap: () => chooseApps(context, ref, g.id)),
        ],
        const SizedBox(height: Space.lg),
        Anchor(
          'limit.save',
          child: AppButton(
            g == null && measuring ? tr('Continue to choosing apps') : tr('Save'),
            onTap: name.text.trim().isEmpty ? null : save,
          ),
        ),
        if (g != null) ...[
          const SizedBox(height: Space.sm),
          AppButton(
            tr('Remove group'),
            kind: ButtonKind.ghost,
            onTap: () async {
              final nav = Navigator.of(context), p = ref.read(screenServiceProvider).provider;
              if (await ref.act('screen.removeGroup', {'id': g.id}) == null) return;
              await p.drop(g.id);
              nav.pop();
            },
          ),
        ],
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ExcludeSemantics(child: Text(label, style: context.t.bodyStrong)),
      ),
      const SizedBox(width: Space.md),
      child,
    ],
  );
}

/// Minutes won back, turned into something one can picture.
class ReclaimedCard extends ConsumerWidget {
  const ReclaimedCard(this.byDay, {super.key});
  final Map<String, double> byDay;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = Day.weekStart(ref.watch(todayProvider));
    final min = byDay.entries.where((e) => e.key.compareTo(week) >= 0).fold<double>(0, (s, e) => s + e.value);
    final pace = ReadingStats.pagesPerHour(
      ref.watch(booksProvider).value ?? const [],
      ref.watch(readingSessionsProvider).value ?? const [],
    );
    final pages = pace == null ? 0 : (min / 60 * pace / 5).round() * 5;
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: AppCard(
        color: context.c.successSoft,
        borderColor: context.c.successSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Won back this week'), style: context.t.label.copyWith(color: context.c.successText)),
            const SizedBox(height: Space.xs),
            AnimatedNumber(min, format: (v) => '≈ ${durationText(v.round())}', style: context.t.number(34)),
            const SizedBox(height: Space.xs),
            Text(switch (min) {
              < 10 => tr('Counted against your first week. It never goes below zero.'),
              _ when pages >= 5 => tr('Since Monday. Enough to read about {n} pages of your book.', {'n': pages}),
              _ => tr('Enough for {n, plural, one{# walk} other{# walks}} of twenty minutes.', {'n': (min / 20).floor().clamp(1, 99)}),
            }, style: context.t.body),
          ],
        ),
      ),
    );
  }
}

/// Drawn by the report extension. The numbers never reach the app.
class _Exact extends ConsumerWidget {
  const _Exact();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(screenProvider).value ?? const <GroupUse>[], clock = ref.app.clock, today = ref.watch(todayProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('Exact, shown by iOS')),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Space.md),
          child: SizedBox(
            height: 24 + 34.0 * groups.length,
            child: UiKitView(
              key: ValueKey('$today$dark${groups.length}'),
              viewType: 'apogee/exact',
              creationParams: {'from': clock.startOf(today), 'to': clock.startOf(Day.add(today, 1)), 'dark': dark},
              creationParamsCodec: const StandardMessageCodec(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Blocks extends ConsumerWidget {
  const _Blocks();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), custom = [for (final b in s['blockCustom']! as List) ?BlockPeriod.parse(b)];
    final notes = s.flag('notifyOn');
    Future<void> store(List<BlockPeriod> l) => ref.set('blockCustom', [for (final b in l) b.toJson()]);
    final any = s.flag('blockWindDown') || s.flag('blockMorning') || s.flag('blockFocus') || custom.isNotEmpty;
    final shields = (ref.watch(screenProvider).value ?? const <GroupUse>[]).any((g) => g.group.shieldOn && g.group.limitMin != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          tr('Closed times'),
          action: custom.length < ShieldPlanner.maxCustom ? tr('Add') : null,
          onAction: () => _editPeriod(context, null, custom, store),
        ),
        RowGroup(
          children: [
            SwitchRow(
              icon: LucideIcons.moon,
              title: tr('Wind-down and night'),
              detail: tr('From your wind-down until you wake up'),
              value: s.flag('blockWindDown'),
              onChanged: (v) => ref.set('blockWindDown', v),
            ),
            SwitchRow(
              icon: LucideIcons.sunrise,
              title: tr('First 30 minutes of the day'),
              value: s.flag('blockMorning'),
              onChanged: (v) => ref.set('blockMorning', v),
            ),
            SwitchRow(
              icon: LucideIcons.timer,
              title: tr('Focus sessions'),
              detail: tr('Opens again when the session ends'),
              value: s.flag('blockFocus'),
              onChanged: (v) => ref.set('blockFocus', v),
            ),
            for (final b in custom)
              ListRow(
                icon: LucideIcons.clock,
                title: b.title,
                detail: '${span(b.startMin, b.endMin)} · ${b.days.length == 7 ? tr('Every day') : b.days.map(weekdayName).join(', ')}',
                chevron: true,
                onTap: () => _editPeriod(context, b, custom, store),
              ),
          ],
        ),
        if (!notes) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('With reminders on, you hear from iOS at 50% and 80% of a limit.'),
            icon: LucideIcons.bell,
            action: tr('Turn on'),
            onAction: () => ensureNotifications(context, ref, why: tr('A short note at 50% and 80% of a limit helps you stop in time.')),
          ),
        ],
        if (any || shields) ...[
          const SizedBox(height: Space.lg),
          AppButton(
            tr('Remove all blocks now'),
            kind: ButtonKind.ghost,
            icon: LucideIcons.lockOpen,
            onTap: () async {
              await ref.read(screenServiceProvider).removeAllBlocks();
              toast(tr('Everything is open. Measuring goes on.'));
            },
          ),
        ],
      ],
    );
  }
}

Future<void> _editPeriod(BuildContext context, BlockPeriod? b, List<BlockPeriod> all, Future<void> Function(List<BlockPeriod>) store) {
  final title = TextEditingController(text: b?.title);
  var start = b?.startMin ?? 720, end = b?.endMin ?? 780, days = b?.days ?? const [1, 2, 3, 4, 5, 6, 7];
  return showAppSheet<void>(
    context,
    title: b == null ? tr('New closed time') : tr('Edit closed time'),
    builder: (_) => StatefulBuilder(
      builder: (context, set) {
        final ok = title.text.trim().isNotEmpty && days.isNotEmpty && (end - start) % 1440 >= ShieldPlanner.minPeriod;
        ListRow time(String label, int v, void Function(int) use) => ListRow(
          title: label,
          trailing: Text(hhmm(v), style: context.t.bodyStrong),
          onTap: () async {
            final x = await pickTime(context, title: label, initial: v);
            if (x != null) set(() => use(x));
          },
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(controller: title, label: tr('Name'), hint: tr('Lunch'), maxLength: 40, onChanged: (_) => set(() {})),
            const SizedBox(height: Space.md),
            RowGroup(children: [time(tr('From'), start, (v) => start = v), time(tr('Until'), end, (v) => end = v)]),
            const SizedBox(height: Space.md),
            WeekdayPicker(value: days, onChanged: (v) => set(() => days = v)),
            const SizedBox(height: Space.sm),
            Text(tr('At least 15 minutes. It may run past midnight.'), style: context.t.secondary),
            const SizedBox(height: Space.lg),
            AppButton(
              tr('Save'),
              onTap: !ok
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final n = BlockPeriod(
                        b?.id ?? 'custom${DateTime.now().millisecondsSinceEpoch}',
                        title.text.trim(),
                        start,
                        end,
                        [...days]..sort(),
                      );
                      await store([for (final x in all) x.id == n.id ? n : x, if (b == null) n]);
                      nav.pop();
                    },
            ),
            if (b != null) const SizedBox(height: Space.sm),
            if (b != null)
              AppButton(
                tr('Remove'),
                kind: ButtonKind.ghost,
                onTap: () async {
                  final nav = Navigator.of(context);
                  await store([
                    for (final x in all)
                      if (x.id != b.id) x,
                  ]);
                  nav.pop();
                },
              ),
          ],
        );
      },
    ),
  );
}

/// Debug builds in the simulator only: pretends that iOS reported a threshold.
class _Simulate extends ConsumerWidget {
  const _Simulate(this.groups);
  final List<GroupUse> groups;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionHeader('Simulator'),
      Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final g in groups)
            AppButton(
              '${g.group.name}: +5',
              compact: true,
              kind: ButtonKind.tonal,
              onTap: () async {
                final s = ref.read(screenServiceProvider), next = (g.used ?? 0) + 5;
                (s.provider as FakeScreenTime).use(g.group.id, next, ref.app.clock.now(), fresh: true);
                await s.collect();
              },
            ),
          AppButton(
            'Shield button',
            compact: true,
            kind: ButtonKind.tonal,
            onTap: () {
              (ref.read(screenServiceProvider).provider as FakeScreenTime).pending = groups.first.group.id;
              ref.read(screenServiceProvider).resumed();
            },
          ),
          AppButton('iOS Settings', compact: true, kind: ButtonKind.ghost, onTap: Device.openSettings),
        ],
      ),
    ],
  );
}
