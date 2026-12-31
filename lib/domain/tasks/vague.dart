/// Finds titles that name a subject instead of an action ("website", "taxes"), with simple rules and no internet.
/// It only ever leads to one optional question. When in doubt the title is fine.
abstract final class Vague {
  /// Words an action usually begins with.
  static const _verbs = {
    'add', 'answer', 'apply', 'arrange', 'ask', 'assemble', 'back', 'bake', 'book', 'bring', 'build', 'buy', 'call', 'cancel', 'change', //
    'charge', 'check', 'choose', 'clean', 'clear', 'close', 'collect', 'compare', 'complete', 'confirm', 'cook', 'copy', 'correct',
    'create', 'cut', 'decide', 'deliver', 'design', 'do', 'download', 'draft', 'draw', 'drop', 'edit', 'email', 'empty', 'fill', 'find',
    'finish', 'fix', 'fold', 'follow', 'format', 'get', 'give', 'go', 'hang', 'install', 'invite', 'iron', 'learn', 'list', 'look',
    'mail', 'make', 'measure', 'meet', 'message', 'move', 'mow', 'open', 'order', 'organise', 'organize', 'outline', 'pack', 'paint',
    'pay', 'phone', 'pick', 'plan', 'plant', 'post', 'practice', 'practise', 'prepare', 'print', 'put', 'read', 'record', 'register',
    'remove', 'renew', 'repair', 'replace', 'reply', 'request', 'research', 'return', 'review', 'revise', 'ring', 'run', 'save',
    'schedule', 'search', 'sell', 'send', 'set', 'share', 'shop', 'show', 'sign', 'solve', 'sort', 'start', 'stop', 'study', 'submit',
    'swim', 'take', 'talk', 'tell', 'test', 'text', 'thank', 'throw', 'tidy', 'transfer', 'translate', 'try', 'turn', 'update',
    'upload',
    'vacuum',
    'visit',
    'walk',
    'wash',
    'watch',
    'water',
    'weigh',
    'wrap',
    'write',
    'summarise',
    'summarize',
    'finalise',
    'finalize',
  };

  /// Short words that say nothing about what to do.
  static const _filler = {'my', 'the', 'a', 'an', 'our', 'new', 'some', 'stuff', 'things', 'thing', 'work', 'on', 'for', 'about', 'with'};

  static bool isVague(String title) {
    final words = title.toLowerCase().split(RegExp(r"[^\p{L}\p{N}']+", unicode: true)).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return false;
    // "Work on the website" is as open as "website".
    if (words.length <= 5 && words.first == 'work' && words.contains('on')) return true;
    if (_verbs.contains(words.first)) {
      // "Do taxes" and "finish project" have a verb and still no first step.
      return words.length == 2 && const {'do', 'finish', 'start', 'fix', 'make'}.contains(words.first);
    }
    // A number usually makes it concrete: "Chapter 4", "10 km".
    if (words.any((w) => RegExp(r'\d').hasMatch(w))) return false;
    // Other alphabets are not judged with English rules.
    if (words.any((w) => RegExp(r'[^\x00-\u024F]').hasMatch(w))) return false;
    return words.where((w) => !_filler.contains(w)).length <= 2;
  }
}
