"""All drawings of the game, once, for phone and dashboard.
python3 tool/gen_art.py  ->  lib/features/game/art.gen.dart, web_dashboard/src/art/art.gen.json
Shapes: [kind, numbers or path, colour token, options]
  r x y w h radius | c x y r | e x y rx ry | p path (filled) | s path width (stroke)
Options: l first level, u last level, o opacity, a animation, ax ay origin of the animation, st states, no hidden with this outfit, g group."""
import json, os, random, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def r(x, y, w, h, rad, col, **k): return ['r', [x, y, w, h, rad], col, k]
def c(x, y, rad, col, **k): return ['c', [x, y, rad], col, k]
def e(x, y, rx, ry, col, **k): return ['e', [x, y, rx, ry], col, k]
def p(d, col, **k): return ['p', d, col, k]
def s(d, col, w, **k): return ['s', [d, w], col, k]

def star(x, y, big, small, n=5, rot=-90):
    import math
    pts = []
    for i in range(n * 2):
        q, a = (big if i % 2 == 0 else small), math.radians(rot + i * 180 / n)
        pts.append(f'{x + q * math.cos(a):.1f} {y + q * math.sin(a):.1f}')
    return 'M' + ' L'.join(pts) + ' Z'

def capsule_shade(x, y, w, h, rad):
    """Lower 45% of a rounded rectangle."""
    top = y + h * .55
    return f'M{x} {top:.1f} H{x+w} V{y+h-rad} A{rad} {rad} 0 0 1 {x+w-rad} {y+h} H{x+rad} A{rad} {rad} 0 0 1 {x} {y+h-rad} Z'

def crescent(x, y, q): return f'M{x+q*.35:.1f} {y-q:.1f} A{q} {q} 0 1 0 {x+q:.1f} {y+q*.45:.1f} A{q*.8:.1f} {q*.8:.1f} 0 0 1 {x+q*.35:.1f} {y-q:.1f} Z'

sleep_pod = [
    c(50, 2, 14, 'windowLit', l=5, o=.2, a='pulse'), s('M50 20 V8', 'hullDark', 2.6, l=5), p(crescent(50, 0, 9), 'windowLit', l=5),
    p('M14 46 L3 39 Q1 38 1 41 V65 Q1 68 3 67 L14 62 Z', 'calm', l=4), r(24, 73, 52, 5, 2.5, 'hullDark', l=4),
    r(28, 18, 44, 24, 11, 'hull', l=3), p('M28 31 H72 V42 H28 Z', 'hullShade', l=3),
    r(36, 24, 11, 7, 3.5, 'windowLit', l=3), r(53, 24, 11, 7, 3.5, 'windowLit', l=3),
    r(12, 35, 76, 40, 20, 'hull'), p('M12 56 H88 A20 19 0 0 1 68 75 H32 A20 19 0 0 1 12 56 Z', 'hullShade'),
    r(54, 35, 5, 40, 0, 'calm', l=2), r(62, 35, 2.4, 40, 0, 'calm', l=2, o=.6),
    c(35, 54, 14, 'hullDark'), c(35, 54, 11, 'windowLit'), p(crescent(36, 54, 6), 'calm'),
    c(74, 54, 5, 'hullDark', l=2), c(74, 54, 3.2, 'windowLit', l=2, a='blink'),
]
gym_bay = [
    s('M50 20 V8', 'hullDark', 2.6, l=5), r(34, -2, 32, 3.4, 1.7, 'hull', l=5), r(33, -8, 5, 15.5, 2.5, 'area1', l=5), r(62, -8, 5, 15.5, 2.5, 'area1', l=5),
    r(40, -5.5, 3.6, 10.5, 1.8, 'area1', l=5, o=.7), r(56.4, -5.5, 3.6, 10.5, 1.8, 'area1', l=5, o=.7),
    s('M24 34 A26 17 0 0 1 76 34', 'hullDark', 8, l=3), s('M24 34 A26 17 0 0 1 76 34', 'success', 4.6, l=3), c(50, 17, 2.6, 'hull', l=3, a='blink'),
    r(1, 40, 18, 34, 6, 'hullShade', l=4), c(6, 48, 2, 'area1', l=4), c(12, 54, 2, 'warning', l=4), c(6, 61, 2, 'success', l=4), c(12, 67, 2, 'calm', l=4),
    r(14, 32, 72, 43, 9, 'hull'), p(capsule_shade(14, 32, 72, 43, 9), 'hullShade'),
    r(14, 32, 72, 6, 3, 'area1', l=2),
    r(23, 42, 54, 18, 6, 'hullDark'), r(25, 44, 50, 14, 4.5, 'windowLit', o=.9),
    r(33, 50, 34, 2.4, 1.2, 'hullDark'), r(36, 45.5, 4.4, 11.4, 2, 'area1'), r(59.6, 45.5, 4.4, 11.4, 2, 'area1'), r(32, 47.7, 3, 7, 1.5, 'area1'), r(65, 47.7, 3, 7, 1.5, 'area1'),
    r(43, 64, 14, 11, 3, 'hullDark', l=2), r(30, 66, 6, 3, 1.5, 'windowLit', l=2), r(64, 66, 6, 3, 1.5, 'windowLit', l=2),
]
_r = random.Random(4)
def books(y, h, x0, x1, l):
    out, x, cols = [], x0, ['area1', 'area2', 'area3', 'area4', 'area5', 'area6', 'area7', 'hull']
    last = None
    while x < x1 - 3:
        w, hh = _r.choice([3, 3.6, 4.4]), h * _r.uniform(.68, 1)
        col = _r.choice([q for q in cols if q != last]); last = col
        out.append(r(round(x, 1), round(y + h - hh, 1), w, round(hh, 1), .8, col, l=l)); x += w + .7
    return out
