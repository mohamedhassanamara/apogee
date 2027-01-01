import { describe, expect, it } from 'vitest';
import { isVague } from './clarity';

const t = (title: string, more: Partial<{ estimateMin: number; notes: string }> = {}) => ({ title, estimateMin: null, notes: '', ...more });
/** The phone has the same rule: `test/domain/clarity_test.dart` holds the same titles. */
describe('first action', () => {
  it('asks for topics and leaves actions alone', () => {
    for (const x of ['Website', 'website', 'New website', 'Taxes', 'My project', 'Garden']) expect(isVague(t(x)), x).toBe(true);
    for (const x of ['Call Mom', 'Buy stamps', 'Reply to Alex', 'Book the dentist', 'Website: write the headline', 'Oma anrufen', 'Clean', '']) expect(isVague(t(x)), x).toBe(false);
  });
  it('needs no question with a step, a note or a short estimate', () => {
    expect(isVague(t('Website'), true)).toBe(false);
    expect(isVague(t('Website', { notes: 'Start with the logo' }))).toBe(false);
    expect(isVague(t('Laundry', { estimateMin: 15 }))).toBe(false);
  });
});
