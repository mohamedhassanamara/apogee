import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../platform/health.dart';

/// Turns the Health import on, with the reason before the iOS question.
class HealthRow extends ConsumerWidget {
  const HealthRow({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(practiceProvider)) return const SizedBox();
    final on = ref.watch(settingsProvider.select((s) => s.flag('healthOn')));
    return SwitchRow(
      icon: LucideIcons.heartPulse,
      title: tr('Import from Apple Health'),
      detail: on ? tr('Sleep, workouts and steps. Your own entries always win.') : tr('Sleep and workouts without typing'),
      value: on,
      onChanged: (v) async {
        final app = ref.app;
        if (!v) return ref.set('healthOn', false).ignore();
        if (!await HealthImport.available()) return toast(tr('Apple Health is not available on this device.'));
        if (!context.mounted) return;
        final yes = await confirm(
          context,
          title: tr('Read from Apple Health?'),
          body: tr('Apogee reads sleep, workouts and steps, and never writes. The data stays on this iPhone.'),
          action: tr('Continue'),
        );
        if (!yes || !await HealthImport.request()) return;
        await act(app, 'settings.set', {'key': 'healthOn', 'value': true}, true);
        await HealthImport.run(app);
        toast(tr('Import is on. If nothing appears, allow Apogee in the Health app under Sharing.'));
      },
    );
  }
}
