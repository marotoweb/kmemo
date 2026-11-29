// lib/services/widget_service.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/models/attachment_paths.dart';
import 'package:kmemo/models/home_sort.dart';
import 'package:kmemo/models/note_palette.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'image_attachment_service.dart';
import 'widget_debug_log.dart';

class WidgetService {
  /// Fully qualified provider class.
  ///
  /// The plugin builds `<applicationId>.<name>` from `androidName`, and the
  /// classes keep their source package when the application id changes (the
  /// test build is `com.marotoweb.kmemo.test`): the relative name resolved to a
  /// class that does not exist there, the update threw ClassNotFoundException
  /// and the widget never reloaded, while the payload was written normally.
  static const String _androidWidgetQualifiedName =
      'com.marotoweb.kmemo.KMemoWidgetProvider';

  // Shared JSON file between Dart and Kotlin (same location for both)
  static const String _widgetDataFile = 'widget_data.json';

  // Localized labels (saved by the UI) used when a note has no title or content
  static const String _labelUntitledKey = 'widget_label_untitled';
  static const String _labelEmptyKey = 'widget_label_empty';
  static const String _labelListItemKey = 'widget_label_list_item';
  static const String _labelMoreKey = 'widget_label_more';

  /// Notes the widget lists before the "more" row.
  ///
  /// It is a quick view of the library, not a second home screen: the payload,
  /// the collection transaction and the per-card image strips stay bounded,
  /// and the rest is one tap away in the app.
  static const int maxNotes = 30;

  /// Folder of the image strips the widget shows at the top of a card.
  ///
  /// They are generated here instead of in Kotlin so the card and the home
  /// card draw the same layout (one image full width, up to four tiles), and
  /// they live outside `attachments/` because they are not note attachments.
  static const String _cardImagesDir = 'widget_cards';
  static const int _cardImagesWidth = 640;
  static const int _cardImagesHeight = 200;
  static const int _cardImagesSingleHeight = 300;
  static const int _maxCardTiles = 4;

  /// Set when the widget payload changed while the app was in the background.
  /// The native reload is deferred until the app is resumed so the list is not
  /// replaced while the user is scrolling the home-screen widget.
  static bool _reloadPending = false;

  static Future<void> saveLabels({
    required String untitled,
    required String empty,
    required String listItem,
    required String more,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_labelUntitledKey, untitled);
    await prefs.setString(_labelEmptyKey, empty);
    await prefs.setString(_labelListItemKey, listItem);
    await prefs.setString(_labelMoreKey, more);
  }

  static const List<int> _lightColorsHex = [
    0xFFFFFFFF, // Branco
    0xFFFFCDD2, // Vermelho claro
    0xFFFFE0B2, // Laranja claro
    0xFFFFF9C4, // Amarelo claro
    0xFFC8E6C9, // Verde claro
    0xFFB2DFDB, // Teal claro
    0xFFBBDEFB, // Azul claro
    0xFFC5CAE9, // Light indigo
    0xFFE1BEE7, // Roxo claro
    0xFFF8BBD0, // Rosa claro
    0xFFD7CCC8, // Castanho claro
    0xFFCFD8DC, // Azul-acinzentado claro
    0xFFFFECB3, // Light amber
    0xFFDCEDC8, // Verde-lima claro
    0xFFB2EBF2, // Ciano claro
    0xFFF5F5F5, // Cinzento muito claro
  ];

  /// Dark palette shared with the Flutter UI (editor, home cards) so the
  /// native widget stays in sync with the in-app colors.
  static final List<int> _darkColorsHex = kDarkNotePalette
      .map((color) => color.toARGB32())
      .toList(growable: false);

