import { useState } from 'react';
import { run, startSession, useTable, useToday } from '../api/store';
import { tr } from '../i18n';
import { addDays, parseHhmm } from '../lib/day';
import { Dialog } from '../ui';
import { go, setUi } from './nav';

type Reason = 'big' | 'how' | 'mood' | 'wait' | 'when' | 'later' | 'gone';

/** "I'm stuck": every reason has one way on. The same as on the phone. */
export function Stuck({ id }: { id: string }) {
  const t = useTable('task')[id], today = useToday(), [why, setWhy] = useState<Reason | null>(null), [text, setText] = useState(''), [day, setDay] = useState(addDays(today, 3)), [at, setAt] = useState('09:00');
  const close = () => setUi({ stuck: null });
  if (!t) return null;
  const act = (args: Record<string, unknown>) => void run('task.stuck', { id, ...args }).then((r) => { if (r) { close(); if (args.choice === 'split' || args.choice === 'delete') setUi({ task: null }); } });
  const parts = text.split('\n').map((x) => x.trim()).filter(Boolean);
  const reasons: [Reason, string, string][] = [
    ['big', tr('It is too big'), tr('Split it into smaller tasks')],
    ['how', tr('I\'m not sure how'), tr('Write the question to answer first')],
    ['mood', tr('I don\'t feel like it'), tr('Just 5 minutes, then decide')],
    ['wait', tr('I\'m waiting for someone'), tr('Bring it back on a day')],
    ['when', tr('The moment is never right'), tr('Give it a fixed time. Auto-plan will not move it.')],
    ['later', tr('Not now'), tr('Move it to Someday. Out of sight, not lost.')],
    ['gone', tr('It is not important anymore'), tr('Delete it. It stays in the trash for 30 days.')],
  ];
  const pick = (r: Reason) => { if (r === 'mood') { close(); void startSession(t.id, 5).then((ok) => { if (ok) go('wall'); }); } else if (r === 'later') act({ choice: 'someday' }); else if (r === 'gone') act({ choice: 'delete' }); else setWhy(r); };
  return (
    <Dialog title={why ? reasons.find((r) => r[0] === why)![2] : tr('What is in the way?')} onClose={close}>
      {!why && <div className="col">{reasons.map(([k, a, b]) => <button type="button" key={k} className="btn choice" onClick={() => pick(k)}><b>{a}</b><span className="muted small">{b}</span></button>)}</div>}
      {why === 'big' && <form className="col" onSubmit={(e) => { e.preventDefault(); act({ choice: 'split', parts }); }}><textarea className="field" rows={5} autoFocus aria-label={tr('Smaller tasks')} placeholder={tr('One small task per line')} value={text} onChange={(e) => setText(e.target.value)} /><button className="btn primary" disabled={parts.length < 2}>{tr('Split it')}</button></form>}
      {why === 'how' && <form className="col" onSubmit={(e) => { e.preventDefault(); act({ choice: 'question', text }); }}><input className="field" autoFocus aria-label={tr('Question')} placeholder={tr('Who could I ask? What do I need to know?')} value={text} onChange={(e) => setText(e.target.value)} /><button className="btn primary" disabled={!text.trim()}>{tr('Make it the first step')}</button></form>}
      {why === 'wait' && <form className="col" onSubmit={(e) => { e.preventDefault(); act({ choice: 'waiting', day }); }}><label className="lab">{tr('Ask again on')}<input type="date" className="field" min={addDays(today, 1)} value={day} onChange={(e) => setDay(e.target.value)} /></label><button className="btn primary" disabled={day <= today}>{tr('Bring it back on that day')}</button></form>}
      {why === 'when' && <form className="col" onSubmit={(e) => { e.preventDefault(); act({ choice: 'schedule', day, min: parseHhmm(at) }); }}><div className="two"><label className="lab">{tr('Day')}<input type="date" className="field" min={today} value={day} onChange={(e) => setDay(e.target.value)} /></label><label className="lab">{tr('Time')}<input type="time" className="field" value={at} onChange={(e) => setAt(e.target.value)} /></label></div><button className="btn primary" disabled={day < today || !at}>{tr('Fix the time')}</button></form>}
    </Dialog>
  );
}
