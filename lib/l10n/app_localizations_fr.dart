// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Notes Securisees';

  @override
  String get notesAppBarTitle => 'Mes Notes Securisees';

  @override
  String get lockNotes => 'Verrouiller les notes';

  @override
  String get deleteAllNotes => 'Supprimer toutes les notes';

  @override
  String get noNotesFound => 'Aucune note trouvee. Ajoutons-en une!';

  @override
  String noteDeleted(Object title) {
    return '$title supprimee';
  }

  @override
  String get deleteAllDialogTitle => 'Tout supprimer ?';

  @override
  String get deleteAllDialogMessage =>
      'Cela supprimera definitivement toutes vos notes securisees.';

  @override
  String get cancel => 'Annuler';

  @override
  String get deleteAll => 'Tout supprimer';

  @override
  String get editNoteTitle => 'Modifier la note';

  @override
  String get newNoteTitle => 'Nouvelle note';

  @override
  String get titleFieldLabel => 'Titre';

  @override
  String get descriptionFieldLabel => 'Description';

  @override
  String get titleRequiredError => 'Veuillez saisir un titre';

  @override
  String get descriptionRequiredError => 'La description ne peut pas etre vide';

  @override
  String get saveNote => 'Enregistrer';

  @override
  String get updateNote => 'Mettre a jour';

  @override
  String get secureNotesLocked => 'Notes securisees verrouillees';

  @override
  String get authPrompt =>
      'Authentifiez-vous avec l\'empreinte ou la reconnaissance faciale pour continuer.';

  @override
  String get authenticating => 'Authentification...';

  @override
  String get unlockNotes => 'Deverrouiller les notes';

  @override
  String get sessionLocked =>
      'Session verrouillee. Authentifiez-vous pour continuer.';

  @override
  String get authUnavailable =>
      'L\'authentification biometrique n\'est pas disponible sur cet appareil.';

  @override
  String get authNotEnrolled =>
      'Aucune empreinte ou reconnaissance faciale n\'est configuree sur cet appareil.';

  @override
  String get authFailedOrCancelled =>
      'L\'authentification a ete annulee ou a echoue. Veuillez reessayer.';

  @override
  String authPlatformError(Object details) {
    return 'Echec de l\'authentification : $details';
  }

  @override
  String get authUnknownError =>
      'Une erreur est survenue pendant l\'authentification.';
}
