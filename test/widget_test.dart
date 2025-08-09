// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gantt_chart_editor/main.dart';

void main() {
  testWidgets('Gantt chart editor smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GanttChartApp());

    // Verify that the Gantt Chart Editor title is present.
    expect(find.text('Gantt Chart Editor'), findsOneWidget);
    // Verify that at least one task is present.
    expect(find.text('Design'), findsOneWidget);
    // Add a new task
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    // Check for the new task default name
    expect(find.text('New Task'), findsOneWidget);
  });
}
