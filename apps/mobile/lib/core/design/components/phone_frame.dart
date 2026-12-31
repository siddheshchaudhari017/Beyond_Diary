import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the app at phone size in a wide browser window. The app is designed
/// for phones; the browser is only a preview.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({required this.child, super.key});

  static const _phone = Size(412, 892);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width < 600) return child;
    final size = Size(
      _phone.width,
      min(_phone.height, media.size.height - 2 * AppSpacing.xl),
    );
    final c = context.colors;
    return ColoredBox(
      color: c.surfaceMuted,
      child: Center(
        child: Container(
          width: size.width,
          height: size.height,
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadii.frame,
            border: Border.all(color: c.controlBorder),
          ),
          decoration: const BoxDecoration(borderRadius: AppRadii.frame),
          child: MediaQuery(
            data: media.copyWith(size: size),
            child: child,
          ),
        ),
      ),
    );
  }
}
