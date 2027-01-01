import 'dart:math';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/book/page_curl.dart';
import 'package:beyond_diary/features/book/paginator.dart';
import 'package:beyond_diary/features/book/reading_settings.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The open book (board screen 12), one page at a time.
///
/// Tap or swipe at the sides to turn a page. A tap in the middle hides and
/// shows the controls. The arrow keys work too.
class ReaderView extends StatefulWidget {
  const ReaderView({
    required this.chapters,
    required this.textOf,
    required this.settings,
    required this.marks,
    required this.onPlace,
    required this.onMark,
    required this.onContents,
    required this.onText,
    required this.onMore,
    required this.onRetry,
    this.place,
    this.pages,
    super.key,
  });

  static const _side = 28.0;
  static const _top = 56.0;
  static const _bottom = 60.0;
  static const _widest = 640.0;

  static Size _inside(double width, double height) =>
      Size(width - 2 * _side, max(height - _top - _bottom, 120));

  /// The room for words on one page, before the book is open.
  static Size pageSize(BuildContext context) {
    final screen = MediaQueryData.fromView(View.of(context));
    final free = screen.padding.deflateSize(screen.size);
    return _inside(min(free.width, _widest), free.height);
  }

  static TextStyle _style(BuildContext context, ReadingSettings settings) =>
      Theme.of(context).textTheme.bodyLarge!.copyWith(
        fontSize: ReadingSettingsController.sizes[settings.size],
        height: 1.6,
        color: settings.color.ink,
      );

  /// Everything that decides where the pages of a chapter end.
  static Object layoutKey(
    BuildContext context,
    ChapterInfo info,
    Size size,
    ReadingSettings settings,
  ) => (
    info.id,
    info.version,
    info.title,
    size,
    settings.size,
    MediaQuery.textScalerOf(context).scale(16),
    Localizations.localeOf(context),
  );

  /// The first letter of every page of a chapter.
  static List<int> startsOf(
    BuildContext context,
    ChapterInfo info,
    String content,
    Size size,
    ReadingSettings settings,
  ) => paginate(
    text: content,
    style: _style(context, settings),
    scaler: MediaQuery.textScalerOf(context),
    direction: Directionality.of(context),
    width: size.width,
    height: size.height,
    firstHeight: size.height - _Opening.height(context, info, size, settings),
  );

  final List<ChapterInfo> chapters;

  /// Called while building, for this chapter and its neighbours.
  final AsyncValue<ChapterText> Function(ChapterInfo chapter) textOf;
  final ReadingSettings settings;
  final List<BookPlace> marks;

  /// Where to open. Null opens at the first page.
  final BookPlace? place;

  /// The pages of every chapter, to number them through the whole book. Null
  /// counts inside the chapter.
  final Map<String, int>? pages;
  final ValueChanged<BookPlace> onPlace;

  /// [end] is the first letter after the page, so any mark on it is found.
  final void Function(BookPlace place, int end) onMark;
  final Future<BookPlace?> Function() onContents;
  final VoidCallback onText;
  final ValueChanged<ChapterInfo> onMore;
  final ValueChanged<ChapterInfo> onRetry;

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

typedef _Spot = ({int chapter, int page});

class _ReaderViewState extends State<ReaderView> {
  static const _side = ReaderView._side;
  static const _top = ReaderView._top;
  static const _bottom = ReaderView._bottom;
  static const _endOfChapter = 1 << 30;

  final _curl = GlobalKey<PageCurlState>();
  final _pages = <Object, List<int>>{};
  late int _chapter;
  late int _offset;
  bool _controls = true;

  @override
  void initState() {
    super.initState();
    _open(widget.place);
  }

  @override
  void didUpdateWidget(ReaderView old) {
    super.didUpdateWidget(old);
    if (old.chapters == widget.chapters || old.chapters.isEmpty) return;
    // Chapters can be added while the book is open. Stay in the same one.
    final id = old.chapters[_chapter].id;
    final index = widget.chapters.indexWhere((chapter) => chapter.id == id);
    _chapter = index >= 0 ? index : min(_chapter, widget.chapters.length - 1);
  }

  void _open(BookPlace? place) {
    final index = widget.chapters.indexWhere(
      (chapter) => chapter.id == place?.chapterId,
    );
    _chapter = max(index, 0);
    _offset = index < 0 ? 0 : place!.offset;
  }

  TextStyle _style(BuildContext context) =>
      ReaderView._style(context, widget.settings);

  /// Null until the chapter has loaded.
  List<int>? _starts(BuildContext context, int chapter, Size size) {
    final info = widget.chapters[chapter];
    final text = widget.textOf(info).value;
    if (text == null) return null;
    final key = ReaderView.layoutKey(context, info, size, widget.settings);
    if (_pages.length > 24) _pages.clear();
    return _pages[key] ??= ReaderView.startsOf(
      context,
      info,
      text.content,
      size,
      widget.settings,
    );
  }

