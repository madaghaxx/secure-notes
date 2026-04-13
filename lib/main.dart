import 'package:flutter/material.dart';
import 'services/database_helper.dart';
import 'services/auth_service.dart';
import 'models/note.dart';
import 'screens/note_form_screen.dart'; // We will create this next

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
      title: 'Secure Notes',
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
  String? _errorMessage;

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
      _errorMessage = null;
    });

    final result = await AuthService.instance.authenticate();
    if (!mounted) return;

    setState(() {
      _isAuthenticated = result.isAuthenticated;
      _isAuthenticating = false;
      _errorMessage = result.isAuthenticated ? null : result.message;
    });
  }

  void _lockNow() {
    setState(() {
      _isAuthenticated = false;
      _errorMessage = 'Session locked. Authenticate to continue.';
    });
  }

  @override
  Widget build(BuildContext context) {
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
              const Text(
                'Secure Notes Locked',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage ??
                    'Authenticate with fingerprint or face recognition to continue.',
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
                    _isAuthenticating ? 'Authenticating...' : 'Unlock Notes',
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
  // Helper to refresh the UI
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Secure Notes",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock),
            onPressed: widget.onLockRequested,
            tooltip: "Lock Notes",
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            onPressed: () => _confirmDeleteAll(context),
            tooltip: "Delete All Notes",
          ),
        ],
      ),
      body: FutureBuilder<List<Note>>(
        future: DatabaseHelper.instance.getAllNotes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No notes found. Let's add some!"));
          }

          final notes = snapshot.data!;

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Dismissible(
                key: Key(note.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) async {
                  final messenger = ScaffoldMessenger.of(context);
                  await DatabaseHelper.instance.deleteNote(note.id!);
                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(content: Text("${note.title} deleted")),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 7.0),
                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      note.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () async {
                      // Navigate to Edit Mode
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NoteFormScreen(note: note),
                        ),
                      );
                      if (!mounted) return;
                      _refresh();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigate to Create Mode
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteFormScreen()),
          );
          if (!mounted) return;
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete All?"),
        content: const Text(
          "This will permanently remove all your secure notes.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await DatabaseHelper.instance.deleteAllNotes();
              if (!context.mounted) return;
              navigator.pop();
              if (!mounted) return;
              _refresh();
            },
            child: const Text(
              "Delete All",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
