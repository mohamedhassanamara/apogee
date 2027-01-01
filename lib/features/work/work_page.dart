import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../routines/routine_pages.dart';
import '../tasks/pickers.dart';

int workMinutes(WorkSession s, int now) => ((s.endedAt ?? now) - s.startedAt) ~/ 60000;

class WorkPage extends ConsumerStatefulWidget {
  const WorkPage({super.key});
  @override
  ConsumerState<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends ConsumerState<WorkPage> {
  var kind = WorkKind.deep;
  String? project;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<String?> pickProject(BuildContext context) async {
    final list = (ref.read(projectsProvider).value ?? const <Project>[]).where((p) => p.status == ProjectStatus.active);
    final v = await pickOne<String>(
      context,
      title: tr('Project'),
      none: tr('No project'),
      options: [for (final p in list) (p.id, p.title, LucideIcons.folder, areaColor(context, p.color))],
    );
    return v == null ? project : v.value;
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(workSessionsProvider).value;
    if (list == null) return AppPage(title: tr('Work'), children: const [Skeleton(height: 180)]);
    final now = ref.app.clock.now(),
        today = ref.watch(todayProvider),
        projects = ref.watch(projectMapProvider),
        s = ref.watch(settingsProvider);
    final running = list.where((w) => w.endedAt == null).firstOrNull, week = Day.weekStart(today);
    final thisWeek = list.where((w) => w.logicalDay.compareTo(week) >= 0);
    int sum(Iterable<WorkSession> l) => l.fold(0, (a, w) => a + workMinutes(w, now));
    final deep = sum(thisWeek.where((w) => w.kind == WorkKind.deep)), shallow = sum(thisWeek.where((w) => w.kind == WorkKind.shallow));
    final planned = s.ints('workDays').length * (s.integer('workEnd') - s.integer('workStart')).clamp(0, 1440);
    final windDown = ref.watch(dayTimesProvider).bed - (ref.watch(sleepPlanProvider).value?.windDownMin ?? 45);
    final late = running != null && ref.watch(minuteProvider) >= windDown;
    final shutdown = ref.watch(routinesProvider).value?.where((r) => r.kind == RoutineKind.workShutdown && r.enabled).firstOrNull;
    final sec = running == null ? 0 : (now - running.startedAt) ~/ 1000;
    String two(int v) => v.toString().padLeft(2, '0');
    return AppPage(
      title: tr('Work'),
      actions: [AppIconButton(LucideIcons.plus, label: tr('Add past work'), onTap: () => _past(context))],
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (running != null) ...[
                Text(running.kind == WorkKind.deep ? tr('Deep work') : tr('Shallow work'), style: context.t.label),
                Text('${two(sec ~/ 3600)}:${two(sec % 3600 ~/ 60)}:${two(sec % 60)}', style: context.t.number(46)),
                Text(projects[running.projectId]?.title ?? tr('No project'), style: context.t.secondary),
                const SizedBox(height: Space.lg),
                Anchor(
                  'work.stop',
                  child: AppButton(tr('Stop'), icon: LucideIcons.square, onTap: () => ref.act('work.stop')),
                ),
              ] else ...[
                SegmentedTabs<WorkKind>(
                  options: {WorkKind.deep: tr('Deep'), WorkKind.shallow: tr('Shallow')},
                  value: kind,
                  onChanged: (v) => setState(() => kind = v),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  kind == WorkKind.deep ? tr('One demanding thing, without interruptions.') : tr('Mail, calls, small things.'),
                  style: context.t.caption,
                ),
                const SizedBox(height: Space.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppChip(
                    projects[project]?.title ?? tr('Choose a project'),
                    icon: LucideIcons.folder,
                    onTap: () async {
                      final p = await pickProject(context);
                      if (mounted) setState(() => project = p);
                    },
                  ),
                ),
                const SizedBox(height: Space.lg),
                Anchor(
                  'work.start',
                  child: AppButton(
                    tr('Start working'),
                    icon: LucideIcons.play,
                    onTap: () => ref.act('work.start', {'kind': kind.name, 'projectId': ?project}, true),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (late) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('Your wind-down began at {time}. Work now costs sleep later.', {'time': hhmm(windDown % 1440)}),
            icon: LucideIcons.moon,
            tone: NoticeTone.warning,
          ),
        ],
        SectionHeader(tr('This week')),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('{a} of {b} planned hours', {'a': durationText(deep + shallow), 'b': durationText(planned)}),
                style: context.t.section,
              ),
              const SizedBox(height: Space.md),
              ProgressLine(value: planned == 0 ? 0 : (deep + shallow) / planned, label: tr('Weekly hours')),
              const SizedBox(height: Space.md),
              Text(tr('{a} deep, {b} shallow', {'a': durationText(deep), 'b': durationText(shallow)}), style: context.t.secondary),
              if (planned > 0 && deep + shallow > planned) ...[
                const SizedBox(height: Space.sm),
                Text(tr('More than you planned. Is something able to wait?'), style: context.t.caption),
              ],
              const SizedBox(height: Space.lg),
              BarChart(
                height: 90,
                color: context.c.calm,
                format: (v) => durationText(v.round()),
                data: [
                  for (final d in Day.range(week, Day.add(week, 6)))
                    BarDatum(weekdayLetter(Day.weekday(d)), sum(list.where((w) => w.logicalDay == d)).toDouble(), highlight: d == today),
                ],
              ),
            ],
          ),
        ),
        SectionHeader(tr('Shutdown')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.power,
              title: shutdown?.title ?? tr('Set up a shutdown routine'),
              detail: shutdown == null ? tr('A few steps that close the work day, so your evening is yours') : tr('Close the work day'),
              chevron: true,
              onTap: () => shutdown == null
                  ? context.push('/routine-edit?template=shutdown')
                  : startRoutine(context, ref, shutdown.id, RunVersion.full),
            ),
            ListRow(
              icon: LucideIcons.moon,
              title: tr('Evening landing'),
              detail: tr('Clear what is left and choose tomorrow\'s frog'),
              chevron: true,
              onTap: () => context.push('/landing'),
            ),
          ],
        ),
        if (list.any((w) => w.endedAt != null)) ...[
          SectionHeader(tr('Recent')),
          RowGroup(
            children: [
              for (final w in list.where((w) => w.endedAt != null).take(20))
                ListRow(
                  icon: w.kind == WorkKind.deep ? LucideIcons.brain : LucideIcons.mail,
                  title: projects[w.projectId]?.title ?? (w.kind == WorkKind.deep ? tr('Deep work') : tr('Shallow work')),
                  detail:
                      '${dayName(w.logicalDay, today)}  ·  ${span(ref.app.clock.minuteOf(w.startedAt), ref.app.clock.minuteOf(w.endedAt!))}  ·  ${durationText(workMinutes(w, now))}',
                  trailing: AppIconButton(
                    LucideIcons.trash2,
                    size: 18,
                    label: tr('Delete this session'),
                    onTap: () => ref.act('entity.delete', {'type': 'workSession', 'id': w.id}),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _past(BuildContext context) {
    final app = ref.app, m = app.clock.nowMin;
    var from = (m - 60).clamp(0, 1439), to = m, k = kind, p = project;
    return showAppSheet<void>(
      context,
      title: tr('Add past work'),
      builder: (sheet) => StatefulBuilder(
        builder: (context, set) {
          Widget time(String t, int v, ValueChanged<int> f) => ListRow(
            title: t,
            trailing: Text(hhmm(v), style: context.t.number(18)),
            onTap: () async {
              final r = await pickTime(context, title: t, initial: v);
              if (r != null) set(() => f(r));
            },
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedTabs<WorkKind>(
                options: {WorkKind.deep: tr('Deep'), WorkKind.shallow: tr('Shallow')},
                value: k,
                onChanged: (v) => set(() => k = v),
              ),
              const SizedBox(height: Space.lg),
              RowGroup(
                children: [
                  time(tr('Started'), from, (v) => from = v),
                  time(tr('Ended'), to, (v) => to = v),
                  ListRow(
                    title: ref.read(projectMapProvider)[p]?.title ?? tr('No project'),
                    icon: LucideIcons.folder,
                    chevron: true,
                    onTap: () async {
                      final v = await pickProject(context);
                      set(() => p = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: Space.xl),
              AppButton(
                tr('Save'),
                onTap: () async {
                  final c = app.clock, day = c.today;
                  final ok = await act(app, 'work.log', {
                    'startedAt': c.at(day, from),
                    'endedAt': c.at(day, to),
                    'kind': k.name,
                    'projectId': ?p,
                  });
                  if (ok != null && sheet.mounted) Navigator.pop(sheet);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