library = [
    c(50, 1, 12, 'windowLit', l=5, o=.2, a='pulse'), s('M50 12 V3', 'hullDark', 2.6, l=5), p('M36 -4 Q43 -8 50 -3 Q57 -8 64 -4 V6 Q57 2 50 7 Q43 2 36 6 Z', 'windowLit', l=5), s('M50 -3 V7', 'hullDark', 1.4, l=5),
    p('M10 30 L46 12.5 Q50 10.5 54 12.5 L90 30 Z', 'hullShade', l=3), c(50, 22, 4, 'windowLit', l=3),
    r(-2, 46, 20, 30, 4, 'hull', l=4), r(2, 52, 12, 14, 2.5, 'windowLit', l=4), s('M8 52 V66 M2 59 H14', 'hull', 1.4, l=4), r(-2, 69, 20, 7, 3, 'hullShade', l=4),
    r(14, 28, 72, 48, 5, 'hull'), r(20, 34, 60, 34, 3, 'hullDark'),
    *books(36, 13, 23, 50, 1), *books(36, 13, 51, 77.5, 2), *books(53, 13, 23, 77.5, 2),
    r(20, 49.4, 60, 2.2, 0, 'hull'), r(20, 66.4, 60, 2, 0, 'hull'),
    r(14, 70, 72, 6, 3, 'hullShade'),
]
work_deck = [
    s('M40 22 V6', 'hullDark', 2.4, l=5), c(40, 4, 3, 'area1', l=5, a='blink'), p('M41 8 H56 L52 12 L56 16 H41 Z', 'warning', l=5),
    r(24, 20, 34, 15, 3, 'panel', l=4), s('M24 27.5 H58 M35 20 V35 M46.5 20 V35', 'hull', 1.2, l=4, o=.7),
    s('M72 60 V21 H94', 'hullDark', 4, l=3), s('M72 32 L83 21', 'hullDark', 2.4, l=3),
    s('M90 21 V34', 'hullDark', 1.6, l=3, a='sway', ax=90, ay=21), r(84, 34, 12, 9, 2, 'area1', l=3, a='sway', ax=90, ay=21),
    r(64, 47, 13, 12, 2, 'area8', l=2), s('M64 53 H77', 'hullDark', 1.2, l=2, o=.5), r(79, 50, 9, 9, 2, 'area4', l=2),
    r(14, 34, 46, 26, 5, 'hull'), r(19, 39, 36, 14, 3, 'hullDark'), r(20.5, 40.5, 33, 11, 2, 'windowLit'),
    s('M24 48.5 L30 45 L36 47 L43 42.5 L50 44', 'area1', 2), r(14, 55, 46, 5, 0, 'hullShade'),
    r(4, 59, 92, 8, 4, 'hull'), r(4, 63.5, 92, 8.5, 4, 'hullShade'), *[r(12 + i * 14, 66, 6, 2.6, 1.3, 'windowLit', l=2) for i in range(6)],
    p('M16 72 L24 80 H30 L26 72 Z M84 72 L76 80 H70 L74 72 Z', 'hullDark'),
]
focus_dome = [
    p('M54 40 L73 9 Q74 7 76 8.4 L83 12.6 Q85 14 83.8 15.8 L64 46 Z', 'hull', l=4), p('M73 9 Q74 7 76 8.4 L83 12.6 Q85 14 83.8 15.8 L81.6 19 L70.8 12.4 Z', 'area1', l=4),
    p('M14 64 A36 36 0 0 1 86 64 Z', 'calm'), p('M20 64 A30 30 0 0 1 80 64 Z', 'panel', o=.35),
    p('M31 64 A19 19 0 0 1 69 64 Z', 'hull', o=.9), p('M38 64 A12 12 0 0 1 62 64 Z', 'area1'), p('M45 64 A5 5 0 0 1 55 64 Z', 'hull'),
    p('M22 52 A30 30 0 0 1 40 33.5 L42 38 A25 25 0 0 0 27 54 Z', 'hull', o=.45),
    s('M50 28 V45', 'hull', 2.2, l=2), s('M26.5 36.6 Q34 48 31.4 63 M73.5 36.6 Q66 48 68.6 63', 'hull', 2.2, l=2),
    r(8, 62, 84, 13, 6, 'hull'), r(8, 68.5, 84, 6.5, 3.2, 'hullShade'), *[c(20 + i * 12, 67, 2.2, 'windowLit', l=3) for i in range(6)],
    r(18, 75, 64, 4, 2, 'hullDark', l=3),
    s('M4 46 A46 11 0 0 0 96 46', 'star', 2, l=5), s('M4 46 A46 11 0 0 1 96 46', 'star', 2, l=5, o=.35), c(50, 57, 3.6, 'warning', l=5, a='orbit', ax=50, ay=46),
]
comms_tower = [
    s('M66 6 A13 13 0 0 1 66 22 M34 6 A13 13 0 0 0 34 22', 'area7', 2.6, l=3, a='blink'), s('M72 1 A21 21 0 0 1 72 27 M28 1 A21 21 0 0 0 28 27', 'area7', 2.2, l=3, o=.55, a='blink'),
    p(star(50, 4, 7, 3), 'warning', l=5),
    s('M40 64 L48.4 18 M60 64 L51.6 18', 'hullDark', 3.6), s('M42.4 52 L56 42 M57.6 52 L44.4 42 M45 38 L54.2 30 M55 38 L46 30', 'hullDark', 1.8),
    r(33, 27, 34, 5.4, 2.7, 'hull', l=5), r(36, 32, 28, 2, 1, 'hullShade', l=5),
    s('M58 45 L66 41', 'hullDark', 3), p('M60 28 A15.5 15.5 0 0 0 81 50 Z', 'hull'), p('M63.6 31.8 A15.5 15.5 0 0 0 81 50 Z', 'hullShade', o=.6), s('M70.5 39 L77 32', 'hullDark', 1.8), c(77.6, 31.4, 2.6, 'area1'),
    s('M43 50 L33 47', 'hullDark', 2.6, l=2), p('M37 37 A11 11 0 0 1 22 53 Z', 'hull', l=2), s('M29.5 45 L24.6 40', 'hullDark', 1.6, l=2), c(24.2, 39.6, 2.1, 'calm', l=2),
    c(50, 16, 4, 'area1', a='blink', u=4),
    r(12, 56, 18, 20, 5, 'hull', l=4), r(70, 56, 18, 20, 5, 'hull', l=4), r(16, 61, 10, 6, 3, 'windowLit', l=4), r(74, 61, 10, 6, 3, 'windowLit', l=4),
    r(26, 60, 48, 16, 6, 'hull'), r(12, 70, 76, 6, 3, 'hullShade', l=4), r(26, 69, 48, 7, 3.5, 'hullShade'),
    c(40, 65.4, 2.4, 'windowLit'), c(50, 65.4, 2.4, 'windowLit'), c(60, 65.4, 2.4, 'windowLit'),
]
def plant(x, top, l, col='success', fruit=None, base=64):
    out = [s(f'M{x} {base} V{top}', col, 2, l=l)]
    n, y = 0, base - 6
    while y > top - 1:
        d = 1 if n % 2 == 0 else -1
        out.append(p(f'M{x} {y} Q{x+d*3} {y-6} {x+d*8} {y-5} Q{x+d*6} {y+1} {x} {y} Z', col, l=l)); n += 1; y -= 5
    out.append(e(x, top - 1.5, 2.6, 3.8, col, l=l))
    if fruit: out += [c(x + 4, top + 7, 2.2, fruit, l=l), c(x - 4, top + 12, 2.2, fruit, l=l)]
    return out
