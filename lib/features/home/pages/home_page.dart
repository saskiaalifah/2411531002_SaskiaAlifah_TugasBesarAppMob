import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data/models/game.dart';
import '../../catalog/pages/game_detail_page.dart';
import '../../../shared/widgets/game_card.dart';
import '../../../providers/tracker_provider.dart';

/// Beranda merangkum progres pribadi dan menampilkan rekomendasi dari katalog.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.games,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onOpenCatalog,
    required this.onSave,
    required this.onRemove,
  });
  final List<Game> games;
  final bool loading;
  final Object? error;
  final VoidCallback onRetry;
  final VoidCallback onOpenCatalog;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<TrackerProvider>().entries;
    final playing = entries.values
        .where((e) => e.status == PlayStatus.playing)
        .length;
    final completed = entries.values
        .where((e) => e.status == PlayStatus.completed)
        .length;
    final featured = games.take(6).toList();
    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: CustomScrollView(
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
                          'Temukan. Mainkan. Catat.',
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
                const SizedBox(height: 28),
                Text(
                  'Ruang mainmu,',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  'semua progres dalam satu tempat.',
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
                      Text(
                        'TRACKER PRIBADI',
                        style: TextStyle(
                          color: Color(0xFFB8F36B),
                          letterSpacing: 1.3,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _Stat(
                            value: '${entries.length}',
                            label: 'di library',
                          ),
                          _Stat(value: '$playing', label: 'dimainkan'),
                          _Stat(value: '$completed', label: 'selesai'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Jelajahi game',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: onOpenCatalog,
                      child: Text('Lihat semua'),
                    ),
                  ],
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (error != null)
                  _LoadError(message: error.toString(), onRetry: onRetry)
                else if (featured.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada data katalog. Tarik layar untuk mencoba lagi.',
                    ),
                  )
                else
                  SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final game = featured[index];
                        return SizedBox(
                          width: 230,
                          child: GameCard(
                            game: game,
                            entry: entries[game.id],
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
                            onFavorite: () => onSave(
                              TrackedGame(
                                gameId: game.id,
                                status:
                                    entries[game.id]?.status ??
                                    PlayStatus.wantToPlay,
                                hours: entries[game.id]?.hours ?? 0,
                                rating: entries[game.id]?.rating ?? 0,
                                note: entries[game.id]?.note ?? '',
                                isFavorite:
                                    !(entries[game.id]?.isFavorite ?? false),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),
                Text(
                  'Catatan kecil',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simpan game favorit, tandai status bermain, lalu catat jam dan rating versimu sendiri.',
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
    );
  }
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
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 25),
        ),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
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
          'Katalog belum dapat dimuat',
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
            label: Text('Coba lagi'),
          ),
        ),
      ],
    ),
  );
}
