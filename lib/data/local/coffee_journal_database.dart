import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class CoffeeJournalDatabase {
  static const _dbName = 'coffee_journal.db';
  static const _dbVersion = 2;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final db = await _openDatabase();
    _database = db;
    return db;
  }

  Future<Database> _openDatabase() async {
    final basePath = await getDatabasesPath();
    final fullPath = p.join(basePath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE coffee_journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_username TEXT NOT NULL,
        coffee_id TEXT NOT NULL,
        coffee_name TEXT NOT NULL,
        title TEXT NOT NULL,
        note TEXT NOT NULL,
        rating INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE coffee_journal_entries ADD COLUMN owner_username TEXT NOT NULL DEFAULT ''",
      );
    }
  }
}
