import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/game.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/tracker_provider.dart';
import '../../../shared/widgets/game_card.dart';
import 'game_detail_page.dart';

/// Katalog menyediakan pencarian, filter, dan pilihan tampilan list/grid.
class CatalogPage extends StatefulWidget {
  const CatalogPage({
    super.key,
    required this.games,
    required this.entries,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onSave,
    required this.onRemove,
    this.usingOfflineCache = false,
  });
  final List<Game> games;
  final Map<int, TrackedGame> entries;
  final bool loading;
  final Object? error;
  final VoidCallback onRetry;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;
  final bool usingOfflineCache;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _search = TextEditingController();
  String _genre = 'Semua genre';
  String _platform = 'Semua platform';
  String _query = '';
  Timer? _searchDebounce;
  final ScrollController _scrollController = ScrollController();
  int _visibleCount = 24;
  int _filteredCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadNextPage);
  }

  void _loadNextPage() {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 360 ||
        _visibleCount >= _filteredCount) {
      return;
    }
    setState(
      () => _visibleCount = (_visibleCount + 24).clamp(0, _filteredCount),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_loadNextPage);
    _scrollController.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final colors = Theme.of(context).colorScheme;
    final genres = widget.games.map((g) => g.genre).toSet().toList()..sort();
    final platforms = widget.games.map((g) => g.platform).toSet().toList()
      ..sort();
    final query = _query.toLowerCase();
    final visible = widget.games.where((game) {
      final matchesSearch =
          query.isEmpty ||
          '${game.title} ${game.genre} ${game.publisher}'
              .toLowerCase()
              .contains(query);
      return matchesSearch &&
          (_genre == 'Semua genre' || game.genre == _genre) &&
          (_platform == 'Semua platform' || game.platform == _platform);
    }).toList();
    _filteredCount = visible.length;
    final pageItems = visible.take(_visibleCount).toList();

    Widget buildGame(BuildContext itemContext, int index) {
      final game = pageItems[index];
      final entry = widget.entries[game.id];
      return GameCard(
        game: game,
        entry: entry,
        isListTile: !settings.isGrid,
        onTap: () => Navigator.push(
          itemContext,
          MaterialPageRoute(
            builder: (_) => GameDetailPage(
              game: game,
              entry: entry,
              onSave: widget.onSave,
              onRemove: widget.onRemove,
            ),
          ),
        ),
        onFavorite: () => context.read<TrackerProvider>().save(
          TrackedGame(
            gameId: game.id,
            status: entry?.status ?? PlayStatus.wantToPlay,
            hours: entry?.hours ?? 0,
            rating: entry?.rating ?? 0,
            note: entry?.note ?? '',
            isFavorite: !(entry?.isFavorite ?? false),
          ),
        ),
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Katalog game',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: settings.isGrid
                          ? 'Ubah ke tampilan list'
                          : 'Ubah ke tampilan grid',
                      onPressed: () => context.read<SettingsProvider>().setGrid(
                        !settings.isGrid,
                      ),
                      icon: Icon(
                        settings.isGrid
                            ? Icons.view_list_rounded
                            : Icons.grid_view_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${visible.length} game cocok · menampilkan ${pageItems.length}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _search,
                  onChanged: (value) {
                    _searchDebounce?.cancel();
                    _searchDebounce = Timer(
                      const Duration(milliseconds: 350),
                      () {
                        if (!mounted) return;
                        setState(() {
                          _query = value.trim();
                          _visibleCount = 24;
                        });
                      },
                    );
                  },
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Cari judul, genre, atau publisher',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                _FilterRow(
                  label: 'Genre',
                  value: _genre,
                  values: ['Semua genre', ...genres],
                  onChanged: (value) => setState(() {
                    _genre = value;
                    _visibleCount = 24;
                  }),
                ),
                const SizedBox(height: 8),
                _FilterRow(
                  label: 'Platform',
                  value: _platform,
                  values: ['Semua platform', ...platforms],
                  onChanged: (value) => setState(() {
                    _platform = value;
                    _visibleCount = 24;
                  }),
                ),
              ],
            ),
          ),
        ),
        if (widget.usingOfflineCache)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Material(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Offline: menampilkan katalog terakhir yang tersimpan.',
                  ),
                ),
              ),
            ),
          ),
        if (widget.loading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (widget.error != null)
          SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 48),
                    const SizedBox(height: 12),
                    const Text('Koneksi katalog bermasalah'),
                    const SizedBox(height: 8),
                    Text(
                      widget.error.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    TextButton.icon(
                      onPressed: widget.onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (visible.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: Text(
                'Tidak ada game yang cocok. Ubah kata kunci atau filter.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: settings.isGrid
                ? SliverGrid.builder(
                    itemCount: pageItems.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 242,
                        ),
                    itemBuilder: buildGame,
                  )
                : SliverList.builder(
                    itemCount: pageItems.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: buildGame(context, index),
                    ),
                  ),
          ),
      ],
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 64,
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: values
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: item == value,
                      onSelected: (_) => onChanged(item),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    ],
  );
}
