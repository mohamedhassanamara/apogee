/** Browsers slow down timers of hidden tabs to one a minute. A worker keeps the second, so the end is never late. */
let t: ReturnType<typeof setInterval> | undefined;
onmessage = (e: MessageEvent<boolean>) => {
  clearInterval(t);
  if (e.data) t = setInterval(() => postMessage(0), 250);
};
