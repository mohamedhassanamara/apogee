import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/commands/import_commands.dart';
import '../../platform/files.dart';

final filesProvider = Provider((_) => FileGateway());

/// Asks for a file, confirms, and replaces everything. True when it was done.
Future<bool> restoreBackup(BuildContext context, WidgetRef ref) async {
  final app = ref.app, files = ref.read(filesProvider);
  final Object? backup;
  try {
    final text = await files.pickJson();
    if (text == null) return false;
    backup = jsonDecode(text);
  } on Object {
    toastError(tr('This file could not be read.'));
    return false;
  }
  if (backup is! Map || !context.mounted) {
    if (backup is! Map) toastError(tr('This is not an Apogee backup'));
    return false;
  }
  if (!await confirm(
    context,
    title: tr('Replace everything with this backup?'),
    body: tr('All data in Apogee on this iPhone is replaced. This cannot be undone.'),
    action: tr('Replace everything'),
    danger: true,
  )) {
    return false;
  }
  if (await act(app, 'data.import', {'backup': backup.cast<String, Object?>()}, true) == null) return false;
  // A backup always comes from somebody who has been through the welcome.
  await app.run('settings.set', {'key': 'onboarded', 'value': true});
  await app.run('day.roll');
  toast(tr('Backup restored'));
  return true;
}

class DataPage extends ConsumerStatefulWidget {
  const DataPage({super.key});
  @override
  ConsumerState<DataPage> createState() => _DataPageState();
}

class _DataPageState extends ConsumerState<DataPage> {
  bool busy = false;

  Future<void> _share(String name, Future<String> Function() make, {bool backup = false}) async {
    if (busy) return;
    setState(() => busy = true);
    final app = ref.app, files = ref.read(filesProvider), size = MediaQuery.sizeOf(context);
    try {
      final done = await files.share(name, await make(), from: Rect.fromLTWH(0, size.height / 2, size.width, 1));
      if (done && backup) await app.run('settings.set', {'key': 'lastExportAt', 'value': app.clock.now()});
    } on Object {
      toastError(tr('The file could not be shared.'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _wipe() async {
    final app = ref.app, server = ref.read(missionServerProvider), router = GoRouter.of(context);
    if (!await confirm(
      context,
      title: tr('Delete everything?'),
      body: tr(
        'Tasks, habits, notes, sleep, the station, alarms, reminders and app blocks are deleted from this iPhone. This cannot be undone.',
      ),
      action: tr('Delete everything'),
      danger: true,
    )) {
      return;
    }
    if (!mounted) return;
    if (!await confirm(
      context,
      title: tr('Are you sure?'),
      body: tr('Apogee keeps no copy anywhere. Only a backup you saved yourself can bring the data back.'),
      action: tr('Yes, delete everything'),
      danger: true,
    )) {
      return;
    }
    await server.forget();
    await wipeAll(app);
    router.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.app, day = ref.watch(todayProvider), last = ref.watch(settingsProvider)['lastExportAt'] as int?;
    return AppPage(
      title: tr('Privacy and data'),
      subtitle: tr('Everything lives on this iPhone. Apogee has no account, no cloud and no analytics.'),
      children: [
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.laptop,
              title: tr('What a laptop may see'),
              detail: tr('Notes and Health data stay here unless you allow them'),
              chevron: true,
              onTap: () => context.push('/mission'),
            ),
          ],
        ),
        SectionHeader(tr('Take your data with you')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.download,
              title: tr('Save a full backup'),
              detail: last == null
                  ? tr('One JSON file with everything, notes included')
                  : tr('Last saved: {day}', {'day': dayName(app.clock.dayOf(last), day)}),
              chevron: true,
              onTap: () => _share('apogee-backup-$day.json', () async => jsonEncode(await exportBackup(app)), backup: true),
            ),
            ListRow(
              icon: LucideIcons.listChecks,
              title: tr('Tasks as a table'),
              detail: tr('CSV for Numbers or Excel'),
              chevron: true,
              onTap: () => _share('apogee-tasks-$day.csv', () async => '\uFEFF${await tasksCsv(app)}'),
            ),
            ListRow(
              icon: LucideIcons.repeat,
              title: tr('Habits as a table'),
              detail: tr('CSV for Numbers or Excel'),
              chevron: true,
              onTap: () => _share('apogee-habits-$day.csv', () async => '\uFEFF${await habitsCsv(app)}'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Text(tr('A backup is a plain file that anybody can open. Keep it in a place you trust.'), style: context.t.caption),
        ),
        SectionHeader(tr('Start over')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.history,
              title: tr('Restore a backup'),
              detail: tr('Replaces everything on this iPhone'),
              chevron: true,
              onTap: () => restoreBackup(context, ref),
            ),
            ListRow(icon: LucideIcons.trash2, title: tr('Delete everything'), danger: true, onTap: _wipe),
          ],
        ),
      ],
    );
  }
}
