import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'services/database_helper.dart';
import 'services/auth_service.dart';
import 'models/note.dart';
import 'screens/note_form_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SecureNotesApp());
}

class SecureNotesApp extends StatelessWidget {
  const SecureNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF174C4F)),
        scaffoldBackgroundColor: const Color(0xFFF4F7F7),
      ),
      home: const AuthGateScreen(),
    );
  }
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen>
    with WidgetsBindingObserver {
  bool _isAuthenticated = false;
  bool _isAuthenticating = false;
  AuthFailureReason? _failureReason;
  String? _failureDetails;
  bool _showSessionLockedMessage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authenticate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      setState(() {
        _isAuthenticated = false;
      });
    }

    if (state == AppLifecycleState.resumed &&
        !_isAuthenticating &&
        !_isAuthenticated) {
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _failureReason = null;
      _failureDetails = null;
      _showSessionLockedMessage = false;
    });

    final result = await AuthService.instance.authenticate();
    if (!mounted) return;

    setState(() {
      _isAuthenticated = result.isAuthenticated;
      _isAuthenticating = false;
      _failureReason = result.failureReason;
      _failureDetails = result.details;
    });
  }

  void _lockNow() {
    setState(() {
      _isAuthenticated = false;
      _showSessionLockedMessage = true;
      _failureReason = null;
      _failureDetails = null;
    });
  }

  String _resolveAuthMessage(AppLocalizations localizations) {
    if (_showSessionLockedMessage) return localizations.sessionLocked;

    switch (_failureReason) {
      case AuthFailureReason.unavailable:
        return localizations.authUnavailable;
      case AuthFailureReason.notEnrolled:
        return localizations.authNotEnrolled;
      case AuthFailureReason.failedOrCancelled:
        return localizations.authFailedOrCancelled;
      case AuthFailureReason.platformError:
        return localizations.authPlatformError(
          _failureDetails?.trim().isNotEmpty == true
              ? _failureDetails!
              : localizations.authUnknownError,
        );
      case AuthFailureReason.unknown:
        return localizations.authUnknownError;
      case null:
        return localizations.authPrompt;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (_isAuthenticated) {
      return NotesListScreen(onLockRequested: _lockNow);
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 64,
                color: Color(0xFF174C4F),
              ),
              const SizedBox(height: 16),
              Text(
                localizations.secureNotesLocked,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _resolveAuthMessage(localizations),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isAuthenticating ? null : _authenticate,
                  icon: _isAuthenticating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.fingerprint),
                  label: Text(
                    _isAuthenticating
                        ? localizations.authenticating
                        : localizations.unlockNotes,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotesListScreen extends StatefulWidget {
  final VoidCallback? onLockRequested;

  const NotesListScreen({super.key, this.onLockRequested});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await DatabaseHelper.instance.getAllNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  Future<void> _removeNote(Note note, BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await DatabaseHelper.instance.deleteNote(note.id!);
    if (!mounted) return;
    await _loadNotes();
    messenger.showSnackBar(
      SnackBar(content: Text(localizations.noteDeleted(note.title))),
    );
  }

  Future<void> _reorderNotes(int oldIndex, int newIndex) async {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final movedNote = _notes.removeAt(oldIndex);
      _notes.insert(newIndex, movedNote);
    });

    await DatabaseHelper.instance.updateNotesOrder(_notes);
    await _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.notesAppBarTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock),
            onPressed: widget.onLockRequested,
            tooltip: localizations.lockNotes,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _confirmDeleteAll(context),
            tooltip: localizations.deleteAllNotes,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? Center(child: Text(localizations.noNotesFound))
          : ReorderableListView.builder(
              itemCount: _notes.length,
              onReorder: _reorderNotes,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return Dismissible(
                  key: ValueKey('dismiss-${note.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _removeNote(note, context),
                  child: Card(
                    key: ValueKey(note.id),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 7,
                      ),
                      title: Text(
                        note.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        note.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.drag_handle),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NoteFormScreen(note: note),
                          ),
                        );
                        if (!mounted) return;
                        _loadNotes();
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteFormScreen()),
          );
          if (!mounted) return;
          _loadNotes();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.deleteAllDialogTitle),
        content: Text(localizations.deleteAllDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await DatabaseHelper.instance.deleteAllNotes();
              if (!context.mounted) return;
              navigator.pop();
              if (!mounted) return;
              _loadNotes();
            },
            child: Text(
              localizations.deleteAll,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
