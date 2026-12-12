import 'package:flutter/material.dart';

import '../../data/models/game.dart';
import 'game_artwork.dart';

/// Kartu game yang bisa tampil sebagai kartu grid atau baris list.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    this.entry,
    required this.onTap,
    this.onFavorite,
    this.isListTile = false,
  });

  final Game game;
  final TrackedGame? entry;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isListTile;

  Widget _artwork() => Stack(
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
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  key: ValueKey(entry?.isFavorite == true),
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
        ),
    ],
  );

  Widget _details(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        game.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(
        '${game.genre}  Â·  ${game.platform}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      if (entry != null) ...[
        const SizedBox(height: 8),
        Text(
          entry!.status.label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: isListTile
          ? SizedBox(
              height: 132,
              child: Row(
                children: [
                  SizedBox(width: 124, height: 132, child: _artwork()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: _details(context),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _artwork()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: _details(context),
                ),
              ],
            ),
    ),
  );
}
