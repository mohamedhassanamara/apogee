import 'dart:async';
import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/automation/rules.dart';
import '../../domain/entities/entities.dart';
import '../../domain/msg.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import '../metrics.dart';
import '../settings.dart';
import '../store.dart';
import 'body_commands.dart';
import 'derive.dart';
import 'entity_commands.dart';
import 'game_commands.dart';
import 'habit_commands.dart';
import 'import_commands.dart';
import 'learn_commands.dart';
import 'calendar_commands.dart';
import 'rule_commands.dart';
import 'screen_commands.dart';
import 'season_commands.dart';
import 'server_commands.dart';
import 'session_commands.dart';
import 'setup_commands.dart';
import 'task_commands.dart';
import 'tx.dart';

export 'tx.dart';

typedef Handler = Future<Object?> Function(Tx tx, Args a);

class CommandSpec {
  const CommandSpec(this.handler, {this.laptop = true});
  final Handler handler;

  /// False for actions that must be confirmed on the phone.
  final bool laptop;
}

class CommandResult {
  const CommandResult({
    required this.opId,
    required this.value,
    required this.label,
    required this.changes,
    required this.events,
    required this.undoable,
    this.replayed = false,
  });
  final String opId;
  final Msg label;
  final Object? value;
  final List<Change> changes;
  final List<GameEvent> events;
  final bool undoable, replayed;
}

/// A committed command, broadcast to the phone UI and to connected browsers.
class LiveUpdate {
  const LiveUpdate(this.opId, this.origin, this.label, this.changes, this.events);
  final String opId, origin;
  final Msg label;
  final List<Change> changes;
  final List<GameEvent> events;
}

/// The single entry point for every change, from the phone UI, a notification action, a widget or the laptop.
class AppCommands {
  AppCommands({required this.store, required this.settings, required this.clock, String Function()? newId})
    : newId = newId ?? const Uuid().v4 {
    for (final register in [
      registerEntities,
      registerTasks,
      registerHabits,
      registerSessions,
      registerBody,
      registerScreen,
      registerSeasons,
      registerGame,
      registerImport,
      registerServer,
      registerSetup,
      registerLearn,
      registerRules,
      registerCalendar,
    ]) {
      register(_specs);
    }
  }

  final EntityStore store;
  final SettingsStore settings;

  /// Replaced when the time zone or the start of the day changes.
  LogicalClock clock;
  final String Function() newId;
  final _specs = <String, CommandSpec>{};
  final _live = StreamController<LiveUpdate>.broadcast();
  Future<void> _queue = Future.value();

  Metrics get metrics => Metrics(store);
  Stream<LiveUpdate> get live => _live.stream;
  Iterable<String> get names => _specs.keys;
  bool allowedOnLaptop(String name) => _specs[name]?.laptop ?? false;

  /// Runs one command atomically. The same [opId] never applies twice: a retry returns the first result.
  Future<CommandResult> run(String name, [Map<String, Object?> args = const {}, String? opId, String origin = 'phone']) {
    // One at a time: a tap and a laptop edit can never interleave half-way.
    final done = _queue.then((_) async {
      final r = await _run(name, args, opId ?? newId(), origin);
      if (!r.replayed) await _rules(name, r, const []);
      return r;
    });
    _queue = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  /// Runs the rules a finished command sets off. A failing rule is logged and never spoils the command itself.
  Future<void> _rules(String name, CommandResult r, List<String> chain) async {
    final moments = momentsOf(name, r.changes, r.events, clock.today);
    if (moments.isEmpty) return;
    for (final rule in await store.list<Rule>(where: 'enabled = 1', order: 'created_at')) {
      if (!moments.any((m) => Rules.matches(rule, m))) continue;
      Future<void> note(Msg why) => _run('rule.note', {'id': rule.id, 'message': why.toJson()}, 'note:${rule.id}:${r.opId}', 'rule');
      try {
        if (chain.contains(rule.id) || chain.length >= Rules.maxChain) {
          await note(Rules.reasons.chain);
          continue;
        }
        final next = await _run('rule.run', {'id': rule.id}, newId(), 'rule');
        await _rules('rule.run', next, [...chain, rule.id]);
      } on RuleSkipped catch (e) {
        await note(e.why);
      } on AppError catch (e) {
        await note(Msg(e.message));
      }
    }
  }

  Future<CommandResult> _run(String name, Map<String, Object?> args, String opId, String origin) async {
    final spec = _specs[name] ?? (throw NotFound('command $name'));
    if (opId.isEmpty || opId.length > 80) throw const InvalidInput('Invalid operation id', 'opId');
    final result = await store.db.transaction(() async {
      final seen = await store.get<AppliedOperation>(opId);
      if (seen != null) {
        return CommandResult(
          opId: opId,
          value: jsonDecode(seen.result),
          label: Msg.fromJson((jsonDecode(seen.label) as Map).cast<String, Object?>()),
          changes: const [],
          events: const [],
          undoable: false,
          replayed: true,
        );
      }
      final tx = Tx(store, settings, clock, clock.now(), newId, origin);
      final value = await spec.handler(tx, Args(args));
      await derive(tx, metrics);
      final changes = [
        for (final c in tx.changes.values)
          if (c.before != null || c.after != null) c,
      ];
      await store.write(
        AppliedOperation(
          id: opId,
          createdAt: tx.now,
          updatedAt: tx.now,
          revision: 1,
          command: name,
          label: jsonEncode(tx.message.toJson()),
          origin: origin,
          at: tx.now,
          undoable: tx.undoable && changes.isNotEmpty && tx.label.isNotEmpty,
          changes: jsonEncode([
            if (tx.undoable)
              for (final c in changes) c.toJson(),
          ]),
          result: jsonEncode(value),
        ),
      );
      return CommandResult(
        opId: opId,
        value: value,
        label: tx.message,
        changes: changes,
        events: tx.events,
        undoable: tx.undoable && changes.isNotEmpty && tx.label.isNotEmpty,
      );
    });
    if (!result.replayed && (result.changes.isNotEmpty || result.events.isNotEmpty)) {
      _live.add(LiveUpdate(result.opId, origin, result.label, result.changes, result.events));
    }
    return result;
  }

  /// Another connection (a notification button) changed the database: everything shown must be read again.
  Future<void> changedOutside() async {
    await settings.load();
    _live.add(LiveUpdate('outside', 'system', const Msg(''), const [], const [GameEvent('newDay')]));
  }

  Future<void> dispose() => _live.close();
}
