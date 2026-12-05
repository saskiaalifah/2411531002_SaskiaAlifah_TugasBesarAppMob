import 'package:flutter/material.dart';

/// Gambar sampul dengan placeholder konsisten saat jaringan atau URL bermasalah.
class GameArtwork extends StatelessWidget {
  const GameArtwork({super.key, required this.url, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => Container(
      color: const Color(0xFF283025),
      alignment: Alignment.center,
      child: const Icon(
        Icons.sports_esports_rounded,
        size: 36,
        color: Colors.white54,
      ),
    ),
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : Container(
            color: const Color(0xFF20271D),
            alignment: Alignment.center,
            child: const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
  );
}
