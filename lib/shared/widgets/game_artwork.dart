import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/images/playtrack_logo.svg',
        width: 52,
        height: 52,
      ),
    ),
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
  );
}
