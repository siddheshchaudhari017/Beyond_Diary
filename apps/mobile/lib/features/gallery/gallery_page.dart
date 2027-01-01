import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_progress.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/components/app_surfaces.dart';
import 'package:beyond_diary/core/design/components/app_text_field.dart';
import 'package:beyond_diary/core/design/components/entry_card.dart';
import 'package:beyond_diary/core/design/theme_controller.dart';
import 'package:beyond_diary/features/gallery/gallery_fixtures.dart';
import 'package:beyond_diary/features/gallery/gallery_screens.dart';
import 'package:beyond_diary/features/settings/settings_page.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum GallerySection { home, controls, content, states, screens }

/// Development-only page for reviewing the design system.
class GalleryPage extends ConsumerStatefulWidget {
  const GalleryPage({this.initial = GallerySection.home, super.key});

  final GallerySection initial;

  @override
  ConsumerState<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends ConsumerState<GalleryPage> {
  late GallerySection _section = widget.initial;
  String _filter = 'All';
  bool _starred = true;

  void _showTap(String name) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$name tapped')));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.md);
    return AppPage(
      title: l10n.openGallery,
      children: [
        AppChoiceChips(
          options: {
            for (final theme in AppThemeChoice.values)
              theme: themeName(l10n, theme),
          },
          selected: ref.watch(themeControllerProvider),
          onSelected: ref.read(themeControllerProvider.notifier).select,
        ),
        AppChoiceChips(
          options: const {
            GallerySection.home: 'Home',
            GallerySection.controls: 'Controls',
            GallerySection.content: 'Content',
            GallerySection.states: 'States',
            GallerySection.screens: 'Screens',
          },
          selected: _section,
          onSelected: (value) => setState(() => _section = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        ...switch (_section) {
          GallerySection.screens => [
            Text(
              'Designs with sample data. Their features are not built yet.',
              style: context.text.titleMedium,
            ),
            for (final screen in SampleScreen.values) ...[
              AppListRow(
                label: screen.title,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SampleScreenPage(screen),
                  ),
                ),
              ),
              const Divider(),
            ],
          ],
          GallerySection.home => [
            Row(
              children: [
                const AppAvatar(name: GalleryFixtures.name),
                const Spacer(),
                AppIconButton(
                  icon: AppIcons.search,
                  label: 'Search',
                  onPressed: () => _showTap('Search'),
                ),
                AppIconButton(
                  icon: AppIcons.notifications,
                  label: 'Notifications',
                  onPressed: () => _showTap('Notifications'),
                ),
              ],
            ),
            gap,
            Text('Hey, Aanya!', style: context.text.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              "Ready to write today's chapter?",
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StreakCard(
              days: 12,
              message: 'Keep it up!',
              onTap: () => _showTap('Streak'),
            ),
            gap,
            LevelCard(
              level: 5,
              title: 'Story Explorer',
              xp: 320,
              xpGoal: 500,
              onTap: () => _showTap('Level'),
            ),
            AppSection(
              title: "Today's progress",
              children: [
                const GoalCard(label: '1 entry logged', done: true),
                gap,
                AppButton(
                  label: 'View journey',
                  style: AppButtonStyle.secondary,
                  onPressed: () {
                    _showTap('View journey');
                    return null;
                  },
                ),
              ],
            ),
          ],
          GallerySection.controls => [
            AppButton(
              label: 'Save entry',
              onPressed: () => Future<void>.delayed(const Duration(seconds: 2)),
            ),
            gap,
            AppButton(
              label: 'View journey',
              style: AppButtonStyle.secondary,
              onPressed: () => null,
            ),
            gap,
            const AppButton(label: 'Not available', onPressed: null),
            gap,
            Align(
              child: AppButton(
                label: 'Log in',
                style: AppButtonStyle.text,
                onPressed: () => null,
              ),
            ),
            AppSection(
              title: 'Fields',
              children: const [
                AppTextField(
                  label: 'Your name',
                  hint: 'Aanya Kulkarni',
                  icon: AppIcons.person,
                ),
                SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Email address',
                  icon: AppIcons.email,
                  errorText: 'Enter an address like name@example.com',
                ),
                SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password',
                  icon: AppIcons.password,
                  isPassword: true,
                ),
              ],
            ),
            AppSection(
              title: 'Choices and rows',
              children: [
                AppChoiceChips(
                  options: const {
                    'All': 'All',
                    'Unlocked': 'Unlocked',
                    'Locked': 'Locked',
                  },
                  selected: _filter,
                  onSelected: (value) => setState(() => _filter = value),
                ),
                AppListRow(
                  label: 'Daily reminder',
                  value: '7:30 PM',
                  icon: AppIcons.reminder,
                  onTap: () => _showTap('Daily reminder'),
                ),
                const Divider(),
                AppListRow(
                  label: 'Language',
                  value: 'English',
                  icon: AppIcons.language,
                  onTap: () => _showTap('Language'),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppIconButton(
                    icon: _starred ? AppIcons.starSelected : AppIcons.star,
                    label: 'Bookmark',
                    selected: _starred,
                    onPressed: () => setState(() => _starred = !_starred),
                  ),
                ),
              ],
            ),
          ],
          GallerySection.content => [
            for (final entry in GalleryFixtures.entries) ...[
              EntryCard(
                date: entry.date,
                title: entry.title,
                category: entry.category,
                bookmarked: entry.bookmarked,
                onTap: () => _showTap('Entry'),
              ),
              gap,
            ],
            const AppSection(
              title: 'Achievements',
              children: [
                BadgeRow(
                  name: 'Early Bird',
                  description: 'Write an entry before 8 AM',
                  current: 1,
                  goal: 1,
                  unlocked: true,
                ),
                gap,
                BadgeRow(
                  name: 'Consistent One',
                  description: '30 day streak',
                  current: 12,
                  goal: 30,
                  unlocked: false,
                ),
              ],
            ),
            const AppSection(
              title: 'Numbers',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatTile(value: '56', label: 'Entries'),
                    ),
                    Expanded(
                      child: StatTile(value: '12', label: 'Streak'),
                    ),
                    Expanded(
                      child: StatTile(value: '5', label: 'Milestones'),
                    ),
                    AppProgressRing(percent: 75),
                  ],
                ),
              ],
            ),
            const AppSection(
              title: 'Picture without a file',
              children: [AppImage(image: null, description: 'Riverside walk')],
            ),
          ],
          GallerySection.states => [
            const AppStatusView.loading(),
            const Divider(),
            const AppStatusView.empty(
              icon: AppIcons.journal,
              title: 'No entries yet',
              body: 'Record your first day to start your journal.',
            ),
            const Divider(),
            AppStatusView.error(
              title: 'Could not load your journal',
              body: 'Check your internet connection.',
              onRetry: () => Future<void>.delayed(const Duration(seconds: 1)),
            ),
          ],
        },
      ],
    );
  }
}
