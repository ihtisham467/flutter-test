# DevNotes – Flutter Practice App

A small developer notes app for learning Flutter: full CRUD with a clean folder structure, API integration, and simple state management.

## What the app does

- **List notes** – Fetches notes from a public API and shows them in a list (title + content preview).
- **Create note** – Tap the floating + button, fill title and content, tap Save.
- **Edit note** – Tap a note to open the form, edit, and save.
- **Delete note** – Swipe a note left; a confirmation dialog appears. Confirm to delete.
- **Refresh list** – Pull down on the list to refetch notes from the API.
- **Search** – Use the search bar to filter notes by title or content (case-insensitive).

Loading indicators are shown while API calls are in progress.

## Project structure

```
lib/
  main.dart                 # App entry; MaterialApp and home screen
  models/
    note.dart               # Note model (id, title, content); fromJson / toJson
  services/
    api_service.dart        # All HTTP calls: fetchNotes, createNote, updateNote, deleteNote
  screens/
    notes_list_screen.dart   # List view, FAB, swipe-to-delete, navigation to form
    note_form_screen.dart   # Create/edit form (title + content, Save)
  widgets/
    note_card.dart          # Single note row (title + preview) for the list
```

## Mapping to backend concepts (e.g. Laravel)

| Flutter              | Backend analogy                          |
|----------------------|------------------------------------------|
| `models/note.dart`   | Eloquent model or DTO; fromJson/toJson like serialization |
| `services/api_service.dart` | HTTP client or API service; all external API calls live here |
| Screens              | Controllers + views; they hold UI state and call the service |
| `setState()`         | Updating state that triggers a re-render (like re-rendering a view after data change) |
| `Navigator.push` / `pop` | Redirect or route to another “page” and back |

## How to run

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run the app (device or emulator):
   ```bash
   flutter run
   ```
3. Run tests:
   ```bash
   flutter test
   ```

## Tests

- **test/note_test.dart** – Unit tests for the `Note` model: `fromJson` (including body→content), `toJson`, and `copyWith`.
- **test/api_service_test.dart** – Unit tests for `ApiService`: fetch/create/update/delete with a fake HTTP client; success responses are parsed correctly, non-2xx throws.
- **test/note_card_test.dart** – Widget tests for `NoteCard`: displays title and preview, truncates long content, and invokes `onTap` when tapped.
- **test/widget_test.dart** – Smoke test: app launches and shows the DevNotes list screen.
- **test/fake_http_client.dart** – Test helper: fake `http.Client` used to mock API responses in `api_service_test.dart`.

## API used

The app uses **JSONPlaceholder** for demonstration:

- Base URL: `https://jsonplaceholder.typicode.com/posts`
- GET returns 100 fake posts; we treat them as “notes” (title + body → content).
- POST, PUT, and DELETE are **faked**: the API returns success (e.g. 201, 200) but does not persist data. After a full refresh (e.g. pull or restart), the list will show the original 100 items again. This is fine for learning API integration and CRUD flow.
