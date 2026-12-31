import { useEffect, useRef, useState } from 'react';
import { get, post, type ApiError } from '../api/client';
import { connect, retryNow, useApp } from '../api/store';
import { tr } from '../i18n';

/** Two hulls and a docking collar. The ship waits, comes closer while the phone asks, and locks in when allowed. */
export function DockArt({ stage }: { stage: 'far' | 'near' | 'docked' }) {
  return (
    <svg className={`dockart ${stage === 'far' ? '' : stage}`} viewBox="0 0 330 150" aria-hidden>
      <circle className="ring" cx="165" cy="75" r="42" fill="none" stroke="var(--success)" strokeWidth="3" />
      <g>
        <rect x="258" y="24" width="60" height="30" rx="4" fill="var(--panel)" /><rect x="258" y="96" width="60" height="30" rx="4" fill="var(--panel)" />
        <path d="M288 54v42" stroke="var(--hull-dark)" strokeWidth="6" />
        <rect x="186" y="45" width="112" height="60" rx="22" fill="var(--hull)" /><path d="M186 82h112a22 22 0 0 1-22 23h-68a22 22 0 0 1-22-23Z" fill="var(--hull-shade)" />
        <rect x="170" y="56" width="20" height="38" rx="5" fill="var(--hull-dark)" />
        <circle cx="218" cy="70" r="8" fill="var(--window-lit)" /><circle cx="244" cy="70" r="8" fill="var(--window-lit)" /><circle className="lamp" cx="272" cy="70" r="5" />
      </g>
      <g className="ship">
        <path d="M34 75c0-24 22-32 52-32h50a16 16 0 0 1 16 16v32a16 16 0 0 1-16 16H86c-30 0-52-8-52-32Z" fill="var(--hull)" /><path d="M36 84h116v7a16 16 0 0 1-16 16H86c-28 0-46-7-50-23Z" fill="var(--hull-shade)" />
        <rect x="150" y="59" width="18" height="32" rx="4" fill="var(--hull-dark)" /><path d="M54 62c8-7 20-9 34-9v18H50c0-4 1-7 4-9Z" fill="var(--window-lit)" />
        <rect x="104" y="56" width="30" height="5" rx="2.5" fill="var(--primary)" /><circle className="lamp" cx="119" cy="75" r="5" />
      </g>
    </svg>
  );
}

type Step = { s: 'idle' } | { s: 'waiting'; id: string; code: string; until: number } | { s: 'done' } | { s: 'no'; text: string };

export function Pair({ onBack }: { onBack?: () => void }) {
  const connection = useApp((x) => x.connection);
  const [step, setStep] = useState<Step>({ s: 'idle' });
  const [left, setLeft] = useState(60);
  const alive = useRef(true);
  useEffect(() => { alive.current = true; return () => { alive.current = false; }; }, []);

  const ask = async () => {
    try {
      const p = await post<{ id: string; code: string; expiresInMs: number }>('pair');
      setStep({ s: 'waiting', id: p.id, code: p.code, until: Date.now() + p.expiresInMs });
    } catch (e) {
      setStep({ s: 'no', text: tr((e as ApiError).message) });
    }
  };
  useEffect(() => {
    if (step.s !== 'waiting') return;
    const t = setInterval(async () => {
      setLeft(Math.max(0, Math.ceil((step.until - Date.now()) / 1000)));
      const r = await get<{ state: string }>(`pair/${step.id}`).catch(() => null);
      if (!alive.current || !r || r.state === 'pending') return;
      clearInterval(t);
      if (r.state === 'approved') {
        setStep({ s: 'done' });
        // The ship locks in before the workspace opens.
        setTimeout(connect, window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 100 : 1500);
      } else setStep({ s: 'no', text: r.state === 'denied' ? tr('The phone said no to this browser.') : tr('The code ran out after 60 seconds.') });
    }, 500);
    return () => clearInterval(t);
  }, [step]);

  if (connection === 'stopped' || connection === 'asleep' || connection === 'lost') {
    return (
      <div className="dock"><div className="panel">
        <DockArt stage="far" /><h1>{connection === 'stopped' ? tr('Mission Control is off') : tr('Phone is asleep')}</h1>
        <p className="muted">{connection === 'stopped' ? tr('On your phone, open Apogee, tap your profile and turn on Mission Control again.') : tr('Open Apogee on the phone. This page reconnects by itself.')}</p>
        <button type="button" className="btn" onClick={retryNow}>{tr('Try now')}</button>
      </div></div>
    );
  }
  return (
    <div className="dock">
      <div className="panel">
        <DockArt stage={step.s === 'done' ? 'docked' : step.s === 'waiting' ? 'near' : 'far'} />
        {step.s === 'waiting' ? (
          <>
            <h1>{tr('Compare this code')}</h1>
            <div className="code" data-testid="code" aria-live="polite"><span>{step.code.slice(0, 3)}</span><span>{step.code.slice(3)}</span></div>
            <p className="muted">{tr('Your phone shows the same six digits. Allow this browser there if they match.')}</p>
            <p className="faint small num">{tr('{n, plural, one{# second left} other{# seconds left}}', { n: left })}</p>
          </>
        ) : step.s === 'done' ? (
          <><h1>{tr('Connected')}</h1><p className="muted">{tr('Loading your plan from the phone.')}</p></>
        ) : (
          <>
            <h1>{connection === 'revoked' ? tr('This browser was disconnected') : step.s === 'no' ? tr('Not connected yet') : tr('Use Apogee on your laptop')}</h1>
            <p className="muted">{step.s === 'no' ? step.text : tr('This is Mission Control. Press the button, then compare the code on your phone. Everything stays on the phone.')}</p>
            {step.s === 'no' && <p className="muted small">{tr('Check that Apogee is open on the phone and shows Mission Control, then ask again.')}</p>}
            <button type="button" className="btn primary" autoFocus onClick={ask}>{step.s === 'no' ? tr('Ask again') : tr('Connect to the phone')}</button>
            {onBack && <button type="button" className="btn quiet" onClick={onBack}>{tr('Back to the timer')}</button>}
          </>
        )}
      </div>
    </div>
  );
}
