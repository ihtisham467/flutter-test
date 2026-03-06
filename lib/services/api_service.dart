import 'dart:convert';

import 'package:hello_flutter/models/note.dart';
import 'package:http/http.dart' as http;

/// Central API layer for notes. All HTTP calls go through this service.
/// Think of it like a Laravel API client or a dedicated HTTP service class.
/// [client] is optional: pass a custom client in tests to mock HTTP (defaults to real client).
class ApiService {
  ApiService([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  /// GET /posts — fetch all notes.
  Future<List<Note>> fetchNotes() async {
    final response = await _client.get(Uri.parse(_baseUrl));
    if (response.statusCode != 200) {
      throw Exception('Failed to load notes: ${response.statusCode}');
    }
    final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
    return list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /posts — create a new note. API returns the created note with an id.
  Future<Note> createNote(Note note) async {
    final response = await _client.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'title': note.title, 'body': note.content}),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create note: ${response.statusCode}');
    }
    return Note.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// PUT /posts/:id — update an existing note.
  Future<Note> updateNote(Note note) async {
    final response = await _client.put(
      Uri.parse('$_baseUrl/${note.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(note.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update note: ${response.statusCode}');
    }
    return Note.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// DELETE /posts/:id — delete a note.
  Future<void> deleteNote(int id) async {
    final response = await _client.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete note: ${response.statusCode}');
    }
  }
}
