import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Kept in the app's private folder, so it survives closing the app.
Future<String> newVoicePath() async {
  final folder = await getApplicationSupportDirectory();
  final time = DateTime.now().millisecondsSinceEpoch;
  return '${folder.path}/voice-$time.m4a';
}

Future<bool> fileExists(String path) => File(path).exists();

Future<void> deleteFile(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}
