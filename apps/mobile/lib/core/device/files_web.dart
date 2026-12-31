import 'dart:typed_data';
import 'dart:ui';

import 'package:image_picker/image_picker.dart';

Future<String> newVoicePath() async => '';

/// A browser forgets its recordings when the page closes.
Future<bool> fileExists(String path) async => false;

Future<void> deleteFile(String path) async {}

Future<void> saveFile(Uint8List bytes, String name, String type, Rect _) =>
    XFile.fromData(bytes, name: name, mimeType: type).saveTo(name);
