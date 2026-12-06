// lib/ui/widgets/tag_count_badge.dart

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/tag_palette.dart';

/// The count of active notes that carry a tag.
///
/// A small pill in the tag colour, or in neutral colours when [colorIndex] is
/// null. The drawer keeps it neutral and only tints the tag icon, so the count
/// looks the same for every tag. The caller decides whether a zero count is
/// worth showing.
class TagCountBadge extends StatelessWidget {
  const TagCountBadge({
    super.key,
    required this.colorIndex,
    required this.count,
  });

  final int? colorIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tagColor = tagColorAt(colorIndex);
    final background = tagColor ?? theme.colorScheme.surfaceContainerHighest;
    final foreground = tagColor == null
        ? theme.colorScheme.onSurfaceVariant
        : ThemeData.estimateBrightnessForColor(tagColor) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final label = count > 99 ? '99+' : '$count';

    return Semantics(
      label: AppLocalizations.of(context)!.tagsNoteCount(count),
      // The intrinsic width keeps the badge at its text width inside a
      // ListTile trailing; without it the alignment expands the container to
      // the whole trailing slot.
      child: IntrinsicWidth(
        child: Container(
          // A fixed height keeps the badge a small circle instead of a tall
          // pill inside a ListTile.
          height: 18,
          constraints: const BoxConstraints(minWidth: 18),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(9),
          ),
          child: ExcludeSemantics(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.1,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
