// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Secure Notes';

  @override
  String get notesAppBarTitle => 'My Secure Notes';

  @override
  String get lockNotes => 'Lock Notes';

  @override
  String get deleteAllNotes => 'Delete All Notes';

  @override
  String get noNotesFound => 'No notes found. Let\'s add some!';

  @override
  String noteDeleted(Object title) {
    return '$title deleted';
  }

  @override
  String get deleteAllDialogTitle => 'Delete All?';

  @override
  String get deleteAllDialogMessage =>
      'This will permanently remove all your secure notes.';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAll => 'Delete All';

  @override
  String get editNoteTitle => 'Edit Note';

  @override
  String get newNoteTitle => 'New Note';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get descriptionFieldLabel => 'Description';

  @override
  String get titleRequiredError => 'Please enter a title';

  @override
  String get descriptionRequiredError => 'Description cannot be empty';

  @override
  String get saveNote => 'Save Note';

  @override
  String get updateNote => 'Update Note';

  @override
  String get secureNotesLocked => 'Secure Notes Locked';

  @override
  String get authPrompt =>
      'Authenticate with fingerprint or face recognition to continue.';

  @override
  String get authenticating => 'Authenticating...';

  @override
  String get unlockNotes => 'Unlock Notes';

  @override
  String get sessionLocked => 'Session locked. Authenticate to continue.';

  @override
  String get authUnavailable =>
      'Biometric authentication is not available on this device.';

  @override
  String get authNotEnrolled =>
      'No face or fingerprint biometrics are enrolled on this device.';

  @override
  String get authFailedOrCancelled =>
      'Authentication was cancelled or failed. Please try again.';

  @override
  String authPlatformError(Object details) {
    return 'Authentication failed: $details';
  }

  @override
  String get authUnknownError => 'Something went wrong during authentication.';
}
