import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/screen_service.dart';
import '../../core/ui.dart';
import '../../data/read/soon.dart';
import '../../domain/content/tools.dart';
import '../../domain/msg.dart';
import '../../platform/screen_time.dart';
import '../today/today_tab.dart' show SoonLine;

/// Extras, off until wanted.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final on = tools.where((t) => s.tool(t.key)).toList(), off = tools.where((t) => !s.tool(t.key)).toList();
    Widget row(ToolInfo t) => ListRow(
      icon: lineIcon(t.icon),
      iconColor: s.tool(t.key) ? context.c.primaryText : null,
      title: trMsg(t.title),
      detail: trMsg(t.line),
      chevron: true,
      onTap: () => context.push(s.tool(t.key) ? t.path : '/tool/${t.key.name}'),
      onLongPress: () => context.push('/tool/${t.key.name}'),
    );
    return AppPage(
      title: tr('Tools'),
      subtitle: tr('Extras for one specific problem. You do not need any of them to get things done.'),
      children: [
        if (on.isNotEmpty) ...[
          SectionHeader(tr('Your tools'), top: 0),
          RowGroup(children: [for (final t in on) row(t)]),
        ],
        if (off.isNotEmpty) ...[
          SectionHeader(tr('Add one when you want it'), top: on.isEmpty ? 0 : Space.xl),
          Anchor('tools.list', child: RowGroup(children: [for (final t in off) row(t)])),
        ],
      ],
    );
  }
}

SoonItem _preview(ToolKey k) => switch (k) {
  ToolKey.habits => const SoonItem(
    'repeat-2',
    Msg('{n, plural, one{# habit left} other{# habits left}}', {'n': 2}),
    Msg('{done} of {all} today', {'done': 1, 'all': 3}),
    '',
  ),
  ToolKey.routines => const SoonItem('list-ordered', Msg('Morning routine'), Msg('at {time}', {'time': '07:15'}), ''),
  ToolKey.sleep => const SoonItem('moon', Msg('Slow down for bed'), Msg('bedtime {time}', {'time': '23:00'}), ''),
  ToolKey.social => const SoonItem(
    'smartphone',
    Msg('Short videos'),
    Msg('{n, plural, one{# minute left} other{# minutes left}}', {'n': 10}),
    '',
  ),
  ToolKey.reading => const SoonItem('book-open', Msg('Your book'), Msg('a few pages tonight?'), ''),
  ToolKey.sport => const SoonItem(
    'dumbbell',
    Msg('{n, plural, one{# workout to go} other{# workouts to go}}', {'n': 1}),
    Msg('this week'),
    '',
  ),
  ToolKey.work => const SoonItem('briefcase', Msg('Work clock is running'), Msg('since {time}', {'time': '09:00'}), ''),
};

/// What a tool does, who it helps, what it looks like, and one button.
class ToolPage extends ConsumerWidget {
  const ToolPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = ToolKey.values.asNameMap()[id];
    if (key == null) return AppPage(title: tr('Tools'), children: const []);
    final t = toolInfo(key), s = ref.watch(settingsProvider), on = s.tool(key), c = context.c;
    Future<void> add() async {
      final router = GoRouter.of(context), app = ref.app;
      final active = s.strings('tools').length;
      if (active >= 3) {
        final yes = await confirm(
          context,
          title: tr('Are your first tools working for you?'),
          body: tr('You already use {n}. A few that help are worth more than many. You can turn one off and keep everything in it.', {
            'n': active,
          }),
          action: tr('Yes, add this one too'),
        );
        if (!yes) return;
      }
      if (await act(app, 'tool.set', {'tool': key.name, 'on': true}) == null) return;
      ref.read(justAddedProvider.notifier).set(key);
      router.pushReplacement(t.path).ignore();
    }

    Widget fact(IconData i, String title, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, size: 20, color: c.calmText),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.t.label.copyWith(color: c.textMuted)),
                Text(text, style: context.t.body),
              ],
            ),
          ),
        ],
      ),
    );
    return AppPage(
      title: trMsg(t.title),
      subtitle: trMsg(t.line),
      bottom: on
          ? Row(
              children: [
                Expanded(
                  child: AppButton(
                    tr('Turn off'),
                    kind: ButtonKind.tonal,
                    onTap: () => ref.act('tool.set', {'tool': key.name, 'on': false}),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(child: AppButton(tr('Open'), onTap: () => context.pushReplacement(t.path))),
              ],
            )
          : Anchor('tool.add', child: AppButton(tr('Add {tool}', {'tool': trMsg(t.title)}), expand: true, onTap: add)),
      children: [
        fact(LucideIcons.userRound, tr('Who it helps'), trMsg(t.who)),
        fact(LucideIcons.arrowRight, tr('Which step it helps with'), '${trMsg(t.step.title)}: ${trMsg(t.step.line)}'),
        fact(LucideIcons.sunMedium, tr('What changes on Today'), trMsg(t.onToday)),
        ExcludeSemantics(child: IgnorePointer(child: SoonLine([_preview(key)]))),
        const SizedBox(height: Space.lg),
        if (key == ToolKey.social && ref.watch(screenStatusProvider).mode == ScreenMode.manual)
          Notice(tr('On this version of Apogee you enter the minutes yourself. It cannot measure or block other apps.')),
        if (on) Text(tr('Turning it off hides it. Everything you entered stays.'), style: context.t.caption, textAlign: TextAlign.center),
      ],
    );
  }
}
