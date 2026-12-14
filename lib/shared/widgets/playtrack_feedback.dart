import 'package:flutter/material.dart';

import '../../data/models/game.dart';

/// Displays a readable message with a color that matches the completed action.
void showPlayTrackFeedback(
  BuildContext context, {
  required String message,
  required Color color,
  Color foreground = Colors.white,
  IconData icon = Icons.check_circle_outline_rounded,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Row(
          children: [
            Icon(icon, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
}

/// Favorites are independent of play status, so toggling one never removes a game.
void showFavoriteFeedback(
  BuildContext context, {
  required String gameTitle,
  required bool added,
}) {
  showPlayTrackFeedback(
    context,
    message: added
        ? '$gameTitle added to Favorites.'
        : '$gameTitle removed from Favorites.',
    color: added ? Colors.green.shade700 : Colors.amber.shade700,
    foreground: added ? Colors.white : Colors.black87,
    icon: added ? Icons.favorite_rounded : Icons.favorite_border_rounded,
  );
}

/// Confirms deleting a game and its tracker details from the local library.
Future<bool> confirmLibraryRemoval(
  BuildContext context, {
  required String gameTitle,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700),
        title: const Text('Remove game?'),
        content: Text(
          'Remove $gameTitle from your Library? Its play status, hours, rating, and notes will also be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Remove game'),
          ),
        ],
      ),
    ) ??
    false;

/// Shows a detailed saved or updated progress summary.
void showProgressFeedback(
  BuildContext context, {
  required String gameTitle,
  required TrackedGame entry,
  required bool isNew,
}) {
  final rating = entry.rating == 0 ? 'Not rated' : '${entry.rating}/5';
  final status = entry.status.label;
  showPlayTrackFeedback(
    context,
    message: isNew
        ? '$gameTitle added to your tracker: $status, ${entry.hours.toStringAsFixed(1)} hrs, rating $rating.'
        : '$gameTitle progress updated: $status, ${entry.hours.toStringAsFixed(1)} hrs, rating $rating.',
    color: isNew ? Colors.green.shade700 : Colors.amber.shade700,
    foreground: isNew ? Colors.white : Colors.black87,
    icon: isNew ? Icons.check_circle_outline_rounded : Icons.edit_note_rounded,
  );
}
