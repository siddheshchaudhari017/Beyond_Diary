import 'dart:typed_data';

import 'package:beyond_diary/core/device/files_web.dart'
    if (dart.library.io) 'package:beyond_diary/core/device/files_io.dart'
    as platform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Where the next recording is written. Browsers keep it in memory instead.
Future<String> newVoicePath() => platform.newVoicePath();

/// Files on this device. Replaced in tests.
class DeviceFiles {
  const DeviceFiles();

  Future<Uint8List> read(String path) => XFile(path).readAsBytes();

  Future<bool> exists(String path) => platform.fileExists(path);

  Future<void> delete(String path) => platform.deleteFile(path);

  /// Null when closed without choosing. Large photos are made smaller first,
  /// which also turns the iPhone's HEIC into JPEG.
  Future<Uint8List?> pickPhoto({required bool camera}) async {
    final photo = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 88,
      requestFullMetadata: false,
    );
    return photo?.readAsBytes();
  }
}

final deviceFilesProvider = Provider<DeviceFiles>((ref) => const DeviceFiles());

/// The real type of a picture, from its first bytes. Null when it is not one
/// that the server accepts.
String? photoType(Uint8List bytes) => switch (bytes) {
  [0xFF, 0xD8, ...] => 'image/jpeg',
  [0x89, 0x50, 0x4E, 0x47, ...] => 'image/png',
  [0x52, 0x49, 0x46, 0x46, _, _, _, _, 0x57, 0x45, 0x42, 0x50, ...] =>
    'image/webp',
  _ => null,
};