greenhouse = [
    s('M50 40 V8', 'area8', 4, l=5), c(50, 6, 13, 'success', l=5, a='sway', ax=50, ay=30), c(39, 12, 8.5, 'area3', l=5, a='sway', ax=50, ay=30), c(61, 12, 8.5, 'area3', l=5, a='sway', ax=50, ay=30),
    c(45, 3, 2.2, 'area5', l=5, a='sway', ax=50, ay=30), c(56, 9, 2.2, 'area5', l=5, a='sway', ax=50, ay=30), c(63, 13, 2, 'area5', l=5, a='sway', ax=50, ay=30),
    r(-1, 52, 18, 22, 5, 'hull', l=4), r(-1, 66, 18, 8, 4, 'hullShade', l=4), e(4, 50, 4.6, 5, 'success', l=4), e(11, 48.6, 5, 6, 'area3', l=4), c(4, 47, 1.8, 'area5', l=4), c(12, 44, 1.8, 'warning', l=4),
    p('M13 66 V46 A24 22 0 0 1 37 24 H63 A24 22 0 0 1 87 46 V66 Z', 'successSoft'), p('M13 66 V46 A24 22 0 0 1 37 24 H63 A24 22 0 0 1 87 46 V66 Z', 'area7', o=.28),
    *plant(30, 52, 1), *plant(50, 46, 1), *plant(70, 53, 1), *plant(22, 50, 2, 'area3'), *plant(40, 40, 2, 'area3', 'area1'), *plant(60, 42, 2, 'area3', 'warning'), *plant(79, 48, 3),
    p('M19 47 A19 17 0 0 1 34 30 L37 33.5 A15 14 0 0 0 24 48 Z', 'hull', o=.5),
    s('M13 66 V46 A24 22 0 0 1 37 24 H63 A24 22 0 0 1 87 46 V66', 'hull', 3.4), s('M37.5 25 V66 M62.5 25 V66', 'hull', 2, l=3), s('M14 47 H86', 'hull', 2, l=3),
    r(10, 63, 80, 13, 5, 'hull'), r(10, 69.5, 80, 6.5, 3.2, 'hullShade'), *[c(22 + i * 14, 68, 1.9, 'windowLit', l=3) for i in range(5)],
]
core = [ # 40 x 330, drawn behind the connectors
    p('M12 306 L4 326 Q20 332 36 326 L28 306 Z', 'hullDark'), p('M9 328 Q20 362 31 328 Q20 334 9 328 Z', 'area1', a='flame', ax=20, ay=328), p('M14 329 Q20 348 26 329 Q20 333 14 329 Z', 'windowLit', a='flame', ax=20, ay=328),
    r(4, 0, 32, 312, 10, 'hull'), r(24, 0, 12, 312, 6, 'hullShade'), *[r(4, y, 32, 5, 0, 'hullDark', o=.55) for y in (62, 162, 262)],
    *[c(15, y, 4.4, 'hullDark') for y in (84, 104, 184, 204, 284)], *[c(15, y, 3, 'windowLit', a='blink' if y == 104 else None) for y in (84, 104, 184, 204, 284)],
]
for x in core:
    if x[3].get('a', 1) is None: del x[3]['a']
