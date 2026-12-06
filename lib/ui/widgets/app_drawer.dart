// lib/ui/widgets/app_drawer.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../models/tag_palette.dart';
import '../../providers/memo_provider.dart';
import 'tag_count_badge.dart';

/// Top-level destinations that own the drawer.
///
/// Tags and Settings are reached from the drawer but keep their back button;
/// their pages do not show the drawer, so they are not a "current section"
/// there.
/// Whether the tag list under "Tags" is expanded. The value survives a
/// restart; the chevron remains the way to collapse it.
const String kTagsDrawerExpandedKey = 'tags_drawer_expanded';

enum AppSection {
  notes('/'),
  archive('/archive'),
  tags('/tags'),
  trash('/trash'),
  settings('/settings');

  const AppSection(this.route);

  final String route;
}

/// The drawer shared by the notes, archive and trash pages.
///
/// The current section is highlighted. The archive and trash pages switch
/// between each other, while "Notes" returns to the root. The tag list is a
/// shortcut to the home filter: outside the home it sets the filter and
/// returns to the notes.
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key, required this.currentSection});

  final AppSection currentSection;

  @override
  State<AppDrawer> createState() => AppDrawerState();
}

class AppDrawerState extends State<AppDrawer> {
  bool _tagsExpanded = false;
  List<TagWithCount>? _drawerTags;
  bool _drawerTagsLoading = false;
  bool _userToggled = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollHintTimer;
  bool _showScrollHint = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreTagsExpanded());
  }

  @override
  void dispose() {
    _scrollHintTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  /// Flashes the scrollbar for a moment when the drawer opens.
  ///
  /// The hint is skipped when the list fits the screen, so an irrelevant bar
  /// never appears. Once the flash ends the scrollbar keeps the default
  /// behavior: it shows while the user scrolls and fades when they stop.
  void flashScrollbar() {
    _scrollHintTimer?.cancel();
    _scheduleScrollHint(0);
  }

  void _scheduleScrollHint(int attempt) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isDrawerOpen) return;
      final position = _scrollController.hasClients
          ? _scrollController.position
          : null;
      if (position == null || position.maxScrollExtent <= 0) {
        // The drawer opens before the tag list has been laid out, so give the
        // next frames a chance before deciding that there is no scroll.
        if (attempt < 3) {
          _scheduleScrollHint(attempt + 1);
        } else if (_showScrollHint) {
          setState(() => _showScrollHint = false);
        }
        return;
      }
      if (!_showScrollHint) setState(() => _showScrollHint = true);
      _scrollHintTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _showScrollHint = false);
      });
    });
  }

  bool get _isDrawerOpen => Scaffold.maybeOf(context)?.isDrawerOpen ?? false;

  Future<void> _restoreTagsExpanded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expanded = prefs.getBool(kTagsDrawerExpandedKey) ?? false;
      if (!mounted || _userToggled || !expanded) return;
      setState(() => _tagsExpanded = true);
      unawaited(_loadDrawerTags());
    } catch (_) {
      // A read failure leaves the drawer collapsed.
    }
  }

  Future<void> _saveTagsExpanded(bool expanded) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kTagsDrawerExpandedKey, expanded);
    } catch (_) {
      // The drawer still works for this session.
    }
  }

  void _selectSection(AppSection section) {
    final nav = Navigator.of(context);
    nav.pop();
    if (section == widget.currentSection) return;
    if (section == AppSection.notes) {
      nav.popUntil((route) => route.isFirst);
      return;
    }
    if (section == AppSection.tags || section == AppSection.settings) {
      // These pages keep their back button, so they are pushed and the back
      // returns to the archive or trash the user came from.
      nav.pushNamed(section.route);
      return;
    }
    // Archive and trash are the drawer sections: one level above the home,
    // and replacing the other keeps the system back returning to the home.
    if (widget.currentSection == AppSection.notes) {
      nav.pushNamed(section.route);
    } else {
      nav.pushReplacementNamed(section.route);
    }
  }

  void _selectTag(Tag tag) {
    final provider = context.read<MemoProvider>();
    final current = provider.activeTag;
    provider.setActiveTag(current?.id == tag.id ? null : tag);
    final nav = Navigator.of(context);
    nav.pop();
    if (widget.currentSection != AppSection.notes) {
      nav.popUntil((route) => route.isFirst);
    }
  }

  Future<void> _loadDrawerTags() async {
    if (_drawerTagsLoading) return;
    setState(() => _drawerTagsLoading = true);
    try {
      final tags = await context.read<MemoProvider>().allTagsWithCounts();
      if (!mounted) return;
      setState(() => _drawerTags = tags);
      if (_isDrawerOpen) flashScrollbar();
    } finally {
      if (mounted) setState(() => _drawerTagsLoading = false);
    }
  }

  void _toggleTagsExpanded() {
    _userToggled = true;
    final expanded = !_tagsExpanded;
    setState(() => _tagsExpanded = expanded);
    unawaited(_saveTagsExpanded(expanded));
    if (expanded && _drawerTags == null && !_drawerTagsLoading) {
      unawaited(_loadDrawerTags());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<MemoProvider>();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Drawer(
      child: ScrollbarTheme(
        data: ScrollbarThemeData(
          // A muted thumb blends with the drawer in both themes; the default
          // light grey stood out too much on the dark background.
          thumbColor: WidgetStatePropertyAll(
            theme.colorScheme.onSurface.withValues(alpha: 0.25),
          ),
        ),
        child: Scrollbar(
          controller: _scrollController,
          // The bar is shown for a moment when the drawer opens, then fades.
          // While the user scrolls, the default behavior brings it back and
          // fades it again; a list that fits never draws one.
          thumbVisibility: _showScrollHint,
          interactive: true,
          child: ListView(
            controller: _scrollController,
            // The drawer header stays full bleed at the top. The bottom inset
            // keeps the last entries above the system navigation bar once the
            // list is scrolled to the end.
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewPaddingOf(context).bottom,
            ),
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF3B2E1E) : Colors.amber,
                ),
                child: Text(
                  'kMemo',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _sectionTile(
                theme,
                AppSection.notes,
                Icons.lightbulb_outline,
                l10n.notes,
              ),
              _sectionTile(
                theme,
                AppSection.archive,
                Icons.archive_outlined,
                l10n.archiveScreen,
              ),
              _tagsTile(theme, l10n),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: _tagsExpanded
                    ? _buildDrawerTags(provider)
                    : const SizedBox.shrink(),
              ),
              _sectionTile(
                theme,
                AppSection.trash,
                Icons.delete_outline,
                l10n.trash,
              ),
              _sectionTile(
                theme,
                AppSection.settings,
                Icons.settings_outlined,
                l10n.settings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTile(
    ThemeData theme,
    AppSection section,
    IconData icon,
    String label,
  ) {
    final selected = widget.currentSection == section;
    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      selectedColor: theme.colorScheme.onSecondaryContainer,
      leading: Icon(icon),
      title: Text(
        label,
        style: selected ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
      onTap: () => _selectSection(section),
    );
  }

  Widget _tagsTile(ThemeData theme, AppLocalizations l10n) {
    final selected = widget.currentSection == AppSection.tags;
    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      selectedColor: theme.colorScheme.onSecondaryContainer,
      leading: const Icon(Icons.sell_outlined),
      title: Text(
        l10n.tags,
        style: selected ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
      trailing: IconButton(
        tooltip: _tagsExpanded ? l10n.hideTags : l10n.showTags,
        icon: Icon(_tagsExpanded ? Icons.expand_less : Icons.expand_more),
        onPressed: _toggleTagsExpanded,
      ),
      onLongPress: _toggleTagsExpanded,
      onTap: () => _selectSection(AppSection.tags),
    );
  }

  Widget _buildDrawerTags(MemoProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (_drawerTagsLoading && _drawerTags == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(56, 8, 16, 8),
        child: SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final tags = _drawerTags;
    if (tags == null || tags.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(56, 4, 16, 8),
        child: Text(
          l10n.noTags,
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final counts = provider.tagNoteCounts;
    final active = provider.activeTag;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in tags)
          _buildDrawerTagRow(
            provider,
            entry.tag,
            counts[entry.tag.id] ?? 0,
            active,
          ),
      ],
    );
  }

  Widget _buildDrawerTagRow(
    MemoProvider provider,
    Tag tag,
    int count,
    Tag? active,
  ) {
    final theme = Theme.of(context);
    final tagColor = tagColorAt(tag.color);
    final isActive = active?.id == tag.id;
    return ListTile(
      key: ValueKey('drawer_tag_${tag.id}'),
      dense: true,
      contentPadding: const EdgeInsets.only(left: 56, right: 16),
      leading: Icon(
        tag.color == null ? Icons.sell_outlined : Icons.sell,
        size: 18,
        color: tagColor ?? theme.colorScheme.onSurfaceVariant,
      ),
      // The count follows the name instead of sitting at the far edge, so a
      // tag with notes does not stretch the row across the whole drawer.
      // The badge keeps the neutral colours of a tag without a colour; the
      // icon and the selected row carry the tag colour.
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              tag.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 8),
            TagCountBadge(
              key: ValueKey('drawer_tag_badge_${tag.id}'),
              colorIndex: null,
              count: count,
            ),
          ],
        ],
      ),
      tileColor: isActive
          ? (tagColor ?? theme.colorScheme.primary).withValues(alpha: 0.14)
          : null,
      onTap: () => _selectTag(tag),
    );
  }
}
