import { expect, test } from 'vitest';
import { format } from '.';

test('names, plurals and numbers', () => {
  expect(format('Hi {name}', { name: 'x' })).toBe('Hi x');
  expect(format('{n, plural, one{# task} other{# tasks}}', { n: 1 })).toBe('1 task');
  expect(format('{n, plural, =0{none} one{# of {t}} other{# of {t}}}', { n: 3, t: 9 })).toBe('3 of 9');
  expect(format('{n, plural, =0{none} other{#}}', { n: 0 })).toBe('none');
});
