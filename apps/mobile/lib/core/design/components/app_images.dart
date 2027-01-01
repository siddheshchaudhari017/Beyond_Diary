import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A cropped picture that keeps its space while loading or when missing.
class AppImage extends StatelessWidget {
  const AppImage({
    required this.image,
    required this.description,
    this.ratio = AppRatios.cover,
    this.focus = Alignment.center,
    super.key,
  });

  final ImageProvider? image;

  /// Read aloud. Null marks the picture as decoration.
  final String? description;
  final double ratio;

  /// The part to keep visible when cropping.
  final Alignment focus;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: context.colors.surfaceMuted,
      child: Icon(
        Icons.image_outlined,
        color: context.colors.textSecondary,
        size: 32,
      ),
    );
    return Semantics(
      image: true,
      label: description,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: AppRadii.medium,
          child: image == null
              ? fallback
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  alignment: focus,
                  frameBuilder: (_, child, frame, _) =>
                      frame == null ? fallback : child,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

/// Round profile picture. Shows the first letter when there is no photo.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.name,
    this.image,
    this.drawing,
    this.size = 48,
    super.key,
  });

  final String name;
  final ImageProvider? image;

  /// Shown without a photo, instead of the first letter.
  final Widget? drawing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter =
        drawing ??
        ColoredBox(
          color: context.colors.levelSurface,
          child: Center(
            child: Text(
              trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase(),
              textScaler: TextScaler.noScaling,
              style: context.text.titleLarge?.copyWith(fontSize: size * 0.42),
            ),
          ),
        );
    return Semantics(
      image: true,
      label: trimmed.isEmpty ? null : trimmed,
      excludeSemantics: true,
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: image == null
              ? letter
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  // The link changes on every visit; the picture does not.
                  gaplessPlayback: true,
                  frameBuilder: (_, child, frame, _) =>
                      frame == null ? letter : child,
                  errorBuilder: (_, _, _) => letter,
                ),
        ),
      ),
    );
  }
}
