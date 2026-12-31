import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_select.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Board screen 4. Drawn only; connected in Sprint 6.
class DailyPromptView extends StatelessWidget {
  const DailyPromptView({
    required this.prompts,
    required this.onPrompt,
    required this.onStart,
    super.key,
  });

  final List<String> prompts;
  final ValueChanged<String> onPrompt;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      actions: const [],
      action: AppButton(
        label: l10n.promptStart,
        onPressed: () {
          onStart();
          return null;
        },
      ),
      children: [
        _Heading(l10n.promptTitle, l10n.promptBody),
        const SizedBox(height: AppSpacing.lg),
        const AppArtwork(AppArt.openBook, height: 200),
        const SizedBox(height: AppSpacing.lg),
        for (final prompt in prompts) ...[
          AppCard(
            onTap: () => onPrompt(prompt),
            child: Text(prompt, style: context.text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// Board screen 5. Drawn only; connected in Sprint 6.
class RecordingView extends StatelessWidget {
  const RecordingView({
    required this.elapsed,
    required this.levels,
    required this.onStop,
    super.key,
  });

  final Duration elapsed;

  /// Loudness from 0 to 1, oldest first.
  final List<double> levels;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    Widget wave(Iterable<double> values) => Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final value in values)
            Container(
              width: 3,
              height: 6 + 42 * value.clamp(0, 1).toDouble(),
              decoration: BoxDecoration(
                color: c.brandText,
                borderRadius: AppRadii.pill,
              ),
            ),
        ],
      ),
    );
    final half = levels.length ~/ 2;
    String two(int number) => number.toString().padLeft(2, '0');
    return AppPage(
      actions: const [],
      children: [
        _Heading(l10n.recordingTitle, l10n.recordingBody),
        const SizedBox(height: AppSpacing.xxl),
        ExcludeSemantics(
          child: Row(
            children: [
              wave(levels.take(half)),
              Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.levelSurface,
                ),
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.surface,
                    border: Border.all(color: c.brandText, width: 6),
                  ),
                  child: Icon(
                    AppIcons.microphone,
                    size: 56,
                    color: c.brandText,
                  ),
                ),
              ),
              wave(levels.skip(half)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          '${two(elapsed.inMinutes)}:${two(elapsed.inSeconds % 60)}',
          style: context.text.headlineSmall?.copyWith(color: c.brandText),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.recordingStopHint,
          style: context.text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: IconButton.filled(
            onPressed: onStop,
            tooltip: l10n.recordingStop,
            iconSize: 32,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(68),
              backgroundColor: c.brand,
              foregroundColor: c.onBrand,
            ),
            icon: const Icon(AppIcons.stop),
          ),
        ),
      ],
    );
  }
}

/// Board screen 6. Drawn only; connected in Sprint 7.
class EntryPreviewView extends StatelessWidget {
  const EntryPreviewView({
    required this.text,
    required this.mood,
    required this.category,
    required this.categories,
    required this.bookmarked,
    required this.onMood,
    required this.onCategory,
    required this.onBookmark,
    required this.onSave,
    super.key,
  });

  final String text;
  final Mood mood;
  final String category;
  final List<String> categories;
  final bool bookmarked;
  final ValueChanged<Mood> onMood;
  final ValueChanged<String> onCategory;
  final ValueChanged<bool> onBookmark;
  final Future<void>? Function() onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget choice(String label, Widget select) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: context.text.titleMedium),
          ),
          Expanded(flex: 3, child: select),
        ],
      ),
    );
    return AppPage(
      actions: const [],
      action: AppButton(label: l10n.previewSave, onPressed: onSave),
      children: [
        _Heading(l10n.previewTitle, l10n.previewBody),
        const SizedBox(height: AppSpacing.lg),
        AppCard(child: Text(text, style: context.text.bodyLarge)),
        choice(
          l10n.previewMood,
          AppSelect(
            label: l10n.previewMood,
            options: {for (final m in Mood.values) m: m.label(l10n)},
            selected: mood,
            onSelected: onMood,
          ),
        ),
        choice(
          l10n.previewCategory,
          AppSelect(
            label: l10n.previewCategory,
            options: {for (final name in categories) name: name},
            selected: category,
            onSelected: onCategory,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.previewBookmark, style: context.text.titleMedium),
          value: bookmarked,
          onChanged: onBookmark,
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: context.text.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        body,
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.textSecondary,
        ),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
