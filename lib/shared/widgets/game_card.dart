import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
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
    this.heroTag,
    this.isListTile = false,
  });

  final Game game;
  final TrackedGame? entry;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final String? heroTag;
  final bool isListTile;

  Widget _artwork(BuildContext context, {bool showFavorite = true}) => Stack(
    fit: StackFit.expand,
    children: [
      Hero(
        tag: heroTag ?? 'game-art-${game.id}',
        child: GameArtwork(url: game.thumbnail),
      ),
      if (showFavorite && onFavorite != null)
        Positioned(
          right: 8,
          top: 8,
          child: Material(
            color: Colors.black.withValues(alpha: 0.58),
            shape: const CircleBorder(),
            child: _favoriteButton(context),
          ),
        ),
    ],
  );

  Widget _favoriteButton(BuildContext context, {bool listMode = false}) {
    final isFavorite = entry?.isFavorite == true;
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
      onPressed: onFavorite,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          key: ValueKey(isFavorite),
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite
              ? (listMode && Theme.of(context).brightness == Brightness.light
                    ? AppTheme.neonPink
                    : AppTheme.neonPink)
              : listMode
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : Colors.white,
          size: 21,
        ),
      ),
    );
  }

  Widget _details(BuildContext context, {bool compact = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        game.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      SizedBox(height: compact ? 3 : 5),
      Text(
        compact ? '${game.genre} · ${game.platform}' : game.genre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: compact ? 11 : null,
        ),
      ),
      if (entry != null) ...[
        SizedBox(height: compact ? 3 : 5),
        _statusBadge(context, entry!.status, compact: compact),
      ],
    ],
  );

  Widget _statusBadge(
    BuildContext context,
    PlayStatus status, {
    required bool compact,
  }) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      PlayStatus.saved =>
        Theme.of(context).brightness == Brightness.light
            ? AppTheme.neonPink
            : AppTheme.neonPink,
      PlayStatus.wantToPlay => colors.primary,
      PlayStatus.playing => colors.primary,
      PlayStatus.completed => colors.primary,
      PlayStatus.paused => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 0 : 9,
        vertical: compact ? 0 : 4,
      ),
      decoration: compact
          ? null
          : BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    elevation: 0,
    child: InkWell(
      onTap: onTap,
      child: isListTile
          ? SizedBox(
              height: 76,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: _artwork(context, showFavorite: false),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: _details(context, compact: true),
                    ),
                  ),
                  if (onFavorite != null)
                    _favoriteButton(context, listMode: true),
                  const SizedBox(width: 2),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(aspectRatio: 1.4, child: _artwork(context)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: _details(context),
                  ),
                ),
              ],
            ),
    ),
  );
}
