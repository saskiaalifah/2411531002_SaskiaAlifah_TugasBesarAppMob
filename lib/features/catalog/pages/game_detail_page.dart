import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../data/models/game.dart';
import '../../../shared/widgets/game_artwork.dart';
import '../../../shared/widgets/playtrack_feedback.dart';
import '../../tracker/pages/tracker_editor.dart';

/// Halaman detail menampilkan metadata API dan menghubungkannya ke tracker lokal.
class GameDetailPage extends StatefulWidget {
  const GameDetailPage({
    super.key,
    required this.game,
    required this.entry,
    required this.onSave,
    required this.onRemove,
    this.heroTag,
  });
  final Game game;
  final TrackedGame? entry;
  final Future<void> Function(TrackedGame) onSave;
  final Future<void> Function(int) onRemove;
  final String? heroTag;
  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  late TrackedGame? _entry = widget.entry;

  Future<void> _editTracker() async {
    final isNew = _entry == null;
    final result = await showTrackerEditor(
      context,
      game: widget.game,
      initial: _entry,
    );
    if (result == null) return;
    await widget.onSave(result);
    if (!mounted) return;
    setState(() => _entry = result);
    showProgressFeedback(
      context,
      gameTitle: widget.game.title,
      entry: result,
      isNew: isNew,
    );
  }

  Future<void> _openGame() async {
    final uri = Uri.tryParse(widget.game.gameUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      showPlayTrackFeedback(
        context,
        message: 'Could not open ${widget.game.title}\'s game website.',
        color: Colors.red.shade700,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final colors = Theme.of(context).colorScheme;
    final pageColor = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      body: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 260,
              stretch: false,
              leading: IconButton(
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.58),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: false,
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 72,
                  bottom: 16,
                ),
                title: Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: widget.heroTag ?? 'game-art-${game.id}',
                      child: GameArtwork(url: game.thumbnail),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.48, 0.78, 1],
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            pageColor.withValues(alpha: 0.72),
                            pageColor,
                          ],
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
                    'Game information',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _Info(label: 'Developer', value: game.developer),
                  _Info(label: 'Publisher', value: game.publisher),
                  _Info(label: 'Release date', value: game.releaseDate),
                  _Info(label: 'Platform', value: game.platform),
                  if (_entry != null) ...[
                    const SizedBox(height: 16),
                    _Info(
                      label: 'Hours played',
                      value: '${_entry!.hours.toStringAsFixed(1)} hrs',
                    ),
                    _Info(label: 'Your rating', value: '${_entry!.rating}/5'),
                    if (_entry!.note.isNotEmpty)
                      _Info(label: 'Notes', value: _entry!.note),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _editTracker,
                    icon: const Icon(Icons.edit_note_rounded),
                    label: Text(
                      _entry == null ? 'Add to tracker' : 'Update progress',
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _openGame,
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open game website'),
                  ),
                  if (_entry != null)
                    TextButton.icon(
                      onPressed: () async {
                        final confirmed = await confirmLibraryRemoval(
                          context,
                          gameTitle: game.title,
                        );
                        if (!confirmed || !context.mounted) return;
                        await widget.onRemove(game.id);
                        if (!context.mounted) return;
                        setState(() => _entry = null);
                        showPlayTrackFeedback(
                          context,
                          message: '${game.title} removed from your Library.',
                          color: Colors.red.shade700,
                          icon: Icons.delete_outline_rounded,
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Remove from Library'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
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

/// Menonaktifkan stretch Android agar gambar tidak ikut memanjang saat scroll.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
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
            ? AppTheme.navy
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
    backgroundColor: highlighted
        ? AppTheme.neonPink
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
