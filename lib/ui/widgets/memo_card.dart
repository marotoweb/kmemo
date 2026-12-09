// lib/ui/widgets/memo_card.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../database/database.dart';
import '../../models/background_images.dart';
import '../../models/date_time_format.dart';
import '../../models/note_palette.dart';
import '../../models/tag_palette.dart';
import '../../providers/memo_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/image_attachment_service.dart';
import '../../services/link_preview_service.dart';
import 'highlighted_text.dart';
import 'package:kmemo/l10n/app_localizations.dart';

class MemoCard extends StatelessWidget {
  final Memo memo;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String searchQuery;
  final List<Tag> tags;

  const MemoCard({
    super.key,
    required this.memo,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    this.searchQuery = '',
    this.tags = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final strikethroughChecked = context
        .watch<ThemeProvider>()
        .strikethroughChecked;
    final showLinkPreviews = context.watch<ThemeProvider>().showLinkPreviews;
    final autoWrap = context.watch<ThemeProvider>().autoWrap;

    final List<Color> lightColorsPalette = [
      Colors.white,
      Colors.red.shade50,
      Colors.orange.shade50,
      Colors.yellow.shade50,
      Colors.green.shade50,
      Colors.teal.shade50,
      Colors.blue.shade50,
      Colors.indigo.shade50,
      Colors.purple.shade50,
      Colors.pink.shade50,
      Colors.brown.shade50,
      Colors.blueGrey.shade50,
      Colors.amber.shade100,
      Colors.lightGreen.shade100,
      Colors.cyan.shade50,
      Color(0xFFF5F5F5),
    ];

    final colorsPalette = isDarkMode ? kDarkNotePalette : lightColorsPalette;

    final cardColor = isSelected
        ? (isDarkMode ? Color(0xFF4A3810) : Colors.amber.shade50)
        : (memo.colorIndex < colorsPalette.length
              ? colorsPalette[memo.colorIndex]
              : (isDarkMode ? Color(0xFF1E1E1E) : Colors.white));

    // When a background image is set, it is painted inside the card
    // decoration and the text must stay light over it, regardless of theme.
    final bgImagePath = noteBackgroundImagePath(memo.bgImageIndex);
    final hasBgImage = bgImagePath != null;

    // A translucent scrim darkens the image (see the decoration below) so the
    // white text stays readable on both light and dark images.
    final textColor = hasBgImage
        ? Colors.white
        : (isDarkMode ? Colors.white70 : Colors.black87);
    final subtitleColor = hasBgImage
        ? Colors.white70
        : (isDarkMode ? Colors.white60 : Colors.black45);
    final mutedTextColor = hasBgImage
        ? Colors.white60
        : (isDarkMode ? Colors.white38 : Colors.black38);

    List<String> images = [];
    try {
      images = List<String>.from(jsonDecode(memo.imageAttachments));
    } catch (_) {}

    // Blocks come from the provider's warmed cache, so scrolling never
    // triggers a SQLite query and the card height stays stable.
    final blocks =
        context.read<MemoProvider>().cachedBlocksFor(memo.uuid) ??
        const <Block>[];
    final memoText = blocks
        .map((b) => b.content['text']?.toString() ?? '')
        .join('\n');

    // Previews are read synchronously from the preloaded cache, so the card
    // never grows after layout (which caused scroll jumps).
    final linkPreview = showLinkPreviews
        ? _firstCachedPreview(memo, memoText)
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: cardColor,
          image: bgImagePath == null
              ? null
              : DecorationImage(
                  image: AssetImage(bgImagePath),
                  fit: BoxFit.cover,
                  // Darken the image so white text stays readable.
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.30),
                    BlendMode.darken,
                  ),
                  // Missing asset: keep the selected color as fallback.
                  onError: (exception, stackTrace) {},
                ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isDarkMode ? Colors.amber.shade400 : Colors.amber.shade700)
                : (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
            width: isSelected ? 2.5 : 1,
          ),
        ),
        child: ClipRRect(
          // The decoration rounds the card, but a child (the image strip at
          // the top) is not clipped by it. Without this, the strip paints
          // square corners over the rounded card.
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            onLongPress: onLongPress,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (images.isNotEmpty) _CardImagesPreview(paths: images),
                Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isSelected) ...[
                        Padding(
                          padding: EdgeInsets.only(top: 2.0),
                          child: Icon(
                            Icons.check_circle,
                            color: isDarkMode
                                ? Colors.amber.shade400
                                : Colors.amber.shade800,
                            size: 22,
                          ),
                        ),
                        SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (memo.title.isNotEmpty || memo.isPinned) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (memo.isPinned)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        right: 4,
                                        top: 2,
                                      ),
                                      child: Icon(
                                        Icons.push_pin,
                                        size: 14,
                                        color: subtitleColor,
                                      ),
                                    ),
                                  Expanded(
                                    child: HighlightedText(
                                      text: memo.title,
                                      query: searchQuery,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                      // Automatic line wrapping applies to titles too.
                                      maxLines: autoWrap ? null : 1,
                                      overflow: autoWrap
                                          ? TextOverflow.clip
                                          : TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                            ],
                            Builder(
                              builder: (context) {
                                if (blocks.isEmpty) {
                                  return SizedBox.shrink();
                                }
                                final isChecklist = blocks.any(
                                  (b) => b.type == BlockType.checklist,
                                );
                                if (isChecklist) {
                                  final sortedBlocks = List<Block>.from(blocks)
                                    ..sort(
                                      (a, b) =>
                                          a.sortOrder.compareTo(b.sortOrder),
                                    );
                                  final hasMoreThanEight =
                                      sortedBlocks.length > 8;
                                  final visibleBlocks = sortedBlocks
                                      .take(8)
                                      .toList();
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 6.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ...visibleBlocks.map((block) {
                                          final checked =
                                              block.content['checked']
                                                  as bool? ??
                                              false;
                                          final text =
                                              block.content['text']
                                                  ?.toString() ??
                                              '';
                                          return Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                checked
                                                    ? Icons.check_box_outlined
                                                    : Icons
                                                          .check_box_outline_blank,
                                                size: 14,
                                                color: checked
                                                    ? mutedTextColor
                                                    : subtitleColor,
                                              ),
                                              SizedBox(width: 6),
                                              Expanded(
                                                child: HighlightedText(
                                                  text: text.isEmpty
                                                      ? AppLocalizations.of(
                                                          context,
                                                        )!.listItem
                                                      : text,
                                                  query: searchQuery,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: checked
                                                        ? mutedTextColor
                                                        : textColor,
                                                    decoration:
                                                        (checked &&
                                                            strikethroughChecked)
                                                        ? TextDecoration
                                                              .lineThrough
                                                        : TextDecoration.none,
                                                  ),
                                                  maxLines: autoWrap ? null : 1,
                                                  overflow: autoWrap
                                                      ? TextOverflow.clip
                                                      : TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          );
                                        }),
                                        if (hasMoreThanEight)
                                          Padding(
                                            padding: EdgeInsets.only(
                                              left: 20.0,
                                              top: 2.0,
                                            ),
                                            child: Text(
                                              '...',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: subtitleColor,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                } else {
                                  final contentText = blocks
                                      .map(
                                        (b) =>
                                            b.content['text']?.toString() ?? '',
                                      )
                                      .join('\n');
                                  if (contentText.trim().isEmpty) {
                                    return SizedBox.shrink();
                                  }
                                  final lines = contentText.split('\n');
                                  final hasMoreThanEight = lines.length > 8;
                                  final visibleText = hasMoreThanEight
                                      ? '${lines.take(8).join('\n')}\n...'
                                      : contentText;
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 6.0),
                                    child: HighlightedText(
                                      text: visibleText,
                                      query: searchQuery,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: textColor,
                                        height: 1.3,
                                      ),
                                      maxLines: 9,
                                      overflow: TextOverflow.clip,
                                    ),
                                  );
                                }
                              },
                            ),
                            if (linkPreview != null)
                              _CardLinkPreview(
                                preview: linkPreview,
                                textColor: textColor,
                                subtitleColor: subtitleColor,
                              ),
                            if (tags.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              _CardTags(tags: tags, textColor: textColor),
                            ],
                            Text(
                              AppLocalizations.of(context)!.updatedOn(
                                _formatDate(context, memo.updatedAt),
                              ),
                              style: TextStyle(
                                fontSize: 10,
                                color: hasBgImage
                                    ? Colors.white60
                                    : (isDarkMode
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return formatNoteDateTime(
      date,
      dateChoice: themeProvider.dateFormat,
      timeChoice: themeProvider.timeFormat,
      languageCode: Localizations.localeOf(context).languageCode,
      includeYear: false,
    );
  }

  /// First cached preview that was not removed by the user, read synchronously.
  LinkPreview? _firstCachedPreview(Memo memo, String text) {
    final removed = _removedUrls(memo);
    for (final url in LinkPreviewService.extractUrls(text)) {
      if (removed.contains(url)) continue;
      final preview = LinkPreviewService.cachedPreviewSync(url);
      if (preview != null) return preview;
    }
    return null;
  }

  /// The note's hidden preview cards, stored in the synced payload.
  Set<String> _removedUrls(Memo memo) {
    final raw = memo.removedLinkPreviews;
    if (raw == null || raw.isEmpty) return const {};
    try {
      return Set<String>.from(jsonDecode(raw));
    } catch (_) {
      return const {};
    }
  }
}

/// Image strip at the top of a note card.
///
/// One attachment fills the card width; several share it as square tiles, up to
/// four, and the last one carries a "+N" when the note has more. The strip is
/// independent from the note's background image, which keeps painting the card
/// behind the text.
class _CardImagesPreview extends StatelessWidget {
  const _CardImagesPreview({required this.paths});

  /// Attachment paths exactly as stored in the note.
  final List<String> paths;

  static const double _singleHeight = 160;
  static const double _stripHeight = 84;
  static const int _maxTiles = 4;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    // A single image fills the card width, so it is decoded from the full file
    // at the screen resolution: the thumbnail would be stretched.
    final singleWidth = (media.size.width * media.devicePixelRatio)
        .round()
        .clamp(600, 1440);
    // The card also clips its content, but the strip gets its own rounded top
    // corners so it does not depend on the decoration's clip behaviour.
    const topCorners = BorderRadius.vertical(top: Radius.circular(12));
    if (paths.length == 1) {
      return ClipRRect(
        borderRadius: topCorners,
        child: SizedBox(
          height: _singleHeight,
          width: double.infinity,
          child: _tile(
            paths.first,
            isDarkMode,
            useFullImage: true,
            cacheWidth: singleWidth,
          ),
        ),
      );
    }

    final visible = paths.take(_maxTiles).toList();
    final hidden = paths.length - visible.length;
    return ClipRRect(
      borderRadius: topCorners,
      child: SizedBox(
        height: _stripHeight,
        child: Row(
          children: [
            for (var i = 0; i < visible.length; i++)
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _tile(
                      visible[i],
                      isDarkMode,
                      useFullImage: false,
                      cacheWidth: 320,
                    ),
                    if (i == visible.length - 1 && hidden > 0)
                      ColoredBox(
                        color: Colors.black54,
                        child: Center(
                          child: Text(
                            '+$hidden',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    String stored,
    bool isDarkMode, {
    required bool useFullImage,
    required int cacheWidth,
  }) {
    final service = ImageAttachmentService();
    final thumbnail = service.thumbnailPath(stored);
    final full = service.resolve(stored);
    final file = useFullImage
        ? (File(full).existsSync()
              ? File(full)
              : (File(thumbnail).existsSync() ? File(thumbnail) : null))
        : (File(thumbnail).existsSync()
              ? File(thumbnail)
              : (File(full).existsSync() ? File(full) : null));

    if (file == null) {
      // The note arrived before its file: keep the slot so the card does not
      // jump when the image lands.
      return Container(
        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
        child: Icon(
          Icons.image_outlined,
          size: 22,
          color: isDarkMode ? Colors.white38 : Colors.black26,
        ),
      );
    }
    return Image.file(
      file,
      fit: BoxFit.cover,
      // The single image is decoded at the card width; a tile from the 640 px
      // thumbnail at a little more than its own size.
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stackTrace) => Container(
        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
        child: Icon(
          Icons.broken_image_outlined,
          size: 22,
          color: isDarkMode ? Colors.white38 : Colors.black26,
        ),
      ),
    );
  }
}

/// Shows the first cached link preview of a note at the bottom of its card.
/// Reads local cache only; no network requests are made here.
class _CardLinkPreview extends StatelessWidget {
  final LinkPreview preview;
  final Color textColor;
  final Color subtitleColor;

  const _CardLinkPreview({
    required this.preview,
    required this.textColor,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDarkMode
        ? Colors.grey.shade800
        : Colors.grey.shade200;
    return Padding(
      padding: EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: preview.localImagePath != null
                ? Image.file(
                    File(preview.localImagePath!),
                    width: 40,
                    height: 40,
                    cacheWidth: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 40,
                      height: 40,
                      color: placeholderColor,
                      child: Icon(Icons.link, size: 18, color: subtitleColor),
                    ),
                  )
                : Container(
                    width: 40,
                    height: 40,
                    color: placeholderColor,
                    child: Icon(Icons.link, size: 18, color: subtitleColor),
                  ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  preview.siteName,
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTags extends StatelessWidget {
  const _CardTags({required this.tags, required this.textColor});

  final List<Tag> tags;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final visible = tags.take(4).toList();
    final muted = textColor.withValues(alpha: 0.75);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final tag in visible)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: (tagColorAt(tag.color) ?? muted).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: (tagColorAt(tag.color) ?? muted).withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sell,
                  size: 11,
                  color: tagColorAt(tag.color) ?? muted,
                ),
                const SizedBox(width: 3),
                Text(tag.name, style: TextStyle(fontSize: 11, color: muted)),
              ],
            ),
          ),
        if (tags.length > visible.length)
          Text(
            '+${tags.length - visible.length}',
            style: TextStyle(fontSize: 11, color: muted),
          ),
      ],
    );
  }
}
