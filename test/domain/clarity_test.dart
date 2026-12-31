import 'package:apogee/domain/tasks/clarity.dart';
import 'package:flutter_test/flutter_test.dart';

/// The laptop has the same rule: `web_dashboard/src/lib/clarity.test.ts` holds the same titles.
void main() {
  test('asks for topics and leaves actions alone', () {
    for (final t in ['Website', 'website', 'New website', 'Taxes', 'My project', 'Garden']) {
      expect(Clarity.isVague(t), isTrue, reason: t);
    }
    for (final t in [
      'Call Mom',
      'Buy stamps',
      'Reply to Alex',
      'Book the dentist',
      'Website: write the headline',
      'Oma anrufen',
      'Clean',
      '',
    ]) {
      expect(Clarity.isVague(t), isFalse, reason: t);
    }
  });
  test('a step, a note or a short estimate is clear enough', () {
    expect(Clarity.isVague('Website', hasSteps: true), isFalse);
    expect(Clarity.isVague('Website', notes: 'Start with the logo'), isFalse);
    expect(Clarity.isVague('Laundry', estimateMin: 15), isFalse);
  });
}
