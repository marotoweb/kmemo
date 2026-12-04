// lib/ui/share_actions.dart

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Shares [text] with the system share sheet, falling back to the clipboard.
///
/// Not every platform can share. The Linux build of share_plus opens a
/// `mailto:` URI, which fails when no mail handler is registered; Android and
/// iOS throw `PlatformException` when the sheet cannot be shown; a plugin
/// missing from a desktop build throws `MissingPluginException`. Copying the
/// text is the closest thing to sharing there, and it is what the user can
/// paste into the app they wanted.
///
/// [imagePaths] are the note's images to attach. A platform that cannot share
/// files gets a second attempt with the text alone, so the note still leaves
/// the device; only when that fails too is the text copied.
///
/// Returns true when something was shared, false when it was only copied.
///
/// [sharePlus] exists for tests only: `SharePlus.instance` is a `static final`
/// that captures the platform implementation the first time it is read, so a
/// test cannot replace it afterwards (see `SharePlus.custom`).
Future<bool> shareTextOrCopy({
  required String text,
  required String title,
  List<String> imagePaths = const [],
  SharePlus? sharePlus,
}) async {
  final files = [
    for (final path in imagePaths)
      XFile(
        path,
        mimeType: path.toLowerCase().endsWith('.png')
            ? 'image/png'
            : 'image/jpeg',
      ),
  ];
  final share = sharePlus ?? SharePlus.instance;
  try {
    await share.share(
      ShareParams(
        text: text,
        title: title,
        files: files.isEmpty ? null : files,
      ),
    );
    return true;
  } catch (_) {
    if (files.isNotEmpty) {
      try {
        await share.share(ShareParams(text: text, title: title));
        return true;
      } catch (_) {
        // Fall through to the clipboard.
      }
    }
    await Clipboard.setData(ClipboardData(text: text));
    return false;
  }
}
