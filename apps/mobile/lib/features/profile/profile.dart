import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.emailVerified,
  });

  Profile.fromJson(Map<String, dynamic> json)
    : name = json['displayName'] as String,
      email = json['email'] as String,
      emailVerified = json['emailVerified'] as bool;

  final String name;
  final String email;
  final bool emailVerified;
}

/// The signed-in user. Loaded again after every sign-in or sign-out, so one
/// person never sees another's details.
final profileProvider = FutureProvider.autoDispose<Profile>((ref) async {
  ref.watch(authControllerProvider);
  return Profile.fromJson(await ref.watch(apiClientProvider).get('me'));
});
