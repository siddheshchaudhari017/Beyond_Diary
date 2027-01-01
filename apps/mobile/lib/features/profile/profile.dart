import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.emailVerified,
    required this.premium,
    required this.entries,
    required this.entriesToday,
    required this.streak,
    required this.milestones,
    required this.level,
    required this.xp,
    required this.xpGoal,
    this.tagline,
    this.photoUrl,
    this.avatar,
    this.setupDone = true,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>;
    final progress = json['gamification'] as Map<String, dynamic>;
    return Profile(
      name: json['displayName'] as String,
      email: json['email'] as String,
      emailVerified: json['emailVerified'] as bool,
      premium: json['accountType'] == 'premium',
      entries: stats['entries'] as int,
      entriesToday: stats['entriesToday'] as int,
      tagline: json['tagline'] as String?,
      streak: stats['streak'] as int,
      milestones: stats['milestones'] as int,
      level: progress['level'] as int,
      xp: progress['xp'] as int,
      xpGoal: progress['xpToNext'] as int?,
      photoUrl: json['photoUrl'] as String?,
      avatar: Avatar.fromJson(json['avatar']),
      setupDone: json['setupDone'] as bool? ?? true,
    );
  }

  final String name;
  final String email;
  final bool emailVerified;
  final bool premium;
  final int entries;

  /// By the user's own timezone.
  final int entriesToday;
  final String? tagline;
  final int streak;
  final int milestones;
  final int level;
  final int xp;

  /// The XP at which the next level starts.
  final int? xpGoal;

  /// Works for a few minutes only.
  final String? photoUrl;

  /// Null until the user has made one.
  final Avatar? avatar;

  /// Whether the first-time setup was finished or skipped.
  final bool setupDone;

  ImageProvider? get photo => photoUrl == null ? null : NetworkImage(photoUrl!);
}

/// The signed-in user. Loaded again after every sign-in or sign-out, so one
/// person never sees another's details.
final profileProvider = FutureProvider.autoDispose<Profile>((ref) async {
  ref.watch(diaryChangesProvider);
  return Profile.fromJson(await ref.watch(apiClientProvider).get('me'));
});
