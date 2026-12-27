import { DndContext, DragOverlay, PointerSensor, pointerWithin, useDraggable, useDroppable, useSensor, useSensors } from '@dnd-kit/core';
import { useEffect, useState } from 'react';
import { run, useApp, useList, useOnline } from '../api/store';
import type { ShopItem } from '../api/types.gen';
import type { StationState } from '../api/client';
import { drawings, Shapes, slotOf, StationArt } from '../art/Station';
import { tr } from '../i18n';
import { Card, cx, Empty } from '../ui';

type Module = StationState['modules'][number];
const art = (d: ShopItem) => drawings.decor[d.key.split('.').at(-1)!] ?? [];
const Picture = ({ d, size = 40 }: { d: ShopItem; size?: number }) => <svg width={size} height={size} viewBox="0 0 40 42" aria-hidden><Shapes list={art(d)} /></svg>;

/** Drag a module onto another to swap them, drag decorations onto modules. Tab and Enter do the same. */
export function StationDesigner() {
  const s = useApp((x) => x.phone!.station), online = useOnline(), decor = useList('shopItem', (i) => i.kind === 'decoration' && i.owned);
  const [drag, setDrag] = useState<string | null>(null), [picked, setPicked] = useState<string | null>(null);
  const sensors = useSensors(useSensor(PointerSensor, { activationConstraint: { distance: 4 } }));
  const save = (modules: Module[]) => run('station.arrange', { modules: modules.map((m) => ({ key: m.key, slot: m.slot, decorations: m.decorations })) });
  const where = (d: ShopItem) => s.modules.find((m) => d.equipped && m.decorations.includes(d.key));
  const drop = async (what: string, to: string) => {
    const [kind, id] = what.split('/') as [string, string];
    if (kind === 'module') {
      const a = s.modules.find((m) => m.key === id), b = s.modules.find((m) => m.key === to);
      if (a && b && a !== b) await save(s.modules.map((m) => ({ ...m, slot: m === a ? b.slot : m === b ? a.slot : m.slot })));
      return;
    }
    const d = decor.find((x) => x.id === id);
    if (!d) return;
    const target = s.modules.find((m) => m.key === to), rest = s.modules.map((m) => ({ ...m, decorations: m.decorations.filter((k) => k !== d.key) }));
    if (to !== 'store' && !d.equipped) await run('shop.equip', { id: d.id }, { toast: false });
    if (where(d) || target) await save(rest.map((m) => (m.key === target?.key ? { ...m, decorations: [...m.decorations, d.key].slice(-3) } : m)));
    if (to === 'store' && d.equipped) await run('shop.equip', { id: d.id, on: false });
  };
  const act = (what: string) => {
    if (!online) return;
    if (!picked) return setPicked(what);
    const [kind, id] = what.split('/') as [string, string];
    if (picked !== what && kind === 'module') void drop(picked, id);
    setPicked(picked !== what && kind !== 'module' ? what : null);
  };
  useEffect(() => { const f = (e: KeyboardEvent) => { if (e.key === 'Escape') setPicked(null); }; window.addEventListener('keydown', f); return () => window.removeEventListener('keydown', f); }, []);
  const held = drag ?? picked, dd = drag?.startsWith('decor/') ? decor.find((d) => `decor/${d.id}` === drag) : undefined, dm = drag?.startsWith('module/') ? s.modules.find((m) => `module/${m.key}` === drag) : undefined;
  return (
    <DndContext sensors={sensors} collisionDetection={pointerWithin} onDragStart={(e) => { setPicked(null); setDrag(String(e.active.id)); }} onDragCancel={() => setDrag(null)} onDragEnd={(e) => { setDrag(null); if (e.over && online) void drop(String(e.active.id), String(e.over.id)); }}>
      <div className="designer">
        <section className="card station" data-testid="designer">
          <div className="scenebox">
            <StationArt s={s} className="scene" />
            <Hull active={!!held?.startsWith('decor/')} onPick={() => { if (picked?.startsWith('decor/')) { void drop(picked, 'hull'); setPicked(null); } }} />
            {s.modules.map((m) => <Spot key={m.key} m={m} held={held} picked={picked === `module/${m.key}`} online={online} onPick={() => act(`module/${m.key}`)} />)}
          </div>
        </section>
        <div className="col" style={{ gap: 14 }}>
          <Card title={tr('Decorations')} testId="decor">
            <p className="muted small" style={{ marginBottom: 10 }}>{picked ? tr('Now choose where it goes. Press Escape to let go.') : tr('Drag them onto a module or the hull. Up to three fit on one module.')}</p>
            {decor.length > 0 && <Store>{decor.map((d) => <Piece key={d.id} d={d} on={where(d)?.title} picked={picked === `decor/${d.id}`} online={online} onPick={() => act(`decor/${d.id}`)} />)}</Store>}
            {!decor.length && <Empty title={tr('No decorations yet')} text={tr('You can buy them with coins in the shop on the phone.')} />}
          </Card>
          <Card title={tr('Modules')}>{[...s.modules].sort((a, b) => b.level - a.level).map((m) => <div key={m.key} className="li"><span className="grow"><span className="strong">{m.title}</span><br /><span className="faint small">{m.hint}</span></span><span className="chip num">{tr('Level {level}', { level: m.level })}</span></div>)}</Card>
        </div>
      </div>
      <DragOverlay dropAnimation={null}>{dd ? <Picture d={dd} size={64} /> : dm ? <svg width={150} height={126} viewBox="0 0 120 100" aria-hidden><Shapes list={drawings.modules[dm.key]!} level={dm.level} dim={dm.dim} /></svg> : null}</DragOverlay>
    </DndContext>
  );
}

