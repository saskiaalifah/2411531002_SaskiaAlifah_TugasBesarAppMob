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
      version: 4,
      onCreate: (db, version) async {
        // JSON katalog disimpan sebagai cache agar detail tetap ada saat offline.
        await db.execute(
          'CREATE TABLE games (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
        );
        await db.execute('''
          CREATE TABLE tracked_games (
            user_id TEXT NOT NULL,
            game_id INTEGER NOT NULL,
            status TEXT NOT NULL DEFAULT 'saved',
            hours REAL NOT NULL DEFAULT 0,
            rating INTEGER NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            is_favorite INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (user_id, game_id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Data lama ditandai kosong dan akan diwariskan oleh akun pertama.
          await db.execute(
            'ALTER TABLE tracked_games RENAME TO tracked_games_v1',
          );
          await db.execute('''
            CREATE TABLE tracked_games (
              user_id TEXT NOT NULL,
              game_id INTEGER NOT NULL,
              status TEXT NOT NULL DEFAULT 'saved',
              hours REAL NOT NULL DEFAULT 0,
              rating INTEGER NOT NULL DEFAULT 0,
              note TEXT NOT NULL DEFAULT '',
              is_favorite INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (user_id, game_id)
            )
          ''');
          await db.execute('''
            INSERT INTO tracked_games
              (user_id, game_id, status, hours, rating, note, is_favorite)
            SELECT '', game_id,
              CASE WHEN status IS NULL THEN 'saved' ELSE status END,
              hours, rating, note, is_favorite
            FROM tracked_games_v1
          ''');
          await db.execute('DROP TABLE tracked_games_v1');
        }
        if (oldVersion < 3) {
          // Rebuild the tracker table while keeping legacy Saved entries.
          await db.execute(
            'ALTER TABLE tracked_games RENAME TO tracked_games_v2',
          );
          await db.execute('''
            CREATE TABLE tracked_games (
              user_id TEXT NOT NULL,
              game_id INTEGER NOT NULL,
              status TEXT NOT NULL DEFAULT 'saved',
              hours REAL NOT NULL DEFAULT 0,
              rating INTEGER NOT NULL DEFAULT 0,
              note TEXT NOT NULL DEFAULT '',
              is_favorite INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (user_id, game_id)
            )
          ''');
          await db.execute('''
            INSERT INTO tracked_games
              (user_id, game_id, status, hours, rating, note, is_favorite)
            SELECT user_id, game_id,
              CASE WHEN status IS NULL THEN 'saved' ELSE status END,
              hours, rating, note, is_favorite
            FROM tracked_games_v2
          ''');
          await db.execute('DROP TABLE tracked_games_v2');
        }
        if (oldVersion < 4) {
          // Restore entries that were migrated to a null status as Saved.
          await db.execute(
            "UPDATE tracked_games SET status = 'saved' WHERE status IS NULL",
          );
        }
      },
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
    return _database!;
  }
}
