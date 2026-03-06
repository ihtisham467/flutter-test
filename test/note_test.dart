import 'package:flutter_test/flutter_test.dart';

import 'package:hello_flutter/models/note.dart';

void main() {
  group('Note', () {
    test('fromJson parses API response and maps body to content', () {
      final json = {
        'id': 1,
        'userId': 10,
        'title': 'Test title',
        'body': 'Test body content',
      };
      final note = Note.fromJson(json);
      expect(note.id, 1);
      expect(note.title, 'Test title');
      expect(note.content, 'Test body content');
    });

    test('fromJson uses empty string when title or body is null', () {
      final json = {'id': 2, 'title': null, 'body': null} as Map<String, dynamic>;
      final note = Note.fromJson(json);
      expect(note.id, 2);
      expect(note.title, '');
      expect(note.content, '');
    });

    test('toJson maps content to body for API', () {
      const note = Note(id: 1, title: 'A', content: 'B');
      final json = note.toJson();
      expect(json['id'], 1);
      expect(json['title'], 'A');
      expect(json['body'], 'B');
      expect(json.containsKey('content'), false);
    });

    test('copyWith updates only provided fields', () {
      const note = Note(id: 1, title: 'Old', content: 'Old content');
      final updated = note.copyWith(title: 'New');
      expect(updated.id, 1);
      expect(updated.title, 'New');
      expect(updated.content, 'Old content');
    });

    test('copyWith with no args returns equal note', () {
      const note = Note(id: 1, title: 'T', content: 'C');
      final copied = note.copyWith();
      expect(copied.id, note.id);
      expect(copied.title, note.title);
      expect(copied.content, note.content);
    });
  });
}
