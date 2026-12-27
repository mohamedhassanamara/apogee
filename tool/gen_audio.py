"""Generates every sound of the app from noise and sine waves. No recordings, no licences.
python3 tool/gen_audio.py  ->  assets/audio/*.caf"""
import math, os, random, struct, subprocess, sys, tempfile, wave
from concurrent.futures import ProcessPoolExecutor
SR, OUT = 22050, os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')
TAU = 2 * math.pi

def save(name, x, peak):
    m = max(map(abs, x)) or 1
    with tempfile.NamedTemporaryFile(suffix='.wav', delete=False) as f: path = f.name
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(v / m * peak * 32767)) for v in x))
    subprocess.run(['afconvert', '-f', 'caff', '-d', 'ima4', path, os.path.join(OUT, name + '.caf')], check=True)
    os.unlink(path)

def seamless(x, fade):
    """Cross-fades the tail into the head, so the loop has no seam."""
    n = len(x) - fade
    return [x[i] * math.sin(i / fade * math.pi / 2) + x[n + i] * math.cos(i / fade * math.pi / 2) if i < fade else x[i] for i in range(n)]

def low(x, hz):
    a, y, out = 1 - math.exp(-TAU * hz / SR), 0.0, []
    for v in x:
        y += a * (v - y); out.append(y)
    return out

def noise(n, r): return [r.uniform(-1, 1) for _ in range(n)]
def slow(i, periods, total, depth, phase=0.0): return 1 - depth / 2 + depth / 2 * math.sin(TAU * periods * i / total + phase)

def loop(name):
    r, secs, fade = random.Random(name), 12, SR
    n = SR * secs + fade
    w = noise(n, r)
    if name == 'brown':
        x = low(low(w, 90), 400)
    elif name == 'rain':
        base = [a - b for a, b in zip(low(w, 5200), low(w, 700))]
        x = [v * 0.5 for v in base]
        for _ in range(secs * 26):
            at, f, g = r.randrange(n - 900), r.uniform(900, 3200), r.uniform(0.05, 0.4) ** 1.5
            for i in range(800): x[at + i] += g * math.exp(-i / 90) * math.sin(TAU * f * i / SR)
    elif name == 'engine':
        hum = low(w, 160)
        x = [hum[i] * 3 + 0.5 * math.sin(TAU * 55 * i / SR) + 0.25 * math.sin(TAU * 110 * i / SR + 1) * slow(i, 3, n, .4) + 0.12 * math.sin(TAU * 82.5 * i / SR) for i in range(n)]
    elif name == 'ocean':
        a, b = low(w, 420), low(w, 2600)
        x = []
        for i in range(n):
            s = (0.5 + 0.5 * math.sin(TAU * 2 * i / (SR * secs) - 1)) ** 2
            x.append(a[i] * (0.5 + s) * 1.6 + b[i] * s * 0.7)
    elif name == 'wind':
        x, y, z = [], 0.0, 0.0
        for i, v in enumerate(w):
            f = 420 + 260 * math.sin(TAU * 2 * i / (SR * secs)) + 120 * math.sin(TAU * 5 * i / (SR * secs) + 1)
            k = 2 * math.sin(math.pi * f / SR)
            y += k * z; z += k * (v * 0.25 - y - 0.22 * z)
            x.append(z * slow(i, 3, SR * secs, .7))
    else:  # fire
        x = [v * 1.6 for v in low(low(w, 240), 900)]
        for _ in range(secs * 9):
            at, g, d = r.randrange(n - 1500), r.uniform(.08, .5), r.uniform(20, 130)
            for i in range(1200): x[at + i] += g * math.exp(-i / d) * r.uniform(-1, 1)
    save(name, seamless(x, fade), 0.5)

def tone(notes, secs, attack=0.006, bright=0.25):
    """notes: (start, hz, gain, decay)."""
    x = [0.0] * int(SR * secs)
    for start, hz, g, decay in notes:
        for i in range(int(start * SR), len(x)):
            t = i / SR - start
            e = min(1, t / attack) * math.exp(-t / decay)
            x[i] += g * e * (math.sin(TAU * hz * t) + bright * math.sin(TAU * hz * 2 * t) * math.exp(-t / decay) + bright * .4 * math.sin(TAU * hz * 3.01 * t) * math.exp(-t * 2 / decay))
    tail = int(SR * .02)
    for i in range(tail): x[-1 - i] *= i / tail
    return x

SFX = {
    'tick': ([(0, 1250, .5, .02)], .09, .35),
    'done': ([(0, 587, .6, .12), (.07, 880, .7, .2)], .6, .55),
    'coin': ([(0, 1175, .5, .07), (.06, 1568, .6, .22)], .55, .45),
    'streak': ([(0, 440, .5, .16), (.1, 554, .5, .16), (.2, 659, .6, .35)], 1.0, .55),
    'levelUp': ([(0, 392, .5, .2), (.12, 494, .5, .2), (.24, 587, .5, .24), (.36, 784, .7, .7), (.36, 587, .3, .7)], 1.8, .6),
    'dock': ([(0, 98, .9, .25), (.18, 196, .5, .4), (.42, 392, .4, .5), (.5, 588, .35, .6)], 1.4, .6),
    'soft': ([(0, 523, .4, .25)], .5, .35),
    'alert': ([(0, 330, .6, .12), (.14, 277, .6, .2)], .6, .5),
}
def effect(name):
    n, s, peak = SFX[name]
    save('sfx_' + name, tone(n, s), peak)

def alarm(_):
    beat = [(b + d, f, .6, .35) for b in [i * 1.2 for i in range(23)] for d, f in ((0, 659), (.16, 784), (.32, 988))]
    x = tone(beat, 28, bright=.4)
    save('alarm', [v * min(1, .35 + i / SR / 14) for i, v in enumerate(x)], .95)

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    jobs = [(loop, n) for n in ('rain', 'brown', 'engine', 'ocean', 'wind', 'fire')] + [(effect, n) for n in SFX] + [(alarm, '')]
    with ProcessPoolExecutor(8) as p:
        for f in [p.submit(fn, a) for fn, a in jobs]: f.result()
