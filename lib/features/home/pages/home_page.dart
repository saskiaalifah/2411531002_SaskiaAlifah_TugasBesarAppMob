import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;

  Future<void> _toggleFavorite(
    BuildContext context,
    Game game,
    TrackedGame? entry,
  ) async {
    final adding = !(entry?.isFavorite ?? false);
    final savedOnly =
        entry != null &&
        entry.status == PlayStatus.saved &&
        entry.hours == 0 &&
        entry.rating == 0 &&
        entry.note.isEmpty;
    if (!adding && savedOnly) {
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
    if (context.mounted) showFavoriteFeedback(context, added: adding);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entries = context.watch<TrackerProvider>().entries;
    final playing = entries.values
        .where((e) => e.status == PlayStatus.playing)
        .length;
    final completed = entries.values
        .where((e) => e.status == PlayStatus.completed)
        .length;
    final featured = (popularGames ?? games).take(8).toList();
    final name = accountName?.trim() ?? '';
    final greetingName = name.isEmpty
        ? 'Pemain'
        : name.split(RegExp(r'\s+')).first.split('@').first;
    return RefreshIndicator(
      // Tunggu sampai proses muat ulang selesai sebelum indikator ditutup.
      onRefresh: onRetry,
      // Refresh tetap bisa dipicu, tapi Android tidak meregangkan seluruh
      // halaman saat gesture melewati batas scroll.
      child: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SvgPicture.asset(
                          'assets/images/playtrack_logo.svg',
                          width: 30,
                          height: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PLAYTRACK',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'Discover. Play. Track.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Hello, $greetingName!',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'What would you like to play today?',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF354A24), Color(0xFF20291A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.sports_esports_rounded,
                              color: Color(0xFFB8F36B),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'YOUR PLAY STATS',
                              style: TextStyle(
                                color: Color(0xFFB8F36B),
                                letterSpacing: 1.3,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _Stat(
                              value: '${entries.length}',
                              label: 'in Library',
                            ),
                            _Stat(value: '$playing', label: 'playing'),
                            _Stat(value: '$completed', label: 'completed'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Popular right now',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Trending on FreeToGame',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: onOpenCatalog,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: const Text('Browse all'),
                      ),
                    ],
                  ),
                  if (loading && featured.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (error != null && featured.isEmpty)
                    _LoadError(
                      message: error.toString(),
                      onRetry: () => onRetry(),
                    )
                  else if (featured.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No catalog data yet. Pull down to try again.',
                      ),
                    )
                  else
                    SizedBox(
                      height: 244,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: featured.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final game = featured[index];
                          return SizedBox(
                            width: 250,
                            child: _PopularGameCard(
                              game: game,
                              isFavorite: entries[game.id]?.isFavorite ?? false,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GameDetailPage(
                                    game: game,
                                    entry: entries[game.id],
                                    onSave: onSave,
                                    onRemove: onRemove,
                                  ),
                                ),
                              ),
                              onFavorite: () => _toggleFavorite(
                                context,
                                game,
                                entries[game.id],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Make it your game',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save favorites, track your play status, and record your hours and ratings.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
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

/// Kartu rekomendasi memakai sampul penuh dan gradasi agar judul tetap terbaca.
class _PopularGameCard extends StatelessWidget {
  const _PopularGameCard({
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: Material(
      color: const Color(0xFF20271D),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'game-art-${game.id}',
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFB8F36B),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up_rounded, size: 15),
                    SizedBox(width: 4),
                    Text(
                      'POPULAR',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 7,
              right: 7,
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
                    color: isFavorite ? const Color(0xFFFF7D82) : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 15,
              right: 15,
              bottom: 14,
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
                  const SizedBox(height: 4),
                  Text(
                    '${game.genre} · ${game.platform}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE5E8E0),
                      fontSize: 11,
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 25,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFD8E0CF), fontSize: 11),
        ),
      ],
    ),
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
