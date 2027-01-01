import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef FoundEntry = ({
  String id,
  DateTime date,
  String snippet,
  Feeling? feeling,
  Category? category,
});
typedef SearchResults = ({bool wordsOnly, List<FoundEntry> entries});

final searchProvider = FutureProvider.autoDispose.family<SearchResults, String>(
  (ref, query) async {
    ref.watch(diaryChangesProvider);
    final json = await ref.watch(apiClientProvider).post('search', {
      'query': query,
      'limit': 30,
    });
    return (
      wordsOnly: json['mode'] != 'semantic',
      entries: [
        for (final item
            in (json['results'] as List<dynamic>).cast<Map<String, dynamic>>())
          (
            id: item['entryId'] as String,
            date: DateTime.parse(item['entryDate'] as String),
            snippet: item['snippet'] as String,
            feeling: Feeling.from(item['mood']),
            category: Category.from(item['category']),
          ),
      ],
    );
  },
);

/// Finds entries by meaning, such as "times I felt proud".
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _text = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search([String? example]) {
    if (example != null) _text.text = example;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _query = _text.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.actionSearch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.searchField,
                controller: _text,
                autofocus: true,
                icon: AppIcons.search,
                textInputAction: TextInputAction.search,
                inputFormatters: [LengthLimitingTextInputFormatter(300)],
                onSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: AppIcons.forward,
              label: l10n.searchGo,
              onPressed: _search,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_query.isEmpty)
          ..._examples(l10n)
        else
          AsyncView(
            value: ref.watch(searchProvider(_query)),
            errorTitle: l10n.searchError,
            onRetry: () => ref.refresh(searchProvider(_query).future),
            builder: _results,
          ),
      ],
    );
  }

  List<Widget> _examples(AppLocalizations l10n) => [
    Text(l10n.searchHint, style: context.text.bodyLarge),
    const SizedBox(height: AppSpacing.md),
    Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final example in [
          l10n.searchExampleProud,
          l10n.searchExampleFamily,
          l10n.searchExampleLearned,
        ])
          ActionChip(label: Text(example), onPressed: () => _search(example)),
      ],
    ),
  ];

  Widget _results(BuildContext context, SearchResults found) {
    final l10n = AppLocalizations.of(context);
    if (found.entries.isEmpty) {
      return AppStatusView.empty(
        picture: const UserAvatar(action: AvatarAction.think),
        title: l10n.searchNothing,
        body: l10n.searchNothingBody,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.searchFound(found.entries.length),
            style: context.text.titleMedium,
          ),
        ),
        if (found.wordsOnly)
          Text(
            l10n.searchWordsOnly,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        for (final entry in found.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: EntryCard(
              date: entry.date,
              title: entry.snippet,
              category: entry.category?.label(l10n),
              mood: entry.feeling?.mood,
              onTap: () => context.push(AppRoutes.entry(entry.id)),
            ),
          ),
      ],
    );
  }
}
