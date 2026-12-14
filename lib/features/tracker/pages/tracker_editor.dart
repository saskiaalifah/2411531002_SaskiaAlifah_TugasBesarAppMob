import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import '../../../data/models/game.dart';

/// Membuka form progres; nilai yang sama dipakai untuk tambah maupun revisi.
Future<TrackedGame?> showTrackerEditor(
  BuildContext context, {
  required Game game,
  TrackedGame? initial,
}) => showModalBottomSheet<TrackedGame>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Theme.of(context).colorScheme.surface,
  builder: (_) => _TrackerEditor(game: game, initial: initial),
);

class _TrackerEditor extends StatefulWidget {
  const _TrackerEditor({required this.game, required this.initial});
  final Game game;
  final TrackedGame? initial;
  @override
  State<_TrackerEditor> createState() => _TrackerEditorState();
}

class _TrackerEditorState extends State<_TrackerEditor> {
  final _formKey = GlobalKey<FormState>();
  late PlayStatus _status = widget.initial?.status ?? PlayStatus.wantToPlay;
  late final _hours = TextEditingController(
    text: '${widget.initial?.hours ?? 0}',
  );
  late final _note = TextEditingController(text: widget.initial?.note ?? '');
  late int _rating = widget.initial?.rating ?? 0;

  @override
  void dispose() {
    _hours.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      TrackedGame(
        gameId: widget.game.id,
        status: _status,
        hours: double.tryParse(_hours.text.replaceAll(',', '.')) ?? 0,
        rating: _rating,
        note: _note.text.trim(),
        isFavorite: widget.initial?.isFavorite ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      22,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 24,
    ),
    child: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.initial == null ? 'Add to tracker' : 'Update progress',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              widget.game.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<PlayStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Play status',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: PlayStatus.values
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _hours,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Hours played',
                suffixText: 'hrs',
                prefixIcon: Icon(Icons.schedule_rounded),
              ),
              validator: (value) {
                final hours = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );
                if (hours == null || hours < 0 || hours > 99999) {
                  return 'Enter a valid number of hours.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Your rating',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: List.generate(
                5,
                (index) => IconButton(
                  tooltip: 'Rate ${index + 1}',
                  onPressed: () => setState(() => _rating = index + 1),
                  icon: Icon(
                    index < _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppTheme.neonPink,
                    size: 29,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _note,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Build, last mission, or your thoughts',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text('Save progress'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
