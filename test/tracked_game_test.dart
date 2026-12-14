import 'package:flutter_test/flutter_test.dart';
import 'package:playtrack_1002/data/models/game.dart';

void main() {
  test('tracker mengubah JSON menjadi progres yang benar', () {
    final entry = TrackedGame.fromJson({
      'gameId': 42,
      'status': 'playing',
      'hours': 12.5,
      'rating': 4,
      'note': 'Main bareng teman',
      'isFavorite': true,
    });

    expect(entry.gameId, 42);
    expect(entry.status, PlayStatus.playing);
    expect(entry.hours, 12.5);
    expect(entry.rating, 4);
    expect(entry.note, 'Main bareng teman');
    expect(entry.isFavorite, isTrue);
  });
}
