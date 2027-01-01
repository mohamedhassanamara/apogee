import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tutorial.dart';
import '../../domain/content/tutorials.gen.dart';

/// Every tutorial, to try as often as you like.
class LearnPage extends ConsumerStatefulWidget {
  const LearnPage({super.key});
  @override
  ConsumerState<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends ConsumerState<LearnPage> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = ref.watch(settingsProvider).strings('learned').toSet(), words = search.text.toLowerCase().trim().split(RegExp(r'\s+'));
    bool hit(Tutorial t) {
      final all = [t.title, t.what, t.when].map(trMsg).join(' ').toLowerCase();
      return words.every(all.contains);
    }

    final own = tutorials.where((t) => t.phone && hit(t)).toList(), laptop = tutorials.where((t) => !t.phone);
    Widget row(Tutorial t) {
      final ok = done.contains(t.id);
      return ListRow(
        icon: lineIcon(t.icon),
        title: trMsg(t.title),
        detail: ok ? tr('Done, try it again any time') : tr('{n} seconds', {'n': t.sec}),
        trailing: Icon(
          ok ? LucideIcons.circleCheck : LucideIcons.chevronRight,
          size: 20,
          color: ok ? context.c.successText : context.c.textFaint,
          semanticLabel: ok ? tr('Done') : null,
        ),
        onTap: () => context.push('/learn/${t.id}'),
      );
    }

    return AppPage(
      title: tr('Learn'),
      subtitle: tr('Short practices with sample data. Nothing of yours changes.'),
      bottomPadding: Space.xxxl,
      children: [
        AppField(controller: search, hint: tr('Search'), action: TextInputAction.search, onChanged: (_) => setState(() {})),
        const SizedBox(height: Space.lg),
        if (own.isEmpty)
          EmptyState(
            icon: LucideIcons.search,
            title: tr('Nothing found'),
            body: tr('Try another word, for example "day" or "stuck".'),
            action: tr('Show all'),
            onAction: () => setState(search.clear),
          ),
        for (final g in LessonGroup.values)
          if (own.any((t) => t.group == g)) ...[
            SectionHeader(trMsg(g.title)),
            RowGroup(
              children: [
                for (final t in own)
                  if (t.group == g) row(t),
              ],
            ),
          ],
        if (search.text.isEmpty) ...[
          const SizedBox(height: Space.lg),
          Text(
            tr('The laptop has {n} practices of its own. Open them there with the Learn button. {done} done.', {
              'n': laptop.length,
              'done': laptop.where((t) => done.contains(t.id)).length,
            }),
            style: context.t.caption,
          ),
        ],
      ],
    );
  }
}
