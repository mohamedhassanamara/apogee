import 'package:apogee/domain/screentime/usage.dart';
import 'package:flutter_test/flutter_test.dart';

const _min = 60000;
UsageEvent _in(int m, [String app = 'a', String page = 'p']) => UsageEvent(UsageKind.entered, m * _min, app, page);
UsageEvent _out(int m, [String app = 'a', String page = 'p']) => UsageEvent(UsageKind.left, m * _min, app, page);
UsageEvent _all(int m, [UsageKind k = UsageKind.allOff]) => UsageEvent(k, m * _min);

void main() {
  List<int> sum(List<UsageEvent> e, {Set<String> apps = const {'a', 'b'}, List<(int, int)> days = const [(0, 1000)], int now = 1000}) =>
      UsageMeter.onScreen(e, apps, [for (final (a, b) in days) (a * _min, b * _min)], now: now * _min).map((ms) => ms ~/ _min).toList();

  test('minutes between coming and going, only of the chosen apps', () {
    expect(sum([_in(10), _out(15), _in(20, 'x'), _out(60, 'x'), _in(70, 'b'), _out(72, 'b')]), [7]);
  });
  test('moving between pages of one app, and two apps side by side, count once', () {
    expect(sum([_in(10), _in(12, 'a', 'q'), _out(12), _out(20, 'a', 'q')]), [10]);
    expect(sum([_in(10), _in(12, 'b'), _out(20), _out(25, 'b')]), [15]);
  });
  test('the screen going off ends it, also without a goodbye, and a late goodbye changes nothing', () {
    expect(sum([_in(10), _all(14), _out(50)]), [4]);
  });
  test('after a crash only what is certain counts', () {
    expect(sum([_in(10), _in(13, 'a', 'q'), _all(300, UsageKind.restarted)]), [3]);
  });
  test('time is split at the edge of a day, and an open app counts until now', () {
    expect(sum([_in(90), _out(110), _in(150)], days: [(0, 100), (100, 160)], now: 160), [10, 20]);
    expect(sum([_in(-30), _out(5)]), [5]);
  });
}
