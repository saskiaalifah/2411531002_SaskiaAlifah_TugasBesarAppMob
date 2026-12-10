import 'package:flutter/material.dart';

import '../../data/models/game.dart';
import 'game_artwork.dart';

/// Kartu game dipakai ulang pada beranda, hasil pencarian, dan library.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    this.entry,
    required this.onTap,
    this.onFavorite,
  });
  final Game game;
  final TrackedGame? entry;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: 'game-art-${game.id}',
                  child: GameArtwork(url: game.thumbnail),
                ),
                if (onFavorite != null)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: entry?.isFavorite == true
                            ? 'Hapus favorit'
                            : 'Tambah favorit',
                        onPressed: onFavorite,
                        icon: Icon(
                          entry?.isFavorite == true
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: entry?.isFavorite == true
                              ? const Color(0xFFFF7D82)
                              : Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  '${game.genre}  ·  ${game.platform}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.white60),
                ),
                if (entry != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    entry!.status.label,
                    style: const TextStyle(
                      color: Color(0xFFB8F36B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
