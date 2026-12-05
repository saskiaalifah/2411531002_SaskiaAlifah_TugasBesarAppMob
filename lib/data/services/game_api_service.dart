import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/game.dart';

/// Klien HTTP kecil agar URL, timeout, dan parsing API tidak bercampur dengan UI.
class GameApiService {
  GameApiService({http.Client? client}) : _client = client ?? http.Client();

  static final Uri _gamesUri = Uri.parse(
    'https://www.freetogame.com/api/games',
  );
  final http.Client _client;

  Future<List<Game>> fetchGames() async {
    final response = await _client
        .get(_gamesUri)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw GameApiException(
        'Server katalog merespons ${response.statusCode}.',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const GameApiException('Format data katalog tidak sesuai.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Game.fromJson)
        .toList(growable: false);
  }
}

class GameApiException implements Exception {
  const GameApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
