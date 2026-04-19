import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/models/task.dart';
import 'package:uniearn/widgets/task_card.dart';

Task _task({bool urgent = false, TaskStatus status = TaskStatus.pending}) =>
    Task(
      id: 't1',
      publisherId: 'u1',
      title: '幫忙買大門口的滷味',
      category: TaskCategory.errand,
      location: '女二舍 3 樓',
      reward: 150,
      status: status,
      verificationCode: '1234',
      isUrgent: urgent,
      createdAt: DateTime.now(),
    );

void main() {
  group('TaskCard', () {
    testWidgets('renders title, reward and location', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TaskCard(task: _task())),
      ));
      expect(find.text('幫忙買大門口的滷味'), findsOneWidget);
      expect(find.text('150 UC'), findsOneWidget);
      expect(find.text('女二舍 3 樓'), findsOneWidget);
    });

    testWidgets('shows UrgentPill when task.isUrgent', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TaskCard(task: _task(urgent: true))),
      ));
      expect(find.byType(UrgentPill), findsOneWidget);
      expect(find.text('急件'), findsOneWidget);
    });

    testWidgets('hides status badge by default, shows when showStatus',
        (tester) async {
      // Default: no status badge
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TaskCard(task: _task())),
      ));
      expect(find.text('等待接單'), findsNothing);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TaskCard(task: _task(), showStatus: true),
        ),
      ));
      expect(find.text('等待接單'), findsOneWidget);
    });

    testWidgets('fires onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TaskCard(task: _task(), onTap: () => tapped = true),
        ),
      ));
      await tester.tap(find.byType(TaskCard));
      expect(tapped, true);
    });
  });
}
