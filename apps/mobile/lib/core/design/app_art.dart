import 'package:material_ui/material_ui.dart';

/// Pictures cut from the approved boards, with transparent backgrounds so they
/// suit both themes. Replace the files with the original artwork, keeping the
/// names, when it is available.
enum AppArt {
  boyCelebrating('boy_celebrating'),
  boyThinking('boy_thinking'),
  boyWriting('boy_writing'),
  openBook('open_book'),
  bookCover('book_cover'),
  bookCoverDark('book_cover_dark'),
  campfire('campfire'),
  flame('flame'),
  robot('robot'),
  boyPortrait('boy_portrait'),
  portraitLavender('portrait_lavender'),
  portraitPeach('portrait_peach');

  const AppArt(this._file);

  final String _file;

  AssetImage get image => AssetImage('assets/art/$_file.png');
}

/// Decoration beside text that already says the same, so it is not read aloud.
class AppArtwork extends StatelessWidget {
  const AppArtwork(
    this.art, {
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    super.key,
  });

  final AppArt art;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image(
      image: art.image,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
    ),
  );
}