def wing(x):
    out = [r(x, 0, 118, 34, 4, 'hullDark')]
    for i in range(6):
        for j in range(2): out.append(r(x + 3 + i * 19, 3 + j * 14.5, 17, 13, 1.5, 'panel'))
    return out + [p(f'M{x+3} 3 H{x+40} L{x+18} 31 H{x+3} Z', 'hull', o=.1)]
solar = [r(0, 14, 330, 6, 3, 'hullShade'), *wing(0), *wing(212)] # 330 x 34

juno = [ # 100 x 122
    e(50, 116, 17, 3.6, 'calm', o=.35, a='pulse'),
    s('M50 24 V12', 'hullDark', 3, no='cap'), c(50, 9, 5, 'primary', no='cap', a='blink'),
    s('M33 74 Q21 79 19 91', 'hullShade', 6.4, g='armL'), c(18.6, 92, 5.2, 'hull', g='armL'),
    s('M67 74 Q79 79 81 91', 'hullShade', 6.4, g='armR'), c(81.4, 92, 5.2, 'hull', g='armR'),
    r(31, 66, 38, 36, 15, 'hull'), p('M31 86 H69 A15 16 0 0 1 54 102 H46 A15 16 0 0 1 31 86 Z', 'hullShade'),
    c(50, 82, 6.4, 'hullDark'), c(50, 82, 4, 'success', st=['idle', 'happy', 'celebrating']), c(50, 82, 4, 'primary', st=['focused']), c(50, 82, 4, 'calm', st=['sleepy']), c(50, 82, 4, 'warning', st=['worried']),
    r(12, 34, 10, 18, 5, 'primary'), r(78, 34, 10, 18, 5, 'primary'),
    r(17, 20, 66, 47, 20, 'hull'), p('M17 47 H83 A20 20 0 0 1 63 67 H37 A20 20 0 0 1 17 47 Z', 'hullShade'),
    r(24, 26, 52, 33, 14, 'visor'),
    # idle
    e(39, 40, 4.4, 6, 'windowLit', st=['idle'], a='eye', ax=50, ay=40), e(61, 40, 4.4, 6, 'windowLit', st=['idle'], a='eye', ax=50, ay=40), s('M45 51 Q50 54 55 51', 'windowLit', 2.4, st=['idle']),
    s('M33 43 Q39 34 45 43 M55 43 Q61 34 67 43', 'windowLit', 3.4, st=['happy']), s('M43 49.5 Q50 56 57 49.5', 'windowLit', 2.8, st=['happy']),
    p('M34 38.6 H44.4 V41 A5.2 5.4 0 0 1 34 41 Z M55.6 38.6 H66 V41 A5.2 5.4 0 0 1 55.6 41 Z', 'windowLit', st=['focused']), s('M33.4 34.6 H45 M55 34.6 H66.6', 'windowLit', 2.2, st=['focused']), s('M46.5 52 H53.5', 'windowLit', 2.4, st=['focused']),
    s('M34 41 Q39 45.4 44 41 M56 41 Q61 45.4 66 41', 'windowLit', 3, st=['sleepy']), e(50, 51.6, 2.6, 2.2, 'windowLit', st=['sleepy']),
    s('M84 22 H91 L84 30 H91', 'calm', 2.4, st=['sleepy'], a='drift', ax=87, ay=26), s('M94 8 H99 L94 14 H99', 'calm', 2, st=['sleepy'], a='drift', ax=96, ay=11),
    e(39, 42, 3.6, 4.8, 'windowLit', st=['worried'], a='eye', ax=50, ay=42), e(61, 42, 3.6, 4.8, 'windowLit', st=['worried'], a='eye', ax=50, ay=42), s('M33.6 35.4 L43 32.4 M66.4 35.4 L57 32.4', 'windowLit', 2.2, st=['worried']), s('M45.5 53 Q50 49.4 54.5 53', 'windowLit', 2.4, st=['worried']),
    p(star(39, 40, 7, 3.1) + ' ' + star(61, 40, 7, 3.1), 'windowLit', st=['celebrating'], a='pulse', ax=50, ay=40), p('M43.5 48.6 H56.5 A6.5 6.8 0 0 1 43.5 48.6 Z', 'area5', st=['celebrating']),
    # outfits: equipped key is the state
    r(31, 63, 38, 9, 4.5, 'area5', st=['scarf']), p('M56 68 L67 70 L63 90 L53 87 Z', 'area5', st=['scarf'], a='sway', ax=60, ay=68), s('M54.4 80 L64.8 82.6', 'hull', 2, st=['scarf'], a='sway', ax=60, ay=68),
    p('M25 23 Q27 4 50 4 Q73 4 75 23 Z', 'panel', st=['cap']), r(21, 20, 58, 6.4, 3.2, 'hullDark', st=['cap']), p(star(50, 13, 5.6, 2.5), 'warning', st=['cap']),
    s('M17 36 A33 30 0 0 1 83 36', 'area6', 5.4, st=['headphones']), r(8, 31, 14, 24, 7, 'area6', st=['headphones']), r(78, 31, 14, 24, 7, 'area6', st=['headphones']),
    *[c(27 + dx, 20 + dy, 4.4, 'area5', st=['flower']) for dx, dy in ((0, -5.6), (5.4, -1.8), (3.4, 4.6), (-3.4, 4.6), (-5.4, -1.8))], c(27, 20, 3.4, 'warning', st=['flower']),
]
decor = { # 40 x 40, standing on y = 40
    'flag': [s('M10 40 V4', 'hullDark', 2.4), p('M11 5 Q19 1 26 5 T38 5 V18 Q31 22 25 18 T11 18 Z', 'area1', a='sway', ax=11, ay=12), c(10, 3.4, 2.4, 'warning')],
    'lamp': [c(20, 22, 15, 'windowLit', o=.22, a='pulse'), s('M20 4 V12', 'hullDark', 2), p('M12 14 Q20 6 28 14 Z', 'hullDark'), r(13, 14, 14, 16, 3, 'windowLit'), s('M20 14 V30', 'hullDark', 1.4), r(11, 29, 18, 4, 2, 'hullDark')],
    'antenna': [s('M20 40 V10', 'area8', 2.6), s('M10 16 H30 M13 23 H27 M16 30 H24', 'area8', 2.2), c(20, 7, 3.2, 'area1', a='blink')],
    'garden': [c(9, 23, 5, 'success'), c(18, 20, 6, 'area3'), c(28, 22, 5.6, 'success'), c(8, 18, 2.4, 'area5'), c(18, 14, 2.6, 'warning'), c(29, 17, 2.4, 'area5'), r(3, 26, 34, 10, 3, 'area8'), r(3, 26, 34, 3, 1.5, 'hull')],
    'telescope': [s('M20 24 L11 40 M20 24 L29 40 M20 24 V40', 'hullDark', 2.4), p('M6 22 L30 6 L35 13.4 L11 29 Z', 'hull'), p('M28 7.4 L33 4 L38.4 12 L33.4 15.4 Z', 'panel'), c(20, 22, 3, 'area1')],
    'beacon': [c(20, 9, 13, 'windowLit', o=.28, a='pulse'), p('M12 40 L16 16 H24 L28 40 Z', 'hull'), p('M20 16 H24 L28 40 H20 Z', 'hullShade'), p('M15 22 H25 L25.8 27 H14.2 Z', 'area1'), p('M13.6 31 H26.4 L27.2 36 H12.8 Z', 'area1'), r(13, 13, 14, 3.4, 1.4, 'hullDark'), r(15.6, 4.6, 8.8, 8.8, 2.4, 'windowLit', a='blink'), p('M14 5.4 Q20 -1.6 26 5.4 Z', 'hullDark')],
    'kite': [s('M20 24 Q14 32 22 36 T20 48', 'hullDark', 1.4, a='sway', ax=20, ay=24), p('M20 0 L33 12 L20 28 L7 12 Z', 'panel', a='sway', ax=20, ay=14), p('M20 0 L33 12 H7 Z', 'calm', a='sway', ax=20, ay=14), s('M20 0 V28 M7 12 H33', 'hull', 1.2, a='sway', ax=20, ay=14)],
}
badge = [ # 100 x 100, level = rank
    s('M50 6 A44 44 0 1 1 49.9 6', 'warning', 2, l=7, o=.9), c(81, 19, 3.6, 'warning', l=7),
    p('M22 44 Q2 34 0 50 Q10 52 12 58 Q4 58 4 63 Q14 70 28 64 Z M78 44 Q98 34 100 50 Q90 52 88 58 Q96 58 96 63 Q86 70 72 64 Z', 'hullShade', l=2),
    p('M50 12 L80 23 V50 Q80 74 50 88 Q20 74 20 50 V23 Z', 'hullDark'), p('M50 17 L75.6 26.4 V50 Q75.6 70.4 50 83 Q24.4 70.4 24.4 50 V26.4 Z', 'panel'), p('M50 17 L75.6 26.4 V50 Q75.6 70.4 50 83 Z', 'visor', o=.22),
    p(star(50, 48, 17, 5, 4), 'hull', l=3), p(star(50, 48, 11, 4, 4, -45), 'calm', l=3), p('M36 52 L50 38 L64 52 V59 L50 45 L36 59 Z', 'hull', u=2),
    s('M34 66 Q50 76 66 66', 'warning', 3, l=4), p(star(50, 29, 5.4, 2.4), 'warning', l=5), p(star(37, 32, 4, 1.8) + ' ' + star(63, 32, 4, 1.8), 'warning', l=6),
]
drift = [ # 140 x 100, level = remaining strength 1..5
    e(34, 66, 30, 20, 'area6', o=.45, l=3, a='float'), e(108, 64, 28, 19, 'area6', o=.45, l=4, a='float'), e(72, 34, 40, 24, 'hullDark', o=.75, l=5, a='float'),
    e(70, 56, 46, 30, 'area6', o=.7, l=2), e(70, 58, 34, 25, 'hullDark'), e(48, 72, 22, 14, 'area6', o=.8), e(94, 74, 20, 12, 'area6', o=.8, l=2),
    e(59, 55, 5, 6.4, 'windowLit', a='eye', ax=70, ay=55), e(81, 55, 5, 6.4, 'windowLit', a='eye', ax=70, ay=55), s('M63 69 Q70 65 77 69', 'windowLit', 2.6),
    r(14, 26, 11, 17, 3, 'windowDim', l=3, a='float'), r(16, 29, 7, 9, 1, 'calm', l=3, a='float'), r(116, 22, 11, 17, 3, 'windowDim', l=4, a='float'), r(118, 25, 7, 9, 1, 'area5', l=4, a='float'), r(92, 6, 9, 14, 2.5, 'windowDim', l=5, a='float'), r(93.6, 8.4, 6, 7.6, 1, 'area3', l=5, a='float'),
]
backlog = [
    r(46, 4, 24, 20, 3, 'area8', l=5), s('M46 11 H70', 'hullDark', 1.6, l=5, o=.5), r(34, 26, 28, 24, 3, 'area4', l=4), s('M34 34 H62', 'hullDark', 1.6, l=4, o=.45), r(66, 24, 30, 26, 3, 'area8', l=3), s('M66 33 H96', 'hullDark', 1.6, l=3, o=.5),
    r(16, 52, 34, 32, 3, 'area8', l=2), s('M16 62 H50', 'hullDark', 1.8, l=2, o=.5), r(90, 54, 32, 30, 3, 'area4', l=2), s('M90 63 H122', 'hullDark', 1.8, l=2, o=.45),
    r(48, 48, 44, 38, 4, 'area8'), r(48, 48, 44, 7, 3.5, 'hullDark', o=.35), e(62, 66, 4, 5.4, 'windowLit', a='eye', ax=70, ay=66), e(78, 66, 4, 5.4, 'windowLit', a='eye', ax=70, ay=66), s('M65 78 H75', 'windowLit', 2.4),
    r(8, 85, 124, 5, 2.5, 'hullDark', o=.5),
]
ART = {
    'modules': {'sleepPod': sleep_pod, 'gymBay': gym_bay, 'library': library, 'workDeck': work_deck, 'focusDome': focus_dome, 'commsTower': comms_tower, 'greenhouse': greenhouse},
    'core': core, 'solar': solar, 'juno': juno, 'decor': decor, 'badge': badge, 'drift': drift, 'backlog': backlog,
}
# Scene, 390 x 440. Module boxes are 100 x 100, scaled by 0.96. Slot 0 is the top.
SCENE = {'w': 390, 'h': 440, 'scale': .96, 'core': [175, 92], 'solar': [30, 366],
    'slots': [[147, 14], [34, 96], [260, 96], [34, 196], [260, 196], [34, 292], [260, 292]],
    'decor': {'flag': [232, 48], 'lamp': [137, 158], 'antenna': [214, 338], 'garden': [212, 158], 'telescope': [140, 330], 'kite': [326, 34], 'beacon': [22, 46]}}
