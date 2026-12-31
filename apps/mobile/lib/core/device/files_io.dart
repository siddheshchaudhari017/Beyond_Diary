import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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

/// Writes a temporary copy for the share sheet and removes it afterwards.
Future<void> saveFile(
  Uint8List bytes,
  String name,
  String type,
  Rect origin,
) async {
  final folder = await (await getTemporaryDirectory()).createTemp('share');
  final file = File('${folder.path}/$name');
  try {
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: type)],
        sharePositionOrigin: origin,
      ),
    );
  } finally {
    // Android returns before the other app has read the file, so the system
    // clears the folder there.
    if (Platform.isIOS) await folder.delete(recursive: true);
  }
}
