import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/game.dart';
import '../../catalog/pages/game_detail_page.dart';
import '../../../shared/widgets/game_artwork.dart';
import '../../../shared/widgets/playtrack_feedback.dart';
import '../../../providers/tracker_provider.dart';

/// Beranda merangkum progres pribadi dan menampilkan rekomendasi dari katalog.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.games,
    this.popularGames,
    this.accountName,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onOpenCatalog,
    required this.onOpenLibrary,
    required this.onSave,
    required this.onRemove,
  });
  final List<Game> games;
  final List<Game>? popularGames;
  final String? accountName;
  final bool loading;
  final Object? error;
  final Future<void> Function() onRetry;
  final VoidCallback onOpenCatalog;
  final VoidCallback onOpenLibrary;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;

  Future<void> _toggleFavorite(
    BuildContext context,
    Game game,
    TrackedGame? entry,
  ) async {
    final adding = !(entry?.isFavorite ?? false);
    final favoriteOnlyEntry =
        entry?.status == PlayStatus.saved &&
        entry?.hours == 0 &&
        entry?.rating == 0 &&
        (entry?.note.isEmpty ?? false);
    if (!adding && favoriteOnlyEntry) {
      await onRemove(game.id);
    } else {
      await onSave(
        TrackedGame(
          gameId: game.id,
          status: entry?.status ?? PlayStatus.saved,
          hours: entry?.hours ?? 0,
          rating: entry?.rating ?? 0,
          note: entry?.note ?? '',
          isFavorite: adding,
        ),
      );
    }
    if (context.mounted) {
      showFavoriteFeedback(context, gameTitle: game.title, added: adding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<TrackerProvider>().entries;
    final playing = entries.values
        .where((entry) => entry.status == PlayStatus.playing)
        .length;
    final completed = entries.values
        .where((entry) => entry.status == PlayStatus.completed)
        .length;
    final featured = (popularGames ?? games).take(6).toList();
    final featuredIds = featured.map((game) => game.id).toSet();
    final recommended = games
        .where(
          (game) =>
              !entries.containsKey(game.id) && !featuredIds.contains(game.id),
        )
        .take(6)
        .toList();
    final name = accountName?.trim() ?? '';
    final greetingName = name.isEmpty
        ? 'Player'
        : name.split(RegExp(r'\s+')).first.split('@').first;

    return RefreshIndicator(
      onRefresh: onRetry,
      child: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _DashboardWelcome(
                    name: greetingName,
                    onExploreCatalog: onOpenCatalog,
                    onExploreLibrary: onOpenLibrary,
                  ),
                  const SizedBox(height: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionHeading(
                        title: 'Your overview',
                        subtitle: 'A quick look at your game progress',
                      ),
                      const SizedBox(height: 12),
                      _LibraryStats(
                        inLibrary: entries.length,
                        playing: playing,
                        completed: completed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: _SectionHeading(
                              title: 'Trending',
                              subtitle: 'Popular free-to-play games',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onOpenCatalog,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                            ),
                            label: const Text('View all'),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 30),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (loading && featured.isEmpty)
                        const SizedBox(
                          height: 120,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (error != null && featured.isEmpty)
                        _LoadError(
                          message: error.toString(),
                          onRetry: () => onRetry(),
                        )
                      else if (featured.isEmpty)
                        const SizedBox(
                          height: 72,
                          child: Center(child: Text('No catalog data yet.')),
                        )
                      else
                        _TrendingCarousel(
                          games: featured,
                          entries: entries,
                          badgeLabel: 'POPULAR',
                          onOpenGame: (game, heroTag) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GameDetailPage(
                                  game: game,
                                  entry: entries[game.id],
                                  heroTag: heroTag,
                                  onSave: onSave,
                                  onRemove: onRemove,
                                ),
                              ),
                            );
                          },
                          onFavorite: (game) =>
                              _toggleFavorite(context, game, entries[game.id]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionHeading(
                        title: 'Recommended for you',
                        subtitle: 'Discover more games to add to your library',
                      ),
                      const SizedBox(height: 12),
                      if (recommended.isEmpty)
                        _EmptyRecommendations(onExplore: onOpenCatalog)
                      else
                        _RecommendedCarousel(
                          games: recommended,
                          entries: entries,
                          onOpenGame: (game, heroTag) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GameDetailPage(
                                  game: game,
                                  entry: entries[game.id],
                                  heroTag: heroTag,
                                  onSave: onSave,
                                  onRemove: onRemove,
                                ),
                              ),
                            );
                          },
                          onFavorite: (game) =>
                              _toggleFavorite(context, game, entries[game.id]),
                        ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mematikan efek stretch Android tanpa menonaktifkan tarik-untuk-refresh.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Carousel game memakai sampul penuh dan gradasi agar judul tetap terbaca.
class _TrendingCarousel extends StatefulWidget {
  const _TrendingCarousel({
    required this.games,
    required this.entries,
    required this.onOpenGame,
    required this.onFavorite,
    required this.badgeLabel,
  });

  final List<Game> games;
  final Map<int, TrackedGame> entries;
  final void Function(Game game, String heroTag) onOpenGame;
  final ValueChanged<Game> onFavorite;
  final String badgeLabel;

  @override
  State<_TrendingCarousel> createState() => _TrendingCarouselState();
}

class _TrendingCarouselState extends State<_TrendingCarousel> {
  late final PageController _controller = PageController(
    viewportFraction: 0.93,
  );
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 176,
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.games.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) {
            final game = widget.games[index];
            final heroTag = 'home-featured-game-art-${game.id}';
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _PopularGameCard(
                game: game,
                heroTag: heroTag,
                isFavorite: widget.entries[game.id]?.isFavorite ?? false,
                onTap: () => widget.onOpenGame(game, heroTag),
                onFavorite: () => widget.onFavorite(game),
                badgeLabel: widget.badgeLabel,
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < widget.games.length; index++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: index == _page ? 18 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: index == _page
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
    ],
  );
}

class _PopularGameCard extends StatelessWidget {
  const _PopularGameCard({
    required this.game,
    required this.heroTag,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.badgeLabel,
  });

  final Game game;
  final String heroTag;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: heroTag,
              child: GameArtwork(url: game.thumbnail),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.42, 1],
                  colors: [
                    Color(0x44000000),
                    Color(0x00000000),
                    Color(0xE6000000),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.neonPink,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 15,
                      color: AppTheme.navy,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: const TextStyle(
                        fontSize: 8,
                        color: AppTheme.navy,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: Material(
                color: Colors.black.withValues(alpha: 0.42),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: isFavorite
                      ? 'Remove from Favorites'
                      : 'Add to Favorites',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border,
                    color: isFavorite ? AppTheme.neonPink : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 15,
              right: 15,
              bottom: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${game.genre} · ${game.platform}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE5E8E0),
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LibraryStats extends StatelessWidget {
  const _LibraryStats({
    required this.inLibrary,
    required this.playing,
    required this.completed,
  });

  final int inLibrary;
  final int playing;
  final int completed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _LibraryMetric(
        value: inLibrary,
        label: 'In library',
        icon: Icons.bookmark_outline_rounded,
        accent: AppTheme.neonPink,
      ),
      const SizedBox(width: 10),
      _LibraryMetric(
        value: playing,
        label: 'Playing',
        icon: Icons.sports_esports_outlined,
        accent: AppTheme.neonPink,
      ),
      const SizedBox(width: 10),
      _LibraryMetric(
        value: completed,
        label: 'Completed',
        icon: Icons.task_alt_rounded,
        accent: AppTheme.neonPink,
      ),
    ],
  );
}

class _LibraryMetric extends StatelessWidget {
  const _LibraryMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.accent,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: accent),
            ),
            const SizedBox(height: 7),
            Text(
              '$value',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, height: 1),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardWelcome extends StatelessWidget {
  const _DashboardWelcome({
    required this.name,
    required this.onExploreCatalog,
    required this.onExploreLibrary,
  });

  final String name;
  final VoidCallback onExploreCatalog;
  final VoidCallback onExploreLibrary;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF758F), Color(0xFFE65570)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -48,
            right: -35,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.34 : 0.28),
                    Colors.white.withValues(alpha: 0.01),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $name!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Find your next favorite free game.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.navy.withValues(alpha: 0.82),
                    fontSize: 13,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onExploreCatalog,
                        icon: const Icon(Icons.explore_outlined, size: 15),
                        label: const Text('Explore catalog'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.neonPink,
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onExploreLibrary,
                        icon: const Icon(
                          Icons.bookmark_border_rounded,
                          size: 15,
                        ),
                        label: const Text('Explore library'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.neonPink,
                          side: BorderSide(
                            color: AppTheme.neonPink.withValues(alpha: 0.48),
                          ),
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedCarousel extends StatefulWidget {
  const _RecommendedCarousel({
    required this.games,
    required this.entries,
    required this.onOpenGame,
    required this.onFavorite,
  });

  final List<Game> games;
  final Map<int, TrackedGame> entries;
  final void Function(Game game, String heroTag) onOpenGame;
  final ValueChanged<Game> onFavorite;

  @override
  State<_RecommendedCarousel> createState() => _RecommendedCarouselState();
}

class _RecommendedCarouselState extends State<_RecommendedCarousel> {
  late final PageController _controller = PageController();
  int _page = 0;

  int get _pageCount => (widget.games.length + 2) ~/ 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 256,
        child: PageView.builder(
          controller: _controller,
          itemCount: _pageCount,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, page) {
            final start = page * 3;
            final end = (start + 3).clamp(0, widget.games.length);
            return Column(
              children: [
                for (var index = start; index < end; index++) ...[
                  if (index > start) const SizedBox(height: 8),
                  _RecommendedGameTile(
                    game: widget.games[index],
                    isFavorite:
                        widget.entries[widget.games[index].id]?.isFavorite ??
                        false,
                    onTap: () {
                      final game = widget.games[index];
                      widget.onOpenGame(
                        game,
                        'home-recommended-game-art-${game.id}',
                      );
                    },
                    onFavorite: () => widget.onFavorite(widget.games[index]),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      if (_pageCount > 1) ...[
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < _pageCount; index++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: index == _page ? 18 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: index == _page
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ],
    ],
  );
}

class _RecommendedGameTile extends StatelessWidget {
  const _RecommendedGameTile({
    required this.game,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final Game game;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final heroTag = 'home-recommended-game-art-${game.id}';
    return SizedBox(
      height: 78,
      child: Card(
        margin: EdgeInsets.zero,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              const SizedBox(width: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: Hero(
                    tag: heroTag,
                    child: GameArtwork(url: game.thumbnail),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800, height: 1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${game.genre} · ${game.platform}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 38,
                  height: 38,
                ),
                padding: EdgeInsets.zero,
                tooltip: isFavorite
                    ? 'Remove from Favorites'
                    : 'Add to Favorites',
                onPressed: onFavorite,
                icon: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border,
                  color: isFavorite
                      ? AppTheme.neonPink
                      : colors.onSurfaceVariant,
                  size: 20,
                ),
              ),
              const SizedBox(width: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecommendations extends StatelessWidget {
  const _EmptyRecommendations({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, color: AppTheme.neonPink),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'That’s everything for now. Explore the catalog to discover more games.',
            ),
          ),
          IconButton(
            tooltip: 'Explore catalog',
            onPressed: onExplore,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w800, height: 1),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.05,
          fontSize: 10,
        ),
      ),
    ],
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF402525),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Could not load the game catalog',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text('Try again'),
          ),
        ),
      ],
    ),
  );
}
