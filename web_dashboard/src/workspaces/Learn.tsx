import { tr } from '../i18n';
import { shortcuts } from '../shell/Palette';
import { Card } from '../ui';

/** The "?" page: how it works, and every shortcut. Nothing here is needed to use Mission Control. */
export function Learn() {
  return (
    <div className="slim wide">
      <Card title={tr('Keyboard shortcuts')}><p className="muted" style={{ marginBottom: 12 }}>{tr('Never needed, sometimes faster.')}</p><Shortcuts /></Card>
    </div>
  );
}
export const Shortcuts = () => <div className="keys">{shortcuts().map(([g, l]) => <section key={g}><h3 className="muted">{g}</h3>{l.map(([k, t]) => <div key={k + t} className="row between"><span>{t}</span><kbd>{k}</kbd></div>)}</section>)}</div>;
