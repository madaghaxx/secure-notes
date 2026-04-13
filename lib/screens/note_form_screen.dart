import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../services/database_helper.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;

  @override
  void initState() {
    super.initState();
    _title = widget.note?.title ?? '';
    _description = widget.note?.description ?? '';
  }

  void _saveNote() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (widget.note == null) {
        final newNote = Note(
          title: _title,
          description: _description,
          position: 0,
        );
        await DatabaseHelper.instance.addNote(newNote);
      } else {
        final updatedNote = widget.note!.copyWith(
          title: _title,
          description: _description,
        );
        await DatabaseHelper.instance.updateNote(updatedNote);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isEditing = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? localizations.editNoteTitle : localizations.newNoteTitle,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: InputDecoration(
                  labelText: localizations.titleFieldLabel,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 17,
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? localizations.titleRequiredError
                    : null,
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: _description,
                decoration: InputDecoration(
                  labelText: localizations.descriptionFieldLabel,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 17,
                  ),
                ),
                maxLines: 5,
                validator: (value) => (value == null || value.isEmpty)
                    ? localizations.descriptionRequiredError
                    : null,
                onSaved: (value) => _description = value!,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 20.0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveNote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF174C4F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isEditing
                          ? localizations.updateNote
                          : localizations.saveNote,
                    ),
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
