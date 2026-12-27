import { CalendarPlus, Download } from 'lucide-react';
import { useRef, useState } from 'react';
import { post, type ApiError } from '../api/client';
import { run, toast, useOnline, useToday } from '../api/store';
import { msg, tr, type Msg } from '../i18n';
import { addDays, dayShort, hhmm } from '../lib/day';
import { Card } from '../ui';

interface Preview { events: { key: string; title: string; day: string; startMin: number; endMin: number; known: boolean }[]; notes: Msg[] }

/** Calendar files in and out. Nothing is created before it was shown here. */
export function CalendarFiles() {
  const online = useOnline(), today = useToday(), input = useRef<HTMLInputElement>(null), [weeks, setWeeks] = useState('4');
  const [file, setFile] = useState<{ text: string; view: Preview } | null>(null), [skip, setSkip] = useState<Set<string>>(new Set()), [busy, setBusy] = useState(false);
  const read = async (f: File | undefined) => {
    if (!f) return;
    if (f.size > 5e6) return toast(tr('This file is too large. Export a shorter time from your calendar.'), { tone: 'error' });
    try { const text = await f.text(), view = await post<Preview>('calendar/preview', { text }); setSkip(new Set()); setFile({ text, view }); }
    catch (e) { toast(tr((e as ApiError).message), { tone: 'error' }); }
  };
  const n = file ? file.view.events.length - skip.size : 0;
  const save = async () => { setBusy(true); const r = await run('calendar.import', { text: file!.text, skip: [...skip] }); setBusy(false); if (r) setFile(null); };
  const toggle = (k: string) => { const s = new Set(skip); if (!s.delete(k)) s.add(k); setSkip(s); };
  return (
    <Card title={tr('Calendar')} testId="calendar">
      <p className="muted" style={{ marginBottom: 12 }}>{tr('Appointments from a calendar file block time in your plan. Your plan can go into another calendar the same way. It is a copy, later changes do not follow.')}</p>
      <div className="row wrap">
        <button type="button" className="btn" disabled={!online} onClick={() => input.current?.click()}><CalendarPlus size={16} />{tr('Read a calendar file (.ics)')}</button>
        <input ref={input} type="file" accept=".ics,text/calendar" hidden aria-label={tr('Calendar file')} onChange={(e) => { const f = e.target.files?.[0]; e.target.value = ''; void read(f); }} />
        <select className="field auto" aria-label={tr('How much to export')} value={weeks} onChange={(e) => setWeeks(e.target.value)}><option value="1">{tr('One week')}</option><option value="4">{tr('4 weeks')}</option><option value="12">{tr('12 weeks')}</option></select>
        <a className={online ? 'btn' : 'btn disabled'} aria-disabled={!online} download href={online ? `/api/v1/export/calendar?from=${today}&to=${addDays(today, Number(weeks) * 7 - 1)}` : undefined}><Download size={16} />{tr('Save plan as .ics')}</a>
      </div>
      {file && (
        <div style={{ marginTop: 16 }} data-testid="ics-preview">
          {file.view.notes.map((x, i) => <p key={i} className="warntext small">{msg(x)}</p>)}
          {!file.view.events.length && <p className="strong">{tr('There is no appointment to import in the next six months.')}</p>}
          <div className="scroll" style={{ maxHeight: 300, marginBlock: 10 }}>{file.view.events.map((e) => <label key={e.key} className="li"><input type="checkbox" checked={!skip.has(e.key)} onChange={() => toggle(e.key)} /><span className="grow cut">{e.title}</span>{e.known && <span className="chip">{tr('Already there, will be updated')}</span>}<span className="faint small num">{dayShort(e.day)}, {hhmm(e.startMin)} – {hhmm(e.endMin)}</span></label>)}</div>
          <div className="row"><span className="grow" /><button type="button" className="btn" onClick={() => setFile(null)}>{tr('Cancel')}</button><button type="button" className="btn primary" disabled={!n || busy} onClick={() => void save()}>{tr('{n, plural, one{Import # appointment} other{Import # appointments}}', { n })}</button></div>
        </div>
      )}
    </Card>
  );
}
