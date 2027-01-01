import { GraduationCap } from 'lucide-react';
import { useEffect, useState } from 'react';
import { activeFocus, run, useApp } from '../api/store';
import { tr } from '../i18n';
import type { Place } from '../shell/nav';
import { openPractice, practiceId, tutorials } from './tutorials';

/** One quiet line the first time a place is opened: at most one a day on phone and laptop together, never during a session. */
export function Offer({ place }: { place: Place }) {
  const ready = useApp((s) => s.connection === 'online' && !s.pending.length && !s.wall.length && !activeFocus(s.tables, s.wall));
  const phone = useApp((s) => s.phone), [id, setId] = useState<string | null>(null);
  const s = phone?.settings, t = tutorials.find((x) => x.offer === place && !s?.learned.includes(x.id) && !s?.offered.includes(x.id));
  const may = !practiceId && ready && !!s && !!t && s.tipDay !== phone!.today && s.firstDay !== phone!.today;
  useEffect(() => {
    if (!may || !t) return;
    setId(t.id);
    void run('learn.offer', { id: t.id }, { toast: false });
  }, [may, t]);
  const shown = tutorials.find((x) => x.id === id && x.offer === place);
  if (!shown) return null;
  return (
    <div className="offer" role="note" data-testid="offer">
      <GraduationCap size={18} /><span className="grow"><b>{tr(shown.title)}.</b> {tr(shown.what)}</span>
      <button type="button" className="btn small" onClick={() => openPractice(shown.id)}>{tr('Show me ({n} sec)', { n: shown.sec })}</button>
      <button type="button" className="btn quiet small" onClick={() => setId(null)}>{tr('Not now')}</button>
    </div>
  );
}
