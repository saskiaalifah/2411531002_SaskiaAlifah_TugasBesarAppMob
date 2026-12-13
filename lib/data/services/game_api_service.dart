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

  Future<List<Game>> fetchGames({String? sortBy}) async {
    final uri = sortBy == null
        ? _gamesUri
        : _gamesUri.replace(queryParameters: {'sort-by': sortBy});
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw GameApiException(
        'The game catalog returned ${response.statusCode}.',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const GameApiException(
        'The game catalog returned an invalid response.',
      );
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
