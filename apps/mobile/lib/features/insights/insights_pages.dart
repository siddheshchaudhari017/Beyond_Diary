import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/insights/insights.dart';
import 'package:beyond_diary/features/insights/insights_views.dart';
import 'package:beyond_diary/features/insights/living_robot.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  Period _period = Period.thisMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = insightsProvider(_period);
    final loaded = ref.watch(provider);
    final data = loaded.value;
    int share(int part) =>
        data!.days == 0 ? 0 : (100 * part / data.days).round().clamp(0, 100);
    final filled = data != null && data.entries > 0;
    return InsightsView(
      periods: Period.values,
      period: _period,
      onPeriod: (period) => setState(() => _period = period),
      facts: !filled
          ? null
          : [
              (
                icon: AppIcons.calendar,
                name: l10n.insightsRecorded,
                value: l10n.dayCount(data.recordedDays),
                percent: share(data.recordedDays),
              ),
              if (data.feeling case final feeling?)
                (
                  icon: feeling.mood.icon,
                  name: l10n.previewMood,
                  value: l10n.insightsMostly(feeling.label(l10n)),
                  percent: (100 * data.moodScore!).round(),
                ),
              (
                icon: AppIcons.work,
                name: l10n.insightsProductive,
                value: l10n.dayCount(data.productiveDays),
                percent: share(data.productiveDays),
              ),
              (
                icon: AppIcons.learning,
                name: l10n.insightsLearnings,
                value: l10n.thingCount(data.newLearnings),
                percent: null,
              ),
              (
                icon: AppIcons.achievement,
                name: l10n.achievementsTitle,
                value: l10n.thingCount(data.achievements),
                percent: null,
              ),
            ],
      insight: !filled
          ? null
          : data.summary == null
          ? (
              text: l10n.insightsSummary(data.entries, data.recordedDays),
              byAi: false,
            )
          : (text: data.summary!, byAi: true),
      status: filled
          ? null
          : AsyncView(
              value: loaded,
              errorTitle: l10n.insightsLoadError,
              onRetry: () => ref.refresh(provider.future),
              builder: (_, _) => AppStatusView.empty(
                picture: const UserAvatar(action: AvatarAction.think),
                title: l10n.insightsEmpty,
                body: l10n.insightsEmptyBody,
                actionLabel: l10n.journalWrite,
                onAction: () {
                  context.push(AppRoutes.capture);
                  return null;
                },
              ),
            ),
    );
  }
}

class MoodPage extends ConsumerStatefulWidget {
  const MoodPage({super.key});

  @override
  ConsumerState<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends ConsumerState<MoodPage> {
  Period _period = Period.thisMonth;

  /// From 0, the best, to 3. Null without any mood.
  static double? _average(Map<int, Mood>? moods) =>
      moods == null || moods.isEmpty
      ? null
      : moods.values.fold(0, (sum, mood) => sum + mood.index) / moods.length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = moodProvider(_period);
    final loaded = ref.watch(provider);
    final moods = loaded.value;
    final today = DateTime.now();
    final now = _average(ref.watch(moodProvider(Period.thisMonth)).value);
    final before = _average(ref.watch(moodProvider(Period.lastMonth)).value);
    final change = now == null || before == null ? null : before - now;
    return MoodView(
      periods: const [Period.thisMonth, Period.lastMonth],
      period: _period,
      onPeriod: (period) => setState(() => _period = period),
      month: _period == Period.thisMonth
          ? DateTime(today.year, today.month)
          : DateTime(today.year, today.month - 1),
      moods: moods ?? const {},
      note: _period == Period.lastMonth || change == null
          ? null
          : change > 0.15
          ? l10n.moodBetter
          : change < -0.15
          ? l10n.moodHarder
          : l10n.moodSame,
      status: moods != null && moods.isNotEmpty
          ? null
          : AsyncView(
              value: loaded,
              errorTitle: l10n.moodLoadError,
              onRetry: () => ref.refresh(provider.future),
              builder: (_, _) => AppStatusView.empty(
                picture: const UserAvatar(action: AvatarAction.wave),
                title: l10n.moodEmpty,
                body: l10n.moodEmptyBody,
              ),
            ),
    );
  }
}

class MentorPage extends ConsumerStatefulWidget {
  const MentorPage({super.key});

  @override
  ConsumerState<MentorPage> createState() => _MentorPageState();
}

class _MentorPageState extends ConsumerState<MentorPage> {
  final _text = TextEditingController();
  final _bottom = GlobalKey();
  final _talk = <({String question, MentorReply? reply})>[];
  bool _open = false;
  bool _waiting = false;
  String? _error;

  /// Set for a while after an answer arrived.
  RobotMood? _reacts;
  Timer? _calm;

