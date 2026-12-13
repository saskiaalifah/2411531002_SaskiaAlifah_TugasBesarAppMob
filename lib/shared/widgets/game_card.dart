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
            color: Colors.black.withValues(alpha: 0.58),
            shape: const CircleBorder(),
            child: IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: entry?.isFavorite == true
                  ? 'Remove from Favorites'
                  : 'Add to Favorites',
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
        '${game.genre} · ${game.platform}',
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
    elevation: 0,
    child: InkWell(
      onTap: onTap,
      child: isListTile
          ? SizedBox(
              height: 116,
              child: Row(
                children: [
                  SizedBox(width: 112, height: 116, child: _artwork()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: _details(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 150, child: _artwork()),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: _details(context),
                  ),
                ),
              ],
            ),
    ),
  );
}
