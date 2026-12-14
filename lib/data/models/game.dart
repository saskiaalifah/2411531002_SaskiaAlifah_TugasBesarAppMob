/// Model game FreeToGame yang dipakai oleh katalog dan tracker PlayTrack.
class Game {
  const Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
  });

  final int id;
  final String title;
  final String thumbnail;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'thumbnail': thumbnail,
    'short_description': description,
    'game_url': gameUrl,
    'genre': genre,
    'platform': platform,
    'publisher': publisher,
    'developer': developer,
    'release_date': releaseDate,
  };

  /// Mengubah satu objek JSON API menjadi objek Dart yang aman dipakai UI.
  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? 'Untitled game',
    thumbnail: json['thumbnail'] as String? ?? '',
    description: json['short_description'] as String? ?? '',
    gameUrl: json['game_url'] as String? ?? '',
    genre: json['genre'] as String? ?? 'Lainnya',
    platform: json['platform'] as String? ?? 'Tidak diketahui',
    publisher: json['publisher'] as String? ?? 'Tidak diketahui',
    developer: json['developer'] as String? ?? 'Tidak diketahui',
    releaseDate: json['release_date'] as String? ?? '-',
  );
}

/// Status progres yang disimpan pengguna untuk setiap game.
enum PlayStatus { saved, wantToPlay, playing, completed, paused }

extension PlayStatusLabel on PlayStatus {
  String get label => switch (this) {
    PlayStatus.saved => 'Saved',
    PlayStatus.wantToPlay => 'Want to Play',
    PlayStatus.playing => 'Playing',
    PlayStatus.completed => 'Completed',
    PlayStatus.paused => 'On Hold',
  };

  static PlayStatus fromName(String? name) {
    for (final status in PlayStatus.values) {
      if (status.name == name) return status;
    }
    // Missing or legacy values safely fall back to the neutral Saved status.
    return PlayStatus.saved;
  }
}

/// Catatan pribadi disimpan terpisah dari katalog API.
class TrackedGame {
  const TrackedGame({
    required this.gameId,
    required this.status,
    this.hours = 0,
    this.rating = 0,
    this.note = '',
    this.isFavorite = false,
  });

  final int gameId;
  final PlayStatus status;
  final double hours;
  final int rating;
  final String note;
  final bool isFavorite;

  Map<String, dynamic> toJson() => {
    'gameId': gameId,
    'status': status.name,
    'hours': hours,
    'rating': rating,
    'note': note,
    'isFavorite': isFavorite,
  };

  factory TrackedGame.fromJson(Map<String, dynamic> json) => TrackedGame(
    gameId: json['gameId'] as int? ?? 0,
    status: PlayStatusLabel.fromName(json['status'] as String?),
    hours: (json['hours'] as num?)?.toDouble() ?? 0,
    rating: json['rating'] as int? ?? 0,
    note: json['note'] as String? ?? '',
    isFavorite: json['isFavorite'] as bool? ?? false,
  );
}
