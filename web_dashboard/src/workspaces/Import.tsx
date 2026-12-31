import { useQuery } from '@tanstack/react-query';
import { ClipboardCopy, OctagonAlert, TriangleAlert } from 'lucide-react';
import { useEffect, useState } from 'react';
import { get, post, type AiPreview } from '../api/client';
import { run, useOnline } from '../api/store';
import { msg, tr } from '../i18n';
import { dayMini, duration, hhmm } from '../lib/day';
import { copyText } from '../lib/id';
import { priorityName } from '../shell/TaskDrawer';
import { Card, Empty } from '../ui';
import { recurrenceText } from '../shell/Capture';

const KINDS = ['goals', 'projects', 'tasks', 'habits', 'routines'] as const;
type Kind = (typeof KINDS)[number];

export function Import() {
  const online = useOnline();
  const prompt = useQuery({ queryKey: ['prompt'], queryFn: () => get<{ prompt: string }>('ai/prompt').then((r) => r.prompt) }).data;
  const [text, setText] = useState(''), [view, setView] = useState<AiPreview | null>(null), [skip, setSkip] = useState<Set<string>>(new Set());
  const [copied, setCopied] = useState<'yes' | 'no' | null>(null), [busy, setBusy] = useState(false);
  useEffect(() => {
    setSkip(new Set());
    if (!text.trim() || !online) return setView(null);
    const t = setTimeout(() => post<AiPreview>('ai/preview', { text }).then(setView, () => setView(null)), 250);
    return () => clearTimeout(t);
  }, [text, online]);
  const names: Record<Kind, string> = { goals: tr('Goals'), projects: tr('Projects'), tasks: tr('Tasks'), habits: tr('Habits'), routines: tr('Routines') };
  const total = view ? KINDS.reduce((n, k) => n + view[k].length, 0) : 0, n = total - skip.size;
  const detail = (k: Kind, x: Record<string, unknown>): string => {
    const l: string[] = [], add = (v: unknown, f: (v: never) => string) => { if (v !== undefined && v !== null && v !== '' && v !== 0) l.push(f(v as never)); };
    if (k === 'tasks') {
      add(x.project, (v: string) => v); add(x.scheduledDay, (v: string) => dayMini(v)); add(x.scheduledMin, (v: number) => hhmm(v)); add(x.dueDay, (v: string) => tr('Due {day}', { day: dayMini(v) })); add(x.estimateMin, (v: number) => duration(v)); add(x.priority, (v: number) => tr('Priority {n}', { n: priorityName(v) }));
      add((x.subtasks as unknown[] | undefined)?.length, (v: number) => tr('{n, plural, one{# step} other{# steps}}', { n: v }));
      add(x.recurrence, (v: Record<string, unknown>) => recurrenceText(v));
    } else if (k === 'goals') { add(x.targetValue, (v: number) => tr('Target {n}', { n: `${v} ${(x.unit as string) ?? ''}`.trim() })); add(x.deadline, (v: string) => tr('Until {day}', { day: dayMini(v) })); add((x.milestones as unknown[] | undefined)?.length, (v: number) => tr('{n, plural, one{# milestone} other{# milestones}}', { n: v })); }
    else if (k === 'projects') add(x.goal, (v: string) => tr('For {goal}', { goal: v }));
    else if (k === 'habits') { add(x.cue, (v: string) => v); add(x.minLabel, (v: string) => tr('At least: {what}', { what: v })); }
    else add((x.steps as { title: string }[] | undefined)?.map((s) => s.title).join(', '), (v: string) => v);
    return l.join(' · ');
  };
  const save = async () => {
    setBusy(true);
    const r = await run('ai.import', { text, skip: [...skip] });
    setBusy(false);
    if (r) { setText(''); setView(null); }
  };
  return (
    <div className="grid cols2 start">
      <div className="col" style={{ gap: 14 }}>
        <Card title={tr('1. Ask any AI assistant')}>
          <p className="muted" style={{ marginBottom: 12 }}>{tr('Copy the prompt, add what you want to achieve at the end, and send it to the assistant you like. Apogee itself never talks to one.')}</p>
          <button type="button" className="btn primary" data-tour="import.copy" disabled={!prompt} onClick={() => void copyText(prompt!).then((ok) => setCopied(ok ? 'yes' : 'no'))}><ClipboardCopy size={16} />{copied === 'yes' ? tr('Copied') : tr('Copy prompt for AI')}</button>
          <details open={copied === 'no'} style={{ marginTop: 12 }}><summary className="muted small">{copied === 'no' ? tr('Copying was blocked. Select the text here.') : tr('Show the prompt')}</summary><textarea className="field mono" rows={9} readOnly aria-label={tr('Prompt')} value={prompt ?? ''} onFocus={(e) => e.target.select()} /></details>
        </Card>
        <Card title={tr('2. Paste the answer')}>
          <textarea className="field mono" data-tour="import.paste" rows={13} aria-label={tr('Answer of the assistant')} placeholder={tr('Paste everything, the text around the plan does not matter.')} value={text} onChange={(e) => setText(e.target.value)} />
        </Card>
      </div>
      <Card title={tr('3. Check and import')} action={view && total > 0 && <button type="button" className="btn primary" data-tour="import.save" disabled={!view.ok || !n || busy} onClick={() => void save()}>{tr('{n, plural, one{Import # item} other{Import # items}}', { n })}</button>} testId="ai-preview">
        {!view && <Empty title={tr('Nothing to check yet')} text={online ? tr('You will see every goal, task and habit here before anything is created.') : tr('The phone checks the plan. Open Apogee to continue.')} />}
        {view?.problems.map((p, i) => <div key={i} className={`problem ${p.blocking ? 'bad' : 'warn'}`}>{p.blocking ? <OctagonAlert size={16} /> : <TriangleAlert size={16} />}<span>{msg(p.message)}</span></div>)}
        {view && KINDS.filter((k) => view[k].length).map((k) => (
          <section key={k} style={{ marginTop: 12 }}>
            <h3 className="muted">{names[k]} <span className="num">{view[k].length}</span></h3>
            {view[k].map((x, i) => {
              const id = `${k}:${i}`;
              return <label key={id} className="li first"><input type="checkbox" checked={!skip.has(id)} onChange={() => { const s = new Set(skip); if (!s.delete(id)) s.add(id); setSkip(s); }} /><span className="grow"><span className="strong">{String(x.title)}</span><br /><span className="faint small num">{detail(k, x)}</span></span></label>;
            })}
          </section>
        ))}
        {view?.ok && <p className="faint small" style={{ marginTop: 12 }}>{tr('Everything arrives as one step, so one undo removes all of it.')}</p>}
      </Card>
    </div>
  );
}
