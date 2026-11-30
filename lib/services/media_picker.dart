// lib/services/media_picker.dart

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Where an image comes from.
enum ImageSourceKind { camera, gallery }

/// Picks images from the camera or the system picker.
///
/// No permission is requested by the app: on Android the camera is opened by
/// the system camera app and the gallery by the system photo picker, and on the
/// desktop the file chooser belongs to the OS. Nothing is requested at startup.
class MediaPicker {
  MediaPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// The camera entry is hidden where the platform has no camera to open.
  bool get supportsCamera => !kIsWeb && Platform.isAndroid;

  /// Returns the paths of the picked files, empty when the user cancels.
  ///
  /// The camera always produces one image. The gallery and the desktop chooser
  /// accept several, so the editor can import them in one go.
  Future<List<String>> pick(ImageSourceKind source) async {
    if (source == ImageSourceKind.camera) {
      if (!supportsCamera) return const [];
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
      return file == null ? const [] : [file.path];
    }

    if (!kIsWeb && Platform.isAndroid) {
      final files = await _picker.pickMultiImage(requestFullMetadata: false);
      return files.map((file) => file.path).toList(growable: false);
    }

    const group = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png'],
    );
    final files = await openFiles(acceptedTypeGroups: const [group]);
    return files.map((file) => file.path).toList(growable: false);
  }
}
