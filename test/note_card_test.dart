import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hello_flutter/models/note.dart';
import 'package:hello_flutter/widgets/note_card.dart';

void main() {
  group('NoteCard', () {
    testWidgets('displays note title and content preview', (WidgetTester tester) async {
      const note = Note(
        id: 1,
        title: 'My note title',
        content: 'Short content',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('My note title'), findsOneWidget);
      expect(find.text('Short content'), findsOneWidget);
    });

    testWidgets('truncates long content to 50 chars in preview', (WidgetTester tester) async {
      const note = Note(
        id: 1,
        title: 'Title',
        content: 'This is a very long content that should be truncated at fifty characters for the preview.',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('Title'), findsOneWidget);
      // Preview is first 50 chars + "..."; full content is not shown.
      expect(find.textContaining('This is a very long content'), findsOneWidget);
      expect(find.textContaining('...'), findsOneWidget);
      expect(find.textContaining('characters for the preview'), findsNothing);
    });

    testWidgets('calls onTap when card is tapped', (WidgetTester tester) async {
      var tapped = false;
      const note = Note(id: 1, title: 'Tap me', content: '');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: note,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ListTile));
      await tester.pump();
      expect(tapped, true);
    });
  });
}
