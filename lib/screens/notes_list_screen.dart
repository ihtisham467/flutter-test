import 'package:flutter/material.dart';

import 'package:hello_flutter/models/note.dart';
import 'package:hello_flutter/services/api_service.dart';
import 'package:hello_flutter/widgets/note_card.dart';
import 'package:hello_flutter/screens/note_form_screen.dart';

/// Main list screen: shows all notes in a ListView, FAB to add, tap to edit, swipe to delete.
/// State is held in _notes and _loading; setState() tells Flutter to rebuild the UI when these change.
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  List<Note> _notes = [];
  bool _loading = true;
  String _searchQuery = '';
  final _apiService = ApiService();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filter notes by search query (title and content, case-insensitive). Empty query = show all.
  List<Note> get _filteredNotes {
    if (_searchQuery.isEmpty) return _notes;
    final q = _searchQuery.toLowerCase();
    return _notes.where((n) {
      return n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q);
    }).toList();
  }

  /// Fetch notes from API and update state. Called on init and when returning from form.
  /// After any async gap we check "mounted" so we don't call setState if the widget was disposed.
  Future<void> _loadNotes() async {
    setState(() => _loading = true); // Triggers a rebuild so the user sees the loading indicator.
    try {
      final list = await _apiService.fetchNotes();
      if (mounted) {
        setState(() {
          _notes = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load notes: $e')),
        );
      }
    }
  }

  /// Navigate to form for creating a new note. When we pop back, refetch the list.
  void _openCreateForm() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => const NoteFormScreen(),
      ),
    );
    _loadNotes();
  }

  /// Navigate to form for editing. When we pop back, refetch the list.
  void _openEditForm(Note note) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormScreen(note: note),
      ),
    );
    _loadNotes();
  }

  /// Ask user to confirm, then delete via API and remove from list.
  Future<void> _deleteNote(Note note) async {
    try {
      await _apiService.deleteNote(note.id);
      if (mounted) {
        setState(() => _notes.removeWhere((n) => n.id == note.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  /// Show a confirmation dialog before deleting. Returns true if user confirmed (item will be removed).
  Future<bool> _confirmDelete(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text(
          'Delete "${note.title}"? This cannot be undone.',
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('DevNotes'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search notes...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value.trim()),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadNotes,
                    child: _notes.isEmpty
                        ? const SingleChildScrollView(
                            physics: AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: 200,
                              child: Center(child: Text('No notes yet. Tap + to add one.')),
                            ),
                          )
                        : filtered.isEmpty
                            ? SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: SizedBox(
                                  height: 200,
                                  child: Center(
                                    child: Text(
                                      _searchQuery.isEmpty
                                          ? 'No notes yet. Tap + to add one.'
                                          : 'No notes match "$_searchQuery".',
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final note = filtered[index];
                        // Dismissible: swipe left to reveal delete. confirmDismiss shows a dialog; if user confirms we delete then return true so the tile is removed.
                        return Dismissible(
                          key: ValueKey<int>(note.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 16),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (_) async {
                            final ok = await _confirmDelete(note);
                            if (ok) await _deleteNote(note);
                            return ok;
                          },
                          child: NoteCard(
                            note: note,
                            onTap: () => _openEditForm(note),
                          ),
                        );
                                },
                              ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateForm,
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
    );
  }
}
