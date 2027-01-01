import { test as base, expect, type Page } from '@playwright/test';
import { spawn, type ChildProcess } from 'node:child_process';
import { networkInterfaces } from 'node:os';
import { createInterface } from 'node:readline';

/** The real backend in its own process, standing in for the phone. */
export class Phone {
  private n = 0;
  private waiting = new Map<number, (v: Record<string, unknown>) => void>();
  pairing: { pairing: string; browser: string } | null = null;
  port = 0;
  private constructor(private p: ChildProcess) {}

  static async start(port: number, args: string[] = []): Promise<Phone> {
    const p = spawn('dart', ['run', 'tool/dev_server.dart', '--control', '--port', String(port), ...args], { cwd: '..', stdio: ['pipe', 'pipe', 'inherit'] });
    const phone = new Phone(p);
    await new Promise<void>((ok, no) => {
      p.on('exit', (c) => no(new Error(`server stopped (${c})`)));
      createInterface({ input: p.stdout! }).on('line', (l) => {
        if (!l.startsWith('{')) return;
        const j = JSON.parse(l) as Record<string, unknown>;
        if (j.ready) { phone.port = j.port as number; ok(); }
        else if (j.pairing) phone.pairing = j as never;
        else phone.waiting.get(j.id as number)?.(j);
      });
    });
    return phone;
  }
  send(m: Record<string, unknown>): Promise<Record<string, unknown>> {
    const id = ++this.n;
    return new Promise((ok) => {
      this.waiting.set(id, ok);
      this.p.stdin!.write(`${JSON.stringify({ ...m, id })}\n`);
    });
  }
  run = async (name: string, args: Record<string, unknown> = {}) => (await this.send({ run: name, args })).value as Record<string, unknown>;
  suspend = () => this.send({ do: 'suspend' });
  resume = () => this.send({ do: 'resume' });
  start = () => this.send({ do: 'start' });
  forward = (min: number) => this.send({ do: 'forward', min });
  answer = (w: 'once' | 'trust' | 'deny') => this.send({ do: 'answer', with: w });
  stop() {
    this.p.removeAllListeners('exit');
    this.p.stdin!.end();
    this.p.kill();
  }
}

export const lan = Object.values(networkInterfaces()).flat().find((a) => a && a.family === 'IPv4' && !a.internal && !a.address.startsWith('169.254'))?.address;

export async function pair(page: Page, phone: Phone, host = 'localhost', how: 'once' | 'trust' = 'trust') {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto(`http://${host}:${phone.port}/`);
  await page.getByRole('button', { name: 'Connect to the phone' }).click();
  await expect(page.getByTestId('code')).toBeVisible();
  await expect.poll(() => phone.pairing?.pairing).toBe(await page.getByTestId('code').textContent());
  await phone.answer(how);
  await expect(page.getByTestId('status')).toHaveText('Phone connected');
}

export const test = base.extend<{ phone: Phone; options: string[]; problems: string[] }>({
  options: [[], { option: true }],
  phone: async ({ options }, use, info) => {
    const phone = await Phone.start(Number(process.env.E2E_PORT ?? 21000) + info.parallelIndex * 100 + info.workerIndex * 7 + (info.retry ? 50 : 0), options);
    await use(phone);
    phone.stop();
  },
  /** Any script error or blocked resource fails the test. */
  problems: [async ({ page }, use) => {
    const l: string[] = [];
    page.on('pageerror', (e) => l.push(e.message));
    page.on('console', (m) => { if (m.type() === 'error' && !/ERR_|WebSocket|Failed to load resource/.test(m.text())) l.push(m.text()); });
    page.on('request', (r) => { if (!/^(http:\/\/(localhost|127|\d+\.)|data:|blob:|ws:)/.test(r.url())) l.push(`outside request ${r.url()}`); });
    await use(l);
    expect(l).toEqual([]);
  }, { auto: true }],
});
export { expect };