COLORS = sorted({x[2] for v in ART.values() for g in (v.values() if isinstance(v, dict) else [v]) for x in g})

def dart(v):
    if isinstance(v, bool): return 'true' if v else 'false'
    if isinstance(v, str): return "'" + v + "'"
    if isinstance(v, (int, float)): return repr(v)
    if isinstance(v, dict): return '{' + ', '.join(f"'{k}': {dart(x)}" for k, x in v.items()) + '}'
    return '[' + ', '.join(map(dart, v)) + ']'
def dart_shape(x):
    k, a, col, o = x
    nums = a if k in 'rce' else ([a[1]] if k == 's' else [])
    path = a if k == 'p' else (a[0] if k == 's' else None)
    args = [f"'{k}'", dart(nums), f"'{col}'"]
    if path: args.append("path: '" + path + "'")
    names = {'l': 'from', 'u': 'to', 'o': 'opacity', 'a': 'anim', 'ax': 'ox', 'ay': 'oy', 'st': 'states', 'no': 'hideWith', 'g': 'group'}
    args += [f'{names[q]}: {dart(v)}' for q, v in o.items()]
    return 'Shape(' + ', '.join(args) + ')'
def write():
    out = ["// Generated by tool/gen_art.py. Do not edit.", "// dart format off", "import 'art.dart';", ""]
    def emit(name, v):
        if isinstance(v, dict): out.append(f'const {name} = <String, List<Shape>>{{'); [out.append(f"  '{k}': [\n    " + ',\n    '.join(map(dart_shape, g)) + ',\n  ],') for k, g in v.items()]; out.append('};')
        else: out.append(f'const {name} = <Shape>[\n  ' + ',\n  '.join(map(dart_shape, v)) + ',\n];')
    for n, v in ART.items(): emit(n + 'Art', v)
    out.append(f"const sceneSlots = <(double, double)>[{', '.join(f'({a}, {b})' for a, b in SCENE['slots'])}];")
    out.append('const decorSpots = <String, (double, double)>{' + ', '.join(f"'{k}': ({a}, {b})" for k, (a, b) in SCENE['decor'].items()) + '};')
    open(os.path.join(ROOT, 'lib/features/game/art.gen.dart'), 'w').write('\n'.join(out) + '\n')
    os.makedirs(os.path.join(ROOT, 'web_dashboard/src/art'), exist_ok=True)
    json.dump({**ART, 'scene': SCENE}, open(os.path.join(ROOT, 'web_dashboard/src/art/art.gen.json'), 'w'), separators=(',', ':'))

