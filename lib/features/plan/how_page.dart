import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../core/ui.dart';
import '../../domain/content/tools.dart';

const methodIcons = {
  MethodStep.capture: LucideIcons.pencil,
  MethodStep.choose: LucideIcons.star,
  MethodStep.act: LucideIcons.play,
  MethodStep.close: LucideIcons.moon,
};

/// The four steps, one line each. The same words everywhere.
class MethodLines extends StatelessWidget {
  const MethodLines({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, m) in MethodStep.values.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.lg),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: context.c.primarySoft, shape: BoxShape.circle),
                child: Icon(methodIcons[m], size: 21, color: context.c.primaryText),
              ),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}. ${trMsg(m.title)}', style: context.t.section),
                    Text(trMsg(m.line), style: context.t.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// "How Apogee works": what you do, what the app does, and why it helps.
class HowPage extends StatelessWidget {
  const HowPage({super.key});
  @override
  Widget build(BuildContext context) {
    final rows = [
      (
        methodIcons[MethodStep.capture]!,
        trMsg(MethodStep.capture.title),
        tr('Press + and write down whatever is on your mind.'),
        tr('It keeps everything in your Inbox and understands days and times, like "Friday 3pm".'),
        tr('What is written down no longer has to be remembered.'),
      ),
      (
        methodIcons[MethodStep.choose]!,
        trMsg(MethodStep.choose.title),
        tr('Pick up to 3 things that matter today.'),
        tr('It shows what is due first and says when 3 do not fit into your day.'),
        tr('With three, you know what a good day looks like before it starts.'),
      ),
      (
        methodIcons[MethodStep.act]!,
        trMsg(MethodStep.act.title),
        tr('Press Start and work on one thing.'),
        tr('It shows only that task and a timer. "I\'m stuck" and "Just 5 minutes" help when it is hard to begin.'),
        tr('One visible task leaves nothing to decide while you work.'),
      ),
      (
        methodIcons[MethodStep.close]!,
        trMsg(MethodStep.close.title),
        tr('In the evening, decide about what is left. It takes less than a minute.'),
        tr('It shows what you finished and puts tomorrow\'s first task on top.'),
        tr('The day has an end, and the next one starts without searching.'),
      ),
      (
        LucideIcons.rotateCcw,
        tr('Once a week: Reset'),
        tr('Take ten minutes to look back and clear out.'),
        tr('It collects your week, so you only decide.'),
        tr('Old plans do not pile up.'),
      ),
    ];
    return AppPage(
      title: tr('How Apogee works'),
      subtitle: tr('Four small steps, every day. Everything in the app helps with one of them.'),
      bottom: AppButton(
        tr('Try the four steps (60 sec)'),
        icon: LucideIcons.play,
        expand: true,
        onTap: () => context.push('/learn/method?go=1'),
      ),
      children: [
        for (final (icon, title, you, app, why) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: AppCard(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 22, color: context.c.primaryText),
                      const SizedBox(width: Space.md),
                      Expanded(child: Text(title, style: context.t.headline)),
                    ],
                  ),
                  for (final (label, text) in [(tr('You'), you), (tr('Apogee'), app), (tr('Why it helps'), why)])
                    Padding(
                      padding: const EdgeInsets.only(top: Space.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: context.t.label.copyWith(color: context.c.textMuted)),
                          Text(text, style: context.t.body),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
