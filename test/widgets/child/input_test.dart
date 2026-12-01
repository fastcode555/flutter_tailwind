import 'package:flutter/material.dart';
import 'package:flutter_tailwind/flutter_tailwind.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_shared/adapter_helpers.dart';

/// [Input] takes the controller, focus node and max lines it is given on every rebuild, not only the first: when its
/// parent's children move (a banner inserted above two fields), the state it keeps may stand for another field.
void main() {
  setUp(setUpMockAdapter);
  tearDown(tearDownAdapter);

  TextField field(WidgetTester tester, [int i = 0]) =>
      tester.widget<TextField>(find.byType(TextField).at(i));

  testWidgets('a new controller is taken: the field shows and edits its text',
      (tester) async {
    final a = TextEditingController(text: 'name');
    final b = TextEditingController(text: 'description');
    await pumpBuilder(tester, Input(controller: a));
    expect(field(tester).controller, same(a));

    await pumpBuilder(tester, Input(controller: b));
    expect(field(tester).controller, same(b));
    expect(find.text('description'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'typed');
    expect(b.text, 'typed');
    expect(a.text, 'name');
  });

  testWidgets(
      'two fields pushed down by a widget above keep their own controllers',
      (tester) async {
    final name = TextEditingController(text: 'John');
    final description = TextEditingController();
    Widget page({required bool banner}) => Column(
          children: [
            if (banner) const Text('Not approved'),
            Input.outline(controller: name),
            Input.outline(controller: description, maxLines: 3),
          ],
        );
    await pumpBuilder(tester, page(banner: false));
    await pumpBuilder(tester, page(banner: true));

    expect(field(tester, 0).controller, same(name));
    expect(field(tester, 0).maxLines, isNot(3));
    expect(field(tester, 1).controller, same(description));
    expect(field(tester, 1).maxLines, 3);

    await tester.enterText(find.byType(TextField).at(0), 'Riverside');
    expect(name.text, 'Riverside');
    expect(description.text, isEmpty);
  });

  testWidgets('a new focus node is taken', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await pumpBuilder(tester, Input(focusNode: first));
    await pumpBuilder(tester, Input(focusNode: second));
    expect(field(tester).focusNode, same(second));

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(second.hasFocus, isTrue);
    expect(first.hasFocus, isFalse);
  });

  testWidgets(
      'given none, it makes its own controller and keeps it across rebuilds',
      (tester) async {
    await pumpBuilder(tester, const Input());
    final own = field(tester).controller;
    await tester.enterText(find.byType(TextField), 'kept');
    await pumpBuilder(tester, const Input(maxLines: 2));
    expect(field(tester).controller, same(own));
    expect(find.text('kept'), findsOneWidget);
    expect(field(tester).maxLines, 2);
  });
}
