/// Data model for a developer note.
/// Similar to an Eloquent model or DTO: holds id, title, and content.
/// We use "content" in the app; the JSONPlaceholder API uses "body", so we map in fromJson/toJson.
class Note {
  final int id;
  final String title;
  final String content;

  const Note({
    required this.id,
    required this.title,
    required this.content,
  });

  /// Build a Note from JSON (e.g. API response). API returns "body", we store as "content".
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      content: json['body'] as String? ?? '',
    );
  }

  /// Convert to JSON for API requests. API expects "body", so we send content as "body".
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': content,
    };
  }

  /// Copy with new fields (useful when updating; id stays the same).
  Note copyWith({int? id, String? title, String? content}) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }
}
