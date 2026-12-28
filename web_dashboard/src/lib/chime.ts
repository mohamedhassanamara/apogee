let ctx: AudioContext | null = null;

/** Browsers allow sound only after a click or a key, so the first one prepares it. */
export function allowSound() {
  const ready = () => {
    try {
      ctx ??= new AudioContext();
      if (ctx.state === 'suspended') void ctx.resume();
    } catch {
      /* no sound on this computer */
    }
  };
  for (const e of ['pointerdown', 'keydown']) window.addEventListener(e, ready, { passive: true });
}

/** Three soft notes, made here: no file to load. Upwards for the end of focus, downwards for the end of a break. */
export async function chime(up: boolean) {
  if (!ctx) return;
  if (ctx.state === 'suspended') await ctx.resume().catch(() => {});
  const c = ctx, notes = [523.25, 659.25, 783.99];
  (up ? notes : notes.reverse()).forEach((hz, i) => {
    const at = c.currentTime + 0.05 + i * 0.28, tone = c.createOscillator(), gain = c.createGain();
    tone.type = 'sine';
    tone.frequency.value = hz;
    gain.gain.setValueAtTime(0.0001, at);
    gain.gain.exponentialRampToValueAtTime(0.22, at + 0.03);
    gain.gain.exponentialRampToValueAtTime(0.0001, at + 1.3);
    tone.connect(gain).connect(c.destination);
    tone.start(at);
    tone.stop(at + 1.4);
  });
}
