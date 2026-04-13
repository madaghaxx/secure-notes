import 'package:flutter/material.dart';
import 'services/database_helper.dart';
import 'models/note.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Required for native plugins like sqflite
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF174C4F),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F7),
      ),
      home: const NotesListScreen(),
    );
  }
}

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Secure Notes")),
      body: const Center(child: Text("Notes will appear here")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Quick Test: Add a dummy note
          await DatabaseHelper.instance.addNote(Note(
            title: "New Note",
            description: "Persistence check",
            position: 1,
          ));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}