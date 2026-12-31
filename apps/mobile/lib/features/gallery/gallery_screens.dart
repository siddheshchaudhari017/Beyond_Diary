import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/features/book/book.dart';
import 'package:beyond_diary/features/book/book_pages.dart';
import 'package:beyond_diary/features/book/reader.dart';
import 'package:beyond_diary/features/book/reading_settings.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/features/insights/insights.dart';
import 'package:beyond_diary/features/insights/insights_views.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/journal/journal_views.dart';
import 'package:beyond_diary/features/journal/journey_view.dart';
import 'package:beyond_diary/features/progress/progress_views.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The board's screens, filled with the board's own example content.
enum SampleScreen {
  prompt('Daily prompt'),
  recording('Voice recording'),
  preview('Entry preview'),
  saved('Entry saved'),
  timeline('Journal timeline'),
  calendar('Calendar'),
  milestones('Milestones'),
  insights('Insights'),
  book('Biography book'),
  chapter('Chapter'),
  streak('Streaks and rewards'),
  achievements('Achievements'),
  mood('Mood tracker'),
  mentor('AI mentor');

  const SampleScreen(this.title);

  final String title;
}

class SampleScreenPage extends StatefulWidget {
  const SampleScreenPage(this.screen, {super.key});

  final SampleScreen screen;

  @override
  State<SampleScreenPage> createState() => _SampleScreenPageState();
}

class _SampleScreenPageState extends State<SampleScreenPage> {
  static final _chapter = ChapterInfo.fromJson({
    'id': '23',
    'number': 23,
    'title': 'The day I cracked the interview',
    'period': '2026-05',
    'userEdited': false,
    'updatedAt': '',
  });
  static const _moods = {
    1: Mood.good,
    3: Mood.okay,
    6: Mood.great,
    9: Mood.good,
    12: Mood.notGood,
    15: Mood.good,
    18: Mood.great,
    21: Mood.okay,
    23: Mood.good,
    25: Mood.great,
    28: Mood.good,
  };
  static final _entries = [
    for (final (day, title, mood, category) in const [
      (25, 'Completed my placement interview today!', 'happy', 'achievement'),
      (24, 'Went for a long walk. Felt refreshed.', 'calm', 'personal'),
      (
        23,
        'Learned about system design. Super interesting!',
        'excited',
        'learning',
      ),
      (
        22,
        'Family dinner night. Lots of fun and laughter.',
        'grateful',
        'family',
      ),
    ])
      EntrySummary.fromJson({
        'id': '$day',
        'entryDate': '2026-05-$day',
        'title': title,
        'mood': mood,
        'category': category,
        'isBookmarked': day == 25,
      }),
  ];
  final _text = TextEditingController(
    text:
        'Today was an amazing day! I completed my placement interview. It '
        'was tough but I handled it well. In the evening, I went for a '
        'walk with my friend. Felt so relaxed and happy.',
  );

  Period _period = Period.thisMonth;
  Feeling _feeling = Feeling.happy;
  Category _category = Category.achievement;
  bool _milestone = true;
  bool _paused = false;
  bool _bookmarksOnly = false;
  bool _bookmarked = true;
  int? _day = 25;
  DateTime _month = DateTime(2026, 5);

  void _tapped(Object what) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what: sample only')));

