import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/ui.dart';
import '../../domain/content/tutorial.dart';
import '../../domain/content/tutorials.gen.dart';
import '../../domain/entities/entities.dart';

/// Off in tests that are about something else.
final offersOnProvider = Provider((_) => true);

/// Offers a tutorial once, when a feature is opened for the first time: at most one a day, never on the first day and
/// never while a session or a routine runs. A tool somebody just added may always ask.
class TutorialOffer extends ConsumerStatefulWidget {
  const TutorialOffer(this.path, {super.key, required this.child});
  final String path;
  final Widget child;
  @override
  ConsumerState<TutorialOffer> createState() => _TutorialOfferState();
}

class _TutorialOfferState extends ConsumerState<TutorialOffer> {
  @override
  void initState() {
    super.initState();
    final t = tutorials.where((t) => t.phone && t.offer == widget.path).firstOrNull;
    if (t != null) unawaited(_offer(t));
  }

  Future<void> _offer(Tutorial t) async {
    if (!ref.read(offersOnProvider) || ref.read(practiceProvider)) return;
    final app = ref.app, s = app.settings.current, today = app.clock.today;
    if (!s.flag('onboarded') || s.strings('learned').contains(t.id) || s.strings('offered').contains(t.id)) return;
    final added = ref.read(justAddedProvider) == t.tool && t.tool != null;
    if (!added && (s.text('tipDay') == today || s.text('firstDay') == today)) return;
    final focus = await app.store.list<FocusSession>(where: "status IN ('running','paused')");
    final run = await app.store.list<RoutineRun>(where: "status = 'running'");
    if (focus.isNotEmpty || run.isNotEmpty || !mounted) return;
    ref.read(justAddedProvider.notifier).set(null);
    await app.run('learn.offer', {'id': t.id});
    // The page is there first, so it is clear what the question is about.
    await Future<void>.delayed(Motion.emphasized);
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final yes = await showAppSheet<bool>(
      context,
      title: trMsg(t.title),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(trMsg(t.what), style: sheet.t.body),
          const SizedBox(height: Space.sm),
          Text(tr('Try it with sample data. Nothing of yours changes.'), style: sheet.t.secondary),
          const SizedBox(height: Space.xl),
          AppButton(tr('Show me ({n} sec)', {'n': t.sec}), icon: LucideIcons.play, onTap: () => Navigator.pop(sheet, true)),
          const SizedBox(height: Space.sm),
          AppButton(tr('Not now'), kind: ButtonKind.ghost, onTap: () => Navigator.pop(sheet, false)),
        ],
      ),
    );
    if (yes == true) unawaited(ref.read(routerProvider).push('/learn/${t.id}?go=1'));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
