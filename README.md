# Secure Notes

Secure Notes is a Flutter mobile app for storing private notes locally with biometric protection.

## What The App Does

- Requires biometric authentication before showing notes
- Stores notes in a local SQLite database
- Supports creating, reading, updating, and deleting notes
- Supports swipe-to-delete and delete-all
- Supports drag-and-drop ordering with persistence
- Supports English and French localization

## Tech Stack

- Flutter
- sqflite for SQLite storage
- path_provider for database path access
- local_auth for fingerprint/face authentication
- Flutter l10n for translations

## Architecture

The app is split into model, services, and UI layers:

- Model:
  - `lib/models/note.dart`
  - Contains the note entity and mapping helpers.

- Services:
  - `lib/services/database_helper.dart`
  - Handles database creation and note CRUD/order updates.
  - `lib/services/auth_service.dart`
  - Handles biometric capability checks and authentication.

- UI:
  - `lib/main.dart`
  - Contains app setup, localization wiring, auth gate, and notes list screen.
  - `lib/screens/note_form_screen.dart`
  - Shared add/edit note form with validation.

## Data Model

Each note includes:

- `id` (auto-increment primary key)
- `title` (required)
- `description` (required)
- `position` (used for persistent list ordering)

## Database Methods

Implemented methods in `DatabaseHelper`:

- `getAllNotes`
- `addNote`
- `updateNote`
- `deleteNote`
- `deleteAllNotes`
- `updateNotesOrder`

The database file is created in the app documents directory.

## Biometric Flow

1. App starts on a locked gate screen.
2. Device biometric support and enrollment are checked.
3. User authenticates with fingerprint/face.
4. On success, notes are shown.
5. On failure/cancel, a clear message is shown and the app stays locked.
6. App locks again when lifecycle moves to inactive/paused and asks again on resume.

## Reordering Notes

- Implemented with `ReorderableListView`.
- Dragging changes list order in UI.
- New order is saved to SQLite using `position`.
- Order persists after restart.

## Localization

- Source files:
  - `lib/l10n/app_en.arb`
  - `lib/l10n/app_fr.arb`
- Generated files:
  - `lib/l10n/app_localizations.dart`
  - `lib/l10n/app_localizations_en.dart`
  - `lib/l10n/app_localizations_fr.dart`

Supported locales:

- English (`en`)
- French (`fr`)

## How To Run

1. Install dependencies:

```bash
flutter pub get
```

2. Generate localization classes:

```bash
flutter gen-l10n
```

3. Run the app:

```bash
flutter run
```

## Validation Commands

```bash
flutter analyze
flutter test
```

## Audit Demo Checklist

Use this sequence during audit:

1. Unlock app with biometrics.
2. Add a note (show validation if fields are empty).
3. Edit the same note and save.
4. Reorder notes by drag and drop.
5. Swipe-delete one note.
6. Use delete-all for full cleanup.
7. Close and reopen app to prove persistence.
8. Change locale and show translated UI labels/messages.
