import type { Task } from '../api/types.gen';

/** The same rule as `lib/domain/tasks/clarity.dart`: a title that names a topic hides its first action. */
const verbs = new Set([
  'add', 'answer', 'apply', 'ask', 'bake', 'book', 'bring', 'buy', 'call', 'cancel', 'change', 'check', 'choose', 'clean', 'clear', 'close',
  'collect', 'compare', 'confirm', 'cook', 'copy', 'create', 'cut', 'decide', 'delete', 'deliver', 'do', 'download', 'draft', 'draw', 'drop', 'edit',
  'email', 'empty', 'feed', 'file', 'fill', 'find', 'finish', 'fix', 'fold', 'follow', 'get', 'give', 'go', 'hang', 'install', 'invite', 'iron',
  'learn', 'list', 'mail', 'make', 'measure', 'meet', 'message', 'mow', 'move', 'open', 'order', 'pack', 'paint', 'pay', 'phone', 'pick', 'plan',
  'plant', 'post', 'practice', 'practise', 'prepare', 'print', 'publish', 'put', 'read', 'record', 'refill', 'register', 'remove', 'renew', 'repair',
  'replace', 'reply', 'request', 'reserve', 'return', 'review', 'run', 'save', 'scan', 'schedule', 'sell', 'send', 'set', 'sew', 'shop', 'sign',
  'solve', 'sort', 'start', 'study', 'submit', 'take', 'talk', 'tell', 'test', 'text', 'throw', 'tidy', 'translate', 'try', 'update', 'upload',
  'vacuum', 'visit', 'walk', 'wash', 'watch', 'water', 'wrap', 'write',
]);
const topics = new Set([
  'app', 'business', 'career', 'finances', 'garden', 'health', 'house', 'marketing', 'money', 'plan', 'portfolio', 'presentation', 'project',
  'report', 'research', 'site', 'stuff', 'taxes', 'thesis', 'things', 'trip', 'website', 'wedding',
]);
export function isVague(t: Pick<Task, 'title' | 'estimateMin' | 'notes'>, hasSteps = false): boolean {
  if (hasSteps || t.notes.trim() || (t.estimateMin !== null && t.estimateMin <= 15)) return false;
  const words = t.title.toLowerCase().split(/[^\p{L}\p{N}']+/u).filter(Boolean);
  if (!words.length || words.length > 2 || verbs.has(words[0]!)) return false;
  return words.length === 1 || topics.has(words.at(-1)!);
}
