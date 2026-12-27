import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(List<int> items) => MaterialApp(
    theme: buildTheme(Brightness.dark),
    home: Scaffold(
      body: AnimatedItems<int>(
        items: items,
        idOf: (i) => i,
        builder: (_, i, _) => SizedBox(height: 50, child: Text('row $i')),
      ),
    ),
  );

  testWidgets('removed rows collapse, then leave', (t) async {
    await t.pumpWidget(host([1, 2, 3]));
    await t.pumpWidget(host([1, 3]));
    expect(find.text('row 2'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('row 2'), findsNothing);
    expect(t.getTopLeft(find.text('row 3')).dy, 50);
  });

  testWidgets('a removed row can come back mid-animation', (t) async {
    await t.pumpWidget(host([1, 2]));
    await t.pumpWidget(host([1]));
    await t.pump(const Duration(milliseconds: 80));
    await t.pumpWidget(host([1, 2]));
    await t.pumpAndSettle();
    expect(find.text('row 2'), findsOneWidget);
  });

  testWidgets('reordering glides instead of jumping', (t) async {
    await t.pumpWidget(host([1, 2, 3]));
    await t.pumpWidget(host([3, 1, 2]));
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    expect(t.getTopLeft(find.text('row 3')).dy, greaterThan(40));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('row 3')).dy, 0);
  });

  test('ICU plurals', () {
    expect(tr('{n, plural, one{# task} other{# tasks}}', {'n': 1}), '1 task');
    expect(tr('{n, plural, one{# task} other{# tasks}}', {'n': 4}), '4 tasks');
  });
}
