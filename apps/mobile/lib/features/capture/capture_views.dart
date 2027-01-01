import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_select.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/capture/mic_buddy.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/insights/living_robot.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

String clock(Duration length) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(length.inMinutes)}:${two(length.inSeconds % 60)}';
}

/// Board screen 4.
class DailyPromptView extends StatelessWidget {
  const DailyPromptView({
    required this.prompts,
    required this.onPrompt,
    required this.onStart,
    this.draft,
    super.key,
  });

  final List<String> prompts;
  final ValueChanged<int> onPrompt;
  final VoidCallback onStart;

  /// Shown first when something was not saved yet.
  final Widget? draft;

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
        if (draft != null) ...[draft!, const SizedBox(height: AppSpacing.lg)],
        const UserAvatar(action: AvatarAction.think, height: 210),
        const SizedBox(height: AppSpacing.lg),
        for (final (i, prompt) in prompts.indexed)
          AppEntrance(
            order: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: () => onPrompt(i),
                child: Text(prompt, style: context.text.titleSmall),
              ),
            ),
          ),
      ],
    );
  }
}

/// Board screen 5. Cartoon shows the microphone of board 1; the other themes
/// the ring of board 2.
class RecordingView extends StatelessWidget {
  const RecordingView({
    required this.elapsed,
    required this.levels,
    required this.onStop,
    required this.onPause,
    this.onResume,
    super.key,
  });

  final Duration elapsed;

  /// Loudness from 0 to 1, oldest first.
  final List<double> levels;
  final VoidCallback onStop;
  final VoidCallback onPause;

  /// Set while paused.
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final cartoon = !c.nightAccents;
    final paused = onResume != null;
    final accent = cartoon ? MicColors.wave : c.brandText;

