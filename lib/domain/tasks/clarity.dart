/// Notices titles that name a topic instead of an action. It only ever asks, and only once per task.
abstract final class Clarity {
  /// Enough verbs to leave ordinary short tasks alone. "Call Mom" is clear, "Website" is not.
  static const verbs = {
    'add', 'answer', 'apply', 'ask', 'bake', 'book', 'bring', 'buy', 'call', 'cancel', 'change', 'check', 'choose', 'clean', 'clear', //
    'close', 'collect', 'compare', 'confirm', 'cook', 'copy', 'create', 'cut', 'decide', 'delete', 'deliver', 'do', 'download', 'draft',
    'draw', 'drop', 'edit', 'email', 'empty', 'feed', 'file', 'fill', 'find', 'finish', 'fix', 'fold', 'follow', 'get', 'give', 'go',
    'hang', 'install', 'invite', 'iron', 'learn', 'list', 'mail', 'make', 'measure', 'meet', 'message', 'mow', 'move', 'open', 'order',
    'pack', 'paint', 'pay', 'phone', 'pick', 'plan', 'plant', 'post', 'practice', 'practise', 'prepare', 'print', 'publish', 'put',
    'read', 'record', 'refill', 'register', 'remove', 'renew', 'repair', 'replace', 'reply', 'request', 'reserve', 'return', 'review',
    'run', 'save', 'scan', 'schedule', 'sell', 'send', 'set', 'sew', 'shop', 'sign', 'solve', 'sort', 'start', 'study', 'submit',
    'take', 'talk', 'tell', 'test', 'text', 'throw', 'tidy', 'translate', 'try', 'update', 'upload', 'vacuum', 'visit', 'walk', 'wash',
    'watch', 'water', 'wrap', 'write', //
  };

  /// Topics that hide many actions, so they stay vague with a word in front of them.
  static const topics = {
    'app', 'business', 'career', 'finances', 'garden', 'health', 'house', 'marketing', 'money', 'plan', 'portfolio', 'presentation', //
    'project', 'report', 'research', 'site', 'stuff', 'taxes', 'thesis', 'things', 'trip', 'website', 'wedding', //
  };

  static bool isVague(String title, {int? estimateMin, String notes = '', bool hasSteps = false}) {
    if (hasSteps || notes.trim().isNotEmpty || (estimateMin != null && estimateMin <= 15)) return false;
    final words = title.toLowerCase().split(RegExp(r"[^\p{L}\p{N}']+", unicode: true)).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty || words.length > 2 || verbs.contains(words.first)) return false;
    return words.length == 1 || topics.contains(words.last);
  }
}
