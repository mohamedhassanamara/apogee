import '../../core/ui.dart';
import '../../domain/time/day.dart';

/// Result of a picker that can also clear the value. A null result means the sheet was closed.
class Picked<T> {
  const Picked(this.value);
  final T? value;
}

Future<Picked<String>?> pickDay(
  BuildContext context, {
  required String title,
  required String today,
  String? value,
  bool clearable = true,
  bool past = false,
}) => showAppSheet<Picked<String>>(
  context,
  title: title,
  builder: (context) {
    final wd = Day.weekday(today);
    final quick = {
      tr('Today'): today,
      tr('Tomorrow'): Day.add(today, 1),
      if (wd < 6) tr('Saturday'): Day.add(today, 6 - wd),
      tr('Next Monday'): Day.add(today, 8 - wd),
      tr('In two weeks'): Day.add(today, 14),
    };
    final first = Day.parse(past ? Day.add(today, -365) : Day.min(value ?? today, today)), current = Day.parse(value ?? today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            if (!past)
              for (final e in quick.entries)
                AppChip(e.key, selected: e.value == value, onTap: () => Navigator.pop(context, Picked(e.value))),
            if (clearable && value != null)
              AppChip(tr('No day'), icon: LucideIcons.x, onTap: () => Navigator.pop(context, const Picked<String>(null))),
          ],
        ),
        CalendarDatePicker(
          initialDate: current,
          firstDate: DateTime(first.year, first.month, first.day),
          lastDate: past ? Day.parse(today) : DateTime(first.year + 6),
          onDateChanged: (d) => Navigator.pop(context, Picked(Day.ymd(d.year, d.month, d.day))),
        ),
      ],
    );
  },
);

Future<Picked<T>?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<(T, String, IconData?, Color?)> options,
  T? value,
  String? none,
}) => showAppSheet<Picked<T>>(
  context,
  title: title,
  builder: (context) => RowGroup(
    children: [
      if (none != null)
        ListRow(title: none, trailing: value == null ? const _Tick() : null, onTap: () => Navigator.pop(context, Picked<T>(null))),
      for (final (v, label, icon, color) in options)
        ListRow(
          title: label,
          icon: icon,
          iconColor: color,
          trailing: v == value ? const _Tick() : null,
          onTap: () => Navigator.pop(context, Picked<T>(v)),
        ),
    ],
  ),
);

class _Tick extends StatelessWidget {
  const _Tick();
  @override
  Widget build(BuildContext context) => Icon(LucideIcons.check, color: context.c.primaryText, size: 20);
}

const durations = [5, 10, 15, 25, 30, 45, 60, 90, 120, 180];

Future<Picked<int>?> pickDuration(BuildContext context, {int? value, String? title, bool clearable = true}) {
  var v = value ?? 30;
  return showAppSheet<Picked<int>>(
    context,
    title: title ?? tr('How long will it take?'),
    builder: (context) => StatefulBuilder(
      builder: (context, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final d in durations) AppChip(durationText(d), selected: d == v, onTap: () => Navigator.pop(context, Picked(d))),
              if (clearable && value != null)
                AppChip(tr('No estimate'), icon: LucideIcons.x, onTap: () => Navigator.pop(context, const Picked<int>(null))),
            ],
          ),
          const SizedBox(height: Space.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NumberStepper(
                value: v,
                step: 5,
                min: 5,
                max: 960,
                label: tr('Minutes'),
                format: durationText,
                onChanged: (n) => set(() => v = n.round()),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          AppButton(tr('Use {time}', {'time': durationText(v)}), expand: true, onTap: () => Navigator.pop(context, Picked(v))),
        ],
      ),
    ),
  );
}

Future<Picked<Map<String, Object?>>?> pickRecurrence(BuildContext context, {Map<String, Object?>? value, required String day}) {
  var days = [Day.weekday(day)];
  var interval = 3;
  return showAppSheet<Picked<Map<String, Object?>>>(
    context,
    title: tr('Repeat'),
    builder: (context) => StatefulBuilder(
      builder: (context, set) {
        void done(Map<String, Object?>? v) => Navigator.pop(context, Picked(v));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RowGroup(
              children: [
                if (value != null) ListRow(title: tr('Does not repeat'), onTap: () => done(null)),
                ListRow(title: tr('Every day'), onTap: () => done({'kind': 'daily'})),
                ListRow(
                  title: tr('Weekdays'),
                  onTap: () => done({
                    'kind': 'weekdays',
                    'days': [1, 2, 3, 4, 5],
                  }),
                ),
                ListRow(
                  title: tr('Every month on day {n}', {'n': Day.parse(day).day}),
                  onTap: () => done({'kind': 'monthly', 'monthDay': Day.parse(day).day}),
                ),
              ],
            ),
            SectionHeader(tr('On chosen days')),
            WeekdayPicker(value: days, onChanged: (v) => set(() => days = v)),
            const SizedBox(height: Space.md),
            AppButton(
              tr('Use these days'),
              kind: ButtonKind.tonal,
              onTap: days.isEmpty ? null : () => done({'kind': 'weekdays', 'days': days}),
            ),
            SectionHeader(tr('Every few days')),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NumberStepper(
                  value: interval,
                  min: 2,
                  max: 60,
                  label: tr('Days'),
                  format: (v) => tr('{n} days', {'n': v.round()}),
                  onChanged: (v) => set(() => interval = v.round()),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            AppButton(
              tr('Every {n} days', {'n': interval}),
              kind: ButtonKind.tonal,
              onTap: () => done({'kind': 'everyN', 'interval': interval}),
            ),
            const SizedBox(height: Space.sm),
            AppButton(
              tr('{n} days after it is done', {'n': interval}),
              kind: ButtonKind.tonal,
              onTap: () => done({'kind': 'afterDone', 'interval': interval}),
            ),
          ],
        );
      },
    ),
  );
}
