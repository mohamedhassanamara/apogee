import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';

enum _Section { archived, trash }

typedef _Row = ({String type, String id, String title, IconData icon, int? at});

final _archivedProvider = FutureProvider.autoDispose((ref) async {
  final goals = await ref.listOf<Goal>('goal', where: "status IN ('done','dropped')", order: 'updated_at DESC');
  return (
    habits: await ref.listOf<Habit>('habit', where: 'archived_at IS NOT NULL', order: 'archived_at DESC'),
    goals: goals,
    projects: await ref.listOf<Project>('project', where: "status = 'done'", order: 'updated_at DESC'),
  );
});

final _trashProvider = FutureProvider.autoDispose((ref) async {
  const kinds = {
    'task': LucideIcons.listTodo,
    'habit': LucideIcons.repeat,
    'goal': LucideIcons.flag,
    'project': LucideIcons.folder,
    'routine': LucideIcons.listChecks,
    'book': LucideIcons.bookOpen,
    'timeBlock': LucideIcons.calendar,
    'area': LucideIcons.circle,
  };
  ref.watchTypes(kinds.keys);
  final store = ref.watch(appProvider).store, out = <_Row>[];
  for (final k in kinds.entries) {
    for (final e in await store.listByType(k.key, deleted: true, where: 'deleted_at IS NOT NULL')) {
      final j = e.toJson();
      out.add((type: k.key, id: e.id, title: (j['title'] ?? j['name'] ?? '') as String, icon: k.value, at: e.deletedAt));
    }
  }
  return out..sort((a, b) => b.at!.compareTo(a.at!));
});

/// Nothing disappears at once: finished and paused things wait here, deleted ones for 30 days.
class ArchivePage extends ConsumerStatefulWidget {
  const ArchivePage({super.key});
  @override
  ConsumerState<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends ConsumerState<ArchivePage> {
  var section = _Section.archived;

  Widget _card(_Row r, String? detail, String action, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: AppCard(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
      child: ListRow(
        icon: r.icon,
        title: r.title,
        detail: detail,
        trailing: AppButton(action, kind: ButtonKind.ghost, compact: true, onTap: onTap),
      ),
    ),
  );

  List<Widget> _list(List<_Row> rows, String? Function(_Row) detail, String action, void Function(_Row) onTap) => [
    AnimatedItems(items: rows, idOf: (r) => r.id, builder: (_, r, _) => _card(r, detail(r), action, () => onTap(r))),
  ];

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(_archivedProvider).value, trash = ref.watch(_trashProvider).value;
    final today = ref.watch(todayProvider), clock = ref.app.clock;
    final empty = section == _Section.trash
        ? trash != null && trash.isEmpty
        : a != null && a.habits.isEmpty && a.goals.isEmpty && a.projects.isEmpty;
    return AppPage(
      title: tr('Archive'),
      children: [
        SegmentedTabs<_Section>(
          options: {_Section.archived: tr('Archived'), _Section.trash: tr('Trash')},
          value: section,
          onChanged: (v) => setState(() => section = v),
        ),
        const SizedBox(height: Space.lg),
        if (empty)
          section == _Section.trash
              ? EmptyState(icon: LucideIcons.trash2, title: tr('The trash is empty'), body: tr('Deleted things wait here for 30 days.'))
              : EmptyState(
                  icon: LucideIcons.archive,
                  title: tr('Nothing archived yet'),
                  body: tr('Habits you put aside and goals you reached rest here, with their history.'),
                )
        else if (section == _Section.trash)
          ..._list(
            trash ?? const [],
            (r) => tr('Deleted: {day}', {'day': dayName(clock.dayOf(r.at!), today)}),
            tr('Restore'),
            (r) => ref.act('entity.restore', {'type': r.type, 'id': r.id}),
          )
        else ...[
          if (a?.habits.isNotEmpty ?? false) ...[
            SectionHeader(tr('Habits'), top: 0),
            ..._list(
              [for (final h in a!.habits) (type: 'habit', id: h.id, title: h.title, icon: iconOf(h.icon), at: null)],
              (_) => null,
              tr('Bring back'),
              (r) => ref.act('habit.archive', {'id': r.id, 'on': false}),
            ),
          ],
          if (a?.goals.isNotEmpty ?? false) ...[
            SectionHeader(tr('Goals')),
            ..._list(
              [for (final g in a!.goals) (type: g.status.name, id: g.id, title: g.title, icon: LucideIcons.flag, at: null)],
              (r) => r.type == 'done' ? tr('Reached') : tr('Let go'),
              tr('Reopen'),
              (r) => ref.act('goal.status', {'id': r.id, 'status': 'active'}),
            ),
          ],
          if (a?.projects.isNotEmpty ?? false) ...[
            SectionHeader(tr('Projects')),
            ..._list(
              [for (final p in a!.projects) (type: 'project', id: p.id, title: p.title, icon: LucideIcons.folder, at: null)],
              (_) => tr('Finished'),
              tr('Reopen'),
              (r) => ref.act('entity.update', {
                'type': 'project',
                'id': r.id,
                'patch': {'status': 'active'},
              }),
            ),
          ],
        ],
      ],
    );
  }
}
