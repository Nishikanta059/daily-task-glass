import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/note.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'daily_task_glass.db');
    return await openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE tasks(id TEXT PRIMARY KEY, title TEXT, assignedDate TEXT, createdDate TEXT, completedDate TEXT, isCompleted INTEGER, hasTime INTEGER DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE notes(id TEXT PRIMARY KEY, title TEXT, content TEXT, createdDate TEXT, modifiedDate TEXT, isLocked INTEGER DEFAULT 0, checklist TEXT)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'CREATE TABLE notes(id TEXT PRIMARY KEY, title TEXT, content TEXT, createdDate TEXT, modifiedDate TEXT)',
          );
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE notes ADD COLUMN isLocked INTEGER DEFAULT 0');
        }
        if (oldVersion < 4) {
          await db.execute('ALTER TABLE tasks ADD COLUMN hasTime INTEGER DEFAULT 0');
        }
        if (oldVersion < 5) {
          await db.execute('ALTER TABLE notes ADD COLUMN checklist TEXT');
        }
      },
    );
  }

  // Clear all data for a new user session
  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete('tasks');
    await db.delete('notes');
  }

  // Task methods
  Future<void> insertTask(Task task) async {
    final db = await database;
    await db.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearCompletedTasks() async {
    final db = await database;
    await db.delete('tasks', where: 'isCompleted = ?', whereArgs: [1]);
  }

  // Note methods
  Future<void> insertNote(Note note) async {
    final db = await database;
    await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notes', orderBy: 'modifiedDate DESC');
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<void> updateNote(Note note) async {
    final db = await database;
    await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
