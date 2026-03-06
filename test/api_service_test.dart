import 'package:flutter_test/flutter_test.dart';

import 'package:hello_flutter/models/note.dart';
import 'package:hello_flutter/services/api_service.dart';
import 'fake_http_client.dart';

void main() {
  group('ApiService', () {
    test('fetchNotes returns list of notes on 200', () async {
      final client = FakeHttpClient()
        ..getBody = '''
        [
          {"id": 1, "title": "One", "body": "Content one"},
          {"id": 2, "title": "Two", "body": "Content two"}
        ]
        ''';
      final service = ApiService(client);
      final notes = await service.fetchNotes();
      expect(notes.length, 2);
      expect(notes[0].id, 1);
      expect(notes[0].title, 'One');
      expect(notes[0].content, 'Content one');
      expect(notes[1].id, 2);
      expect(notes[1].title, 'Two');
    });

    test('fetchNotes throws on non-200', () async {
      final client = FakeHttpClient()..getStatus = 500;
      final service = ApiService(client);
      expect(
        () => service.fetchNotes(),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('500'))),
      );
    });

    test('createNote returns created note on 201', () async {
      final client = FakeHttpClient()
        ..postBody = '{"id": 101, "title": "New", "body": "New content"}';
      final service = ApiService(client);
      final note = await service.createNote(const Note(id: 0, title: 'New', content: 'New content'));
      expect(note.id, 101);
      expect(note.title, 'New');
      expect(note.content, 'New content');
    });

    test('createNote throws on non-201', () async {
      final client = FakeHttpClient()..postStatus = 400;
      final service = ApiService(client);
      expect(
        () => service.createNote(const Note(id: 0, title: 'X', content: 'Y')),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('400'))),
      );
    });

    test('updateNote returns updated note on 200', () async {
      final client = FakeHttpClient()
        ..putBody = '{"id": 1, "title": "Updated", "body": "Updated content"}';
      final service = ApiService(client);
      final note = await service.updateNote(const Note(id: 1, title: 'Updated', content: 'Updated content'));
      expect(note.id, 1);
      expect(note.title, 'Updated');
      expect(note.content, 'Updated content');
    });

    test('updateNote throws on non-200', () async {
      final client = FakeHttpClient()..putStatus = 404;
      final service = ApiService(client);
      expect(
        () => service.updateNote(const Note(id: 999, title: 'X', content: 'Y')),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('404'))),
      );
    });

    test('deleteNote completes on 200', () async {
      final client = FakeHttpClient();
      final service = ApiService(client);
      await expectLater(service.deleteNote(1), completes);
    });

    test('deleteNote throws on non-200', () async {
      final client = FakeHttpClient()..deleteStatus = 500;
      final service = ApiService(client);
      expect(
        () => service.deleteNote(1),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains('500'))),
      );
    });
  });
}
