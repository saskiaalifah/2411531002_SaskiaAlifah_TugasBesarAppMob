import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/game.dart';
import '../../../shared/widgets/game_artwork.dart';
import '../../tracker/pages/tracker_editor.dart';

/// Halaman detail menampilkan metadata API dan menghubungkannya ke tracker lokal.
class GameDetailPage extends StatefulWidget {
  const GameDetailPage({
    super.key,
    required this.game,
    required this.entry,
    required this.onSave,
    required this.onRemove,
  });
  final Game game;
  final TrackedGame? entry;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;
  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  late TrackedGame? _entry = widget.entry;

  Future<void> _editTracker() async {
    final result = await showTrackerEditor(
      context,
      game: widget.game,
      initial: _entry,
    );
    if (result == null) return;
    await widget.onSave(result);
    if (mounted) setState(() => _entry = result);
  }

  Future<void> _openGame() async {
    final uri = Uri.tryParse(widget.game.gameUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan game tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                game.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'game-art-${game.id}',
                    child: GameArtwork(url: game.thumbnail),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xDD10130F)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Tag(game.genre),
                    _Tag(game.platform),
                    if (_entry != null)
                      _Tag(_entry!.status.label, highlighted: true),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  game.description,
                  style: TextStyle(
                    height: 1.55,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Informasi game',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _Info(label: 'Developer', value: game.developer),
                _Info(label: 'Publisher', value: game.publisher),
                _Info(label: 'Tanggal rilis', value: game.releaseDate),
                _Info(label: 'Platform', value: game.platform),
                if (_entry != null) ...[
                  const SizedBox(height: 16),
                  _Info(
                    label: 'Waktu bermain',
                    value: '${_entry!.hours.toStringAsFixed(1)} jam',
                  ),
                  _Info(label: 'Rating pribadi', value: '${_entry!.rating}/5'),
                  if (_entry!.note.isNotEmpty)
                    _Info(label: 'Catatan', value: _entry!.note),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _editTracker,
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(
                    _entry == null ? 'Tambahkan ke tracker' : 'Ubah progres',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _openGame,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Buka halaman game'),
                ),
                if (_entry != null)
                  TextButton.icon(
                    onPressed: () async {
                      await widget.onRemove(game.id);
                      if (mounted) setState(() => _entry = null);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Hapus dari library'),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.highlighted = false});
  final String text;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => Chip(
    label: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: highlighted
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
    backgroundColor: highlighted
        ? Theme.of(context).colorScheme.secondaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHighest,
    side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
