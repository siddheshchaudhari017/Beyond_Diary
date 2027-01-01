import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/book/reader.dart';
import 'package:beyond_diary/features/book/reading_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every chapter with its words, in one request. Loads again when a chapter
/// was written, changed or removed.
final _wordsProvider = FutureProvider.autoDispose<List<(ChapterInfo, String)>>((
  ref,
) async {
  await ref.watch(chaptersProvider.future);
  final json = await ref
      .watch(apiClientProvider)
      .get('biography/chapters?content=true');
  return [
    for (final item in json['items'] as List<dynamic>)
      (
        ChapterInfo.fromJson(item as Map<String, dynamic>),
        item['content'] as String,
      ),
  ];
});

/// Counts of chapters that did not change are kept. Only numbers, no words.
final _countedProvider = Provider<Map<Object, int>>((_) => {});

/// Counts the pages exactly as the reader shows them on this screen with this
/// text size, so the number in the Book tab and the last page of the book are
/// always the same.
class PageCount extends ConsumerStatefulWidget {
  const PageCount({required this.builder, super.key});

  /// Pages by chapter. Null while counting. [failed] when the words could not
  /// be loaded.
  final Widget Function(
    BuildContext context,
    Map<String, int>? pages, {
    required bool failed,
  })
  builder;

  @override
  ConsumerState<PageCount> createState() => _PageCountState();
}

class _PageCountState extends ConsumerState<PageCount> {
  Map<String, int>? _pages;
  Object? _of;

  Future<void> _count(
    List<(ChapterInfo, String)> words,
    Size size,
    ReadingSettings settings,
  ) async {
    final counted = ref.read(_countedProvider);
    final run = _of;
    final pages = <String, int>{};
    for (final (chapter, text) in words) {
      if (!mounted || run != _of) return;
      final key = ReaderView.layoutKey(context, chapter, size, settings);
      var count = counted[key];
      if (count == null) {
        count = ReaderView.startsOf(
          context,
          chapter,
          text,
          size,
          settings,
        ).length;
        counted[key] = count;
        // A long book must not stop the animations.
        await Future<void>.delayed(Duration.zero);
      }
      pages[chapter.id] = count;
    }
    if (mounted && run == _of) setState(() => _pages = pages);
  }

  @override
  Widget build(BuildContext context) {
    final words = ref.watch(_wordsProvider);
    final settings = ref.watch(readingSettingsProvider);
    final size = ReaderView.pageSize(context);
    if (words.value case final list?) {
      final of = (
        list,
        size,
        settings.size,
        MediaQuery.textScalerOf(context).scale(16),
        Localizations.localeOf(context),
      );
      if (of != _of) {
        _of = of;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _of == of) _count(list, size, settings);
        });
      }
    }
    return widget.builder(context, _pages, failed: words.hasError);
  }
}
