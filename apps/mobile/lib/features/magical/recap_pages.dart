import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/core/design/components/night_scope.dart';
import 'package:beyond_diary/core/device/speaker.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/magical/magical.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Loading, failing and having nothing to show, shared by both.
class _Recap extends ConsumerWidget {
  const _Recap({required this.title, required this.builder});

  final String title;
  final Widget Function(List<Scene> scenes) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scenes = ref.watch(recapProvider);
    if (scenes.value case final list? when list.isNotEmpty) {
      return builder(list);
    }
    return AppPage(
      title: title,
      children: [
        AsyncView(
          value: scenes,
          errorTitle: l10n.recapLoadError,
          onRetry: () => ref.refresh(recapProvider.future),
          builder: (_, _) => AppStatusView.empty(
            picture: const UserAvatar(action: AvatarAction.think),
            title: l10n.recapEmpty,
            body: l10n.recapEmptyBody,
          ),
        ),
      ],
    );
  }
}

class MoviePage extends StatelessWidget {
  const MoviePage({super.key});

  @override
  Widget build(BuildContext context) => _Recap(
    title: AppLocalizations.of(context).movieTitle,
    builder: (scenes) => NightScope(always: true, child: MovieView(scenes)),
  );
}

/// The life movie: one scene after another. Tap the sides to move and the
/// middle to pause. With reduced motion it waits for a tap.
class MovieView extends StatefulWidget {
  const MovieView(this.scenes, {super.key});

  final List<Scene> scenes;

  @override
  State<MovieView> createState() => _MovieViewState();
}

