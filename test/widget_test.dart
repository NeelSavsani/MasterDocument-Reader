import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/main.dart';

void main() {
  testWidgets('splash opens the single-select language screen', (tester) async {
    await tester.pumpWidget(const MasterDocumentReaderApp());
    expect(find.text('Master\nDocument Reader'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Abkhazian'), findsOneWidget);
    expect(find.text('Zulu'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pump();

    final checkedOptions = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.checked == true,
    );
    expect(checkedOptions, findsOneWidget);
  });
}

extension on Semantics {
  get checked => null;
}
