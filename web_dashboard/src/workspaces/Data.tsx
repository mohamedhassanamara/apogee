import { Download, FileUp, LogOut, RotateCcw, Trash2 } from 'lucide-react';
import { useRef } from 'react';
import { post, type ApiError } from '../api/client';
import { importQueue, leave, toast, useApp, useOnline } from '../api/store';
import { tr } from '../i18n';
import { Card } from '../ui';
import { CalendarFiles } from './Calendar';

/** Files in and out. Anything that replaces data is confirmed on the phone. */
export function Data() {
  const online = useOnline(), browser = useApp((s) => s.browser), ask = useApp((s) => s.phoneAsk), notes = useApp((s) => s.phone?.notesVisible), waiting = useApp((s) => s.pending.length + s.wall.length);
  const backup = useRef<HTMLInputElement>(null), unsent = useRef<HTMLInputElement>(null);
  const request = async (body: Record<string, unknown>) => {
    try {
      const r = await post<{ id: string; state: string }>('phone-requests', body);
      useApp.setState({ phoneAsk: r });
    } catch (e) {
      toast(tr((e as ApiError).message), { tone: 'error' });
    }
  };
  const read = async (f: File | undefined, use: (t: string) => void | Promise<void>) => { if (f) try { await use(await f.text()); } catch { toast(tr('This file could not be read.'), { tone: 'error' }); } };
  const file = (path: string, label: string, icon = <Download size={16} />) => <a className={online ? 'btn' : 'btn disabled'} href={online ? `/api/v1/export/${path}` : undefined} download aria-disabled={!online}>{icon}{label}</a>;
  const state = ask && { waiting: tr('Look at your phone. It asks whether this is allowed.'), done: tr('Done on the phone.'), denied: tr('The phone said no. Nothing was changed.'), failed: tr('The phone could not read this backup. Nothing was changed.') }[ask.state];
  return (
    <div className="grid cols2 start">
      <Card title={tr('Export')}>
        <p className="muted" style={{ marginBottom: 12 }}>{notes ? tr('The backup holds everything, including notes and journal.') : tr('Notes and journal are hidden from the laptop, so they are left out. Export on the phone for a complete backup.')}</p>
        <div className="row wrap">{file('backup', tr('Backup (JSON)'))}{file('tasks', tr('Tasks (CSV)'))}{file('habits', tr('Habits (CSV)'))}</div>
      </Card>
      <CalendarFiles />
      <Card title={tr('This browser')}>
        <p className="muted" style={{ marginBottom: 12 }}>{browser?.trusted ? tr('{name} is trusted. It reconnects without a new code and may keep unsent changes.', { name: browser.name }) : tr('{name} is allowed until this window closes. Nothing is stored in it.', { name: browser?.name ?? '' })}</p>
        <div className="row wrap">
          <button type="button" className="btn" onClick={() => { if (!waiting || window.confirm(tr('Unsent changes will be lost. Disconnect anyway?'))) void leave(); }}><LogOut size={16} />{tr('Disconnect this browser')}</button>
          <button type="button" className="btn" onClick={() => unsent.current?.click()}><FileUp size={16} />{tr('Load unsent changes')}</button>
          <input ref={unsent} type="file" accept=".json" hidden aria-label={tr('File with unsent changes')} onChange={(e) => { const f = e.target.files?.[0]; e.target.value = ''; void read(f, (t) => { const n = importQueue(t); toast(tr('{n, plural, =0{Nothing new in this file} one{# change loaded} other{# changes loaded}}', { n })); }); }} />
        </div>
      </Card>
      <Card title={tr('Replace or delete')}>
        <p className="muted" style={{ marginBottom: 12 }}>{tr('Both replace what is on the phone, so the phone asks for a tap first.')}</p>
        <div className="row wrap">
          <button type="button" className="btn" disabled={!online || ask?.state === 'waiting'} onClick={() => backup.current?.click()}><RotateCcw size={16} />{tr('Restore a backup')}</button>
          <button type="button" className="btn danger" disabled={!online || ask?.state === 'waiting'} onClick={() => void request({ kind: 'wipe' })}><Trash2 size={16} />{tr('Delete everything')}</button>
          <input ref={backup} type="file" accept=".json" hidden aria-label={tr('Backup file')} onChange={(e) => { const f = e.target.files?.[0]; e.target.value = ''; void read(f, (t) => request({ kind: 'restore', backup: JSON.parse(t) as unknown })); }} />
        </div>
        {state && <p className="strong" role="status" style={{ marginTop: 12 }}>{state}</p>}
      </Card>
    </div>
  );
}