  /// The robot reads along while the user types.
  Offset? get _reading => _text.text.isEmpty || _waiting
      ? null
      : Offset(-0.8 + 1.6 * (_text.text.length % 32) / 32, 0.9);

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  void _react(MentorReply reply) {
    final words = (reply.text ?? '').split(' ').length;
    _reacts = reply.kind == MentorReplyKind.support
        ? RobotMood.caring
        : RobotMood.talking;
    _calm?.cancel();
    _calm = Timer(Duration(milliseconds: (words * 160).clamp(2000, 9000)), () {
      if (mounted) setState(() => _reacts = null);
    });
  }

  @override
  void dispose() {
    _calm?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _showEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final end = _bottom.currentContext;
    if (end == null) return;
    Scrollable.ensureVisible(
      end,
      alignment: 1,
      duration: MediaQuery.disableAnimationsOf(end)
          ? Duration.zero
          : const Duration(milliseconds: 250),
    );
  });

  Future<void> _ask([String? question]) async {
    final l10n = AppLocalizations.of(context);
    final message = question ?? _text.text.trim();
    if (message.isEmpty || _waiting) return;
    setState(() {
      _open = true;
      _waiting = true;
      _error = null;
      _talk.add((question: message, reply: null));
    });
    _showEnd();
    try {
      final reply = await ref.read(mentorProvider)(message);
      if (!mounted) return;
      setState(() {
        _talk.last = (question: message, reply: reply);
        _react(reply);
      });
      _text.clear();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        // The words stay in the field, so nothing has to be typed again.
        _talk.removeLast();
        if (question != null) _text.text = question;
        _error = errorText(l10n, error, {
          ApiException.aiUnavailable: l10n.mentorUnavailable,
        });
      });
    } finally {
      if (mounted) setState(() => _waiting = false);
    }
    _showEnd();
  }

  List<String> _observations(AppLocalizations l10n, Insights? week) {
    if (week == null) return const [];
    if (week.entries == 0) return [l10n.mentorQuietWeek];
    return [
      l10n.mentorRecorded(week.recordedDays, week.days),
      if (week.newLearnings > 0) l10n.mentorLearned(week.newLearnings),
      if (week.achievements > 0) l10n.mentorAchieved(week.achievements),
      if (week.feeling case final feeling?)
        feeling.mood == Mood.notGood
            ? l10n.mentorHard
            : l10n.mentorMood(feeling.label(l10n).toLowerCase()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(profileProvider).value?.name.trim();
    final week = ref.watch(insightsProvider(Period.thisWeek));
    return MentorView(
      greeting: name == null
          ? l10n.mentorHello
          : l10n.mentorGreeting(name.split(RegExp(r'\s+')).first),
      observations: _observations(l10n, week.value),
      mood: _waiting
          ? RobotMood.thinking
          : _reacts ?? (_reading == null ? RobotMood.calm : RobotMood.reading),
      look: _reading,
      onImprove: _open ? null : () => _ask(l10n.mentorImproveQuestion),
      conversation: [
        for (final part in _talk) ..._exchange(l10n, part),
        if (_error case final error?) ...[
          AppErrorNotice(error),
          const SizedBox(height: AppSpacing.lg),
        ],
        Builder(builder: (context) => _field(context, l10n)),
        SizedBox(key: _bottom, height: AppSpacing.lg),
      ],
    );
  }

  List<Widget> _exchange(
    AppLocalizations l10n,
    ({String question, MentorReply? reply}) part,
  ) => [
    Builder(
      builder: (context) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FractionallySizedBox(
          widthFactor: 0.86,
          child: AppCard(
            color: context.colors.levelSurface,
            child: Text(part.question, style: context.text.bodyLarge),
          ),
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.md),
    if (part.reply case final reply?)
      Semantics(
        liveRegion: true,
        child: Builder(
          builder: (context) => AppCard(
            color: reply.kind == MentorReplyKind.support
                ? context.colors.warningSurface
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reply.kind == MentorReplyKind.tooLittle
                      ? l10n.mentorTooLittle
                      : reply.text ?? '',
                  style: context.text.bodyLarge,
                ),
                if (reply.entryIds.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.mentorSources, style: context.text.titleSmall),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final (index, id) in reply.entryIds.indexed)
                        ActionChip(
                          label: Text(l10n.mentorEntry(index + 1)),
                          onPressed: () => context.push(AppRoutes.entry(id)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      )
    else
      const AppStatusView.loading(),
    const SizedBox(height: AppSpacing.lg),
  ];

  Widget _field(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppTextField(
        label: l10n.mentorAsk,
        controller: _text,
        minLines: 1,
        maxLines: 5,
        keyboardType: TextInputType.multiline,
        inputFormatters: [LengthLimitingTextInputFormatter(1000)],
      ),
      const SizedBox(height: AppSpacing.md),
      AppButton(
        label: l10n.mentorSend,
        icon: AppIcons.send,
        style: AppButtonStyle.secondary,
        loading: _waiting,
        onPressed: _ask,
      ),
      const SizedBox(height: AppSpacing.md),
      Text(
        l10n.mentorNote,
        style: context.text.titleSmall?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ],
  );
}
