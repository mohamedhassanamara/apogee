import { getLocale } from '../i18n';

/** Calendar days are `YYYY-MM-DD` strings and all arithmetic happens in UTC, exactly as on the phone. */
const at = (d: string) => new Date(`${d}T00:00:00Z`);
export const addDays = (d: string, n: number) => new Date(at(d).getTime() + n * 86400000).toISOString().slice(0, 10);
export const diffDays = (a: string, b: string) => Math.round((at(b).getTime() - at(a).getTime()) / 86400000);
export const weekday = (d: string) => at(d).getUTCDay() || 7;
export const weekStart = (d: string) => addDays(d, 1 - weekday(d));
export const range = (from: string, n: number) => Array.from({ length: n }, (_, i) => addDays(from, i));
const fmt = (d: string, o: Intl.DateTimeFormatOptions) => new Intl.DateTimeFormat(getLocale(), { ...o, timeZone: 'UTC' }).format(at(d));
export const dayLong = (d: string) => fmt(d, { weekday: 'long', day: 'numeric', month: 'long' });
export const dayShort = (d: string) => fmt(d, { weekday: 'short', day: 'numeric', month: 'short' });
export const dayMini = (d: string) => fmt(d, { day: 'numeric', month: 'short' });
export const weekdayName = (d: string) => fmt(d, { weekday: 'short' });
export const dayNumber = (d: string) => fmt(d, { day: 'numeric' });
/** Weekday names by ISO number, Monday = 1. */
export const isoWeekday = (n: number) => weekdayName(addDays('2024-01-01', n - 1));

export const hhmm = (min: number) => `${String(Math.floor(min / 60) % 24).padStart(2, '0')}:${String(((min % 60) + 60) % 60).padStart(2, '0')}`;
export const parseHhmm = (s: string): number | null => {
  const m = /^(\d{1,2}):(\d{2})$/.exec(s);
  return m ? Number(m[1]) * 60 + Number(m[2]) : null;
};
export const duration = (min: number) => {
  const m = Math.round(min);
  if (m < 60) return `${m}m`;
  return m % 60 ? `${Math.floor(m / 60)}h ${m % 60}m` : `${m / 60}h`;
};
