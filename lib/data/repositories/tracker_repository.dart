import 'package:sqflite/sqflite.dart';

import '../models/game.dart';
import '../services/playtrack_database.dart';

/// Penyimpanan lokal sederhana untuk wishlist, status, rating, jam, dan catatan.
class TrackerRepository {
  TrackerRepository(this._database, {required this.userId});

  final PlayTrackDatabase _database;
  final String userId;

  Future<Map<int, TrackedGame>> load() async {
    final db = await _database.database;
    final rows = await db.transaction((txn) async {
      final ownEntries = await txn.query(
        'tracked_games',
        columns: ['game_id'],
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (ownEntries.isEmpty) {
        // Catatan dari versi sebelum login hanya diwariskan akun pertama.
        await txn.update('tracked_games', {
          'user_id': userId,
        }, where: "user_id = ''");
      }
      return txn.query(
        'tracked_games',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
    return {for (final row in rows) row['game_id']! as int: _fromRow(row)};
  }

  Future<void> save(Map<int, TrackedGame> entries) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final entry in entries.values) {
        await txn.insert(
          'tracked_games',
          _toRow(entry)..['user_id'] = userId,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      final ids = entries.keys.toList();
      if (ids.isEmpty) {
        await txn.delete(
          'tracked_games',
          where: 'user_id = ?',
          whereArgs: [userId],
        );
      } else {
        final marks = List.filled(ids.length, '?').join(',');
        await txn.delete(
          'tracked_games',
          where: 'user_id = ? AND game_id NOT IN ($marks)',
          whereArgs: [userId, ...ids],
        );
      }
    });
  }

  Future<void> remove(int gameId) async {
    await (await _database.database).delete(
      'tracked_games',
      where: 'user_id = ? AND game_id = ?',
      whereArgs: [userId, gameId],
    );
  }

  Map<String, Object?> _toRow(TrackedGame entry) => {
    'game_id': entry.gameId,
    'status': entry.status.name,
    'hours': entry.hours,
    'rating': entry.rating,
    'note': entry.note,
    'is_favorite': entry.isFavorite ? 1 : 0,
  };

  TrackedGame _fromRow(Map<String, Object?> row) => TrackedGame(
    gameId: row['game_id']! as int,
    status: PlayStatusLabel.fromName(row['status'] as String?),
    hours: (row['hours'] as num?)?.toDouble() ?? 0,
    rating: row['rating'] as int? ?? 0,
    note: row['note'] as String? ?? '',
    isFavorite: row['is_favorite'] == 1,
  );
}