def svg(shapes, level=5, states=(), dark=True, w=100, h=100, pad=14):
    """Preview only."""
    tok = json.load(open(os.path.join(ROOT, 'design/tokens.json')))['color']; m = 'dark' if dark else 'light'
    col = lambda n: '#0F1422' if n == 'visor' else tok[n][m]
    out = []
    for k, a, cc, o in shapes:
        if o.get('l', 1) > level or o.get('u', 9) < level or ('st' in o and not set(o['st']) & set(states)) or o.get('no') in states: continue
        f = f'opacity="{o.get("o", 1)}"'
        if k == 'r': out.append(f'<rect x="{a[0]}" y="{a[1]}" width="{a[2]}" height="{a[3]}" rx="{a[4]}" fill="{col(cc)}" {f}/>')
        if k == 'c': out.append(f'<circle cx="{a[0]}" cy="{a[1]}" r="{a[2]}" fill="{col(cc)}" {f}/>')
        if k == 'e': out.append(f'<ellipse cx="{a[0]}" cy="{a[1]}" rx="{a[2]}" ry="{a[3]}" fill="{col(cc)}" {f}/>')
        if k == 'p': out.append(f'<path d="{a}" fill="{col(cc)}" {f}/>')
        if k == 's': out.append(f'<path d="{a[0]}" fill="none" stroke="{col(cc)}" stroke-width="{a[1]}" stroke-linecap="round" stroke-linejoin="round" {f}/>')
    return f'<svg viewBox="{-pad} {-pad} {w+2*pad} {h+2*pad}" width="200" height="{200*(h+2*pad)/(w+2*pad):.0f}">' + ''.join(out) + '</svg>'
def preview(path):
    rows = []
    for dark in (True, False):
        bg = '#1b2540' if dark else '#dfe6ee'
        cells = [svg(g, l, dark=dark) for g in ART['modules'].values() for l in (1, 3, 5)]
        cells += [svg(juno, 9, [st] + ([fit] if fit else []), dark, 100, 122) for st, fit in (('idle', ''), ('happy', 'scarf'), ('focused', 'headphones'), ('sleepy', ''), ('worried', 'flower'), ('celebrating', 'cap'))]
        cells += [svg(g, dark=dark, w=40, h=40) for g in decor.values()] + [svg(badge, l, dark=dark) for l in range(1, 8)] + [svg(b, l, dark=dark, w=140) for b in (drift, backlog) for l in (1, 3, 5)]
        rows.append(f'<div style="background:{bg};display:flex;flex-wrap:wrap;gap:6px;padding:10px">' + ''.join(cells) + '</div>')
    open(path, 'w').write('<body style="margin:0;width:2100px">' + ''.join(rows))
if __name__ == '__main__': preview(sys.argv[2]) if len(sys.argv) > 2 else write()