    // The newest sound is beside the microphone and moves outwards.
    Widget wave(List<double> values) => Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final value in values)
            AnimatedContainer(
              duration: AppMotion.quick(context),
              width: 3,
              height: 6 + (paused ? 0 : 54 * value.clamp(0, 1).toDouble()),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: AppRadii.pill,
              ),
            ),
        ],
      ),
    );
    final near = levels.reversed.take(8).toList();

    return AppPage(
      actions: const [],
      children: [
        _Heading(
          paused ? l10n.recordingPaused : l10n.recordingTitle,
          paused ? l10n.recordingPausedBody : l10n.recordingBody,
        ),
        const SizedBox(height: AppSpacing.xl),
        ExcludeSemantics(
          child: Row(
            children: [
              wave(near.reversed.toList()),
              SizedBox(
                height: 220,
                child: cartoon
                    ? MicBuddy(
                        level: levels.isEmpty ? 0 : levels.last,
                        asleep: paused,
                      )
                    : const Center(child: _RingMicrophone()),
              ),
              wave(near),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          clock(elapsed),
          style: context.text.headlineSmall?.copyWith(
            color: cartoon ? MicColors.button : c.brandText,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (paused) ...[
          AppButton(
            label: l10n.recordingContinue,
            icon: AppIcons.recording,
            onPressed: () {
              onResume!();
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.recordingFinish,
            style: AppButtonStyle.secondary,
            onPressed: () {
              onStop();
              return null;
            },
          ),
        ] else ...[
          Text(
            cartoon ? l10n.recordingStopMic : l10n.recordingStopHint,
            style: context.text.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cartoon ? MicColors.buttonRing : c.levelSurface,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: IconButton.filled(
                  onPressed: onStop,
                  tooltip: l10n.recordingStop,
                  iconSize: 34,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(72),
                    backgroundColor: cartoon ? MicColors.button : c.brand,
                    foregroundColor: c.onBrand,
                  ),
                  icon: Icon(cartoon ? AppIcons.recording : AppIcons.stop),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: AppButton(
              label: l10n.entryPause,
              style: AppButtonStyle.text,
              onPressed: () {
                onPause();
                return null;
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _RingMicrophone extends StatelessWidget {
  const _RingMicrophone();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.levelSurface),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surface,
          border: Border.all(color: c.brandText, width: 6),
        ),
        child: Icon(AppIcons.microphone, size: 56, color: c.brandText),
      ),
    );
  }
}

/// Shown while the server listens and reads. Says what is happening, because
/// this can take a while.
class ThinkingView extends StatelessWidget {
  const ThinkingView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      actions: const [],
      children: [
        const SizedBox(height: AppSpacing.xxl),
        const LivingRobot(mood: RobotMood.thinking),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          liveRegion: true,
          child: _Heading(l10n.thinkingTitle, message),
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: SizedBox(
            width: 160,
            child: LinearProgressIndicator(
              borderRadius: AppRadii.pill,
              minHeight: 6,
              color: context.colors.brandText,
              backgroundColor: context.colors.surfaceMuted,
              semanticsLabel: l10n.stateLoading,
            ),
          ),
        ),
      ],
    );
  }
}

/// Mood and category, used before saving and when editing.
class EntryChoices extends StatelessWidget {
  const EntryChoices({
    required this.feeling,
    required this.category,
    required this.onFeeling,
    required this.onCategory,
    super.key,
  });

  final Feeling? feeling;
  final Category? category;
  final ValueChanged<Feeling> onFeeling;
  final ValueChanged<Category> onCategory;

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
    return Column(
      children: [
        choice(
          l10n.previewMood,
          AppSelect<Feeling?>(
            label: l10n.previewMood,
            placeholder: l10n.choose,
            options: {for (final f in Feeling.values) f: f.label(l10n)},
            selected: feeling,
            onSelected: (value) => onFeeling(value!),
          ),
        ),
        choice(
          l10n.previewCategory,
          AppSelect<Category?>(
            label: l10n.previewCategory,
            placeholder: l10n.choose,
            options: {for (final c in Category.values) c: c.label(l10n)},
            selected: category,
            onSelected: (value) => onCategory(value!),
          ),
        ),
      ],
    );
  }
}

/// The user's own words, folded away until asked for.
class OriginalWords extends StatelessWidget {
  const OriginalWords(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadii.large,
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      title: Text(
        AppLocalizations.of(context).previewOriginal,
        style: context.text.titleSmall,
      ),
      shape: const Border(),
      iconColor: context.colors.textSecondary,
      collapsedIconColor: context.colors.textSecondary,
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [SelectableText(text, style: context.text.bodyMedium)],
    ),
  );
}

/// Board screen 6.
class EntryPreviewView extends StatelessWidget {
  const EntryPreviewView({
    required this.text,
    required this.original,
    required this.fallback,
    required this.feeling,
    required this.category,
    required this.bookmarked,
    required this.onFeeling,
    required this.onCategory,
    required this.onBookmark,
    required this.onSave,
    required this.onDiscard,
    this.milestone,
    this.isMilestone = false,
    this.onMilestone,
    this.photos,
    this.error,
    super.key,
  });

  final TextEditingController text;
  final String original;

  /// The AI could not help.
  final bool fallback;
  final Feeling? feeling;
  final Category? category;
  final bool bookmarked;
  final ValueChanged<Feeling> onFeeling;
  final ValueChanged<Category> onCategory;
  final ValueChanged<bool> onBookmark;
  final Future<void>? Function() onSave;
  final VoidCallback onDiscard;

  /// The big moment that was found, or null.
  final String? milestone;
  final bool isMilestone;
  final ValueChanged<bool>? onMilestone;
  final Widget? photos;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget toggle(
      String title,
      bool value,
      ValueChanged<bool>? onChanged, [
      String? detail,
    ]) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: context.text.titleMedium),
      subtitle: detail == null
          ? null
          : Text(detail, style: context.text.bodyMedium),
      value: value,
      onChanged: onChanged,
    );
    return AppPage(
      actions: [
        AppIconButton(
          icon: AppIcons.delete,
          label: l10n.previewDiscard,
          onPressed: onDiscard,
        ),
      ],
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null) ...[
            AppErrorNotice(error!),
            const SizedBox(height: AppSpacing.md),
          ],
          AppButton(label: l10n.previewSave, onPressed: onSave),
        ],
      ),
      children: [
        _Heading(l10n.previewTitle, l10n.previewBody),
        const SizedBox(height: AppSpacing.lg),
        if (fallback) ...[
          _Notice(l10n.previewFallback),
          const SizedBox(height: AppSpacing.md),
        ],
        AppTextField(
          label: l10n.previewText,
          controller: text,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(20000)],
        ),
        if (!fallback) ...[
          const SizedBox(height: AppSpacing.md),
          OriginalWords(original),
        ],
        EntryChoices(
          feeling: feeling,
          category: category,
          onFeeling: onFeeling,
          onCategory: onCategory,
        ),
        const SizedBox(height: AppSpacing.sm),
        toggle(l10n.previewBookmark, bookmarked, onBookmark),
        if (milestone != null)
          toggle(l10n.previewMilestone, isMilestone, onMilestone, milestone),
        if (photos != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.previewPhotos, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          photos!,
        ],
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.warningSurface,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        Icon(AppIcons.about, color: context.colors.warning),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(message, style: context.text.bodyMedium)),
      ],
    ),
  );
}

