import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/game.dart';
import '../services/game_api_service.dart';
import '../services/playtrack_database.dart';

/// Repository menjadi satu jalur data untuk UI, sekaligus menyimpan cache sesi.
class GameRepository {
  GameRepository(this._api, this._database);
  final GameApiService _api;
  final PlayTrackDatabase _database;
  List<Game>? _sessionCache;
  List<Game>? _popularSessionCache;
  bool _servedFromOfflineCache = false;

  bool get servedFromOfflineCache => _servedFromOfflineCache;

  /// Mengambil daftar yang diurutkan popularitas oleh FreeToGame.
  Future<List<Game>> getPopularGames({bool refresh = false}) async {
    final cached = _popularSessionCache;
    if (!refresh && cached != null) return cached;
    try {
      final games = await _api.fetchGames(sortBy: 'popularity');
      _popularSessionCache = games;
      return games;
    } catch (_) {
      // Gunakan katalog lokal agar rekomendasi tetap tampil saat offline.
      return getGames();
    }
  }

  Future<List<Game>> getGames({bool refresh = false}) async {
    final cached = _sessionCache;
    if (!refresh && cached != null) return cached;
    try {
      final games = await _api.fetchGames();
      final db = await _database.database;
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (final game in games) {
          batch.insert('games', {
            'id': game.id,
            'data': jsonEncode(game.toJson()),
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await batch.commit(noResult: true);
      });
      _sessionCache = games;
      _servedFromOfflineCache = false;
      return games;
    } catch (_) {
      // Cache database memungkinkan katalog terbuka saat API tidak tersedia.
      final rows = await (await _database.database).query(
        'games',
        orderBy: 'id',
      );
      if (rows.isEmpty) rethrow;
      _servedFromOfflineCache = true;
      final cached = rows
          .map(
            (row) => Game.fromJson(
              jsonDecode(row['data']! as String) as Map<String, dynamic>,
            ),
          )
          .toList();
      _sessionCache = cached;
      return cached;
    }
  }

  void clearSessionCache() {
    _sessionCache = null;
    _popularSessionCache = null;
  }
}
