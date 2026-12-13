import 'package:flutter/material.dart';

/// Shows short English feedback after a favorite is added or removed.
void showFavoriteFeedback(BuildContext context, {required bool added}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(added ? 'Added to Favorites' : 'Removed from Favorites'),
        behavior: SnackBarBehavior.floating,
      ),
    );
}
