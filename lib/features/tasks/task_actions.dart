import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../focus/start.dart';
import '../today/ready.dart' show frogIcon, isFrog;
import 'pickers.dart';
import 'stuck.dart';

Future<void> showReschedule(BuildContext context, WidgetRef ref, Task t) async {
  final app = ref.app;
  final day = await pickDay(context, title: tr('When?'), today: ref.read(todayProvider), value: t.scheduledDay);
  if (day == null) return;
  await act(app, 'task.schedule', {'id': t.id, 'day': day.value, 'keepTime': t.scheduledMin != null && day.value != null});
}

Future<void> showTaskMenu(BuildContext context, WidgetRef ref, Task t) {
  final app = ref.app, today = ref.read(todayProvider);
  final focus = ref.read(prioritiesProvider).value ?? const <Task>[];
  final isFocus = focus.any((x) => x.id == t.id);
  final open = t.status != TaskStatus.done && t.status != TaskStatus.dropped;
  return showAppSheet<void>(
    context,
    title: t.title,
    builder: (sheet) {
      Widget row(IconData i, String label, VoidCallback f, {bool danger = false}) => ListRow(
        icon: i,
        title: label,
        danger: danger,
        onTap: () {
          Navigator.pop(sheet);
          f();
        },
      );
      return RowGroup(
        children: [
          if (open)
            row(
              LucideIcons.play,
              tr('Start, {time}', {'time': durationText(focusLength(ref, t))}),
              () => startFocusOn(context, ref, task: t),
            ),
          if (open) row(LucideIcons.feather, tr('Just 5 minutes'), () => startFocusOn(context, ref, task: t, min: smallStart)),
          if (open) row(LucideIcons.lifeBuoy, tr('I\'m stuck'), () => showStuck(context, ref, t)),
          if (open)
            row(
              LucideIcons.star,
              isFocus ? tr('Remove from priorities') : tr('Make a priority today'),
              () => act(app, 'task.focus', {
                'ids': [
                  for (final x in focus)
                    if (x.id != t.id) x.id,
                  if (!isFocus) t.id,
                ],
              }),
            ),
          if (open)
            row(
              frogIcon,
              isFrog(t, today) ? tr('Not the frog any more') : tr('Make it the frog today'),
              () => act(app, 'task.frog', {'id': t.id, 'on': !isFrog(t, today)}),
            ),
          if (open && t.scheduledDay != today)
            row(LucideIcons.sun, tr('Do it today'), () => act(app, 'task.schedule', {'id': t.id, 'day': today})),
          if (open)
            row(
              LucideIcons.arrowRight,
              tr('Tomorrow'),
              () => act(app, 'task.schedule', {'id': t.id, 'day': Day.add(today, 1), 'keepTime': t.scheduledMin != null}),
            ),
          if (open) row(LucideIcons.calendar, tr('Choose a day'), () => showReschedule(context, ref, t)),
          if (open && t.status != TaskStatus.someday)
            row(LucideIcons.cloud, tr('Someday'), () => act(app, 'task.status', {'id': t.id, 'status': 'someday'})),
          row(LucideIcons.copy, tr('Duplicate'), () => act(app, 'task.duplicate', {'id': t.id})),
          if (open) row(LucideIcons.wind, tr('Let it go'), () => act(app, 'task.drop', {'id': t.id})),
          row(LucideIcons.trash2, tr('Move to trash'), () => act(app, 'entity.delete', {'type': 'task', 'id': t.id}), danger: true),
        ],
      );
    },
  );
}
