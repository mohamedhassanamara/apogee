import { run, useList, useToday } from '../api/store';
import { tr } from '../i18n';
import { dayLong, duration, hhmm } from '../lib/day';
import { Card, CheckButton, cx, Empty } from '../ui';

export function Bridge() {
  const today = useToday();
  const tasks = useList('task', (t) => (t.scheduledDay === today && t.status !== 'dropped') || (t.completedDay === today && t.status === 'done'), [today]);
  return (
    <Card title={dayLong(today)} testId="today">
      {tasks.length === 0 && <Empty title={tr('Nothing planned today')} text={tr('Press N to add something.')} />}
      {tasks.map((t) => (
        <div key={t.id} className={cx('li', t.status === 'done' && 'done')}>
          <CheckButton done={t.status === 'done'} label={t.title} onChange={() => void run(t.status === 'done' ? 'task.reopen' : 'task.complete', { id: t.id })} />
          <span className="title grow cut">{t.title}</span>
          <span className="faint small num">{t.scheduledMin !== null ? hhmm(t.scheduledMin) : ''} {t.estimateMin ? duration(t.estimateMin) : ''}</span>
        </div>
      ))}
    </Card>
  );
}
