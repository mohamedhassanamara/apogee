import { Check, X } from 'lucide-react';
import { useEffect, useRef, type ReactNode } from 'react';
import { tr } from '../i18n';

export const cx = (...c: (string | false | null | undefined)[]) => c.filter(Boolean).join(' ');

export function Card(p: { title?: ReactNode; action?: ReactNode; children: ReactNode; className?: string; testId?: string; tour?: string }) {
  return (
    <section className={cx('card', p.className)} data-testid={p.testId} data-tour={p.tour}>
      {(p.title || p.action) && <header>{p.title && <h2>{p.title}</h2>}{p.action}</header>}
      {p.children}
    </section>
  );
}

export function CheckButton(p: { done: boolean; label: string; onChange: () => void }) {
  return (
    <button type="button" className="check" role="checkbox" aria-checked={p.done} aria-label={p.label} onClick={(e) => { e.stopPropagation(); p.onChange(); }}>
      <Check size={13} strokeWidth={3.2} />
    </button>
  );
}

export function Bar(p: { value: number; mark?: number; tone?: string; label: string }) {
  const v = Math.max(0, Math.min(1, p.value));
  return (
    <div className="bar" role="img" aria-label={`${p.label}: ${Math.round(v * 100)}%`} style={p.tone ? ({ '--b': `var(--${p.tone})` } as React.CSSProperties) : undefined}>
      <i style={{ width: `${v * 100}%` }} />
      {p.mark !== undefined && <u style={{ left: `${Math.min(99.4, p.mark * 100)}%` }} />}
    </div>
  );
}

export function Seg<T extends string>(p: { value: T; options: readonly (readonly [T, string])[]; onChange: (v: T) => void; label: string }) {
  return (
    <div className="seg" role="group" aria-label={p.label}>
      {p.options.map(([v, l]) => <button type="button" key={v} aria-pressed={v === p.value} onClick={() => p.onChange(v)}>{l}</button>)}
    </div>
  );
}

const layers: (() => void)[] = [];
export const layerOpen = (above = 0) => layers.length > above;
/** Escape closes only the topmost layer. */
export function useLayer(onClose: () => void) {
  const ref = useRef(onClose);
  ref.current = onClose;
  useEffect(() => {
    const me = () => ref.current();
    layers.push(me);
    const key = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && layers.at(-1) === me) {
        e.stopPropagation();
        me();
      }
    };
    window.addEventListener('keydown', key, true);
    return () => {
      layers.splice(layers.indexOf(me), 1);
      window.removeEventListener('keydown', key, true);
    };
  }, []);
}

export function Dialog(p: { title?: string; onClose: () => void; children: ReactNode; className?: string; tour?: string }) {
  useLayer(p.onClose);
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    const before = document.activeElement as HTMLElement | null;
    if (!box.current?.contains(document.activeElement)) (box.current?.querySelector<HTMLElement>('[autofocus],input,textarea,select,button.primary') ?? box.current)?.focus();
    return () => before?.focus?.();
  }, []);
  const trap = (e: React.KeyboardEvent) => {
    if (e.key !== 'Tab') return;
    const f = [...(box.current?.querySelectorAll<HTMLElement>('button:not(:disabled),input,select,textarea,a[href],[tabindex="0"]') ?? [])];
    const first = f[0], last = f.at(-1);
    if (e.shiftKey ? document.activeElement === first : document.activeElement === last) {
      e.preventDefault();
      (e.shiftKey ? last : first)?.focus();
    }
  };
  return (
    <div className="scrim" onMouseDown={(e) => e.target === e.currentTarget && p.onClose()}>
      <div className={cx('dialog', p.className)} data-tour={p.tour} role="dialog" aria-modal="true" aria-label={p.title} tabIndex={-1} ref={box} onKeyDown={trap}>
        {p.title && (
          <div className="row between" style={{ marginBottom: 14 }}>
            <h1>{p.title}</h1>
            <button type="button" className="btn quiet icon small" aria-label={tr('Close')} onClick={p.onClose}><X size={17} /></button>
          </div>
        )}
        {p.children}
      </div>
    </div>
  );
}

/** Saves on Enter or when leaving the field, never on every key. */
export function TextInput(p: { value: string; onSave: (v: string) => void; label: string; className?: string; multiline?: boolean; placeholder?: string; type?: string; required?: boolean }) {
  const ref = useRef<HTMLInputElement & HTMLTextAreaElement>(null);
  useEffect(() => {
    if (ref.current && document.activeElement !== ref.current) ref.current.value = p.value;
  }, [p.value]);
  const save = () => {
    const v = ref.current!.value;
    if (p.required && !v.trim()) ref.current!.value = p.value;
    else if (v !== p.value) p.onSave(v);
  };
  const common = { ref, defaultValue: p.value, 'aria-label': p.label, placeholder: p.placeholder, className: p.className ?? 'field', onBlur: save } as const;
  return p.multiline
    ? <textarea rows={4} {...common} />
    : <input {...common} type={p.type ?? 'text'} onKeyDown={(e) => {
        if (e.key === 'Enter') e.currentTarget.blur();
        if (e.key === 'Escape') { e.stopPropagation(); e.currentTarget.value = p.value; e.currentTarget.blur(); }
      }} />;
}

export function Empty(p: { title: string; text?: string; action?: ReactNode; mid?: boolean }) {
  return <div className={cx('empty', p.mid && 'mid')}><div><div className="strong">{p.title}</div>{p.text && <div className="muted">{p.text}</div>}</div>{p.action}</div>;
}

/** True while keys belong to a text field or a menu. Tick boxes do not need them. */
export function typing(e: Event): boolean {
  const t = e.target as HTMLElement;
  return t.isContentEditable || /^(TEXTAREA|SELECT)$/.test(t.tagName) || (t.tagName === 'INPUT' && !/^(checkbox|radio)$/.test((t as HTMLInputElement).type));
}
