import 'package:flutter/foundation.dart';

import '../data/models/game.dart';
import '../data/repositories/cloud_tracker_repository.dart';
import '../data/repositories/tracker_repository.dart';

/// State tracker bersama agar halaman yang berbeda melihat koleksi yang sama.
class TrackerProvider extends ChangeNotifier {
  TrackerProvider(this._repository, {CloudTrackerRepository? cloudRepository})
    : _cloudRepository = cloudRepository;

  final TrackerRepository _repository;
  final CloudTrackerRepository? _cloudRepository;
  Map<int, TrackedGame> _entries = {};
  String? _syncError;

  Map<int, TrackedGame> get entries => Map.unmodifiable(_entries);
  String? get syncError => _syncError;

  /// Memuat data lokal, menggabungkannya dengan cloud, lalu isi yang kurang.
  Future<void> load() async {
    final localEntries = await _repository.load();
    final cloud = _cloudRepository;
    if (cloud == null) {
      _entries = localEntries;
      notifyListeners();
      return;
    }

    try {
      final cloudEntries = await cloud.load();
      // Jika catatan ada di dua tempat, versi cloud menjadi acuan.
      _entries = {...localEntries, ...cloudEntries};
      await _repository.save(_entries);
      final localOnly = _entries.entries
          .where((entry) => !cloudEntries.containsKey(entry.key))
          .map((entry) => entry.value);
      await cloud.saveAll(localOnly);
      _syncError = null;
    } catch (_) {
      // Katalog dan tracker tetap bisa dipakai jika cloud belum terjangkau.
      _entries = localEntries;
      _syncError =
          'Data masih tersimpan di perangkat; sinkronisasi cloud gagal.';
    }
    notifyListeners();
  }

  /// Simpan lokal lebih dahulu agar tracker tetap bisa dipakai saat offline.
  Future<void> save(TrackedGame entry) async {
    _entries = {..._entries, entry.gameId: entry};
    notifyListeners();
    await _repository.save(_entries);
    await _sync(() => _cloudRepository?.save(entry));
  }

  /// Menghapus game dari state bersama dan penyimpanan lokal.
  Future<void> remove(int gameId) async {
    final updated = Map<int, TrackedGame>.of(_entries)..remove(gameId);
    _entries = updated;
    notifyListeners();
    await _repository.remove(gameId);
    await _sync(() => _cloudRepository?.remove(gameId));
  }

  Future<void> _sync(Future<void>? Function() operation) async {
    try {
      await operation();
      _syncError = null;
    } catch (_) {
      _syncError =
          'Data masih tersimpan di perangkat; sinkronisasi cloud gagal.';
    }
    notifyListeners();
  }
}
