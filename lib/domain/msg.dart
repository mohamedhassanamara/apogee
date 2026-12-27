/// Text produced by the domain: an English source template plus arguments, translated at the edge.
class Msg {
  const Msg(this.text, [this.args]);
  factory Msg.fromJson(Map<String, Object?> j) => Msg(j['t']! as String, (j['a'] as Map?)?.cast<String, Object>());
  final String text;
  final Map<String, Object>? args;
  Map<String, Object?> toJson() => {'t': text, if (args != null) 'a': args};
  @override
  String toString() => args == null ? text : '$text $args';
}