class _MovieViewState extends State<MovieView>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this);
  int _index = 0;
  bool _paused = false;
  bool _still = false;

  bool get _ended => _index == widget.scenes.length;

  @override
  void initState() {
    super.initState();
    _clock.addStatusListener((status) {
      if (status == AnimationStatus.completed) _go(_index + 1);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (still == _still && _clock.duration != null) return;
    _still = still;
    _play();
  }

  @override
  void didUpdateWidget(MovieView old) {
    super.didUpdateWidget(old);
    if (_index > widget.scenes.length) _index = widget.scenes.length;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _play() {
    if (_ended || _still) {
      _clock
        ..stop()
        ..duration = Duration.zero;
      return;
    }
    // Long enough to read the words calmly.
    final letters = widget.scenes[_index].text.length;
    _clock
      ..duration = Duration(milliseconds: 3000 + letters * 45)
      ..forward(from: 0);
    if (_paused) _clock.stop();
  }

  void _go(int index) {
    if (index < 0 || index > widget.scenes.length) return;
    setState(() => _index = index);
    _play();
  }

  void _pause() {
    setState(() => _paused = !_paused);
    if (_ended || _still) return;
    _paused ? _clock.stop() : _clock.forward();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  AppIconButton(
                    icon: AppIcons.close,
                    label: l10n.actionClose,
                    onPressed: () => leave(context, AppRoutes.home),
                  ),
                  Expanded(
                    child: ExcludeSemantics(
                      child: AnimatedBuilder(
                        animation: _clock,
                        builder: (_, _) => LinearProgressIndicator(
                          value:
                              (_index + (_still || _ended ? 0 : _clock.value)) /
                              widget.scenes.length,
                          color: c.highlight,
                          backgroundColor: c.border,
                          minHeight: 4,
                          borderRadius: AppRadii.pill,
                        ),
                      ),
                    ),
                  ),
                  if (_still || _ended)
                    const SizedBox(width: AppSizes.touchTarget)
                  else
                    AppIconButton(
                      icon: _paused ? AppIcons.play : AppIcons.pause,
                      label: _paused ? l10n.entryPlay : l10n.entryPause,
                      onPressed: _pause,
                    ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, space) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: (tap) {
                    final part = tap.localPosition.dx / space.maxWidth;
                    if (part < 0.3) {
                      _go(_index - 1);
                    } else if (part > 0.7) {
                      _go(_index + 1);
                    } else if (!_ended) {
                      _still ? _go(_index + 1) : _pause();
                    }
                  },
                  child: AnimatedSwitcher(
                    duration: _still
                        ? Duration.zero
                        : const Duration(milliseconds: 600),
                    child: _ended
                        ? _End(onAgain: () => _go(0))
                        : _SceneView(
                            widget.scenes[_index],
                            _still ? null : _clock,
                            key: ValueKey(_index),
                          ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppIconButton(
                  icon: AppIcons.back,
                  label: l10n.moviePrevious,
                  onPressed: _index == 0 ? null : () => _go(_index - 1),
                ),
                AppIconButton(
                  icon: AppIcons.forward,
                  label: l10n.movieNext,
                  onPressed: _ended ? null : () => _go(_index + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SceneView extends StatelessWidget {
  const _SceneView(this.scene, this.clock, {super.key});

  final Scene scene;

  /// Slowly moves the picture closer. Null keeps it still.
  final Animation<double>? clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final person = UserAvatar(
      standsOnEdge: true,
      action: actionOf(scene.feeling),
      feeling: scene.feeling,
    );
    final stage = DecoratedBox(
      decoration: BoxDecoration(gradient: context.colors.brandGradient),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: person,
      ),
    );
    Widget picture = scene.photoUrl == null
        ? stage
        : Image.network(
            scene.photoUrl!,
            fit: BoxFit.cover,
            width: double.infinity,
            semanticLabel: l10n.photoLabel(1),
            errorBuilder: (_, _, _) => stage,
          );
    if (clock case final clock?) {
      picture = ScaleTransition(
        scale: Tween<double>(begin: 1, end: 1.14).animate(clock),
        child: picture,
      );
    }
    if (scene.photoUrl != null) {
      // The author stands in front of every memory.
      picture = Stack(
        fit: StackFit.expand,
        children: [
          picture,
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: FractionallySizedBox(heightFactor: 0.56, child: person),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, space) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
              minHeight: (space.maxHeight - 2 * AppSpacing.page).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: AppRadii.large,
                    child: SizedBox(
                      height: space.maxHeight * 0.45,
                      width: double.infinity,
                      child: picture,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    DateFormat.yMMMMd(locale).format(scene.date),
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.highlight,
                    ),
                  ),
                  if (scene.title case final title?)
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: context.text.headlineSmall,
                    ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    scene.text,
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _End extends StatelessWidget {
  const _End({required this.onAgain});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const Confetti(),
        Center(
          child: SingleChildScrollView(
            child: AppStatusView.empty(
              picture: const UserAvatar(
                action: AvatarAction.cheer,
                feeling: Feeling.excited,
              ),
              title: l10n.movieEnd,
              body: l10n.movieEndBody,
              actionLabel: l10n.movieAgain,
              onAction: () {
                onAgain();
                return null;
              },
            ),
          ),
        ),
      ],
    );
  }
}

class PodcastPage extends ConsumerWidget {
  const PodcastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Recap(
    title: AppLocalizations.of(context).podcastTitle,
    builder: PodcastView.new,
  );
}

/// The podcast: the phone reads the same moments aloud.
class PodcastView extends ConsumerStatefulWidget {
  const PodcastView(this.scenes, {super.key});

  final List<Scene> scenes;

  @override
  ConsumerState<PodcastView> createState() => _PodcastViewState();
}

class _PodcastViewState extends ConsumerState<PodcastView>
    with WidgetsBindingObserver {
  int _index = 0;
  bool _playing = false;
  bool _failed = false;

  /// Grows with every start and stop, so an older run knows it is over.
  int _run = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _run++;
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _playing) _stop();
  }

  void _stop() {
    _run++;
    unawaited(ref.read(speakerProvider).stop());
    setState(() => _playing = false);
  }

  Future<void> _play(int from) async {
    final run = ++_run;
    final speaker = ref.read(speakerProvider);
    // The story is told with a voice that fits the user's own character.
    final voice = ref.read(userAvatarProvider)[AvatarPart.body] == 'male'
        ? SpeakerVoice.male
        : SpeakerVoice.female;
    final language = Localizations.localeOf(context).languageCode;
    final locale = Localizations.localeOf(context).toLanguageTag();
    setState(() {
      _playing = true;
      _failed = false;
    });
    for (var index = from; index < widget.scenes.length; index++) {
      setState(() => _index = index);
      final scene = widget.scenes[index];
      final said = await speaker.say(
        [
          DateFormat.yMMMMd(locale).format(scene.date),
          ?scene.title,
          scene.text,
        ].join('. '),
        language == 'en' ? 'en-US' : language,
        voice,
      );
      if (!mounted || run != _run) return;
      if (!said) {
        setState(() {
          _playing = false;
          _failed = true;
        });
        return;
      }
    }
    setState(() {
      _playing = false;
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the voice while the page is open and stops it afterwards.
    ref.watch(speakerProvider);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final c = context.colors;
    return AppPage(
      title: l10n.podcastTitle,
      children: [
        UserAvatar(
          action: AvatarAction.speak,
          talking: _playing,
          feeling: _playing ? widget.scenes[_index].feeling : null,
          height: 220,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.podcastBody,
          textAlign: TextAlign.center,
          style: context.text.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: _playing ? l10n.entryPause : l10n.entryPlay,
          icon: _playing ? AppIcons.pause : AppIcons.play,
          onPressed: () {
            _playing ? _stop() : unawaited(_play(_index));
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_failed) ...[
          AppErrorNotice(l10n.podcastNoVoice),
          const SizedBox(height: AppSpacing.lg),
        ],
        for (final (index, scene) in widget.scenes.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Semantics(
              selected: _playing && index == _index,
              child: AppCard(
                color: _playing && index == _index ? c.levelSurface : null,
                onTap: () => _play(index),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMMd(locale).format(scene.date),
                      style: context.text.titleSmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    if (scene.title case final title?)
                      Text(title, style: context.text.titleMedium),
                    Text(scene.text, style: context.text.bodyLarge),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
