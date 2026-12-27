import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui.dart';
import '../game/celebration_plan.dart';
import '../game/stage.dart';
import '../today/launch.dart';

/// Three short pages before the first launch.
class MissionTourPage extends ConsumerStatefulWidget {
  const MissionTourPage({super.key});
  @override
  ConsumerState<MissionTourPage> createState() => _MissionTourPageState();
}

class _MissionTourPageState extends ConsumerState<MissionTourPage> {
  int step = 0;
  @override
  Widget build(BuildContext context) {
    final (String title, String text, List<(IconData, String)> points) = switch (step) {
      0 => (
        tr('Room to think'),
        tr('Some things are easier with a keyboard and a big screen.'),
        [
          (LucideIcons.calendarRange, tr('Drag your tasks into the week')),
          (LucideIcons.listChecks, tr('Edit many tasks at once')),
          (LucideIcons.chartLine, tr('Compare any two things about your days')),
        ],
      ),
      1 => (
        tr('Your iPhone is the server'),
        tr('The laptop opens a page that comes straight from this phone.'),
        [
          (LucideIcons.wifi, tr('Both use the same Wi-Fi, or your hotspot')),
          (LucideIcons.cloudOff, tr('Nothing goes through the internet')),
          (LucideIcons.smartphone, tr('It works while Apogee is open on the phone')),
        ],
      ),
      _ => (
        tr('You decide who gets in'),
        tr('Every new browser shows a code and waits for you.'),
        [
          (LucideIcons.keyRound, tr('Allow it once, or trust it for next time')),
          (LucideIcons.eyeOff, tr('Notes and Health data stay on the phone unless you share them')),
          (LucideIcons.house, tr('Use it on networks you trust')),
        ],
      ),
    };
    return RitualPage(
      step: step,
      steps: 3,
      title: title,
      subtitle: text,
      onBack: () => step == 0 ? context.pop() : setState(() => step--),
      actions: [
        AppButton(
          step == 2 ? tr('Go to Mission Control') : tr('Continue'),
          onTap: () => step == 2 ? context.pushReplacement('/mission') : setState(() => step++),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DockPicture(progress: const [0.35, 0.7, 1.0][step]),
          const SizedBox(height: Space.xl),
          for (final (icon, line) in points)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Row(
                children: [
                  IconBadge(icon, color: context.c.calmText),
                  const SizedBox(width: Space.md),
                  Expanded(child: Text(line, style: context.t.bodyStrong)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A still of the docking sequence.
class DockPicture extends StatelessWidget {
  const DockPicture({super.key, this.progress = 1, this.height = 176});
  final double progress, height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(Radii.lg),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.c.skyTop, context.c.skyBottom],
          ),
        ),
        child: CustomPaint(size: Size.infinite, painter: StagePainter(Show.dock, progress, const {}, context.c, context.t, still: true)),
      ),
    ),
  );
}
