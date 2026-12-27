import 'dart:math' as math;

import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import 'art.dart';
import 'art.gen.dart';

class SceneModule {
  const SceneModule(this.key, this.slot, this.level, {this.dim = false, this.decorations = const []});
  final ModuleKey key;
  final int slot, level;
  final bool dim;
  final List<String> decorations;
}

/// The station above its planet. The higher the altitude, the smaller the world below.
class StationScene extends StatelessWidget {
  const StationScene({super.key, required this.modules, required this.altitude, this.decorations = const {}, this.onModule, this.semantic});
  final List<SceneModule> modules;
  final int altitude;

  /// Owned decorations in use that were not given a place of their own.
  final Set<String> decorations;
  final ValueChanged<ModuleKey>? onModule;
  final String Function(SceneModule)? semantic;
  static const box = Size(390, 440), moduleScale = 0.96;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      final k = b.maxWidth / box.width;
      return SizedBox(
        height: box.height * k,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: Clockwork(
                  builder: (context, t, _) => TweenAnimationBuilder<double>(
                    tween: Tween(end: math.sqrt((altitude - Economy.startAltitude).clamp(0, 2700) / 2700)),
                    duration: Motion.of(context, Motion.celebration),
                    curve: Motion.curveInOut,
                    builder: (context, h, _) => RepaintBoundary(child: CustomPaint(painter: _ScenePainter(this, context.c, h, t))),
                  ),
                ),
              ),
              if (onModule != null)
                for (final m in modules)
                  Positioned(
                    left: sceneSlots[m.slot].$1 * k,
                    top: sceneSlots[m.slot].$2 * k,
                    width: 96 * k,
                    height: 84 * k,
                    child: Pressable(semanticLabel: semantic?.call(m), onTap: () => onModule!(m.key), child: const SizedBox.expand()),
                  ),
            ],
          ),
        ),
      );
    },
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.s, this.c, this.height, this.time) : super(repaint: time);
  final StationScene s;
  final AppColors c;
  final double height;
  final Animation<double> time;
  static final _stars = () {
    final r = math.Random(7);
    return [
      for (var i = 0; i < 70; i++)
        (r.nextDouble() * 390, math.pow(r.nextDouble(), 1.3) * 400.0, 0.5 + r.nextDouble() * 1.2, r.nextDouble() * 6),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value, ink = inkOf(c), dimInk = dimmed(ink, c), k = size.width / 390;
    canvas.scale(k);
    const area = Rect.fromLTWH(0, 0, 390, 440);
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.skyTop, c.skyBottom],
        ).createShader(area),
    );
    final star = Paint();
    for (final (x, y, r, p) in _stars) {
      star.color = c.star.withValues(alpha: 0.35 + 0.45 * math.sin(t * 0.9 + p).abs());
      canvas.drawCircle(Offset(x, y), r, star);
    }
    _planet(canvas, t);
    // The whole station breathes slowly.
    canvas
      ..save()
      ..translate(math.sin(t * 0.35) * 1.5, math.sin(t * 0.55) * 3);
    void at(double x, double y, void Function() draw, [double scale = 1]) {
      canvas
        ..save()
        ..translate(x, y)
        ..scale(scale);
      draw();
      canvas.restore();
    }

    at(30, 366, () => paintShapes(canvas, solarArt, ink, time: t));
    at(175, 92, () => paintShapes(canvas, coreArt, ink, time: t));
    final tube = Paint();
    for (final m in s.modules.where((m) => m.slot > 0)) {
      final (x, y) = sceneSlots[m.slot];
      final left = x < 195, cy = y + 60.0;
      final from = left ? x + 78 : 205.0, to = left ? 185.0 : x + 18;
      canvas.drawRect(Rect.fromLTRB(from, cy - 7, to, cy + 7), tube..color = c.hull);
      canvas.drawRect(Rect.fromLTRB(from, cy + 1, to, cy + 7), tube..color = c.hullShade);
      final ring = left ? 170.0 : 212.0;
      canvas.drawRRect(RRect.fromLTRBR(ring, cy - 10, ring + 8, cy + 10, const Radius.circular(3)), tube..color = c.hullDark);
    }
    for (final m in s.modules) {
      final (x, y) = sceneSlots[m.slot];
      at(x.toDouble(), y.toDouble(), () {
        paintShapes(canvas, modulesArt[m.key.name]!, m.dim ? dimInk : ink, level: m.level, time: t + m.slot * 1.7);
        for (final (i, d) in m.decorations.indexed) {
          canvas
            ..save()
            ..translate(const [66.0, 4.0, 38.0][i], const [-2.0, 2.0, 62.0][i])
            ..scale(0.72);
          paintShapes(canvas, decorArt[d.split('.').last]!, ink, time: t);
          canvas.restore();
        }
      }, StationScene.moduleScale);
    }
    final placed = {for (final m in s.modules) ...m.decorations};
    for (final d in s.decorations.difference(placed)) {
      final name = d.split('.').last;
      final (x, y) = decorSpots[name]!;
      at(x.toDouble(), y.toDouble(), () => paintShapes(canvas, decorArt[name]!, ink, time: t), 0.85);
    }
    canvas.restore();
  }

  void _planet(Canvas canvas, double t) {
    final r = 520.0 - 220 * height, top = 326.0 + 58 * height, center = Offset(195, top + r);
    final glow = Paint()..color = c.planet.withValues(alpha: 0.16);
    canvas
      ..drawCircle(center, r + 26, glow)
      ..drawCircle(center, r + 11, glow)
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: r)))
      ..drawPaint(Paint()..color = c.planet);
    // Land turns past underneath.
    final land = Paint()..color = c.planetLand;
    canvas
      ..translate(center.dx, center.dy)
      ..rotate(t * 0.012);
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi / 7, w = 38.0 + (i * 37 % 44), d = r - 12 - (i * 23 % 34);
      canvas
        ..save()
        ..rotate(a)
        ..translate(0, -d)
        ..drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 1.7, height: w * .42), const Radius.circular(40)),
          land,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * .5, 13), width: w, height: w * .34), const Radius.circular(40)),
          land,
        )
        ..restore();
    }
    canvas
      ..rotate(-t * 0.012)
      ..translate(-center.dx, -center.dy)
      ..drawCircle(center + const Offset(60, 34), r, Paint()..color = c.planetShade.withValues(alpha: 0.0));
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: center, radius: r)),
        Path()..addOval(Rect.fromCircle(center: center + const Offset(-70, -26), radius: r)),
      ),
      Paint()..color = c.planetShade.withValues(alpha: 0.6),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.s != s || o.height != height || o.c != c;
}
