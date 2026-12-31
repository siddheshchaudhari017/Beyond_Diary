import 'dart:async';

import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_picker.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for a photo and checks that it is one. Null when none was chosen.
Future<({Uint8List bytes, String type})?> choosePhoto(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final files = ref.read(deviceFilesProvider);
  final camera = kIsWeb
      ? false
      : await showAppPicker(
          context,
          title: l10n.photoAdd,
          options: {true: l10n.photoCamera, false: l10n.photoLibrary},
          icons: const {true: AppIcons.addPhoto, false: AppIcons.photo},
          selected: null,
        );
  if (camera == null) return null;
  Uint8List? bytes;
  try {
    bytes = await files.pickPhoto(camera: camera);
    if (bytes == null) return null;
  } on Object {
    // Access to the camera or the photos was refused.
  }
  final type = bytes == null ? null : photoType(bytes);
  if (type == null) {
    if (context.mounted) showAppMessage(context, l10n.photoFailed);
    return null;
  }
  return (bytes: bytes!, type: type);
}

class _Photo {
  _Photo(this.bytes);

  final Uint8List bytes;
  late final Future<String?> id;
  bool ready = false;
}

/// The photos of a new entry. They are sent as soon as they are chosen, so
/// saving does not have to wait for them.
class PhotoUploads extends ChangeNotifier {
  /// The server's limit for one entry.
  static const limit = 5;

  final _photos = <_Photo>[];
  bool _disposed = false;

  bool get full => _photos.length >= limit;

  List<({Uint8List bytes, bool ready})> get shown => [
    for (final photo in _photos) (bytes: photo.bytes, ready: photo.ready),
  ];

  void add(Uint8List bytes, Future<String> id, VoidCallback onFailed) {
    final photo = _Photo(bytes);
    photo.id = id.then<String?>(
      (id) {
        photo.ready = true;
        _notify();
        return id;
      },
      onError: (Object _) {
        _photos.remove(photo);
        _notify();
        if (!_disposed) onFailed();
        return null;
      },
    );
    _photos.add(photo);
    _notify();
  }

  void removeAt(int index) {
    _photos.removeAt(index);
    _notify();
  }

  /// Waits for the photos still on their way.
  Future<List<String>> ids() async => [
    for (final id in await Future.wait(_photos.map((p) => p.id))) ?id,
  ];

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class PhotoStrip extends ConsumerWidget {
  const PhotoStrip(this.uploads, {super.key});

  final PhotoUploads uploads;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: uploads,
    builder: (_, _) => PhotoStripView(
      photos: uploads.shown,
      onRemove: uploads.removeAt,
      onAdd: uploads.full
          ? null
          : () async {
              final photo = await choosePhoto(context, ref);
              if (photo == null || !context.mounted) return;
              uploads.add(
                photo.bytes,
                ref
                    .read(captureProvider)
                    .upload('entry_photo', photo.bytes, photo.type)
                    .then((file) => file.id),
                () {
                  if (context.mounted) {
                    showAppMessage(
                      context,
                      AppLocalizations.of(context).photoFailed,
                    );
                  }
                },
              );
            },
    ),
  );
}
