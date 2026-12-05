import 'package:sqflite/sqflite.dart';

import '../models/game.dart';
import '../services/playtrack_database.dart';

/// Penyimpanan lokal sederhana untuk wishlist, status, rating, jam, dan catatan.
class TrackerRepository {
  TrackerRepository(this._database);
  final PlayTrackDatabase _database;

  Future<Map<int, TrackedGame>> load() async {
    final rows = await (await _database.database).query('tracked_games');
    return {for (final row in rows) row['game_id']! as int: _fromRow(row)};
  }

  Future<void> save(Map<int, TrackedGame> entries) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final entry in entries.values) {
        await txn.insert(
          'tracked_games',
          _toRow(entry),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      final ids = entries.keys.toList();
      if (ids.isEmpty) {
        await txn.delete('tracked_games');
      } else {
        final marks = List.filled(ids.length, '?').join(',');
        await txn.delete(
          'tracked_games',
          where: 'game_id NOT IN ($marks)',
          whereArgs: ids,
        );
      }
    });
  }

  Future<void> remove(int gameId) async {
    await (await _database.database).delete(
      'tracked_games',
      where: 'game_id = ?',
      whereArgs: [gameId],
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
