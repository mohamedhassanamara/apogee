import 'dart:math' as math;

/// What Android writes down about the pages of apps.
enum UsageKind { left, entered, allOff, restarted }

class UsageEvent {
  const UsageEvent(this.kind, this.at, [this.app = '', this.page = '']);
  final UsageKind kind;
  final int at;
  final String app, page;
}

/// Adds up how long apps were on screen. Android only tells when a page came and went.
abstract final class UsageMeter {
  /// Milliseconds within each of [days] (from, to) in which at least one of [apps] was on screen. Two of them side by side count once.
  /// [events] should begin some hours before the first day, so an app that was already open is known.
  static List<int> onScreen(Iterable<UsageEvent> events, Set<String> apps, List<(int, int)> days, {required int now}) {
    final out = List.filled(days.length, 0), open = <String>{};
    int? since;
    var last = 0;
    void close(int at) {
      if (since case final from?) {
        for (final (i, (a, b)) in days.indexed) {
          out[i] += math.max(0, math.min(at, b) - math.max(from, a));
        }
      }
      since = null;
    }

    for (final e in events) {
      switch (e.kind) {
        case UsageKind.entered:
          if (apps.contains(e.app)) {
            open.add('${e.app}/${e.page}');
            since ??= e.at;
          }
        case UsageKind.left:
          if (open.remove('${e.app}/${e.page}') && open.isEmpty) close(e.at);
        case UsageKind.allOff:
          open.clear();
          close(e.at);
        // After a crash nobody wrote down the end. Only what is certain counts.
        case UsageKind.restarted:
          open.clear();
          close(last);
      }
      last = e.at;
    }
    close(now);
    return out;
  }
}
