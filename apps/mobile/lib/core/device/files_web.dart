Future<String> newVoicePath() async => '';

/// A browser forgets its recordings when the page closes.
Future<bool> fileExists(String path) async => false;

Future<void> deleteFile(String path) async {}