const pct = (n: number, of: number) => `${(n / of) * 100}%`;
function Spot({ m, held, picked, online, onPick }: { m: Module; held: string | null; picked: boolean; online: boolean; onPick: () => void }) {
  const id = `module/${m.key}`, drag = useDraggable({ id, disabled: !online }), over = useDroppable({ id: m.key, disabled: held === id }), [x, y] = slotOf(m.slot) as [number, number];
  return <button type="button" ref={(e) => { drag.setNodeRef(e); over.setNodeRef(e); }} {...drag.listeners} {...drag.attributes} aria-pressed={picked} aria-label={picked ? tr('{name}, chosen', { name: m.title }) : m.title} title={m.title} className={cx('spot', held && held !== id && 'free', over.isOver && 'over', picked && 'sel')} style={{ insetInlineStart: pct(x, 390), top: pct(y, 440), width: pct(96, 390), height: pct(84, 440) }} onClick={onPick} />;
}
function Hull({ active, onPick }: { active: boolean; onPick: () => void }) {
  const { setNodeRef, isOver } = useDroppable({ id: 'hull', disabled: !active });
  return active ? <button type="button" ref={setNodeRef} aria-label={tr('Main hull')} title={tr('Main hull')} className={cx('spot free', isOver && 'over')} style={{ insetInlineStart: pct(150, 390), top: pct(120, 440), width: pct(90, 390), height: pct(200, 440) }} onClick={onPick} /> : null;
}
function Store({ children }: { children: React.ReactNode }) {
  const { setNodeRef, isOver } = useDroppable({ id: 'store' });
  return <div ref={setNodeRef} className={cx('store', isOver && 'over')}>{children}</div>;
}
function Piece({ d, on, picked, online, onPick }: { d: ShopItem; on?: string; picked: boolean; online: boolean; onPick: () => void }) {
  const { setNodeRef, listeners, attributes, isDragging } = useDraggable({ id: `decor/${d.id}`, disabled: !online });
  const place = on ?? (d.equipped ? tr('On the main hull') : tr('Put away'));
  return <button type="button" ref={setNodeRef} {...listeners} {...attributes} aria-pressed={picked} className={cx('piece', isDragging && 'gone', picked && 'sel')} onClick={onPick} aria-label={`${tr(d.title)}, ${place}`}><Picture d={d} /><span className="small strong">{tr(d.title)}</span><span className="faint small cut">{place}</span></button>;
}
