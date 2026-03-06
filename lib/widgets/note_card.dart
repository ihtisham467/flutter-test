import 'package:flutter/material.dart';

import 'package:hello_flutter/models/note.dart';

/// Reusable card for displaying a single note in the list.
/// Extracting this as a widget keeps the list screen simpler and makes the note row easy to reuse.
class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Short preview: first 50 chars of content (or full if shorter).
    final preview = note.content.length > 50
        ? '${note.content.substring(0, 50)}...'
        : note.content;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          note.title,
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          preview,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: onTap,
      ),
    );
  }
}