  /// Deterministic 32-bit FNV-1a hash used as the widget payload version.
  /// `String.hashCode` is not guaranteed to be stable across processes, and
  /// the native side compares this value across app restarts.
  static int _payloadVersion(String payload) {
    var hash = 0x811c9dc5;
    for (final codeUnit in payload.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  // Only one build/write may run at a time. Calls that arrive while a run is
  // in progress are coalesced into a single rerun with the latest parameters:
  // two concurrent updates could otherwise write an older payload after a
  // newer one, leaving widget_data.json stale until the next change.
  static bool _updating = false;
  static bool _rerun = false;
  static AppDatabase? _pendingDb;
  static bool _pendingDark = false;

  /// Syncs active notes with the JSON file shared with the native Android side
  /// [isDark] controls whether light or dark color palette is used for note cards
  /// The widget is a native Android list: the JSON payload is only read by
  /// `KMemoWidgetService.kt`. Writing it on desktop would change nothing and
  /// `HomeWidget.updateWidget` would throw a MissingPluginException.
  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<void> updateWidgetData({
    required AppDatabase db,
    bool isDark = false,
  }) async {
    if (!isSupported) return;
    _pendingDb = db;
    _pendingDark = isDark;
    if (_updating) {
      _rerun = true;
      return;
    }
    _updating = true;
    try {
      do {
        _rerun = false;
        await _updateWidgetDataOnce(db: _pendingDb!, isDark: _pendingDark);
      } while (_rerun);
    } finally {
      _updating = false;
    }
  }

  static Future<void> _updateWidgetDataOnce({
    required AppDatabase db,
    required bool isDark,
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_widgetDataFile');
      final baseDir = (await getApplicationSupportDirectory()).path;
      final isResumed =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      final fileExists = await file.exists();
      await WidgetDebugLog.log(
        'updateWidgetData lifecycle=${WidgetsBinding.instance.lifecycleState?.name} '
        'fileExists=$fileExists',
      );

      // Freeze the widget payload while the app is in the background. The user
      // may be scrolling the home-screen widget; changing the data (or even
      // letting the launcher re-query the service) makes the list jump. The
      // latest data is written and applied when the app is resumed.
      if (!isResumed && fileExists) {
        _reloadPending = true;
        debugPrint('[WidgetService] App not resumed; widget update deferred.');
        await WidgetDebugLog.log('deferred: app not resumed');
        return;
      }

      final allMemos =
          await (db.select(db.memos)
                ..where((t) => t.isArchived.equals(false))
                ..where((t) => t.isDeleted.equals(false)))
              .get();

      final prefs = await SharedPreferences.getInstance();
      // Use the same ordering rule as the home screen (pinned notes first).
      final sortMode = homeSortModeFromName(prefs.getString(kHomeSortModeKey));
      final sortAscending = prefs.getBool(kHomeSortAscendingKey) ?? false;
      allMemos.sort(
        (a, b) => compareMemosForSort(a, b, sortMode, sortAscending),
      );
      final hasMore = allMemos.length > maxNotes;
      final memos = allMemos.take(maxNotes).toList();
      debugPrint(
        '[WidgetService] Active memos: ${allMemos.length}, '
        'shown: ${memos.length}, more: $hasMore',
      );

      final untitledLabel = prefs.getString(_labelUntitledKey) ?? 'Untitled';
      final moreLabel = prefs.getString(_labelMoreKey) ?? 'See more';
      final emptyLabel = prefs.getString(_labelEmptyKey) ?? 'Empty note';
      final listItemLabel =
          prefs.getString(_labelListItemKey) ?? 'Item de lista';
      final strikethroughChecked =
          prefs.getBool('strikethrough_checked') ?? true;
      final autoWrap = prefs.getBool('auto_wrap') ?? false;
      final widgetBgOpacity = prefs.getDouble('widget_bg_opacity') ?? 1.0;
      final widgetCardOpacity = prefs.getDouble('widget_card_opacity') ?? 1.0;

      // Every note's preview is built from the same table: fetch the blocks
      // once and group them, instead of one query per note (this runs on every
      // memo change, including each keystroke in the editor).
      final blocksByMemo = <String, List<Block>>{};
      for (final block in await db.getAllBlocks()) {
        (blocksByMemo[block.memoUuid] ??= <Block>[]).add(block);
      }

      final List<String> idsList = [];
      final List<String> titlesList = [];
      final List<String> previewsList = [];
      final List<int> colorsList = [];
      final List<String> imagesList = [];
      final Map<String, String> cardImages = {};

      for (var memo in memos) {
        idsList.add(memo.uuid);

        final rawTitle = memo.title;
        final baseTitle = rawTitle.trim().isEmpty
            ? untitledLabel
            : rawTitle.trim();
        // Pinned notes are listed first and marked with a pin.
        titlesList.add(memo.isPinned ? '📌 $baseTitle' : baseTitle);

        final colorIndex = memo.colorIndex;
        final palette = isDark ? _darkColorsHex : _lightColorsHex;
        final hexColor = (colorIndex >= 0 && colorIndex < palette.length)
            ? palette[colorIndex]
            : (isDark ? 0xFF1E1E1E : 0xFFFFFFFF);
        colorsList.add(hexColor);

        final blocks = blocksByMemo[memo.uuid] ?? const <Block>[];
        String previewText = '';

        if (blocks.isNotEmpty) {
          final isChecklist = blocks.any((b) => b.type == BlockType.checklist);

          if (isChecklist) {
            // Shows up to 8 items with a checkbox, then "..."
            final sortedBlocks = List<Block>.from(blocks)
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
            final hasMoreThanEight = sortedBlocks.length > 8;
            final visibleBlocks = sortedBlocks.take(8).toList();

            final lines = <String>[];
            for (var block in visibleBlocks) {
              final checked = block.content['checked'] as bool? ?? false;
              final text = block.content['text']?.toString() ?? '';
              final displayText = text.isEmpty ? listItemLabel : text;
              final styledText = (checked && strikethroughChecked)
                  ? displayText.replaceAllMapped(
                      RegExp(r'.'),
                      (m) => '${m.group(0)!}\u0336',
                    )
                  : displayText;
              lines.add('${checked ? '☑' : '☐'} $styledText');
            }
            if (hasMoreThanEight) {
              lines.add('...');
            }
            previewText = lines.join('\n');
          } else {
            // text: shows up to 7 lines + "..." on line 8 (matches maxLines=8 of the preview)
            final contentText = blocks
                .map((b) => b.content['text']?.toString() ?? '')
                .join('\n');
            if (contentText.trim().isEmpty) {
              previewText = '';
            } else {
              final lines = contentText.split('\n');
              final hasMoreThanSeven = lines.length > 7;
              previewText = hasMoreThanSeven
                  ? '${lines.take(7).join('\n')}\n...'
                  : contentText;
            }
          }
        }

        final displayPreview = previewText.isEmpty ? emptyLabel : previewText;
        previewsList.add(displayPreview);

        String? strip;
        try {
          strip = await buildCardImageStrip(memo, baseDir);
        } catch (e) {
          // One unreadable image must not cost the whole widget payload.
          debugPrint('[WidgetService] strip for ${memo.uuid} failed: $e');
        }
        imagesList.add(strip ?? '');
        if (strip != null) cardImages[memo.uuid] = strip;

        debugPrint(
          '[WidgetService] Memo ${memo.uuid}: title="$baseTitle", preview="$displayPreview", color=0x${hexColor.toRadixString(16).padLeft(8, '0')}',
        );
      }

      // Writes JSON file to the application's documents directory
      final widgetPayload = {
        'ids': idsList,
        'titles': titlesList,
        'previews': previewsList,
        'colors': colorsList,
        'images': imagesList,
        'labels': {
          'untitled': untitledLabel,
          'empty': emptyLabel,
          'more': moreLabel,
        },
        'hasMore': hasMore,
        'settings': {
          'autoWrap': autoWrap,
          'strikethroughChecked': strikethroughChecked,
          'dark': isDark,
          'widgetBgOpacity': widgetBgOpacity,
          'widgetCardOpacity': widgetCardOpacity,
        },
      };
      // The version is a deterministic hash of the payload. The native side
      // only reloads the collection when this value changes, so launcher-
      // initiated onUpdate calls with identical data keep the scroll position.
      final payloadJson = jsonEncode(widgetPayload);
      final version = _payloadVersion(payloadJson);
      final json = jsonEncode({...widgetPayload, 'version': version});
      final unchanged = fileExists && await file.readAsString() == json;

      if (!unchanged) {
        await _pruneCardImages(baseDir, notes: idsList);
        await file.writeAsString(json);
        debugPrint('[WidgetService] Widget data written to: ${file.path}');
        debugPrint('[WidgetService] Titles: $titlesList');
        await WidgetDebugLog.log(
          'payload written notes=${memos.length} version=$version',
        );
      }

      // Skip the native reload when nothing changed. Every reload can reset
      // the user's scroll position.
      if (unchanged && !_reloadPending) {
        debugPrint('[WidgetService] Widget data unchanged; skipping reload.');
        await WidgetDebugLog.log('skip: payload unchanged');
        return;
      }

      // Notify the native widget to reload
      await WidgetDebugLog.log(
        'notify widget notes=${memos.length} reloadPending=$_reloadPending',
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: _androidWidgetQualifiedName,
        iOSName: 'KMemoWidgetProvider',
      );
      _reloadPending = false;

      debugPrint(
        '[WidgetService] Widget data synced successfully (${memos.length} notes).',
      );
    } catch (e) {
      debugPrint('[WidgetService] error syncing widget: $e');
      await WidgetDebugLog.log('error: $e');
    }
  }

  /// Builds (or reuses) the image strip the widget shows at the top of a card.
  ///
  /// One image fills the width; several share it as equal tiles, up to four,
  /// and the last one carries a "+N". The file is named after a hash of the
  /// attachment list, so an unchanged note reuses it and a changed one gets a
  /// new strip. Returns null when the note has no image available, and the
  /// widget then keeps the layout without a strip.
  /// Visible for tests: the widget is Android-only and cannot run here.
  static Future<String?> buildCardImageStrip(Memo memo, String baseDir) async {
    final paths = attachmentPathsFromJson(memo.imageAttachments);
    if (paths.isEmpty) return null;

    final single = paths.length == 1;
    final relative = p.join(
      _cardImagesDir,
      '${memo.uuid}_${_payloadVersion(paths.join('|'))}.jpg',
    );
    final target = File(p.join(baseDir, relative));
    // The hash names the file: an unchanged note reuses it without decoding
    // a single thumbnail (this runs on every widget update, including each
    // keystroke in the editor).
    if (target.existsSync()) return relative;

    final service = ImageAttachmentService(baseDir: baseDir);
    final tiles = <img.Image>[];
    for (final stored in paths.take(_maxCardTiles)) {
      final thumbnail = File(service.thumbnailPath(stored));
      final full = File(service.resolve(stored));
      final file = thumbnail.existsSync()
          ? thumbnail
          : (full.existsSync() ? full : null);
      if (file == null) continue;
      try {
        final decoded = img.decodeImage(file.readAsBytesSync());
        if (decoded != null) tiles.add(decoded);
      } catch (_) {
        // A damaged thumbnail only costs the strip, not the widget.
      }
    }
    if (tiles.isEmpty) return null;

    final width = _cardImagesWidth;
    final height = single ? _cardImagesSingleHeight : _cardImagesHeight;
    final tileWidth = width ~/ tiles.length;
    final canvas = img.Image(width: width, height: height);
    img.fill(canvas, color: img.ColorRgb8(45, 45, 45));

    for (var i = 0; i < tiles.length; i++) {
      final source = tiles[i];
      final aspect = tileWidth / height;
      var cropWidth = source.width;
      var cropHeight = source.height;
      if (source.width / source.height > aspect) {
        cropWidth = (source.height * aspect).round();
      } else {
        cropHeight = (source.width / aspect).round();
      }
      final cropped = img.copyCrop(
        source,
        x: (source.width - cropWidth) ~/ 2,
        y: (source.height - cropHeight) ~/ 2,
        width: cropWidth,
        height: cropHeight,
      );
      final scaled = img.copyResize(
        cropped,
        width: tileWidth,
        height: height,
        interpolation: img.Interpolation.average,
      );
      img.compositeImage(canvas, scaled, dstX: i * tileWidth, dstY: 0);
    }

    final hidden = paths.length - tiles.length;
    if (hidden > 0) {
      final left = (tiles.length - 1) * tileWidth;
      img.fillRect(
        canvas,
        x1: left,
        y1: 0,
        x2: width - 1,
        y2: height - 1,
        color: img.ColorRgba8(0, 0, 0, 140),
      );
      img.drawString(
        canvas,
        '+$hidden',
        font: img.arial24,
        x: left + (tileWidth - 24) ~/ 2,
        y: height ~/ 2 - 12,
        color: img.ColorRgb8(255, 255, 255),
      );
    }

    await target.parent.create(recursive: true);
    await target.writeAsBytes(
      Uint8List.fromList(img.encodeJpg(canvas, quality: 80)),
      flush: true,
    );
    canvas.clear();
    await _pruneCardImages(baseDir, notes: [memo.uuid], keep: target);
    return relative;
  }

  /// Deletes card strips that are no longer used.
  ///
  /// With [keep] (one note just generated a strip) its older hashes go; without
  /// it, every strip whose note is not in [notes] goes.
  static Future<void> _pruneCardImages(
    String baseDir, {
    required List<String> notes,
    File? keep,
  }) async {
    try {
      final folder = Directory(p.join(baseDir, _cardImagesDir));
      if (!folder.existsSync()) return;
      await for (final entry in folder.list()) {
        if (entry is! File) continue;
        if (keep != null && entry.path == keep.path) continue;
        final noteUuid = p.basename(entry.path).split('_').first;
        final liveNote = notes.contains(noteUuid);
        if (keep != null ? liveNote : !liveNote) {
          await entry.delete();
        }
      }
    } catch (_) {
      // A read-only folder only costs a stale file.
    }
  }
}
