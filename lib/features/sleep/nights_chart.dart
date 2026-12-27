import 'dart:math' as math;

import '../../app/format.dart';
import '../../core/ui.dart';
import '../../domain/time/day.dart';

class NightBar {
  const NightBar(this.day, {this.from, this.to, required this.planFrom, required this.planTo});
  final String day;

  /// Minutes from midnight of [day], negative for the evening before. Null when nothing is known.
  final int? from, to;
  final int planFrom, planTo;
}

/// When sleep happened, night by night, with the plan behind it. Regularity is visible at a glance.
class NightsChart extends StatelessWidget {
  const NightsChart(this.nights, {super.key, this.height = 170, this.onTap});
  final List<NightBar> nights;
  final double height;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    var lo = nights.map((n) => math.min(n.planFrom, n.from ?? n.planFrom)).reduce(math.min),
        hi = nights.map((n) => math.max(n.planTo, n.to ?? n.planTo)).reduce(math.max);
    lo = (lo - 30).floorToDouble() ~/ 60 * 60 - (lo - 30 < 0 && (lo - 30) % 60 != 0 ? 60 : 0);
    hi = ((hi + 30) / 60).ceil() * 60;
    final range = (hi - lo).toDouble();
    double y(num m) => (m - lo) / range * height;
    final every = range > 720 ? 240 : 180;
    final ticks = [for (var t = (lo / every).ceil() * every; t < hi; t += every) t];
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              for (final t in ticks)
                PositionedDirectional(
                  top: y(t),
                  start: 0,
                  end: 0,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 42,
                        child: FractionalTranslation(
                          translation: const Offset(0, -0.5),
                          child: Text(hhmm(t % 1440), style: context.t.caption.copyWith(fontSize: 11)),
                        ),
                      ),
                      Expanded(child: Container(height: 1, color: c.line)),
                    ],
                  ),
                ),
              PositionedDirectional(
                start: 46,
                end: 0,
                top: 0,
                bottom: 0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final n in nights)
                      Expanded(
                        child: Semantics(
                          label: n.from == null
                              ? '${dayShort(n.day)}: ${tr('nothing recorded')}'
                              : '${dayShort(n.day)}: ${span(n.from! % 1440, n.to! % 1440)}',
                          button: onTap != null,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onTap == null ? null : () => onTap!(n.day),
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Positioned(
                                  top: y(n.planFrom),
                                  left: 0,
                                  right: 0,
                                  height: y(n.planTo) - y(n.planFrom),
                                  child: ColoredBox(color: c.calmSoft),
                                ),
                                if (n.from != null)
                                  AnimatedPositioned(
                                    duration: Motion.of(context, Motion.emphasized),
                                    curve: Motion.curveOut,
                                    top: y(n.from!),
                                    height: math.max(4, y(n.to!) - y(n.from!)),
                                    width: 12,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(color: c.calm, borderRadius: BorderRadius.circular(6)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.xs),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 46),
          child: Row(
            children: [
              for (final n in nights)
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      weekdayLetter(Day.weekday(n.day)),
                      textAlign: TextAlign.center,
                      style: context.t.caption.copyWith(fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
