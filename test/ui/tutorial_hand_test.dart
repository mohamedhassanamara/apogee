import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart';

void main() {
  testWidgets('by hand: the four steps', (t) async {
    final u = await open(t, 'method'), x = by('method');
    await u.tap(find.bySemanticsLabel('Capture something'));
    await t.enterText(find.byType(TextField).first, 'Water the plants');
    await u.settle(2);
    await u.tap(find.text('Save'));
    await at(u, x, 1);
    await u.tap(find.text('Choose'));
    await u.tap(find.text('Book the dentist'));
    await u.tap(find.text('This is my day'));
    await at(u, x, 2);
    await u.tap(find.text('Start'));
    await at(u, x, 3);
    await u.tap(find.text('The task is finished'));
    await at(u, x, 4);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: session', (t) async {
    final u = await open(t, 'session'), x = by('session');
    await u.tap(find.text('Just 5 minutes'));
    await at(u, x, 1);
    await u.tap(find.text('Stop for now'));
    await at(u, x, 2);
    await u.tap(find.text('Start'));
    await at(u, x, 3);
    await u.tap(find.text('The task is finished'));
    await endOf(u);
  });

  testWidgets('by hand: close the day', (t) async {
    final u = await open(t, 'close'), x = by('close');
    await u.tap(an('today.close'));
    await at(u, x, 1);
    for (var i = 0; i < 3 && find.text('Tomorrow').evaluate().isEmpty; i++) {
      await u.tap(find.text('Next').first);
    }
    await u.tap(find.text('Tomorrow'));
    await at(u, x, 2);
    await u.end();
  });

  testWidgets('by hand: habits', (t) async {
    final u = await open(t, 'habits'), x = by('habits');
    await u.tap(an('habits.add'));
    await u.tap(find.descendant(of: an('habit.ideas'), matching: find.byType(ListRow)));
    await u.tap(find.text('Add habit'));
    await at(u, x, 1);
    await u.tap(find.bySemanticsLabel('Complete Read before bed'));
    await at(u, x, 2);
    await t.longPress(find.text('Stretch'));
    await u.settle();
    await u.tap(find.text('Small version'));
    await endOf(u);
  });

  testWidgets('by hand: routines', (t) async {
    final u = await open(t, 'routines'), x = by('routines');
    await u.tap(find.text('New routine'));
    await u.tap(an('routines.ideas'));
    await u.tap(find.text('Save'));
    await at(u, x, 1);
    await u.tap(find.text('Good morning'));
    await u.tap(an('routine.start'));
    await at(u, x, 2);
    await u.tap(an('player.done'));
    await endOf(u);
  });

  testWidgets('by hand: connecting the laptop opens no port', (t) async {
    final u = await open(t, 'laptop'), x = by('laptop');
    await u.tap(find.text('Turn on Mission Control'));
    await at(u, x, 1);
    expect(find.textContaining('192.168.1.20'), findsWidgets);
    await read(u, 'Next');
    await at(u, x, 2);
    await u.tap(find.text('Trust this browser'));
    await at(u, x, 3);
    await read(u, 'Finish');
    await endOf(u);
  });
}