  void _setPeriod(Period value) => setState(() => _period = value);

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.warningSurface,
    child: Column(
      children: [
        Expanded(child: _screen()),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Text(
            'Sample data',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.warning,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _screen() => switch (widget.screen) {
    SampleScreen.prompt => DailyPromptView(
      prompts: const [
        'What made you smile today?',
        'What was the toughest part?',
        'Did you learn something new?',
      ],
      onPrompt: (index) => _tapped('Question ${index + 1}'),
      onStart: () => _tapped('Speak or type'),
    ),
    SampleScreen.recording => RecordingView(
      elapsed: const Duration(seconds: 45),
      levels: const [.2, .5, .9, .4, .7, .3, .8, .6],
      onStop: () => _tapped('Stop'),
      onPause: () => setState(() => _paused = true),
      onResume: _paused ? () => setState(() => _paused = false) : null,
    ),
    SampleScreen.preview => EntryPreviewView(
      text: _text,
      original:
          'amazing day today, finished my placement interview, tough but ok, '
          'then a walk with my friend in the evening, relaxed and happy',
      fallback: false,
      feeling: _feeling,
      category: _category,
      bookmarked: _bookmarked,
      milestone: 'Placement interview',
      isMilestone: _milestone,
      onFeeling: (value) => setState(() => _feeling = value),
      onCategory: (value) => setState(() => _category = value),
      onBookmark: (value) => setState(() => _bookmarked = value),
      onMilestone: (value) => setState(() => _milestone = value),
      onDiscard: () => _tapped('Discard'),
      onSave: () {
        _tapped('Save entry');
        return null;
      },
    ),
    SampleScreen.saved => EntrySavedView(
      xp: 20,
      streak: 12,
      streakGrew: true,
      newLevel: 5,
      badges: const ['Story Writer'],
      onView: () => _tapped('View entry'),
      onDone: () => _tapped('Done'),
    ),
    SampleScreen.timeline => JourneyView(
      stops: JourneyStop.from(
        _entries,
        today: DateTime(2026, 5, 25),
        end: JourneyEnd.start,
      ),
      stats: (memories: 64, mood: Feeling.happy, milestone: 'Got placed'),
      actions: journeyActions(
        AppLocalizations.of(context),
        onSearch: () => _tapped('Search'),
        onCalendar: () => _tapped('Calendar'),
        bookmarksOnly: _bookmarksOnly,
        onBookmarksOnly: (value) => setState(() => _bookmarksOnly = value),
      ),
      list: TimelineView(
        entries: _entries,
        onEntry: (entry) => _tapped(entry.title),
        onSearch: () => _tapped('Search'),
        onCalendar: () => _tapped('Calendar'),
        bookmarksOnly: _bookmarksOnly,
        onBookmarksOnly: (value) => setState(() => _bookmarksOnly = value),
      ),
      onEntry: (entry) => _tapped(entry.title),
      onWrite: () => _tapped('Write an entry'),
      onMood: () => _tapped('Overall mood'),
      onMilestones: () => _tapped('Latest milestone'),
      onRetry: () => _tapped('Try again'),
    ),
    SampleScreen.calendar => CalendarView(
      month: _month,
      moods: _month.month == 5 ? _moods : const {},
      selected: _day,
      dayContent: DayEntries(
        entries: [
          for (final entry in _entries)
            if (_day != null &&
                entry.date == DateTime(_month.year, _month.month, _day!))
              entry,
        ],
        onEntry: (entry) => _tapped(entry.title),
      ),
      onDay: (day) => setState(() => _day = day),
      onMonth: (month) => setState(() {
        _month = month;
        _day = 1;
      }),
    ),
    SampleScreen.milestones => MilestonesView(
      milestones: [
        (
          id: '1',
          title: 'Got placed',
          date: DateTime(2026, 5, 25),
          entryId: '25',
        ),
        (
          id: '2',
          title: 'First internship',
          date: DateTime(2025, 2, 10),
          entryId: '1',
        ),
      ],
      onOpen: (item) => _tapped(item.title),
    ),
    SampleScreen.insights => InsightsView(
      periods: Period.values,
      period: _period,
      onPeriod: _setPeriod,
      facts: const [
        (
          icon: AppIcons.moodGreat,
          name: 'Mood',
          value: 'Mostly happy',
          percent: 78,
        ),
        (
          icon: AppIcons.work,
          name: 'Productive days',
          value: '18 days',
          percent: 80,
        ),
        (
          icon: AppIcons.learning,
          name: 'New learnings',
          value: '12 things',
          percent: 60,
        ),
        (
          icon: AppIcons.achievement,
          name: 'Top category',
          value: 'Achievements',
          percent: null,
        ),
      ],
      insight: (
        text: 'You were super productive this month! Keep pushing your limits.',
        byAi: true,
      ),
    ),
    SampleScreen.book => BookView(
      facts: (chapters: 56, pages: 248, completion: 32, updating: false),
      onRead: () => _tapped('Read my book'),
      onSave: () => _tapped('Save as PDF'),
    ),
    SampleScreen.chapter => ReaderView(
      chapters: [_chapter],
      textOf: (_) => const AsyncData((
        content:
            'It was one of the most important days of my life. All my hard '
            'work, late nights and sacrifices paid off. I walked out of that '
            'interview room with a smile that I will never forget.',
        photos: [],
      )),
      settings: (size: 1, color: PageColor.cream),
      marks: [if (_bookmarked) (chapterId: '23', offset: 0)],
      onPlace: (_) {},
      onMark: (_, _) => setState(() => _bookmarked = !_bookmarked),
      onContents: () async => null,
      onText: () => _tapped('Text and page colour'),
      onMore: (_) => _tapped('More'),
      onRetry: (_) {},
    ),
    SampleScreen.streak => StreakView(
      days: 12,
      best: 21,
      onAll: () => _tapped('All achievements'),
      week: const [true, true, true, true, true, false, false],
      rewards: const [
        (
          name: 'Streak Champion',
          description: 'Keep a 14 day streak',
          current: 12,
          goal: 14,
          unlocked: false,
        ),
        (
          name: 'Story Keeper',
          description: 'Write 30 entries',
          current: 20,
          goal: 30,
          unlocked: false,
        ),
      ],
    ),
    SampleScreen.achievements => const AchievementsView(
      achievements: [
        (
          name: 'Early Bird',
          description: 'Write an entry before 8 AM',
          current: 1,
          goal: 1,
          unlocked: true,
        ),
        (
          name: 'Story Writer',
          description: 'Write 50 entries',
          current: 50,
          goal: 50,
          unlocked: true,
        ),
        (
          name: 'Consistent One',
          description: '30 day streak',
          current: 12,
          goal: 30,
          unlocked: false,
        ),
        (
          name: 'Explorer',
          description: 'Try all categories',
          current: 6,
          goal: 10,
          unlocked: false,
        ),
        (
          name: 'Legend',
          description: '100 day streak',
          current: 12,
          goal: 100,
          unlocked: false,
        ),
      ],
    ),
    SampleScreen.mood => MoodView(
      periods: Period.values,
      period: _period,
      onPeriod: _setPeriod,
      month: DateTime(2026, 5),
      moods: _moods,
      note: 'Your mood is better than last month.',
    ),
    SampleScreen.mentor => MentorView(
      greeting: "Hey Aanya! Here's what I noticed about you this week.",
      observations: const [
        'You were productive 4 out of 7 days.',
        'You learned something new 3 times.',
        'Try to take more breaks. You were stressed on 2 days.',
      ],
      onImprove: () => _tapped("Let's improve together"),
    ),
  };
}
