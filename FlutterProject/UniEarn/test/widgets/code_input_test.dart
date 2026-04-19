import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/widgets/code_input.dart';

void main() {
  group('CodeInput', () {
    testWidgets('fires onCompleted after 4 digits entered', (tester) async {
      String? completed;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CodeInput(
            length: 4,
            onCompleted: (v) => completed = v,
          ),
        ),
      ));
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(4));
      await tester.enterText(fields.at(0), '1');
      await tester.enterText(fields.at(1), '2');
      await tester.enterText(fields.at(2), '3');
      await tester.enterText(fields.at(3), '4');
      await tester.pumpAndSettle();
      expect(completed, '1234');
    });

    testWidgets('fires onChanged progressively', (tester) async {
      final seen = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CodeInput(
            length: 4,
            onChanged: seen.add,
          ),
        ),
      ));
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '7');
      await tester.enterText(fields.at(1), '7');
      expect(seen, ['7', '77']);
    });
  });
}