/// Photos chosen for an entry, and a place to add one.
class PhotoStripView extends StatelessWidget {
  const PhotoStripView({
    required this.photos,
    required this.onRemove,
    this.onAdd,
    super.key,
  });

  final List<({Uint8List bytes, bool ready})> photos;
  final ValueChanged<int> onRemove;

  /// Null when no more fit.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final (i, photo) in photos.indexed)
          Semantics(
            label: l10n.photoLabel(i + 1),
            child: SizedBox.square(
              dimension: 96,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: AppRadii.medium,
                    child: Image.memory(
                      photo.bytes,
                      fit: BoxFit.cover,
                      cacheWidth: 288,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: c.surfaceMuted),
                    ),
                  ),
                  if (!photo.ready)
                    Center(
                      child: CircularProgressIndicator(
                        color: c.brandText,
                        semanticsLabel: l10n.stateLoading,
                      ),
                    ),
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: IconButton(
                      onPressed: () => onRemove(i),
                      tooltip: l10n.photoRemove,
                      icon: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.surface,
                        ),
                        child: Icon(
                          AppIcons.close,
                          size: AppSizes.iconSmall,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (onAdd != null)
          Tooltip(
            message: l10n.photoAdd,
            child: Semantics(
              button: true,
              child: Material(
                color: c.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.medium,
                  side: BorderSide(color: c.controlBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onAdd,
                  child: SizedBox.square(
                    dimension: 96,
                    child: Icon(AppIcons.addPhoto, color: c.brandText),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The reward after saving: what the entry earned, and nothing it did not.
class EntrySavedView extends StatelessWidget {
  const EntrySavedView({
    required this.onView,
    required this.onDone,
    this.xp,
    this.streak = 0,
    this.streakGrew = false,
    this.newLevel,
    this.badges = const [],
    super.key,
  });

  /// Null when only the answer to an earlier save was lost.
  final int? xp;
  final int streak;
  final bool streakGrew;
  final int? newLevel;
  final List<String> badges;
  final VoidCallback? onView;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final news = [
      if (streakGrew) (AppIcons.streak, l10n.streakDays(streak), c.streak),
      if (newLevel case final level?)
        (AppIcons.starSelected, l10n.savedLevel(level), c.highlight),
      for (final badge in badges)
        (AppIcons.achievement, l10n.savedBadge(badge), c.brandText),
    ];
    return Stack(
      children: [
        AppPage(
          action: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: l10n.actionDone,
                onPressed: () {
                  onDone();
                  return null;
                },
              ),
              if (onView != null)
                AppButton(
                  label: l10n.savedView,
                  style: AppButtonStyle.text,
                  onPressed: () {
                    onView!();
                    return null;
                  },
                ),
            ],
          ),
          children: [
            const SizedBox(height: AppSpacing.xxl),
            const _PopIn(
              child: UserAvatar(
                action: AvatarAction.cheer,
                feeling: Feeling.excited,
                height: 240,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              liveRegion: true,
              child: _Heading(l10n.savedTitle, l10n.savedBody),
            ),
            if (xp case final earned?) ...[
              const SizedBox(height: AppSpacing.md),
              TweenAnimationBuilder(
                tween: IntTween(begin: 0, end: earned),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (_, value, _) => Text(
                  l10n.savedXp(value),
                  semanticsLabel: l10n.savedXp(earned),
                  style: context.text.headlineMedium?.copyWith(
                    color: c.brandText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            for (final (i, (icon, label, color)) in news.indexed)
              AppEntrance(
                order: i + 3,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppCard(
                    color: c.warningSurface,
                    child: Row(
                      children: [
                        Icon(icon, color: color, size: 32),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(label, style: context.text.titleMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Positioned.fill(child: Confetti()),
      ],
    );
  }
}

class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.6,
      end: 1.0,
    ),
    duration: const Duration(milliseconds: 700),
    curve: Curves.elasticOut,
    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    child: child,
  );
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
