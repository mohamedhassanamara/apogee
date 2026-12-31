import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import 'choose_page.dart';
import 'ritual.dart';

/// "I'm overwhelmed": empty the head, pick one thing, hide the rest until it is done or wanted back.
class OverwhelmedPage extends ConsumerStatefulWidget {
  const OverwhelmedPage({super.key});
  @override
  ConsumerState<OverwhelmedPage> createState() => _OverwhelmedPageState();
}

class _OverwhelmedPageState extends ConsumerState<OverwhelmedPage> {
  var step = 0;
  final text = TextEditingController();

  /// What was just written down stands first in the next question.
  var fresh = <String>[];
  String? one;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> next() async {
    if (text.text.trim().isNotEmpty) {
      final r = await ref.act('task.paste', {'text': text.text}, true);
      if (r == null || !mounted) return;
      fresh = [...(r.value! as List).cast<String>(), ...fresh];
      text.clear();
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => step = 1);
  }

  @override
  Widget build(BuildContext context) {
    void leave() => context.canPop() ? context.pop() : context.go('/today');
    final all = ref.watch(candidatesProvider).value ?? const <Task>[], today = ref.watch(todayProvider);
    final list = [...all.where((t) => fresh.contains(t.id)), ...all.where((t) => !fresh.contains(t.id))].take(8).toList();
    final nothing = text.text.trim().isEmpty;
    return step == 0
        ? RitualPage(
            step: 0,
            steps: 2,
            title: tr('Get it all out of your head'),
            subtitle: tr('One thing per line, in any order. Nothing gets lost.'),
            onBack: leave,
            actions: [
              Anchor(
                'overwhelmed.next',
                child: AppButton(
                  nothing && all.isNotEmpty ? tr('Skip') : tr('Next'),
                  expand: true,
                  onTap: nothing && all.isEmpty ? null : next,
                ),
              ),
            ],
            child: AppField(
              controller: text,
              autofocus: true,
              hint: '${tr('Call the dentist')}\n${tr('Rent')}\n${tr('Answer Sam')}',
              minLines: 7,
              maxLines: 12,
              onChanged: (_) => setState(() {}),
            ),
          )
        : RitualPage(
            step: 1,
            steps: 2,
            title: tr('Pick one thing'),
            subtitle: tr('The one that would help most, or simply the easiest. Everything else is hidden until you are ready.'),
            onBack: () => setState(() => step = 0),
            actions: [
              Anchor(
                'overwhelmed.pick',
                child: AppButton(
                  tr('Only this for now'),
                  expand: true,
                  onTap: one == null
                      ? null
                      : () async {
                          if (await ref.act('calm.start', {'taskId': one}, true) != null && context.mounted) leave();
                        },
                ),
              ),
            ],
            child: RowGroup(
              children: [
                for (final t in list)
                  ListRow(
                    leading: CheckCircle(done: one == t.id, label: t.title, onTap: () => setState(() => one = t.id)),
                    title: t.title,
                    detail: t.dueDay == null ? null : tr('Due {day}', {'day': dayName(t.dueDay!, today)}),
                    onTap: () => setState(() => one = t.id),
                  ),
              ],
            ),
          );
  }
}
