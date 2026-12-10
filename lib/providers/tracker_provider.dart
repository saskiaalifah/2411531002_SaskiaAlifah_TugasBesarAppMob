import 'package:flutter/foundation.dart';

import '../data/models/game.dart';
import '../data/repositories/tracker_repository.dart';

/// State tracker bersama agar halaman yang berbeda melihat koleksi yang sama.
class TrackerProvider extends ChangeNotifier {
  TrackerProvider(this._repository);

  final TrackerRepository _repository;
  Map<int, TrackedGame> _entries = {};

  Map<int, TrackedGame> get entries => Map.unmodifiable(_entries);

  /// Memuat koleksi lokal saat aplikasi dibuka.
  Future<void> load() async {
    _entries = await _repository.load();
    notifyListeners();
  }

  /// Memperbarui UI lebih dulu, lalu menyimpan seluruh koleksi ke SQLite.
  Future<void> save(TrackedGame entry) async {
    _entries = {..._entries, entry.gameId: entry};
    notifyListeners();
    await _repository.save(_entries);
  }

  /// Menghapus game dari state bersama dan penyimpanan lokal.
  Future<void> remove(int gameId) async {
    final updated = Map<int, TrackedGame>.of(_entries)..remove(gameId);
    _entries = updated;
    notifyListeners();
    await _repository.remove(gameId);
  }
}
