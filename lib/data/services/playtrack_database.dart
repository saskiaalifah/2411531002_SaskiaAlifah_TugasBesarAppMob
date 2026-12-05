import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Database SQLite lokal untuk cache katalog dan tracker pengguna.
class PlayTrackDatabase {
  PlayTrackDatabase._();
  static final PlayTrackDatabase instance = PlayTrackDatabase._();
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    if (_database != null) return _database!;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    final root = await getDatabasesPath();
    _database = await openDatabase(
      path.join(root, 'playtrack_1002.db'),
      version: 1,
      onCreate: (db, version) async {
        // JSON katalog disimpan sebagai cache agar detail tetap ada saat offline.
        await db.execute(
          'CREATE TABLE games (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
        );
        await db.execute('''
          CREATE TABLE tracked_games (
            game_id INTEGER PRIMARY KEY,
            status TEXT NOT NULL,
            hours REAL NOT NULL DEFAULT 0,
            rating INTEGER NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            is_favorite INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(game_id) REFERENCES games(id) ON DELETE CASCADE
          )
        ''');
      },
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
    return _database!;
  }
}
