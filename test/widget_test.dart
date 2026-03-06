// DevNotes app smoke test: launch the app and verify the list screen appears.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hello_flutter/main.dart';

void main() {
  testWidgets('DevNotes app shows list screen with title', (WidgetTester tester) async {
    await tester.pumpWidget(const DevNotesApp());
    expect(find.text('DevNotes'), findsOneWidget);
  });
}
