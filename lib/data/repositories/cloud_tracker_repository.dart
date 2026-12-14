import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/game.dart';

/// Koleksi Firestore milik satu akun: users/{uid}/tracked_games/{gameId}.
class CloudTrackerRepository {
  CloudTrackerRepository({required this.userId, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final String userId;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _entries =>
      _firestore.collection('users').doc(userId).collection('tracked_games');

  /// Mengambil catatan cloud; Firestore juga dapat memakai cache perangkat.
  Future<Map<int, TrackedGame>> load() async {
    final snapshot = await _entries.get();
    final result = <int, TrackedGame>{};
    for (final document in snapshot.docs) {
      final gameId = int.tryParse(document.id);
      if (gameId != null) {
        result[gameId] = TrackedGame.fromJson(document.data());
      }
    }
    return result;
  }

  /// Menyimpan satu progres dan waktu pembaruan ke dokumen game.
  Future<void> save(TrackedGame entry) =>
      _entries.doc(entry.gameId.toString()).set({
        ...entry.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  /// Mengirim catatan lokal yang belum memiliki pasangan di cloud.
  Future<void> saveAll(Iterable<TrackedGame> entries) async {
    final pending = entries.toList(growable: false);
    for (var offset = 0; offset < pending.length; offset += 450) {
      final batch = _firestore.batch();
      final end = (offset + 450).clamp(0, pending.length).toInt();
      for (final entry in pending.sublist(offset, end)) {
        batch.set(_entries.doc(entry.gameId.toString()), {
          ...entry.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      await batch.commit();
    }
  }

  /// Menghapus catatan cloud saat pengguna menghapusnya dari library.
  Future<void> remove(int gameId) => _entries.doc(gameId.toString()).delete();
}
