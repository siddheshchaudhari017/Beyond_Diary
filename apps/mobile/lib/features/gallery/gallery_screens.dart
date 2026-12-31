import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/features/book/book_views.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/features/insights/insights_views.dart';
import 'package:beyond_diary/features/journal/journal_views.dart';
import 'package:beyond_diary/features/progress/progress_views.dart';
import 'package:material_ui/material_ui.dart';

/// Board screens whose features are not built yet, filled with the board's
/// own example content.
enum SampleScreen {
  prompt('Daily prompt'),
  recording('Voice recording'),
  preview('Entry preview'),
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
  static const _periods = ['This week', 'This month', 'This year'];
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
  static final _entries = <JournalItem>[
    (
      date: DateTime(2026, 5, 25),
      title: 'Completed my placement interview today!',
      category: 'Achievement',
      bookmarked: true,
    ),
    (
      date: DateTime(2026, 5, 24),
      title: 'Went for a long walk. Felt refreshed.',
      category: 'Personal',
      bookmarked: false,
    ),
    (
      date: DateTime(2026, 5, 23),
      title: 'Learned about system design. Super interesting!',
      category: 'Learning',
      bookmarked: false,
    ),
    (
      date: DateTime(2026, 5, 22),
      title: 'Family dinner night. Lots of fun and laughter.',
      category: 'Family',
      bookmarked: false,
    ),
  ];

  String _period = _periods[1];
  Mood _mood = Mood.great;
  String _category = 'Achievement';
  bool _bookmarked = true;
  int _day = 25;
  DateTime _month = DateTime(2026, 5);

  void _tapped(Object what) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what: sample only')));

  void _setPeriod(String value) => setState(() => _period = value);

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
      onPrompt: _tapped,
      onStart: () => _tapped('Speak or type'),
    ),
    SampleScreen.recording => RecordingView(
      elapsed: const Duration(seconds: 45),
      levels: const [.2, .5, .9, .4, .7, .3, .3, .7, .4, .9, .5, .2],
      onStop: () => _tapped('Stop'),
    ),
    SampleScreen.preview => EntryPreviewView(
      text:
          'Today was an amazing day! I completed my placement interview. It '
          'was tough but I handled it well. In the evening, I went for a '
          'walk with my friend. Felt so relaxed and happy.',
      mood: _mood,
      category: _category,
      categories: const ['Achievement', 'Personal', 'Learning', 'Family'],
      bookmarked: _bookmarked,
      onMood: (value) => setState(() => _mood = value),
      onCategory: (value) => setState(() => _category = value),
      onBookmark: (value) => setState(() => _bookmarked = value),
      onSave: () {
        _tapped('Save entry');
        return null;
      },
    ),
    SampleScreen.timeline => TimelineView(
      entries: _entries,
      onEntry: (entry) => _tapped(entry.title),
      onSearch: () => _tapped('Search'),
      onCalendar: () => _tapped('Calendar'),
    ),
    SampleScreen.calendar => CalendarView(
      month: _month,
      moods: _month.month == 5 ? _moods : const {},
      selected: _day,
      entries: [
        for (final entry in _entries)
          if (entry.date == DateTime(_month.year, _month.month, _day)) entry,
      ],
      onDay: (day) => setState(() => _day = day),
      onMonth: (month) => setState(() {
        _month = month;
        _day = 1;
      }),
      onEntry: (entry) => _tapped(entry.title),
    ),
    SampleScreen.milestones => MilestonesView(
      milestones: [
        (
          icon: AppIcons.learning,
          name: 'First internship',
          date: DateTime(2025, 2, 10),
        ),
        (icon: AppIcons.work, name: 'Got placed', date: DateTime(2026, 5, 25)),
        (icon: AppIcons.money, name: 'First salary', date: null),
        (icon: AppIcons.car, name: 'First car', date: null),
        (icon: AppIcons.travel, name: 'Solo trip', date: null),
      ],
      onOpen: _tapped,
    ),
    SampleScreen.insights => InsightsView(
      periods: _periods,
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
      insight:
          'You were super productive this month! Keep pushing your limits.',
    ),
    SampleScreen.book => BookView(
      chapters: 56,
      pages: 248,
      completion: 32,
      onRead: () => _tapped('Read my book'),
    ),
    SampleScreen.chapter => ChapterView(
      number: 23,
      title: 'The day I cracked the interview',
      date: DateTime(2026, 5, 25),
      art: AppArt.boyCelebrating,
      text:
          'It was one of the most important days of my life. All my hard '
          'work, late nights and sacrifices paid off. I walked out of that '
          'interview room with a smile that I will never forget.',
      bookmarked: _bookmarked,
      onShare: () => _tapped('Share'),
      onBookmark: () => setState(() => _bookmarked = !_bookmarked),
    ),
    SampleScreen.streak => const StreakView(
      days: 12,
      week: [true, true, true, true, true, false, false],
      rewards: [
        (
          name: 'Streak Champion',
          description: 'Keep a 14 day streak',
          current: 12,
          goal: 14,
        ),
        (
          name: 'Story Keeper',
          description: 'Write 30 entries',
          current: 20,
          goal: 30,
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
        ),
        (
          name: 'Story Writer',
          description: 'Write 50 entries',
          current: 50,
          goal: 50,
        ),
        (
          name: 'Consistent One',
          description: '30 day streak',
          current: 12,
          goal: 30,
        ),
        (
          name: 'Explorer',
          description: 'Try all categories',
          current: 6,
          goal: 10,
        ),
        (name: 'Legend', description: '100 day streak', current: 12, goal: 100),
      ],
    ),
    SampleScreen.mood => MoodView(
      periods: _periods,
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
