import 'package:material_ui/material_ui.dart';

/// Bundled photo with a soft fade-in and a branded fallback if the asset is
/// missing, so a bad path never shows a broken-image box.
class AppImage extends StatelessWidget {
  const AppImage(
    this.asset, {
    super.key,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.cacheWidth = 900,
  });

  final String asset;
  final String? semanticLabel;
  final BoxFit fit;

  /// Decode at a reduced size to save memory on lists of cards.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      frameBuilder: (context, child, frame, wasSync) {
        if (wasSync) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (context, _, _) => const _ImageFallback(),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.landscape_outlined,
          size: 40,
          color: scheme.onPrimaryContainer.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

/// Dark gradient overlay that keeps white text readable on photos.
class PhotoScrim extends StatelessWidget {
  const PhotoScrim({super.key, this.strength = 0.75});

  final double strength;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.35, 1],
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: strength),
          ],
        ),
      ),
    );
  }
}
