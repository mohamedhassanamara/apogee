import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart';

void main() {
  testWidgets('by hand: the first flight', (t) async {
    final u = await open(t, 'flight'), x = by('flight');
    await u.tap(find.bySemanticsLabel('Quick capture'));
    await t.enterText(find.byType(TextField).first, 'Water the plants');
    await u.settle(2);
    await u.tap(find.text('Save'));
    await at(u, x, 1);
    await u.tap(find.text('Begin'));
    await u.tap(find.text('That is right'));
    await u.tap(find.bySemanticsLabel('Energy 4 of 5, Good'));
    await u.tap(find.text('Next'));
    await u.tap(find.text('Book the dentist'));
    await u.tap(find.text('Next'));
    await u.tap(find.text('Next'));
    await at(u, x, 2);
    await u.tap(find.text('Start, 10m'));
    await at(u, x, 3);
    await u.tap(find.text('Finish now'));
    await u.tap(find.text('Finished, complete the task'));
    await at(u, x, 4);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: focus', (t) async {
    final u = await open(t, 'focus'), x = by('focus');
    await u.tap(find.text('Just 5 minutes'));
    await at(u, x, 1);
    await u.tap(find.text('Finish now'));
    await u.tap(find.text('Partly'));
    await at(u, x, 2);
    await u.tap(find.text('Start focus'));
    await at(u, x, 3);
    await u.tap(find.text('Finish now'));
    await u.tap(find.text('Finished, complete the task'));
    await endOf(u);
  });

  testWidgets('by hand: evening landing', (t) async {
    final u = await open(t, 'landing'), x = by('landing');
    await u.tap(find.text('Begin'));
    await at(u, x, 1);
    await u.tap(find.text('Next').first);
    await u.tap(find.text('Tomorrow'));
    await at(u, x, 2);
    await u.tap(find.text('Next').first);
    await u.tap(find.text('Next').first);
    await u.tap(find.text('Prepare the meeting'));
    await u.tap(find.text('Next').first);
    await u.tap(find.text('After breakfast'));
    await u.tap(find.text('Land the day'));
    await endOf(u);
  });

  testWidgets('by hand: auto-plan', (t) async {
    final u = await open(t, 'day'), x = by('day');
    await read(u, 'Next');
    await at(u, x, 1);
    await u.tap(find.text('Auto-plan'));
    await u.tap(find.text('Use this plan'));
    await at(u, x, 2);
    await read(u, 'Finish');
    await endOf(u);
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
    await u.tap(find.text('Minimum version'));
    await endOf(u);
  });

  testWidgets('by hand: routines', (t) async {
    final u = await open(t, 'routines'), x = by('routines');
    await u.tap(find.text('New'));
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
    await u.tap(find.text('Launch Mission Control'));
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
