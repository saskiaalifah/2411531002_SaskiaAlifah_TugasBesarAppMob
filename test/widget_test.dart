import 'package:flutter_test/flutter_test.dart';
import 'package:playtrack_1002/data/models/game.dart';

void main() {
  test('model game membaca data katalog FreeToGame', () {
    final game = Game.fromJson({
      'id': 100,
      'title': 'Demo Game',
      'thumbnail': 'https://example.test/game.jpg',
      'short_description': 'Contoh deskripsi',
      'game_url': 'https://example.test',
      'genre': 'RPG',
      'platform': 'PC (Windows)',
      'publisher': 'Studio Contoh',
      'developer': 'Studio Contoh',
      'release_date': '2026-01-01',
    });

    expect(game.id, 100);
    expect(game.title, 'Demo Game');
    expect(game.genre, 'RPG');
    expect(game.platform, 'PC (Windows)');
  });
}
