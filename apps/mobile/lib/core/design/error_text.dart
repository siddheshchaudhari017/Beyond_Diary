import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';

/// Explains a failure in the user's language. [messages] covers the error
/// codes one screen expects; the server's own text is never shown.
String errorText(
  AppLocalizations l10n,
  Object? error, [
  Map<String, String> messages = const {},
]) {
  // Not from the server: for example, secure storage is unavailable.
  if (error is! ApiException) return l10n.errorUnknown;
  return messages[error.code] ??
      switch (error.code) {
        ApiException.offline => l10n.errorOffline,
        ApiException.rateLimited => l10n.errorTooMany,
        _ => l10n.errorUnknown,
      };
}
