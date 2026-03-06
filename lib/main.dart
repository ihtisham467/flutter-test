import 'package:flutter/material.dart';

import 'package:hello_flutter/screens/notes_list_screen.dart';

/// App entry point. MaterialApp sets the theme and the first screen (home).
/// We use a single home and Navigator.push for the form; no named routes needed for this size.
void main() {
  runApp(const DevNotesApp());
}

class DevNotesApp extends StatelessWidget {
  const DevNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevNotes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotesListScreen(),
    );
  }
}
