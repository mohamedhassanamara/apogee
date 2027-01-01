import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart';

/// The practices of the ten methods, done the person's way.
void main() {
  testWidgets('by hand: one frog a day', (t) async {
    final u = await open(t, 'frog'), x = by('frog');
    await u.tap(find.text('Choose'));
    await u.tap(find.descendant(of: an('priorities.frog'), matching: find.text('Frog')).first);
    await u.tap(find.text('Save'));
    await at(u, x, 1);
    await u.tap(find.text('Start, 25m'));
    await t.enterText(find.descendant(of: an('step.first'), matching: find.byType(TextField)), 'Write three words');
    await u.settle(2);
    await u.tap(an('step.start'));
    await at(u, x, 2);
    await t.enterText(find.descendant(of: an('task.cue'), matching: find.byType(TextField)), 'When I sit down at my desk');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await at(u, x, 3);
    expect(find.text('When I sit down at my desk'), findsOneWidget);
    expect(find.textContaining('Write three words'), findsOneWidget);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: never miss twice', (t) async {
    final u = await open(t, 'comeback'), x = by('comeback');
    await u.tap(find.descendant(of: an('today.comeback'), matching: find.textContaining('One page')));
    await at(u, x, 1);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: fewer tasks at once', (t) async {
    final u = await open(t, 'limit'), x = by('limit');
    await u.tap(find.text('Start, 10m'));
    expect(find.text('Write the summary'), findsOneWidget);
    await u.tap(an('limit.go'));
    await at(u, x, 1);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: a season', (t) async {
    final u = await open(t, 'season'), x = by('season');
    await u.tap(find.text('Start a 12-week season'));
    await at(u, x, 1);
    await u.tap(find.descendant(of: an('season.goals'), matching: find.text('Run 10 km')));
    await t.enterText(find.descendant(of: an('season.name'), matching: find.byType(TextField)), 'Summer of running');
    await u.settle(2);
    await u.tap(find.text('Start the season'));
    await at(u, x, 2);
    await read(u, 'Next');
    await at(u, x, 3);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: who you are becoming', (t) async {
    final u = await open(t, 'identity'), x = by('identity');
    await u.tap(find.text('Read before bed'));
    await at(u, x, 1);
    await u.tap(an('habit.edit'));
    final field = find.descendant(of: an('habit.identity'), matching: find.byType(TextField));
    await t.scrollUntilVisible(field, 200, scrollable: find.byType(Scrollable).last);
    await t.enterText(field, 'I am a reader');
    await u.settle(2);
    await u.tap(an('habit.save'));
    await at(u, x, 2);
    expect(find.text('I am a reader'), findsOneWidget);
    await read(u, 'Finish');
    await endOf(u);
  });

  testWidgets('by hand: urge check', (t) async {
    final u = await open(t, 'urge'), x = by('urge');
    await u.tap(find.text('I feel like scrolling'));
    await at(u, x, 1);
    await u.settle(30);
    await u.tap(find.text('Bored'));
    await u.tap(an('pass.leave'));
    await at(u, x, 2);
    await read(u, 'Finish');
    await endOf(u);
  });
}
