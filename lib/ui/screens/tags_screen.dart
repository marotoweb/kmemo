// lib/ui/screens/tags_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../models/tag_palette.dart';
import '../../providers/memo_provider.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/settings_widgets.dart';

/// The tags of the library: create, rename, recolour and delete.
///
/// The tags on a note are edited in the editor; this page owns the vocabulary.
class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  late Future<List<TagWithCount>> _tags;

  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearching = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tags = _load();
  }

  Future<List<TagWithCount>> _load() {
    return Provider.of<MemoProvider>(
      context,
      listen: false,
    ).allTagsWithCounts();
  }

  void _reload() {
    setState(() => _tags = _load());
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    if (_isSearching) {
      _closeSearch();
      return;
    }
    setState(() => _isSearching = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _search.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearching = false;
      _query = '';
    });
  }

  Widget _buildSearchField(bool isDarkMode) {
    final l10n = AppLocalizations.of(context)!;
    final hintColor = isDarkMode ? Colors.white54 : Colors.black45;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide.none,
    );
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _search,
        focusNode: _searchFocus,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: (value) => setState(() => _query = value),
        style: TextStyle(fontSize: 15, color: textColor),
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.searchTags,
          hintStyle: TextStyle(fontSize: 15, color: hintColor),
          prefixIcon: Icon(Icons.search, size: 20, color: hintColor),
          filled: true,
          fillColor: isDarkMode
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.black.withValues(alpha: 0.06),
          contentPadding: EdgeInsets.zero,
          border: fieldBorder,
          enabledBorder: fieldBorder,
          focusedBorder: fieldBorder,
        ),
      ),
    );
  }

  Future<void> _edit({TagWithCount? existing}) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<MemoProvider>(context, listen: false);
    final controller = TextEditingController(text: existing?.tag.name ?? '');
    int? color = existing?.tag.color;

    final draft = await showDialog<_TagDraft>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? l10n.newTag : l10n.editTag),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.tagName,
                    hintText: l10n.tagNameHint,
                  ),
                ),
                const SizedBox(height: 8),
                Text(l10n.tagColor, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Tooltip(
                      message: l10n.noColor,
                      child: GestureDetector(
                        onTap: () => setDialogState(() => color = null),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color == null
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Theme.of(context).colorScheme.outline,
                              width: color == null ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            Icons.format_color_reset_outlined,
                            size: 18,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    for (var i = 0; i < kTagPalette.length; i++)
                      GestureDetector(
                        onTap: () => setDialogState(() => color = i),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: kTagPalette[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color == i
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: color == i
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color:
                                      ThemeData.estimateBrightnessForColor(
                                            kTagPalette[i],
                                          ) ==
                                          Brightness.dark
                                      ? Colors.white
                                      : Colors.black87,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                Navigator.pop(context, _TagDraft(name, color));
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (draft == null) return;
    if (!mounted) return;

    try {
      if (existing == null) {
        final tag = await provider.createTag(draft.name, color: draft.color);
        // A name that only differs in case or accents resolves to the tag
        // that already exists; the user is told instead of getting a duplicate.
        if (tag.name != draft.name) {
          _showMessage(l10n.tagExists);
        }
      } else {
        await provider.updateTag(
          existing.tag.id,
          name: draft.name,
          color: draft.color,
          clearColor: draft.color == null,
        );
      }
    } on StateError {
      if (!mounted) return;
      _showMessage(l10n.tagExists);
    }
    if (mounted) _reload();
  }

  Future<void> _delete(TagWithCount entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTag),
        content: Text(l10n.deleteTagMessage(entry.count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await Provider.of<MemoProvider>(
      context,
      listen: false,
    ).deleteTag(entry.tag.id);
    if (mounted) _reload();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(buildAppSnackBar(context, message: message));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: !_isSearching,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _isSearching) _closeSearch();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _isSearching ? _buildSearchField(isDarkMode) : Text(l10n.tags),
          actions: [
            IconButton(
              tooltip: _isSearching ? l10n.cancel : l10n.searchTags,
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: _toggleSearch,
            ),
          ],
        ),
        body: Stack(
          children: [
            FutureBuilder<List<TagWithCount>>(
              future: _tags,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(l10n.noTags));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final query = _query.trim().toLowerCase();
                final tags = snapshot.data!
                    .where(
                      (entry) =>
                          query.isEmpty ||
                          entry.tag.name.toLowerCase().contains(query),
                    )
                    .toList();
                if (tags.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noTags,
                      style: TextStyle(
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 220),
                  itemCount: tags.length,
                  itemBuilder: (context, index) {
                    final entry = tags[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SettingsCard(
                        child: ListTile(
                          leading: Icon(
                            Icons.sell,
                            size: 20,
                            color: tagColorAt(entry.tag.color) ?? Colors.grey,
                          ),
                          title: Text(entry.tag.name),
                          subtitle: Text(
                            l10n.tagsNoteCount(entry.count),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDarkMode
                                  ? Colors.grey.shade400
                                  : Colors.grey,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: l10n.deleteTag,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(entry),
                          ),
                          onTap: () => _edit(existing: entry),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            Positioned(
              right: 16,
              // The same offset as the home "+", so the button does not jump
              // between the list and this page.
              bottom: 156,
              child: FloatingActionButton(
                backgroundColor: isDarkMode
                    ? const Color(0xFF3B2E1E)
                    : Colors.amber,
                onPressed: () => _edit(),
                tooltip: l10n.newTag,
                child: Icon(
                  Icons.add,
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagDraft {
  final String name;

  /// Null when the user did not pick a colour: the provider uses the
  /// deterministic default for the name.
  final int? color;

  const _TagDraft(this.name, this.color);
}
