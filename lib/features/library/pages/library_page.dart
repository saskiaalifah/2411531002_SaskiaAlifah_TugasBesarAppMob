import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import 'package:provider/provider.dart';

import '../../../data/models/game.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/game_card.dart';
import '../../../shared/widgets/page_header_card.dart';
import '../../../shared/widgets/playtrack_feedback.dart';
import '../../catalog/pages/game_detail_page.dart';
import '../../../providers/tracker_provider.dart';

/// Library memfilter koleksi lokal dan mengikuti pilihan list/grid pengguna.
class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.games,
    required this.onSave,
    required this.onRemove,
  });
  final List<Game> games;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _filter = 'All';
  final _search = TextEditingController();
  static const _filters = [
    'All',
    'Favorites',
    'Saved',
    'Want to Play',
    'Playing',
    'Completed',
    'On Hold',
  ];

  /// Memuat ulang catatan lokal sekaligus meminta sinkronisasi ulang ke cloud.
  Future<void> _refreshLibrary() async {
    try {
      await context.read<TrackerProvider>().load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not refresh your Library.')),
      );
    }
  }

  Future<void> _toggleFavorite(TrackedGame entry) async {
    final adding = !entry.isFavorite;
    final favoriteOnlyEntry =
        entry.status == PlayStatus.saved &&
        entry.hours == 0 &&
        entry.rating == 0 &&
        entry.note.isEmpty;
    if (!adding && favoriteOnlyEntry) {
      await context.read<TrackerProvider>().remove(entry.gameId);
    } else {
      await context.read<TrackerProvider>().save(
        TrackedGame(
          gameId: entry.gameId,
          status: entry.status,
          hours: entry.hours,
          rating: entry.rating,
          note: entry.note,
          isFavorite: adding,
        ),
      );
    }
    if (mounted) {
      final game = widget.games.firstWhere((item) => item.id == entry.gameId);
      showFavoriteFeedback(context, gameTitle: game.title, added: adding);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<TrackerProvider>().entries;
    final isGrid = context.watch<SettingsProvider>().isGrid;
    final byId = {for (final game in widget.games) game.id: game};
    final needle = _search.text.trim().toLowerCase();
    final items =
        entries.values.where((entry) {
          final game = byId[entry.gameId];
          if (game == null) return false;
          final filterMatches = switch (_filter) {
            'Favorites' => entry.isFavorite,
            'All' => true,
            _ => entry.status.label == _filter,
          };
          return filterMatches &&
              (needle.isEmpty || game.title.toLowerCase().contains(needle));
        }).toList()..sort(
          (a, b) => byId[a.gameId]!.title.compareTo(byId[b.gameId]!.title),
        );

    Widget buildEntry(BuildContext itemContext, int index) {
      final entry = items[index];
      final game = byId[entry.gameId]!;
      final heroTag = 'library-game-art-${game.id}';
      return Dismissible(
        key: ValueKey('tracked-game-${entry.gameId}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
        onDismissed: (_) async {
          await widget.onRemove(entry.gameId);
          if (!context.mounted) return;
          showPlayTrackFeedback(
            context,
            message: '${game.title} removed from your Library.',
            color: Colors.red.shade700,
            icon: Icons.delete_outline_rounded,
          );
        },
        confirmDismiss: (_) =>
            confirmLibraryRemoval(context, gameTitle: game.title),
        child: GameCard(
          game: game,
          entry: entry,
          isListTile: !isGrid,
          heroTag: heroTag,
          onTap: () => Navigator.push(
            itemContext,
            MaterialPageRoute(
              builder: (_) => GameDetailPage(
                game: game,
                entry: entry,
                heroTag: heroTag,
                onSave: widget.onSave,
                onRemove: widget.onRemove,
              ),
            ),
          ),
          onFavorite: () => _toggleFavorite(entry),
        ),
      );
    }

    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _refreshLibrary,
      child: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageHeaderCard(
                      eyebrow: 'YOUR COLLECTION',
                      title: 'My Library',
                      subtitle: '${entries.length} games in your collection',
                      icon: Icons.bookmark_rounded,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search your Library',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filters
                            .map(
                              (filter) => Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: ChoiceChip(
                                  label: Text(
                                    filter,
                                    style: TextStyle(
                                      color: _filter == filter
                                          ? AppTheme.navy
                                          : null,
                                      fontWeight: _filter == filter
                                          ? FontWeight.w700
                                          : null,
                                    ),
                                  ),
                                  selectedColor: AppTheme.neonPink,
                                  selected: _filter == filter,
                                  onSelected: (_) =>
                                      setState(() => _filter = filter),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bookmark_add_outlined,
                          size: 52,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          entries.isEmpty
                              ? 'Your Library is empty'
                              : 'No games match this filter',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Add games from the Catalog to start tracking your progress.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: isGrid
                    ? SliverGrid.builder(
                        itemCount: items.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 242,
                            ),
                        itemBuilder: buildEntry,
                      )
                    : SliverList.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: buildEntry(context, index),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Menghilangkan efek stretch agar gesture tarik terasa konsisten di Android.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
