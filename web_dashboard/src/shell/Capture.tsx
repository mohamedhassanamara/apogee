import { useEffect, useState } from 'react';
import { post } from '../api/client';
import { run, useOnline } from '../api/store';
import { tr } from '../i18n';
import { dayShort, duration, hhmm, isoWeekday } from '../lib/day';
import { Dialog } from '../ui';

interface Part { kind: string; start: number; end: number; value: unknown }

export function partText(p: Part): string {
  const v = p.value;
  switch (p.kind) {
    case 'day': return dayShort(v as string);
    case 'due': return tr('Due {day}', { day: dayShort(v as string) });
    case 'time': return hhmm(v as number);
    case 'duration': return duration(v as number);
    case 'priority': return tr('Priority {n}', { n: [tr('none'), tr('low'), tr('medium'), tr('high')][v as number] });
    case 'tag': return `#${v}`;
    case 'energy': return tr('{level} energy', { level: tr(v as string) });
    default: return recurrenceText(v as Record<string, unknown>);
  }
}
export function recurrenceText(r: Record<string, unknown> | null): string {
  if (!r) return tr('Does not repeat');
  const n = (r.interval as number | undefined) ?? 1;
  switch (r.kind) {
    case 'daily': return tr('Every day');
    case 'weekdays': return (r.days as number[] | undefined)?.length ? (r.days as number[]).map(isoWeekday).join(', ') : tr('Weekdays');
    case 'monthly': return tr('Every month');
    case 'afterDone': return tr('{n, plural, one{# day after done} other{# days after done}}', { n });
    default: return tr('{n, plural, one{Every day} other{Every # days}}', { n });
  }
}

/** One line in, parsed on the phone while typing. Works without the phone too, then the text is parsed when it wakes. */
export function Capture({ onClose }: { onClose: () => void }) {
  const [text, setText] = useState('');
  const [ignore, setIgnore] = useState<number[]>([]);
  const [parsed, setParsed] = useState<{ title: string; parts: Part[] } | null>(null);
  const online = useOnline();
  useEffect(() => {
    if (!text.trim() || !online) return setParsed(null);
    const t = setTimeout(() => post<{ title: string; parts: Part[] }>('parse', { text }).then(setParsed, () => {}), 90);
    return () => clearTimeout(t);
  }, [text, online]);
  const save = () => {
    if (!text.trim()) return;
    void run('task.capture', { text: text.trim(), ignore });
    onClose();
  };
  return (
    <Dialog title={tr('New task')} onClose={onClose}>
      <form className="col" onSubmit={(e) => { e.preventDefault(); save(); }}>
        <input className="field" autoFocus aria-label={tr('Task')} placeholder={tr('Send report tomorrow 3pm 45m #work !high')} value={text} onChange={(e) => { setText(e.target.value); setIgnore([]); }} style={{ fontSize: 16, minHeight: 44 }} />
        <div className="row wrap" style={{ minHeight: 28 }}>
          {parsed?.parts.map((p) => {
            const off = ignore.includes(p.start);
            return <button type="button" key={p.start} className={off ? 'chip' : 'chip calm'} style={{ border: 0, textDecoration: off ? 'line-through' : undefined }} aria-pressed={!off} title={off ? tr('Use this again') : tr('Keep as plain text')} onClick={() => setIgnore(off ? ignore.filter((x) => x !== p.start) : [...ignore, p.start])}>{partText(p)}</button>;
          })}
          {!parsed?.parts.length && <span className="faint small">{online ? tr('Dates, times, #tags and !priority are recognised.') : tr('The phone reads the details when it wakes up.')}</span>}
        </div>
        <div className="row"><span className="faint small grow">{tr('Enter saves')}</span><button className="btn primary" data-tour="capture.save" disabled={!text.trim()}>{tr('Add task')}</button></div>
      </form>
    </Dialog>
  );
}
