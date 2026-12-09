// lib/ui/widgets/sort_filter_sheet.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../models/home_sort.dart';
import '../../models/tag_palette.dart';
import '../../providers/memo_provider.dart';
import 'tag_count_badge.dart';

/// Opens the combined sort and tag filter panel.
///
/// The panel stays open after a choice, so the order and the tag can be
/// adjusted in one visit. [onTagSelected] receives the chosen tag, or null for
/// "all notes"; the caller owns the filter state and the search rerun.
Future<void> showSortFilterSheet(
  BuildContext context, {
  required ValueChanged<Tag?> onTagSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SortFilterSheet(onTagSelected: onTagSelected),
  );
}

class _SortFilterSheet extends StatefulWidget {
  const _SortFilterSheet({required this.onTagSelected});

  final ValueChanged<Tag?> onTagSelected;

  @override
  State<_SortFilterSheet> createState() => _SortFilterSheetState();
}

class _SortFilterSheetState extends State<_SortFilterSheet> {
  late final Future<List<TagWithCount>> _tags;

  @override
  void initState() {
    super.initState();
    _tags = context.read<MemoProvider>().allTagsWithCounts();
  }

  Widget _sectionHeader(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _sortOption(
    BuildContext context,
    MemoProvider provider,
    HomeSortMode mode,
    String label,
  ) {
    final selected = provider.sortMode == mode;
    return ListTile(
      dense: true,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(label),
      onTap: () => unawaited(provider.setSortMode(mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<MemoProvider>();
    final activeTag = provider.activeTag;
    final counts = provider.tagNoteCounts;
    final theme = Theme.of(context);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.sortAndFilter,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _sectionHeader(context, l10n.sortBy),
            _sortOption(
              context,
              provider,
              HomeSortMode.updated,
              l10n.sortByUpdated,
            ),
            _sortOption(
              context,
              provider,
              HomeSortMode.created,
              l10n.sortByCreated,
            ),
            _sortOption(
              context,
              provider,
              HomeSortMode.custom,
              l10n.sortByCustom,
            ),
            if (provider.sortMode != HomeSortMode.custom)
              SwitchListTile(
                dense: true,
                secondary: Icon(
                  provider.sortAscending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                ),
                title: Text(
                  provider.sortAscending ? l10n.ascending : l10n.descending,
                ),
                value: provider.sortAscending,
                onChanged: (value) =>
                    unawaited(provider.setSortAscending(value)),
              ),
            const Divider(height: 24),
            _sectionHeader(context, l10n.filterByTag),
            ListTile(
              key: const Key('filter_sheet_all'),
              leading: const Icon(Icons.notes),
              title: Text(l10n.allNotes),
              trailing: activeTag == null ? const Icon(Icons.check) : null,
              onTap: () => widget.onTagSelected(null),
            ),
            FutureBuilder<List<TagWithCount>>(
              future: _tags,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final tags = snapshot.data ?? const <TagWithCount>[];
                if (tags.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.noTags,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final entry in tags)
                      _tagRow(context, entry.tag, activeTag, counts),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _tagRow(
    BuildContext context,
    Tag tag,
    Tag? activeTag,
    Map<String, int> counts,
  ) {
    final theme = Theme.of(context);
    final count = counts[tag.id] ?? 0;
    final active = activeTag?.id == tag.id;
    final tagColor = tagColorAt(tag.color);
    return ListTile(
      key: ValueKey('filter_sheet_tag_${tag.id}'),
      leading: Icon(
        tag.color == null ? Icons.sell_outlined : Icons.sell,
        size: 20,
        color: tagColor ?? theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(tag.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0)
            TagCountBadge(
              key: ValueKey('filter_sheet_badge_${tag.id}'),
              // The badge keeps the neutral colours of a tag without a
              // colour; the icon and the selected row carry the tag colour.
              colorIndex: null,
              count: count,
            ),
          // The check slot is reserved on every row, so the count keeps the
          // same right edge whether the tag is selected or not.
          const SizedBox(width: 8),
          SizedBox(
            width: 20,
            child: active ? const Icon(Icons.check, size: 20) : null,
          ),
        ],
      ),
      onTap: () => widget.onTagSelected(active ? null : tag),
    );
  }
}
