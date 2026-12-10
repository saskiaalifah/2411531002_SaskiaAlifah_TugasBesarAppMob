import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/game.dart';
import '../../../shared/widgets/game_card.dart';
import '../../catalog/pages/game_detail_page.dart';
import '../../../providers/tracker_provider.dart';

/// Library memfilter koleksi lokal dan menampilkan status permainan pengguna.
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
  String _filter = 'Semua';
  final _search = TextEditingController();
  static const _filters = [
    'Semua',
    'Favorit',
    'Ingin dimainkan',
    'Sedang dimainkan',
    'Selesai',
    'Ditunda',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<TrackerProvider>().entries;
    final byId = {for (final game in widget.games) game.id: game};
    final needle = _search.text.trim().toLowerCase();
    final items =
        entries.values.where((entry) {
          final game = byId[entry.gameId];
          if (game == null) return false;
          final filterMatches = switch (_filter) {
            'Favorit' => entry.isFavorite,
            'Semua' => true,
            _ => entry.status.label == _filter,
          };
          return filterMatches &&
              (needle.isEmpty || game.title.toLowerCase().contains(needle));
        }).toList()..sort(
          (a, b) => byId[a.gameId]!.title.compareTo(byId[b.gameId]!.title),
        );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Library-ku',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  '${entries.length} game tersimpan di perangkat ini',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari di library',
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
                              label: Text(filter),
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
                    const Icon(
                      Icons.bookmark_add_outlined,
                      size: 52,
                      color: Colors.white38,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      entries.isEmpty
                          ? 'Library masih kosong'
                          : 'Belum ada game di filter ini',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tambahkan game dari katalog untuk mulai mencatat progres.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 226,
              ),
              itemBuilder: (context, index) {
                final entry = items[index];
                final game = byId[entry.gameId]!;
                return GameCard(
                  game: game,
                  entry: entry,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameDetailPage(
                        game: game,
                        entry: entry,
                        onSave: widget.onSave,
                        onRemove: widget.onRemove,
                      ),
                    ),
                  ),
                  onFavorite: () => widget.onSave(
                    TrackedGame(
                      gameId: entry.gameId,
                      status: entry.status,
                      hours: entry.hours,
                      rating: entry.rating,
                      note: entry.note,
                      isFavorite: !entry.isFavorite,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