  _Spot? _beside(
    BuildContext context,
    _Spot spot,
    Size size, {
    required bool forward,
  }) {
    final count = _starts(context, spot.chapter, size)?.length ?? 1;
    if (forward) {
      if (spot.page + 1 < count) {
        return (chapter: spot.chapter, page: spot.page + 1);
      }
      return spot.chapter + 1 < widget.chapters.length
          ? (chapter: spot.chapter + 1, page: 0)
          : null;
    }
    if (spot.page > 0) return (chapter: spot.chapter, page: spot.page - 1);
    if (spot.chapter == 0) return null;
    final before = _starts(context, spot.chapter - 1, size);
    return (chapter: spot.chapter - 1, page: (before?.length ?? 1) - 1);
  }

  void _go(BuildContext context, _Spot spot, Size size, {bool atEnd = false}) {
    final starts = _starts(context, spot.chapter, size);
    setState(() {
      _chapter = spot.chapter;
      _offset = starts?[spot.page] ?? (atEnd ? _endOfChapter : 0);
    });
    widget.onPlace((chapterId: widget.chapters[_chapter].id, offset: _offset));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = widget.settings.color;
    final chapter = widget.chapters[_chapter];
    final showControls =
        _controls || MediaQuery.accessibleNavigationOf(context);
    return AnnotatedRegion(
      value: color == PageColor.night
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color.paper,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ReaderView._widest),
              child: LayoutBuilder(
                builder: (context, space) {
                  final size = ReaderView._inside(
                    space.maxWidth,
                    space.maxHeight,
                  );
                  final starts = _starts(context, _chapter, size);
                  final spot = (
                    chapter: _chapter,
                    page: starts == null ? 0 : pageAt(starts, _offset),
                  );
                  final next = _beside(context, spot, size, forward: true);
                  final previous = _beside(context, spot, size, forward: false);
                  final place = (
                    chapterId: chapter.id,
                    offset: starts?[spot.page] ?? 0,
                  );
                  final end = starts == null || spot.page + 1 >= starts.length
                      ? _endOfChapter
                      : starts[spot.page + 1];
                  final marked = widget.marks.any(
                    (mark) =>
                        mark.chapterId == chapter.id &&
                        mark.offset >= place.offset &&
                        mark.offset < end,
                  );
                  void turn({required bool forward}) =>
                      _curl.currentState?.turn(forward: forward);
                  return CallbackShortcuts(
                    bindings: {
                      const SingleActivator(
                        LogicalKeyboardKey.arrowRight,
                      ): () =>
                          turn(forward: true),
                      const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                          turn(forward: false),
                    },
                    child: Focus(
                      autofocus: true,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PageCurl(
                            key: _curl,
                            paper: color.paper,
                            page: _page(context, spot, size),
                            next: next == null
                                ? null
                                : _page(context, next, size),
                            previous: previous == null
                                ? null
                                : _page(context, previous, size),
                            onTurn: (forward) => _go(
                              context,
                              forward ? next! : previous!,
                              size,
                              atEnd: !forward,
                            ),
                            onMiddleTap: () =>
                                setState(() => _controls = !_controls),
                          ),
                          if (marked && !showControls)
                            PositionedDirectional(
                              top: 0,
                              end: _side,
                              child: _Ribbon(color.accent),
                            ),
                          _Controls(
                            visible: showControls,
                            color: color,
                            title: l10n.chapterNumber(chapter.number),
                            place: starts == null
                                ? ''
                                : _number(l10n, spot, starts.length),
                            marked: marked,
                            onMark: starts == null
                                ? null
                                : () => widget.onMark(place, end),
                            onContents: () async {
                              final chosen = await widget.onContents();
                              if (chosen == null || !mounted) return;
                              setState(() => _open(chosen));
                              widget.onPlace(chosen);
                            },
                            onText: widget.onText,
                            onMore: () => widget.onMore(chapter),
                            onNext: next == null
                                ? null
                                : () => turn(forward: true),
                            onPrevious: previous == null
                                ? null
                                : () => turn(forward: false),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _number(AppLocalizations l10n, _Spot spot, int inChapter) {
    final pages = widget.pages;
    final chapters = widget.chapters;
    // A chapter that was just written may not be counted yet.
    if (pages == null ||
        chapters.any((chapter) => !pages.containsKey(chapter.id)) ||
        pages[chapters[spot.chapter].id] != inChapter) {
      return l10n.readerPage(spot.page + 1, inChapter);
    }
    int sum(Iterable<ChapterInfo> some) =>
        some.fold(0, (sum, chapter) => sum + pages[chapter.id]!);
    return l10n.readerPage(
      sum(chapters.take(spot.chapter)) + spot.page + 1,
      sum(chapters),
    );
  }

  Widget _page(BuildContext context, _Spot spot, Size size) {
    final info = widget.chapters[spot.chapter];
    final color = widget.settings.color;
    final starts = _starts(context, spot.chapter, size);
    final loaded = widget.textOf(info);
    final Widget content;
    if (starts == null) {
      content = Center(
        child: loaded.hasError
            ? AppStatusView.error(
                title: AppLocalizations.of(context).chapterLoadError,
                body: AppLocalizations.of(context).errorOffline,
                onRetry: () async => widget.onRetry(info),
              )
            : CircularProgressIndicator(color: color.accent),
      );
    } else {
      final page = min(spot.page, starts.length - 1);
      final text = loaded.value!;
      final end = page + 1 < starts.length
          ? starts[page + 1]
          : text.content.length;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page == 0) _Opening(info, text, size, widget.settings),
          Expanded(
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: SizedBox(
                  width: size.width,
                  child: Text(
                    text.content.substring(starts[page], end).trimRight(),
                    style: _style(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.paper,
        // The page bends into the spine.
        gradient: LinearGradient(
          colors: [
            Color.lerp(color.paper, AppColors.pageShade, 0.09)!,
            color.paper,
            color.paper,
          ],
          stops: const [0, 0.05, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_side, _top, _side, _bottom),
        child: content,
      ),
    );
  }
}

/// The start of a chapter: its number, title, month and a picture.
class _Opening extends StatelessWidget {
  const _Opening(this.info, this.text, this.size, this.settings);

  final ChapterInfo info;
  final ChapterText text;
  final Size size;
  final ReadingSettings settings;

  static const _gap = AppSpacing.xl;

  static double _picture(Size size) =>
      size.height < 420 ? 0 : min(size.height * 0.3, 220);

  static List<TextSpan> _lines(
    BuildContext context,
    ChapterInfo info,
    ReadingSettings settings,
  ) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final l10n = AppLocalizations.of(context);
    final month = DateFormat.yMMMM(locale).format(info.month);
    return [
      TextSpan(
        text: '${l10n.chapterNumber(info.number)}\n',
        style: text.titleSmall?.copyWith(color: settings.color.accent),
      ),
      TextSpan(
        text: info.title,
        style: text.headlineSmall?.copyWith(color: settings.color.ink),
      ),
      // Without AI help the title is already the month.
      if (info.title != month)
        TextSpan(
          text: '\n$month',
          style: text.titleSmall?.copyWith(color: settings.color.accent),
        ),
    ];
  }

  static double height(
    BuildContext context,
    ChapterInfo info,
    Size size,
    ReadingSettings settings,
  ) {
    final painter = TextPainter(
      text: TextSpan(children: _lines(context, info, settings)),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: size.width);
    final height = painter.height;
    painter.dispose();
    // Rounded up, so a fraction of a pixel never pushes out the last line.
    return (height + _picture(size) + 2 * _gap).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final picture = _picture(size);
    final reading = UserAvatar(
      action: AvatarAction.read,
      seated: true,
      still: true,
      height: picture,
    );
    return SizedBox(
      height: min(height(context, info, size, settings), size.height),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text.rich(
                TextSpan(children: _lines(context, info, settings)),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: _gap),
            if (picture > 0)
              SizedBox(
                height: picture,
                child: text.photos.isEmpty
                    ? reading
                    : ClipRRect(
                        borderRadius: AppRadii.large,
                        child: Image.network(
                          text.photos.first,
                          fit: BoxFit.cover,
                          semanticLabel: AppLocalizations.of(context)
                              .photoLabel(1),
                          errorBuilder: (_, _, _) => reading,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: Icon(AppIcons.bookmarkSelected, color: color, size: 34),
    ),
  );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.visible,
    required this.color,
    required this.title,
    required this.place,
    required this.marked,
    required this.onMark,
    required this.onContents,
    required this.onText,
    required this.onMore,
    required this.onNext,
    required this.onPrevious,
  });

  final bool visible;
  final PageColor color;
  final String title;
  final String place;
  final bool marked;
  final VoidCallback? onMark;
  final VoidCallback onContents;
  final VoidCallback onText;
  final VoidCallback onMore;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    Widget button(IconData icon, String label, VoidCallback? onPressed) =>
        IconButton(
          icon: Icon(icon),
          tooltip: label,
          color: color.ink,
          disabledColor: color.ink.withValues(alpha: 0.3),
          onPressed: onPressed,
          constraints: const BoxConstraints(
            minWidth: AppSizes.touchTarget,
            minHeight: AppSizes.touchTarget,
          ),
        );
    Widget fade(Widget child) => IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: AppMotion.quick(context),
          child: child,
        ),
      ),
    );
    return Column(
      children: [
        fade(
          Row(
            children: [
              button(
                AppIcons.back,
                MaterialLocalizations.of(context).backButtonTooltip,
                () => leave(context, AppRoutes.book),
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(color: color.ink),
                ),
              ),
              button(AppIcons.contents, l10n.readerContents, onContents),
              button(AppIcons.textSize, l10n.readerText, onText),
              Semantics(
                toggled: marked,
                child: button(
                  marked ? AppIcons.bookmarkSelected : AppIcons.bookmark,
                  marked ? l10n.actionUnbookmark : l10n.actionBookmark,
                  onMark,
                ),
              ),
              button(AppIcons.more, l10n.readerMore, onMore),
            ],
          ),
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            fade(button(AppIcons.back, l10n.readerPrevious, onPrevious)),
            Text(
              place,
              style: text.labelMedium?.copyWith(
                color: color.ink.withValues(alpha: 0.75),
              ),
            ),
            fade(button(AppIcons.forward, l10n.readerNext, onNext)),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
      ],
    );
  }
}
