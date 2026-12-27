/// Expected failures. The server maps them to status codes, the phone shows the message.
sealed class AppError implements Exception {
  const AppError(this.code, this.message);
  final String code, message;
  Map<String, Object?> toJson() => {'code': code, 'message': message};
  @override
  String toString() => '$code: $message';
}

class InvalidInput extends AppError {
  const InvalidInput(String message, [this.field]) : super('invalid', message);
  final String? field;
  @override
  Map<String, Object?> toJson() => {...super.toJson(), if (field != null) 'field': field};
}

class NotFound extends AppError {
  const NotFound(String what) : super('not_found', what);
}

class NotAllowed extends AppError {
  const NotAllowed(String message) : super('not_allowed', message);
}

/// The same fields changed on both sides. Carries both values so a person can choose.
class Conflict extends AppError {
  const Conflict(this.entityType, this.id, this.revision, this.fields)
    : super('conflict', 'This was changed somewhere else in the meantime.');
  final String entityType, id;
  final int revision;
  final Map<String, ({Object? current, Object? wanted})> fields;
  @override
  Map<String, Object?> toJson() => {
    ...super.toJson(),
    'type': entityType,
    'id': id,
    'revision': revision,
    'fields': {
      for (final e in fields.entries) e.key: {'current': e.value.current, 'wanted': e.value.wanted},
    },
  };
}
