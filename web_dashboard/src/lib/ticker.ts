import TickWorker from './tick.worker?worker';

const subs = new Set<() => void>();
const beat = () => subs.forEach((f) => f());
let worker: Worker | null = null, plain: ReturnType<typeof setInterval> | undefined;

/** Loaded at the start, because the file comes from the phone and the phone may leave. */
export function loadTicker() {
  try {
    const w = new TickWorker();
    w.onmessage = beat;
    w.onerror = () => { worker = null; if (subs.size) run(true); };
    worker = w;
  } catch {
    worker = null;
  }
}
function run(on: boolean) {
  clearInterval(plain);
  if (worker) worker.postMessage(on);
  else if (on) plain = setInterval(beat, 250);
}
/** Calls [f] four times a second, also in a hidden tab. */
export function onTick(f: () => void) {
  subs.add(f);
  if (subs.size === 1) run(true);
  return () => {
    subs.delete(f);
    if (!subs.size) run(false);
  };
}
