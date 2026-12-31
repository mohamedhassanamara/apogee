import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ui.dart';
import '../features/mission/mission_page.dart';
import '../features/tasks/capture.dart';

/// Three places and the plus that is always there.
class AppShell extends ConsumerWidget {
  const AppShell(this.shell, {super.key});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final tabs = [
      (LucideIcons.sunMedium, tr('Today')),
      (LucideIcons.calendarCheck, tr('Plan')),
      (LucideIcons.chartNoAxesColumnIncreasing, tr('Progress')),
    ];
    return Scaffold(
      body: shell,
      floatingActionButton: Anchor(
        'shell.plus',
        child: Pressable(
          onTap: () {
            Feedbacks.light();
            showCapture(context);
          },
          semanticLabel: tr('Capture something'),
          scale: 0.92,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(Radii.lg),
              boxShadow: [BoxShadow(color: c.scrim.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 5))],
            ),
            child: Icon(LucideIcons.plus, color: c.onPrimary, size: 26),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MissionStrip(onTap: () => context.push('/mission')),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 60,
                child: Row(
                  children: [
                    for (final (i, t) in tabs.indexed)
                      Expanded(
                        child: Anchor(
                          'shell.${const ['today', 'plan', 'progress'][i]}',
                          child: Pressable(
                            semanticLabel: t.$2,
                            excludeChildSemantics: true,
                            selected: shell.currentIndex == i,
                            onTap: () {
                              if (shell.currentIndex != i) Feedbacks.select();
                              shell.goBranch(i, initialLocation: i == shell.currentIndex);
                            },
                            child: _Tab(icon: t.$1, label: t.$2, on: shell.currentIndex == i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.on});
  final IconData icon;
  final String label;
  final bool on;
  @override
  Widget build(BuildContext context) {
    final color = on ? context.c.primaryText : context.c.textFaint;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: on ? 1.08 : 1,
          duration: Motion.of(context, Motion.standard),
          curve: Motion.settleCurve,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: color),
            duration: Motion.of(context, Motion.quick),
            builder: (_, v, _) => Icon(icon, size: 23, color: v),
          ),
        ),
        const SizedBox(height: 3),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: AnimatedDefaultTextStyle(
            duration: Motion.of(context, Motion.quick),
            style: context.t.caption.copyWith(color: color, fontSize: 12, fontWeight: on ? FontWeight.w700 : FontWeight.w500),
            child: Text(label, maxLines: 1),
          ),
        ),
      ],
    );
  }
}
