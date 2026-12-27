import { chromium, defineConfig } from '@playwright/test';
import { existsSync, readdirSync } from 'node:fs';
import { homedir } from 'node:os';

/** Uses the matching browser when installed, otherwise the newest headless one already on this Mac. */
function browser(): string | undefined {
  if (existsSync(chromium.executablePath())) return undefined;
  const cache = `${homedir()}/Library/Caches/ms-playwright`;
  const dir = existsSync(cache) ? readdirSync(cache).filter((d) => d.startsWith('chromium_headless_shell-')).sort().at(-1) : undefined;
  return dir && `${cache}/${dir}/chrome-headless-shell-mac-arm64/chrome-headless-shell`;
}

export default defineConfig({
  testDir: 'e2e',
  timeout: 30000,
  workers: 4,
  fullyParallel: true,
  reporter: 'line',
  use: { viewport: { width: 1280, height: 800 }, trace: 'retain-on-failure', actionTimeout: 5000, launchOptions: { executablePath: browser() } },
});
