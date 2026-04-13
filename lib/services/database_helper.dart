import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/note.dart';

class DatabaseHelper {
  static const _dbName = "secure_notes.db";
  static const _dbVersion = 1;
  static const table = 'notes';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _dbName);
    return await openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
        CREATE TABLE $table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          position INTEGER NOT NULL
        )
        ''');
  }

  Future<int> addNote(Note note) async {
    Database db = await instance.database;
    final maps = await db.query(table, columns: ['position']);
    final nextPosition = maps.isEmpty
        ? 0
        : maps
                  .map((entry) => (entry['position'] as int?) ?? 0)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    final map = note.toMap();
    map['position'] = nextPosition;
    return await db.insert(table, map);
  }

  Future<List<Note>> getAllNotes() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      orderBy: "position ASC",
    );
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<int> updateNote(Note note) async {
    Database db = await instance.database;
    return await db.update(
      table,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    Database db = await instance.database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllNotes() async {
    Database db = await instance.database;
    return await db.delete(table);
  }

  Future<void> updateNotesOrder(List<Note> notes) async {
    final db = await instance.database;
    final batch = db.batch();

    for (int i = 0; i < notes.length; i++) {
      final note = notes[i].copyWith(position: i);
      batch.update(table, note.toMap(), where: 'id = ?', whereArgs: [note.id]);
    }

    await batch.commit(noResult: true);
  }
}
