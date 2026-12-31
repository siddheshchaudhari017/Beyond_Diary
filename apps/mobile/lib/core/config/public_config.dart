import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Values that are safe to ship inside the app.
///
/// Never add AI, storage or token-signing keys here: anyone can read them from
/// an installed app.
@immutable
class PublicConfig {
  const PublicConfig._(this.apiBaseUrl);

  /// Reads `--dart-define=API_BASE_URL=...`.
  factory PublicConfig.fromEnvironment() => PublicConfig.parse(
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    isRelease: kReleaseMode,
  );

  /// Release builds must use a public HTTPS server.
  factory PublicConfig.parse({
    required String apiBaseUrl,
    required bool isRelease,
  }) {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      throw const FormatException(
        'Set API_BASE_URL, for example '
        '--dart-define=API_BASE_URL=http://10.0.2.2:3000',
      );
    }
    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    if (isRelease &&
        (!uri.isScheme('https') || localHosts.contains(uri.host))) {
      throw const FormatException(
        'Release builds need a public https API_BASE_URL',
      );
    }
    return PublicConfig._(uri);
  }

  final Uri apiBaseUrl;
}

/// Supplied in `main` so tests can use their own value.
final publicConfigProvider = Provider<PublicConfig>(
  (ref) => throw StateError('publicConfigProvider was not overridden'),
);
