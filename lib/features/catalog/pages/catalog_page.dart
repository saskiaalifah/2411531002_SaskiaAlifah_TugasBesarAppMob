import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import 'package:provider/provider.dart';

import '../../../data/models/game.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/tracker_provider.dart';
import '../../../shared/widgets/game_card.dart';
import '../../../shared/widgets/page_header_card.dart';
import '../../../shared/widgets/playtrack_feedback.dart';
import 'game_detail_page.dart';

/// Katalog dengan pencarian, filter panel, urutan, dan mode grid/list yang jelas.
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
  final Future<void> Function() onRetry;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;
  final bool usingOfflineCache;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  static const _pageSize = 24;
  static const _sortOptions = ['Newest releases', 'Title A-Z'];

  final _search = TextEditingController();
  final _scrollController = ScrollController();
  String _genre = 'All genres';
  String _platform = 'All platforms';
  String _year = 'All years';
  String _sort = 'Newest releases';
  String _query = '';
  Timer? _searchDebounce;
  int _visibleCount = _pageSize;
  int _filteredCount = 0;

  Future<void> _toggleFavorite(Game game, TrackedGame? entry) async {
    final adding = !(entry?.isFavorite ?? false);
    final favoriteOnlyEntry =
        entry?.status == PlayStatus.saved &&
        entry?.hours == 0 &&
        entry?.rating == 0 &&
        (entry?.note.isEmpty ?? false);
    if (!adding && favoriteOnlyEntry) {
      await context.read<TrackerProvider>().remove(game.id);
    } else {
      await context.read<TrackerProvider>().save(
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
    if (mounted) {
      showFavoriteFeedback(context, gameTitle: game.title, added: adding);
    }
  }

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
    setState(() {
      _visibleCount = (_visibleCount + _pageSize).clamp(0, _filteredCount);
    });
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _applySearch(String value) {
    setState(() {
      _query = value.trim();
      _visibleCount = _pageSize;
    });
    _scrollToTop();
  }

  Future<void> _openFilters({
    required List<String> genres,
    required List<String> platforms,
    required List<String> years,
  }) async {
    var selectedGenre = _genre;
    var selectedPlatform = _platform;
    var selectedYear = _year;
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.78,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Catalog filters',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close filters',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  'Choose the genres, platforms, and release years to show.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FilterSection(
                          title: 'Genre',
                          values: ['All genres', ...genres],
                          selected: selectedGenre,
                          onSelected: (value) =>
                              setSheetState(() => selectedGenre = value),
                        ),
                        const SizedBox(height: 22),
                        _FilterSection(
                          title: 'Platform',
                          values: ['All platforms', ...platforms],
                          selected: selectedPlatform,
                          onSelected: (value) =>
                              setSheetState(() => selectedPlatform = value),
                        ),
                        const SizedBox(height: 22),
                        _FilterSection(
                          title: 'Release year · newest first',
                          values: ['All years', ...years],
                          selected: selectedYear,
                          onSelected: (value) =>
                              setSheetState(() => selectedYear = value),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setSheetState(() {
                        selectedGenre = 'All genres';
                        selectedPlatform = 'All platforms';
                        selectedYear = 'All years';
                      }),
                      child: const Text('Reset'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, {
                          'genre': selectedGenre,
                          'platform': selectedPlatform,
                          'year': selectedYear,
                        }),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Apply filters'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted || result == null) return;
    setState(() {
      _genre = result['genre'] ?? 'All genres';
      _platform = result['platform'] ?? 'All platforms';
      _year = result['year'] ?? 'All years';
      _visibleCount = _pageSize;
    });
    _scrollToTop();
  }

  void _clearFilters() {
    setState(() {
      _genre = 'All genres';
      _platform = 'All platforms';
      _year = 'All years';
      _visibleCount = _pageSize;
    });
    _scrollToTop();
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
    final genres = widget.games.map((game) => game.genre).toSet().toList()
      ..sort();
    final platforms = widget.games.map((game) => game.platform).toSet().toList()
      ..sort();
    final years =
        widget.games
            .map((game) => DateTime.tryParse(game.releaseDate)?.year)
            .whereType<int>()
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final yearOptions = years.map((year) => year.toString()).toList();
    final query = _query.toLowerCase();
    final filtered = widget.games.where((game) {
      final matchesSearch =
          query.isEmpty ||
          '${game.title} ${game.genre} ${game.publisher}'
              .toLowerCase()
              .contains(query);
      return matchesSearch &&
          (_genre == 'All genres' || game.genre == _genre) &&
          (_platform == 'All platforms' || game.platform == _platform) &&
          (_year == 'All years' ||
              DateTime.tryParse(game.releaseDate)?.year.toString() == _year);
    }).toList();

    switch (_sort) {
      case 'Title A-Z':
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case 'Newest releases':
        filtered.sort((a, b) {
          final releaseA = DateTime.tryParse(a.releaseDate);
          final releaseB = DateTime.tryParse(b.releaseDate);
          if (releaseA == null) return releaseB == null ? 0 : 1;
          if (releaseB == null) return -1;
          return releaseB.compareTo(releaseA);
        });
        break;
    }

    _filteredCount = filtered.length;
    final pageItems = filtered.take(_visibleCount).toList();
    final activeFilterCount =
        (_genre == 'All genres' ? 0 : 1) +
        (_platform == 'All platforms' ? 0 : 1) +
        (_year == 'All years' ? 0 : 1);

    Widget buildGame(BuildContext itemContext, int index) {
      final game = pageItems[index];
      final entry = widget.entries[game.id];
      final heroTag = 'catalog-game-art-${game.id}';
      return GameCard(
        game: game,
        entry: entry,
        isListTile: !settings.isGrid,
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
        onFavorite: () => _toggleFavorite(game, entry),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRetry,
      child: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageHeaderCard(
                      eyebrow: 'GAME DISCOVERY',
                      title: 'Explore',
                      subtitle: 'Free-to-play games',
                      icon: Icons.explore_rounded,
                      trailing: _LayoutToggle(isGrid: settings.isGrid),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _search,
                            onChanged: (value) {
                              _searchDebounce?.cancel();
                              _searchDebounce = Timer(
                                const Duration(milliseconds: 350),
                                () => _applySearch(value),
                              );
                            },
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Search games',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        _search.clear();
                                        _searchDebounce?.cancel();
                                        _applySearch('');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox.square(
                          dimension: 56,
                          child: IconButton.filledTonal(
                            tooltip: activeFilterCount == 0
                                ? 'Filter games'
                                : 'Filter games ($activeFilterCount active)',
                            onPressed: () => _openFilters(
                              genres: genres,
                              platforms: platforms,
                              years: yearOptions,
                            ),
                            icon: Badge(
                              isLabelVisible: activeFilterCount > 0,
                              label: Text('$activeFilterCount'),
                              child: const Icon(Icons.tune_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (activeFilterCount > 0) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (_genre != 'All genres')
                            _ActiveFilterChip(
                              label: _genre,
                              onDeleted: () {
                                setState(() {
                                  _genre = 'All genres';
                                  _visibleCount = _pageSize;
                                });
                              },
                            ),
                          if (_platform != 'All platforms')
                            _ActiveFilterChip(
                              label: _platform,
                              onDeleted: () {
                                setState(() {
                                  _platform = 'All platforms';
                                  _visibleCount = _pageSize;
                                });
                              },
                            ),
                          if (_year != 'All years')
                            _ActiveFilterChip(
                              label: 'Released $_year',
                              onDeleted: () {
                                setState(() {
                                  _year = 'All years';
                                  _visibleCount = _pageSize;
                                });
                              },
                            ),
                          TextButton(
                            onPressed: _clearFilters,
                            child: const Text('Clear all'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${filtered.length} games',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        _SortSelector(
                          value: _sort,
                          options: _sortOptions,
                          onChanged: (value) => setState(() => _sort = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (widget.usingOfflineCache || widget.error != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off_rounded, color: colors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.usingOfflineCache
                                ? 'Offline · showing saved catalog'
                                : 'Update failed · showing previous data',
                            style: TextStyle(
                              color: colors.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onRetry,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.loading && widget.games.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (widget.error != null && widget.games.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _NoConnectionState(onRetry: widget.onRetry),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyCatalogState(
                  hasQuery: _query.isNotEmpty,
                  hasFilters: activeFilterCount > 0,
                  onReset: () {
                    _search.clear();
                    _searchDebounce?.cancel();
                    setState(() {
                      _query = '';
                      _genre = 'All genres';
                      _platform = 'All platforms';
                      _year = 'All years';
                      _visibleCount = _pageSize;
                    });
                  },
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
                              maxCrossAxisExtent: 260,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.76,
                            ),
                        itemBuilder: buildGame,
                      )
                    : SliverList.builder(
                        itemCount: pageItems.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: buildGame(context, index),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Refresh mengikuti pola platform, tetapi tanpa efek layar yang meregang.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Pilihan tampilan diberi label supaya fungsinya tidak membingungkan.
class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.isGrid});

  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _viewButton(
            icon: Icons.grid_view_rounded,
            tooltip: 'Grid view',
            selected: isGrid,
            onPressed: () => settings.setGrid(true),
          ),
          const SizedBox(width: 2),
          _viewButton(
            icon: Icons.view_list_rounded,
            tooltip: 'List view',
            selected: !isGrid,
            onPressed: () => settings.setGrid(false),
          ),
        ],
      ),
    );
  }

  Widget _viewButton({
    required IconData icon,
    required String tooltip,
    required bool selected,
    required VoidCallback onPressed,
  }) => Tooltip(
    message: tooltip,
    child: Material(
      color: selected ? AppTheme.neonPink : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 18, color: AppTheme.navy),
        ),
      ),
    ),
  );
}

/// Panel filter memakai Wrap agar semua pilihan terlihat, termasuk di ponsel.
class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            ChoiceChip(
              label: Text(
                value,
                style: TextStyle(
                  color: selected == value ? Colors.white : null,
                  fontWeight: selected == value ? FontWeight.w700 : null,
                ),
              ),
              selectedColor: AppTheme.neonPink,
              selected: selected == value,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    ],
  );
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onDeleted});

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => InputChip(
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    onDeleted: onDeleted,
    deleteIcon: const Icon(Icons.close_rounded, size: 16),
    visualDensity: VisualDensity.compact,
  );
}

class _SortSelector extends StatelessWidget {
  const _SortSelector({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.sort_rounded,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 4),
      DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          borderRadius: BorderRadius.circular(16),
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    ],
  );
}

/// Keadaan offline tanpa data cache tetap memberi pesan dan aksi pemulihan.
class _NoConnectionState extends StatelessWidget {
  const _NoConnectionState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 34,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Catalog unavailable',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your Wi-Fi or mobile data, then try loading the catalog again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.45),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCatalogState extends StatelessWidget {
  const _EmptyCatalogState({
    required this.hasQuery,
    required this.hasFilters,
    required this.onReset,
  });

  final bool hasQuery;
  final bool hasFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              hasQuery || hasFilters
                  ? 'No games match your search'
                  : 'The catalog is empty',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Try changing your search or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            if (hasQuery || hasFilters) ...[
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset search and filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
