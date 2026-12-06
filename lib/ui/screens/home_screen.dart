// lib/ui/screens/home_screen.dart

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../database/database.dart';
import '../../models/background_images.dart';
import '../../models/home_sort.dart';
import '../../models/note_palette.dart';
import '../../models/tag_palette.dart';
import '../../models/shared_text.dart';
import '../../models/attachment_paths.dart';
import '../../services/image_attachment_service.dart';
import '../../providers/memo_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/memo_card.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/sync_prompts.dart';
import '../widgets/sync_progress_bar.dart';
import '../widgets/swipe_action_card.dart';
import '../widgets/sort_filter_sheet.dart';
import '../widgets/tag_count_badge.dart';
import '../../services/docx_export_service.dart';
import '../share_actions.dart';
import '../../services/widget_service.dart';
import 'memo_detail_screen.dart';
import 'archive_screen.dart';
import 'trash_screen.dart';
import 'settings_screen.dart';
import 'tags_screen.dart';
import 'sync_settings_screen.dart';
import '../sync_date_format.dart';
import '../cloud_export.dart';
import '../sync_message.dart';
import '../trash_messages.dart';
import 'package:kmemo/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Fixed distance of the "+" button from the bottom of the list.
///
/// The sync progress card takes about 110 dp at the bottom, plus a visible gap
/// so the button never looks attached to it. The value is fixed (not measured)
/// on purpose: the button must not move, and the Scaffold lifts its own
/// floating button when a SnackBar appears, which is why this one is drawn
/// inside the body instead.
const double _kFabBottomOffset = 156;

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final List<String> _selectedUuids = [];
  static const MethodChannel _widgetChannel = MethodChannel(
    'com.marotoweb.kmemo/widget',
  );
  bool _isOpeningNote = false;

  // Bottom progress card while the confirmed replacement of remote copies
  // runs, identical to the one in the sync settings page.
  bool _isSyncing = false;

  /// True while the list is being pulled down: the last-sync hint is shown.
  bool _showLastSync = false;
  int _syncDone = 0;
  int _syncTotal = 0;
  // The warnings float at the top and the list reserves their height: at rest
  // the first note starts below them, and scrolling moves it under them.
  final GlobalKey _bannerKey = GlobalKey();
  double _bannerHeight = 0;

  // AppBar search (pill field replacing the title).
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearching = false;
  String _searchQuery = '';
  List<Memo> _searchResults = [];
  Timer? _searchDebounce;

  /// One search query runs at a time. A change that arrives while a query is
  /// in flight is remembered and the query is repeated once it finishes, so the
  /// list always ends up reflecting the latest memo data.
  bool _searchQueryRunning = false;
  bool _searchQueryPending = false;

  // Drawer tag expansion. The list loads when the drawer opens; the counts
  // come from the provider and update while it is open.
  bool _tagsExpanded = false;
  List<TagWithCount>? _drawerTags;
  bool _drawerTagsLoading = false;

  MemoProvider? _memoProvider;

  // Hybrid gesture (reorder-allowed view): long-press + drag reorders;
  // long-press + release without moving toggles multi-selection.
  //
  // The selection is detected from the reorder callbacks instead of the card
  // itself: once the delayed drag starts, the card widget is unmounted, so a
  // Listener on the card never sees the pointer up. onReorderStart only fires
  // for a long-press (never for a scroll), and onReorderEnd reports the drop
  // index, which stays equal to the start index when the finger did not move.
  int? _dragStartIndex;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-run an open search when the memo data changes: the results are a
    // snapshot, so archiving, trashing, restoring or editing a note used to
    // leave stale cards in the list until the user typed again.
    final provider = context.read<MemoProvider>();
    if (!identical(provider, _memoProvider)) {
      _memoProvider?.removeListener(_onMemoDataChanged);
      _memoProvider = provider;
      provider.addListener(_onMemoDataChanged);
    }
    final l10n = AppLocalizations.of(context)!;
    WidgetService.saveLabels(
      untitled: l10n.widgetUntitled,
      empty: l10n.widgetEmptyNote,
      listItem: l10n.listItem,
      more: l10n.widgetMore,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Apply any widget reload deferred before the first frame (the app may
      // still have been reported as backgrounded while starting).
      if (mounted) {
        Provider.of<MemoProvider>(context, listen: false).refreshWidget();
        // Apply the trash retention before the user sees the lists: a note
        // that expired while the app was closed is gone from the trash.
        Provider.of<MemoProvider>(context, listen: false).purgeExpiredTrash();
      }
      // Shared text and the widget launch intent come from the Android
      // activity. On desktop there is no channel to talk to, so nothing is
      // checked there.
      if (WidgetService.isSupported) {
        // Prioritize shared text over pending widget note to avoid
        // overlapping navigation.
        final prefs = await SharedPreferences.getInstance();
        final sharedImages = prefs.getString('kmemo.shared_images');
        final sharedText = prefs.getString('kmemo.shared_text');
        if (sharedImages != null && sharedImages.isNotEmpty) {
          await _checkSharedImages();
        } else if (sharedText != null && sharedText.isNotEmpty) {
          await _checkSharedText();
        } else {
          await _checkWidgetLaunch();
        }
      }
    });
    if (WidgetService.isSupported) _setupWidgetChannel();
  }

  void _setupWidgetChannel() {
    _widgetChannel.setMethodCallHandler((call) async {
      if (call.method == 'openNote') {
        final String? uuid = call.arguments as String?;
        if (uuid != null && uuid.isNotEmpty) {
          debugPrint('[HomeScreen] Widget channel: opening note $uuid');
          await _openNoteFromWidget(uuid);
        }
      } else if (call.method == 'openHome') {
        // The last widget row: leave any editor that is on top.
        debugPrint('[HomeScreen] Widget channel: openHome');
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else if (call.method == 'getPendingNoteUuid') {
        // Android checks here if there is a pending uuid
        final prefs = await SharedPreferences.getInstance();
        final uuid = prefs.getString('flutter.clicked_note_uuid');
        if (uuid != null && uuid.isNotEmpty) {
          await prefs.setString('flutter.clicked_note_uuid', '');
          debugPrint('[HomeScreen] Returning pending UUID: $uuid');
          await _openNoteFromWidget(uuid);
        }
      } else if (call.method == 'createNewNote') {
        debugPrint('[HomeScreen] Widget channel: createNewNote');
        await _createNoteFromWidget();
      } else if (call.method == 'onSharedTextReceived') {
        debugPrint('[HomeScreen] Widget channel: onSharedTextReceived');
        await _checkSharedText();
      } else if (call.method == 'onSharedImagesReceived') {
        debugPrint('[HomeScreen] Widget channel: onSharedImagesReceived');
        await _checkSharedImages();
      }
    });
  }

  Future<void> _openNoteFromWidget(String uuid) async {
    if (_isOpeningNote) {
      debugPrint('[HomeScreen] Already opening note, skipping');
      return;
    }
    _isOpeningNote = true;
    // Resolve the database before awaiting: the context must not be used
    // across an async gap.
    final db = Provider.of<AppDatabase>(context, listen: false);
    // Consume the pending record as soon as the note is opened: it must not
    // survive the session, otherwise the next app start reopens this note.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('flutter.clicked_note_uuid', '');
    final memo = await (db.select(
      db.memos,
    )..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

    if (memo != null && mounted) {
      debugPrint('[HomeScreen] Opening note: $uuid (${memo.title})');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              MemoDetailScreen(memo: memo, fromTrash: memo.isDeleted),
        ),
      ).then((_) {
        // Clear the flag when returning
        _isOpeningNote = false;
        debugPrint('[HomeScreen] Returned from note detail');
      });
    } else {
      _isOpeningNote = false;
    }
  }

  Future<void> _checkWidgetLaunch() async {
    try {
      debugPrint('[HomeScreen] _checkWidgetLaunch called');

      // Check if there is a flag to create a new note
      bool createNewNote = false;
      try {
        createNewNote =
            await _widgetChannel.invokeMethod<bool>('getCreateNoteFlag') ??
            false;
        debugPrint(
          '[HomeScreen] createNewNote from MethodChannel: $createNewNote',
        );
      } catch (e) {
        debugPrint('[HomeScreen] MethodChannel error (getCreateNoteFlag): $e');
      }

      if (createNewNote) {
        if (!mounted) return;
        await _createNoteFromWidget();
        return;
      }

      // Try to get the uuid via MethodChannel (more reliable than SharedPreferences)
      String? clickedUuid;
      try {
        clickedUuid = await _widgetChannel.invokeMethod<String>(
          'getPendingNoteUuid',
        );
        debugPrint('[HomeScreen] UUID from MethodChannel: $clickedUuid');
      } catch (e) {
        debugPrint('[HomeScreen] MethodChannel error: $e');
      }

      // Fallback: try reading directly from SharedPreferences
      if (clickedUuid == null || clickedUuid.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        clickedUuid = prefs.getString('flutter.clicked_note_uuid');
        if (clickedUuid != null && clickedUuid.isNotEmpty) {
          await prefs.setString('flutter.clicked_note_uuid', '');
        }
        debugPrint('[HomeScreen] clickedUuid from prefs: $clickedUuid');
      }

      if (clickedUuid != null && clickedUuid.isNotEmpty) {
        if (!mounted) return;

        // Check if we are already opening the note
        if (_isOpeningNote) {
          debugPrint(
            '[HomeScreen] Already opening note, skipping _checkWidgetLaunch',
          );
          return;
        }

        final db = Provider.of<AppDatabase>(context, listen: false);
        final memo = await (db.select(
          db.memos,
        )..where((t) => t.uuid.equals(clickedUuid!))).getSingleOrNull();

        if (memo != null && mounted) {
          debugPrint('[HomeScreen] Opening note: $clickedUuid (${memo.title})');
          _isOpeningNote = true;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MemoDetailScreen(memo: memo),
            ),
          ).then((_) {
            // Clear the flag when returning
            _isOpeningNote = false;
            debugPrint('[HomeScreen] Returned from note detail');
          });
        } else {
          debugPrint('[HomeScreen] Memo not found for uuid: $clickedUuid');
        }
      } else {
        debugPrint('[HomeScreen] in pending UUID found');
      }
    } catch (e) {
      debugPrint('[HomeScreen] error opening note via widget: $e');
    }
  }

  Future<void> _createNoteFromWidget() async {
    try {
      if (_isOpeningNote) {
        debugPrint(
          '[HomeScreen] Already opening note, skipping _createNoteFromWidget',
        );
        return;
      }
      _isOpeningNote = true;

      final provider = context.read<MemoProvider>();
      final newMemo = await provider.createNewMemo();

      if (!mounted) {
        _isOpeningNote = false;
        return;
      }

      debugPrint('[HomeScreen] Creating new note from widget: ${newMemo.uuid}');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemoDetailScreen(memo: newMemo, isNew: true),
        ),
      ).then((_) {
        _isOpeningNote = false;
        debugPrint('[HomeScreen] Returned from new note detail');
      });
    } catch (e) {
      _isOpeningNote = false;
      debugPrint('[HomeScreen] error creating note via widget: $e');
    }
  }

  /// Sanitizes text received from other apps before storing it in a note.
  String _sanitizeSharedText(String input) {
    // Remove null bytes and other control characters except newline/tab.
    final cleaned = input.replaceAll(
      RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'),
      '',
    );
    // Normalize line endings and collapse excessive blank lines.
    final normalized = cleaned.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = normalized.split('\n');
    final trimmedLines = lines.map((l) => l.trimRight()).toList();
    // Limit total length to avoid huge notes.
    const maxLength = 100000;
    var result = trimmedLines.join('\n').trim();
    if (result.length > maxLength) {
      result = result.substring(0, maxLength);
    }
    return result;
  }

  /// Creates a note from the images another app shared, with their caption.
  ///
  /// The native side copies the content URIs to `<cache>/shared_images` and
  /// sends their absolute paths separated by newlines. Only files inside that
  /// folder are accepted, so a malformed value cannot point the import at
  /// another file, and the copies are deleted once they are imported. A shared
  /// image goes through the same validation and re-encoding as a picked one.
  Future<void> _checkSharedImages() async {
    if (_isOpeningNote) {
      debugPrint('[HomeScreen] Already opening note, skipping shared images');
      return;
    }
    _isOpeningNote = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('kmemo.shared_images');
      if (raw == null || raw.isEmpty) return;
      final caption = prefs.getString('kmemo.shared_images_text') ?? '';
      final sharedCount = raw
          .split('\n')
          .where((path) => path.isNotEmpty)
          .length;
      await prefs.setString('kmemo.shared_images', '');
      await prefs.setString('kmemo.shared_images_text', '');
      await prefs.setString('kmemo.shared_text', '');
      await prefs.setString('flutter.clicked_note_uuid', '');

      final temp = await getTemporaryDirectory();
      final sharedDir = p.join(temp.path, 'shared_images');
      final paths = raw
          .split('\n')
          .where((path) => path.isNotEmpty && p.isWithin(sharedDir, path))
          .where((path) => File(path).existsSync())
          .take(10)
          .toList();
      final sanitizedCaption = _sanitizeSharedText(caption);
      if (paths.isEmpty && sanitizedCaption.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            buildAppSnackBar(
              context,
              message: AppLocalizations.of(
                context,
              )!.imagesAttachFailed('$sharedCount'),
            ),
          );
        }
        return;
      }
      if (!mounted) return;

      final provider = context.read<MemoProvider>();
      final themeProvider = context.read<ThemeProvider>();
      Memo? note;
      try {
        note = await provider.createNoteFromSharedImages(
          sourcePaths: paths,
          maxSide: themeProvider.imageMaxSide,
          // A share has no dialog: "ask" uses the configured maximum.
          resize: themeProvider.imageResizeMode != ImageResizeMode.never,
          caption: sanitizedCaption,
        );
      } finally {
        for (final path in paths) {
          try {
            await File(path).delete();
          } catch (_) {
            // The cache copy is best effort: the note already has its own.
          }
        }
      }
      if (note == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            buildAppSnackBar(
              context,
              message: AppLocalizations.of(
                context,
              )!.imagesAttachFailed('$sharedCount'),
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MemoDetailScreen(memo: note!, isNew: true),
        ),
      );
    } finally {
      _isOpeningNote = false;
    }
  }

  /// Checks if there is text shared from another app and creates a new note with that content.
  Future<void> _checkSharedText() async {
    if (_isOpeningNote) {
      debugPrint('[HomeScreen] Already opening note, skipping shared text');
      return;
    }
    _isOpeningNote = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final sharedText = prefs.getString('kmemo.shared_text');
      debugPrint('[HomeScreen] sharedText from prefs: $sharedText');
      if (sharedText != null && sharedText.isNotEmpty) {
        await prefs.setString('kmemo.shared_text', '');
        // Clear any pending widget note to avoid overlapping navigation
        await prefs.setString('flutter.clicked_note_uuid', '');

        if (!mounted) return;

        final provider = context.read<MemoProvider>();
        final now = DateTime.now().toUtc();

        // Sanitize the shared text: remove control characters, normalize
        // whitespace and limit length to avoid malformed notes.
        final sanitized = _sanitizeSharedText(sharedText);
        if (sanitized.isEmpty) return;

        // Plain text stays text; only real checklist markers become items.
        final parsed = parseSharedText(
          sanitized,
          fallbackTitle: AppLocalizations.of(context)!.sharedNote,
        );

        debugPrint('[HomeScreen] title: "${parsed.title}"');
        debugPrint('[HomeScreen] blocks: ${parsed.blocks.length}');

        final memo = Memo(
          uuid: Uuid().v4(),
          title: parsed.title,
          createdAt: now,
          updatedAt: now,
          isSynced: false,
          colorIndex: 0,
          bgImageIndex: -1,
          imageAttachments: '[]',
          audioAttachments: '[]',
          linkAttachments: '[]',
          isArchived: false,
          isDeleted: false,
          isPinned: false,
          sortIndex: provider.nextTopSortIndex(),
        );

        final List<Block> blocks = [];
        int sortOrder = 0;
        for (final spec in parsed.blocks) {
          final isChecklist = spec.type == SharedTextBlockType.checklist;
          blocks.add(
            Block(
              id: 0,
              uuid: Uuid().v4(),
              memoUuid: memo.uuid,
              type: isChecklist ? BlockType.checklist : BlockType.text,
              content: isChecklist
                  ? {'text': spec.text, 'checked': spec.checked}
                  : {'text': spec.text},
              sortOrder: sortOrder++,
              isDeleted: false,
            ),
          );
        }

        await provider.saveMemo(memo, blocks);

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MemoDetailScreen(memo: memo, isNew: true),
          ),
        );

        debugPrint(
          '[HomeScreen] New note created from shared text: ${parsed.title}',
        );
      }
    } catch (e) {
      debugPrint('[HomeScreen] error processing shared text: $e');
    } finally {
      _isOpeningNote = false;
    }
  }

  @override
  void dispose() {
    _memoProvider?.removeListener(_onMemoDataChanged);
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // the app returned to foreground (e.g. when clicking the widget while already open)
      if (WidgetService.isSupported) {
        _checkWidgetLaunch();
        _checkSharedText();
      }
      // Apply any widget reload that was deferred while the app was in the
      // background (it is deferred to avoid resetting the widget scroll).
      Provider.of<MemoProvider>(context, listen: false).refreshWidget();
      // The app can stay open for days, so the retention is applied again on
      // every return to the foreground.
      Provider.of<MemoProvider>(context, listen: false).purgeExpiredTrash();
    }
  }

  void _toggleSelection(String uuid) {
    if (_selectedUuids.isEmpty && _isSearching) {
      _closeSearch();
    }
    setState(() {
      if (_selectedUuids.contains(uuid)) {
        _selectedUuids.remove(uuid);
      } else {
        _selectedUuids.add(uuid);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedUuids.clear();
    });
  }

  // ---------------------------------------------------------------------------
  // Search (AppBar pill)
  // ---------------------------------------------------------------------------

  void _toggleSearch() {
    if (_isSearching) {
      _closeSearch();
      return;
    }
    setState(() {
      _isSearching = true;
      _selectedUuids.clear();
    });
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchResults = [];
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) _searchResults = [];
    });
    if (query.isEmpty) return;
    _searchDebounce = Timer(const Duration(milliseconds: 200), () {
      unawaited(_runSearch(query));
    });
  }

  /// A memo changed (edit, archive, trash, restore, sync). An open search is
  /// refreshed so cards that no longer match disappear and new matches appear.
  void _onMemoDataChanged() {
    if (!_isSearching || _searchQuery.isEmpty) return;
    unawaited(_runSearch(_searchQuery));
  }

  /// Applies [tag] to the home, or clears the filter with null.
  ///
  /// Tapping the active tag again removes it, both in the drawer and in the
  /// sheet. An open search is rerun so the results keep the new tag.
  void _applyTagFilter(MemoProvider provider, Tag? tag) {
    if (provider.activeTag?.id == tag?.id) {
      provider.setActiveTag(null);
    } else {
      provider.setActiveTag(tag);
    }
    if (_selectedUuids.isNotEmpty) _clearSelection();
    if (_isSearching && _searchQuery.isNotEmpty) {
      unawaited(_runSearch(_searchQuery));
    }
  }

  /// Loads the tag list shown under "Tags" in the drawer.
  Future<void> _loadDrawerTags() async {
    if (_drawerTagsLoading) return;
    setState(() => _drawerTagsLoading = true);
    try {
      final tags = await context.read<MemoProvider>().allTagsWithCounts();
      if (!mounted) return;
      setState(() => _drawerTags = tags);
    } finally {
      if (mounted) setState(() => _drawerTagsLoading = false);
    }
  }

  void _toggleTagsExpanded() {
    setState(() => _tagsExpanded = !_tagsExpanded);
    if (_tagsExpanded && _drawerTags == null && !_drawerTagsLoading) {
      unawaited(_loadDrawerTags());
    }
  }

  /// The tag list that unfolds under "Tags" in the drawer.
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
      title: Text(
        tag.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      // The trailing slot centres the count vertically, like the tag list in
      // the filter sheet. A tag with no active notes has no badge.
      trailing: count > 0
          ? TagCountBadge(
              key: ValueKey('drawer_tag_badge_${tag.id}'),
              colorIndex: tag.color,
              count: count,
            )
          : null,
      tileColor: isActive
          ? (tagColor ?? theme.colorScheme.primary).withValues(alpha: 0.14)
          : null,
      onTap: () {
        Navigator.pop(context);
        _applyTagFilter(provider, tag);
      },
    );
  }

  /// Runs [MemoProvider.searchMemos] for [query], one query at a time. Results
  /// for a query the user already replaced are dropped, and a change that
  /// arrives mid-query repeats the query once it finishes.
  Future<void> _runSearch(String query) async {
    if (query.isEmpty) return;
    final provider = _memoProvider;
    if (provider == null) return;
    if (_searchQueryRunning) {
      _searchQueryPending = true;
      return;
    }
    _searchQueryRunning = true;
    final tagId = provider.activeTagId;
    try {
      final results = await provider.searchMemos(query, tagId: tagId);
      if (!mounted || _searchQuery != query) return;
      if (provider.activeTagId != tagId) {
        // The filter changed while the query ran. Run it again with the new
        // tag instead of showing the results of the old one.
        _searchQueryPending = true;
        return;
      }
      setState(() => _searchResults = results);
    } finally {
      _searchQueryRunning = false;
      final repeat = _searchQueryPending;
      _searchQueryPending = false;
      if (repeat && mounted && _isSearching && _searchQuery.isNotEmpty) {
        unawaited(_runSearch(_searchQuery));
      }
    }
  }

  /// Fully rounded search field that replaces the AppBar title.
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
        controller: _searchController,
        focusNode: _searchFocus,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: _onSearchChanged,
        style: TextStyle(fontSize: 15, color: textColor),
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.searchNotes,
          hintStyle: TextStyle(fontSize: 15, color: hintColor),
          prefixIcon: Icon(Icons.search, size: 20, color: hintColor),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.clear, size: 18, color: hintColor),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                    _searchFocus.requestFocus();
                  },
                ),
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

  /// Notes currently displayed: search results or the provider's sorted list,
  /// narrowed by the active tag.
  List<Memo> _visibleMemos(MemoProvider provider) =>
      _searchQuery.isEmpty ? provider.homeMemos : _searchResults;

  // ---------------------------------------------------------------------------
  // Custom order (drag only the single selected card)
  // ---------------------------------------------------------------------------

  Future<void> _handleReorder(
    MemoProvider provider,
    List<Memo> items,
    int oldIndex,
    int newIndex,
  ) async {
    // Automatically switch to custom order when the user drags in any other
    // sort mode (seeds the current order so nothing jumps).
    if (provider.sortMode != HomeSortMode.custom) {
      await provider.setSortMode(HomeSortMode.custom);
      if (!mounted) return;
    }

    if (newIndex > oldIndex) newIndex -= 1;

    final list = List<Memo>.from(items);
    final moved = list.removeAt(oldIndex);
    // Pinned and non-pinned notes are separate sections; keep the moved note
    // inside its own section.
    final pinnedInList = list.where((m) => m.isPinned).length;
    final minIndex = moved.isPinned ? 0 : pinnedInList;
    final maxIndex = moved.isPinned ? pinnedInList : list.length;
    final target = newIndex.clamp(minIndex, maxIndex);
    if (target == oldIndex) return;
    list.insert(target, moved);

    _clearSelection();
    await provider.reorderActiveMemos(list.map((m) => m.uuid).toList());
  }

  List<Memo> _selectedMemos(MemoProvider provider) {
    final selected = <Memo>[];
    for (final uuid in _selectedUuids) {
      for (final memo in provider.memos) {
        if (memo.uuid == uuid) {
          selected.add(memo);
          break;
        }
      }
    }
    return selected;
  }

  Future<void> _shareSelectedNotes() async {
    final provider = context.read<MemoProvider>();
    final l10n = AppLocalizations.of(context)!;
    final memos = _selectedMemos(provider);
    if (memos.isEmpty) return;

    final buffer = StringBuffer();
    for (var i = 0; i < memos.length; i++) {
      final memo = memos[i];
      final blocks = await provider.loadBlocks(memo.uuid);
      final body = blocks
          .map((b) => b.content['text']?.toString() ?? '')
          .join('\n');
      final title = memo.title.trim().isEmpty ? l10n.note : memo.title.trim();
      if (i > 0) buffer.write('\n\n');
      buffer.write('$title\n$body');
    }

    final imageService = ImageAttachmentService();
    final imagePaths = <String>[];
    final seenImages = <String>{};
    for (final memo in memos) {
      for (final stored in attachmentPathsFromJson(memo.imageAttachments)) {
        final absolute = imageService.resolve(stored);
        if (seenImages.add(absolute) && File(absolute).existsSync()) {
          imagePaths.add(absolute);
        }
      }
    }

    if (!mounted) return;
    final shared = await shareTextOrCopy(
      text: buffer.toString().trim(),
      title: memos.length == 1
          ? (memos.first.title.trim().isEmpty
                ? l10n.note
                : memos.first.title.trim())
          : l10n.sharedNote,
      imagePaths: imagePaths,
    );
    if (!shared && mounted) {
      // Desktop has no share sheet: the note text is on the clipboard instead.
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(context, message: l10n.copiedToClipboard),
      );
    }
  }

  Future<void> _exportSelectedNotesToRemoteStorage() async {
    final provider = context.read<MemoProvider>();
    final storage = provider.storage;
    final l10n = AppLocalizations.of(context)!;
    final labels = CloudExportLabels.of(l10n, storage);
    final memos = _selectedMemos(provider);
    if (memos.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);

    if (storage == null || !storage.isConfigured) {
      final navigator = Navigator.of(context);
      messenger.showSnackBar(
        buildAppSnackBar(
          context,
          message: labels.notConfigured,
          actionLabel: l10n.settings,
          onAction: () => navigator.push(
            MaterialPageRoute(builder: (_) => SyncSettingsScreen()),
          ),
        ),
      );
      return;
    }

    final sections = <DocxSection>[];
    final imageService = ImageAttachmentService();
    for (final memo in memos) {
      final blocks = await provider.loadBlocks(memo.uuid);
      final body = blocks
          .map((b) => b.content['text']?.toString() ?? '')
          .join('\n');
      sections.add(
        DocxSection(
          title: memo.title.trim().isEmpty ? l10n.note : memo.title.trim(),
          body: body,
          images: await DocxExportService.loadImages(
            imageService,
            attachmentPathsFromJson(memo.imageAttachments),
          ),
        ),
      );
    }

    final docxBytes = DocxExportService.buildDocx(sections: sections);
    final fileName = sections.length == 1
        ? DocxExportService.safeFileName(sections.first.title)
        : 'kMemo-${sections.length}-notes.docx';

    try {
      await storage.uploadFile(fileName: fileName, bytes: docxBytes);
      if (!mounted) return;
      messenger.showSnackBar(
        buildAppSnackBar(
          context,
          message: labels.successMessage(l10n, storage),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        buildAppSnackBar(
          context,
          message: '${labels.failure}: $e',
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _showStyleMenu(BuildContext context) async {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final List<Color> lightColorsPalette = [
      Colors.white,
      Colors.red.shade100,
      Colors.orange.shade100,
      Colors.yellow.shade100,
      Colors.green.shade100,
      Colors.teal.shade100,
      Colors.blue.shade100,
      Colors.indigo.shade100,
      Colors.purple.shade100,
      Colors.pink.shade100,
      Colors.brown.shade100,
      Colors.blueGrey.shade100,
      Colors.amber.shade100,
      Colors.lightGreen.shade100,
      Colors.cyan.shade100,
      Color(0xFFF5F5F5),
    ];

    final colorsPalette = isDarkMode ? kDarkNotePalette : lightColorsPalette;

    final bgImageNumbers = noteBackgroundNumbers;

    if (!context.mounted) return;
    final provider = context.read<MemoProvider>();
    Memo? singleSelectedMemo;
    if (_selectedUuids.length == 1) {
      try {
        singleSelectedMemo = provider.memos.firstWhere(
          (m) => m.uuid == _selectedUuids.first,
        );
      } catch (_) {}
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return DefaultTabController(
          length: 2,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Scaffold(
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  title: TabBar(
                    tabs: [
                      Tab(text: AppLocalizations.of(context)!.colorsTab),
                      Tab(text: AppLocalizations.of(context)!.imagesTab),
                    ],
                  ),
                ),
                body: TabBarView(
                  children: [
                    GridView.builder(
                      padding: EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: colorsPalette.length,
                      itemBuilder: (context, i) {
                        final isSelected =
                            singleSelectedMemo != null &&
                            singleSelectedMemo.bgImageIndex == -1 &&
                            singleSelectedMemo.colorIndex == i;

                        return GestureDetector(
                          onTap: () {
                            context.read<MemoProvider>().changeColorMultiple(
                              _selectedUuids,
                              i,
                            );
                            _clearSelection();
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorsPalette[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : (isDarkMode
                                          ? Colors.grey.shade700
                                          : Colors.grey.shade300),
                                width: isSelected ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    GridView.builder(
                      padding: EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: bgImageNumbers.length,
                      itemBuilder: (context, i) {
                        final number = bgImageNumbers[i];
                        final isSelected =
                            singleSelectedMemo != null &&
                            normalizedBackgroundImageIndex(
                                  singleSelectedMemo.bgImageIndex,
                                ) ==
                                number;

                        return GestureDetector(
                          onTap: () {
                            context.read<MemoProvider>().changeBgImageMultiple(
                              _selectedUuids,
                              number,
                            );
                            _clearSelection();
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : (isDarkMode
                                          ? Colors.grey.shade700
                                          : Colors.grey.shade300),
                                width: isSelected ? 3 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                noteBackgroundImagePath(number)!,
                                fit: BoxFit.cover,
                                cacheWidth: 240,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: isDarkMode
                                          ? Colors.grey.shade800
                                          : Colors.grey.shade200,
                                      child: Icon(
                                        Icons.image_not_supported,
                                        size: 18,
                                        color: isDarkMode
                                            ? Colors.white54
                                            : Colors.black45,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Warning strip above the note list.
  ///
  /// The content is clipped to the rounded shape: without the clip the ink of
  /// the action button paints a rectangle over the corners and the strip looks
  /// like an opaque block.
  Widget _buildSyncBanner({
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDarkMode
        ? Colors.amber.shade200
        : Colors.brown.shade800;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        // The button paints its ink on the nearest Material, so without this
        // transparent Material inside the clip the ripple covers the rounded
        // corners as a rectangle.
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            decoration: BoxDecoration(
              // Opaque card on purpose: the strip has its own space at the top
              // of the list, and this is the only filled surface in it.
              color: isDarkMode
                  ? const Color(0xFF3B2E1E)
                  : Colors.amber.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: foreground.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(fontSize: 12, color: foreground),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    onPressed: onAction,
                    child: Text(
                      actionLabel,
                      style: TextStyle(color: foreground),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSyncSettings() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => SyncSettingsScreen()));
  }

  /// Warns that the destination folder holds copies this device never read.
  ///
  /// Replacing them is destructive (it overwrites content this device cannot
  /// show), so the sync leaves them alone until the user confirms. Reading the
  /// remote copy first is what makes an encrypted folder ask for the
  /// passphrase instead of being rewritten in plain text.
  Widget _buildOverwriteBanner(
    int count,
    bool isDarkMode,
    MemoProvider provider,
  ) {
    return _buildSyncBanner(
      icon: Icons.cloud_sync_outlined,
      message: AppLocalizations.of(context)!.remoteOverwritePending(count),
      actionLabel: AppLocalizations.of(context)!.remoteOverwriteConfirm,
      onAction: () => _confirmOverwriteRemote(provider),
    );
  }

  /// Asks before replacing remote copies this device has never read.
  ///
  /// The remote payload is read during the cycle that follows: that is how an
  /// encrypted folder is detected and the passphrase adopted, and a copy that
  /// cannot be decrypted is never overwritten.
  Future<void> _confirmOverwriteRemote(MemoProvider provider) async {
    if (_isSyncing) return;
    final l10n = AppLocalizations.of(context)!;
    final count = provider.overwritePending;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.remoteOverwriteTitle),
        content: Text(l10n.remoteOverwriteBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.remoteOverwriteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    int undecryptable = 0;
    Object? error;
    _startSyncProgress();
    try {
      undecryptable = await provider.performSync(
        force: true,
        overwriteRemote: true,
        onProgress: _updateSyncProgress,
        // Read the remote copies before replacing them: if they are encrypted
        // this asks for the passphrase and adopts it, so the replacement is
        // uploaded encrypted instead of in plain text.
        requestPassphrase: (file) async => mounted
            ? requestSyncPassphrase(context, remoteFileId: file)
            : Future<String?>.value(),
        confirmDeleteRemote: (_) async =>
            mounted ? confirmDeleteRemoteNote(context) : false,
      );
    } catch (e) {
      error = e;
    }
    _stopSyncProgress();
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(context, message: l10n.syncErrorWithDetail('$error')),
      );
      return;
    }
    final message = undecryptable > 0
        ? l10n.syncPartialFailure('$undecryptable')
        : syncResultMessage(
            l10n,
            synced: provider.lastSyncNoteCount,
            deleted: provider.lastSyncDeletedCount,
          );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(buildAppSnackBar(context, message: message));
  }

  /// Warns that the last sync could not read some remote notes.
  ///
  /// Shown on the home screen because an automatic sync cannot ask for the
  /// passphrase: without it the notes stay out of sync without any sign.
  Widget _buildUndecryptableBanner(int count, bool isDarkMode) {
    return _buildSyncBanner(
      icon: Icons.lock_outline,
      message: AppLocalizations.of(context)!.syncUndecryptableNotes(count),
      actionLabel: AppLocalizations.of(context)!.settings,
      onAction: _openSyncSettings,
    );
  }

  /// Warns that encryption is on but the passphrase is not loaded.
  ///
  /// The automatic sync swallows the refusal (it would log it and stop), so
  /// without this the user edits notes that never leave the device.
  Widget _buildSyncBlockedBanner(bool isDarkMode) {
    return _buildSyncBanner(
      icon: Icons.lock_outline,
      message: AppLocalizations.of(context)!.syncBlockedNoPassphrase,
      actionLabel: AppLocalizations.of(context)!.settings,
      onAction: _openSyncSettings,
    );
  }

  /// Warns that some notes were written by a newer kMemo.
  ///
  /// The sync keeps them as they are instead of publishing a version that
  /// would drop what this build cannot read, so an edit made here stays local
  /// until the app is updated. There is no action to offer: the update comes
  /// from the store.
  Widget _buildNewerPayloadBanner(int count) {
    return _buildSyncBanner(
      icon: Icons.system_update_alt,
      message: AppLocalizations.of(context)!.syncNewerVersionNotes(count),
    );
  }

  /// Shows the last sync while the list is being pulled down.
  ///
  /// The hint appears with the first overscroll at the top and goes away when
  /// the finger is released (the refresh indicator takes over) or when a sync
  /// is already running. It never reserves height: moving the notes during the
  /// gesture would fight the pull.
  bool _handleScrollNotification(
    ScrollNotification notification,
    MemoProvider provider,
  ) {
    if (notification is OverscrollNotification &&
        // Negative: the list is being dragged past its top edge.
        notification.overscroll < 0 &&
        notification.metrics.extentBefore == 0) {
      if (_showLastSync) return false;
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final storage = provider.storage;
      if (!themeProvider.showLastSyncHint) return false;
      if (storage == null || !storage.isConfigured) return false;
      if (_isSyncing || provider.syncPhase != SyncPhase.idle) return false;
      setState(() => _showLastSync = true);
    } else if (notification is ScrollEndNotification ||
        (notification is UserScrollNotification &&
            notification.direction == ScrollDirection.idle)) {
      if (_showLastSync) setState(() => _showLastSync = false);
    }
    return false;
  }

  /// When the last sync ran, shown while the user pulls the list down.
  Widget _buildLastSyncHint(MemoProvider provider) {
    final l10n = AppLocalizations.of(context)!;
    final last = provider.storage?.lastSync;
    final value = last == null
        ? l10n.lastSyncNever
        : formatSyncAbsolute(context, last);
    return _buildSyncBanner(
      icon: Icons.schedule,
      message: '${l10n.lastSync}: $value',
    );
  }

  Widget _buildBody(
    MemoProvider provider,
    List<Memo> items,
    bool isDarkMode,
    bool isSelectionMode,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      final activeTag = provider.activeTag;
      final filtering = activeTag != null && _searchQuery.isEmpty;
      final String emptyMessage;
      if (_searchQuery.isNotEmpty) {
        emptyMessage = l10n.noResults;
      } else if (activeTag != null) {
        emptyMessage = l10n.noNotesWithTag(activeTag.name);
      } else {
        emptyMessage = l10n.noActiveNotes;
      }
      // The pull gesture needs a scrollable, and an empty list has none: a
      // full-height scroll view keeps "pull to sync" working while there are
      // no notes, which is exactly when the user wants to fetch them.
      return RefreshIndicator(
        onRefresh: () => _syncFromPull(provider),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      emptyMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDarkMode ? Colors.white38 : Colors.black45,
                      ),
                    ),
                    if (filtering) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _applyTagFilter(provider, null),
                        child: Text(l10n.allNotes),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Drag & drop is available when not searching: the single selected note
    // can be dragged. Dropping in a date sort mode automatically switches to
    // the custom order (see _handleReorder).
    if (_isSearching) {
      return RefreshIndicator(
        onRefresh: () => _syncFromPull(provider),
        child: _contentWidth(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(top: _bannerHeight, bottom: 220.0),
              itemCount: items.length,
              itemBuilder: (context, index) => _buildMemoItem(
                provider,
                items[index],
                index,
                isDarkMode,
                isSelectionMode,
                reorderableView: false,
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _syncFromPull(provider),
      child: _contentWidth(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: ReorderableListView.builder(
            // The list must accept a downward drag even when the notes fit on
            // screen, otherwise the pull gesture has nothing to move.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: _bannerHeight, bottom: 220.0),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorder: (oldIndex, newIndex) =>
                _handleReorder(provider, items, oldIndex, newIndex),
            // A long-press that never moves the card ends with the same drop
            // index, so treat it as a multi-selection toggle. A real reorder
            // changes the index and is handled by onReorder.
            onReorderStart: (index) {
              _dragStartIndex = index;
            },
            onReorderEnd: (index) {
              final startIndex = _dragStartIndex;
              _dragStartIndex = null;
              if (startIndex == null || startIndex != index) return;
              if (startIndex < items.length) {
                _toggleSelection(items[startIndex].uuid);
              }
            },
            // The default proxy wraps the dragged item in a rectangular
            // Material, which shows as a dark box behind the rounded card. Keep
            // the lift animation but make the proxy transparent so the card
            // shape wins.
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(animation.value);
                  return Transform.scale(
                    scale: 1 + 0.02 * t,
                    child: Material(
                      type: MaterialType.transparency,
                      child: child,
                    ),
                  );
                },
                child: child,
              );
            },
            itemBuilder: (context, index) => _buildMemoItem(
              provider,
              items[index],
              index,
              isDarkMode,
              isSelectionMode,
              // Hidden notes make a drop position ambiguous: reordering is
              // only offered on the full list.
              reorderableView: provider.activeTag == null,
            ),
          ),
        ),
      ),
    );
  }

  /// Reads the height of the warning strip so the list can reserve it.
  void _measureBanner() {
    if (!mounted) return;
    final box = _bannerKey.currentContext?.findRenderObject() as RenderBox?;
    final height = (box != null && box.hasSize) ? box.size.height : 0.0;
    if ((height - _bannerHeight).abs() < 0.5) return;
    setState(() => _bannerHeight = height);
  }

  void _startSyncProgress() {
    setState(() {
      _isSyncing = true;
      _syncDone = 0;
      _syncTotal = 0;
    });
  }

  void _updateSyncProgress(int done, int total) {
    if (!mounted) return;
    setState(() {
      _syncDone = done;
      _syncTotal = total;
    });
  }

  void _stopSyncProgress() {
    if (!mounted) return;
    setState(() => _isSyncing = false);
  }

  /// Runs a manual sync from the pull gesture or from the app bar button.
  ///
  /// This is the manual path (a full pass, not the debounced automatic one), so
  /// the same feedback as the settings screen is shown: how many notes were
  /// touched, an up-to-date message when nothing changed, or the error. Without
  /// a configured backend both paths still answer, instead of silently doing
  /// nothing.
  ///
  /// [showProgress] adds the floating progress card used by the button. The
  /// pull gesture passes false: the refresh indicator is already its feedback,
  /// and a second one underneath it would be redundant.
  Future<void> _manualSync(
    MemoProvider provider, {
    required bool showProgress,
  }) async {
    // A cycle is already running: starting another one would queue a second,
    // redundant pass on top of it.
    if (_isSyncing) return;
    final l10n = AppLocalizations.of(context)!;
    final storage = provider.storage;
    if (storage == null || !storage.isConfigured) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(
          context,
          message: l10n.cloudNotConfigured,
          actionLabel: l10n.settings,
          onAction: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => SyncSettingsScreen())),
        ),
      );
      return;
    }

    if (showProgress) _startSyncProgress();
    try {
      final undecryptable = await provider.performSync(
        force: true,
        onProgress: showProgress ? _updateSyncProgress : null,
        // An encrypted folder has to be readable from here too: asking for
        // the passphrase is how the app adopts the encryption of the folder.
        requestPassphrase: (file) async => mounted
            ? requestSyncPassphrase(context, remoteFileId: file)
            : Future<String?>.value(),
        confirmDeleteRemote: (_) async =>
            mounted ? confirmDeleteRemoteNote(context) : false,
      );
      if (!mounted) return;
      final message = undecryptable > 0
          // The string declares `count` as text, unlike the others.
          ? l10n.syncPartialFailure('$undecryptable')
          : syncResultMessage(
              l10n,
              synced: provider.lastSyncNoteCount,
              deleted: provider.lastSyncDeletedCount,
            );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(buildAppSnackBar(context, message: message));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(context, message: l10n.syncErrorWithDetail('$e')),
      );
    } finally {
      if (showProgress) _stopSyncProgress();
    }
  }

  /// Syncs on pull-to-refresh, the gesture the user reaches for to "fetch".
  Future<void> _syncFromPull(MemoProvider provider) =>
      _manualSync(provider, showProgress: false);

  /// Syncs from the app bar button.
  ///
  /// The pull gesture only follows a drag: a touchscreen finger or a trackpad
  /// two-finger scroll drives it, a mouse cannot drag the list. Without one of
  /// those there was no manual sync at all. The button is that path, and it
  /// also works on Android.
  Future<void> _syncFromButton(MemoProvider provider) =>
      _manualSync(provider, showProgress: true);

  /// Caps the width of the note list on wide windows.
  ///
  /// A phone-width card stretched across a 1100 px desktop window gives one
  /// very long line per note, which is hard to read. Phones are narrower than
  /// [maxWidth], so this changes nothing there.
  Widget _contentWidth(Widget child) {
    const maxWidth = 860.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxWidth) return child;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: maxWidth, child: child),
        );
      },
    );
  }

  /// Colored background revealed while a card is swiped away. The icon stays
  /// on [alignment], the side the card is dragged away from.
  Widget _buildSwipeBackground({
    required bool isDarkMode,
    required IconData icon,
    required Color color,
    required Alignment alignment,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: isDarkMode ? Colors.white70 : Colors.black87),
    );
  }

  Widget _buildMemoItem(
    MemoProvider provider,
    Memo memo,
    int index,
    bool isDarkMode,
    bool isSelectionMode, {
    required bool reorderableView,
  }) {
    final isSelected = _selectedUuids.contains(memo.uuid);

    Widget card = SwipeActionCard(
      dismissKey: Key(memo.uuid),
      // Right archives, left moves the note to the trash. Both directions
      // require a near-complete swipe (see SwipeActionCard).
      direction: DismissDirection.horizontal,
      background: _buildSwipeBackground(
        isDarkMode: isDarkMode,
        icon: Icons.archive,
        color: isDarkMode ? const Color(0xFF3B2E1E) : Colors.amber,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _buildSwipeBackground(
        isDarkMode: isDarkMode,
        icon: Icons.delete_outline,
        color: isDarkMode ? const Color(0xFF4A1E1E) : Colors.red.shade200,
        alignment: Alignment.centerRight,
      ),
      onDismissed: (direction) async {
        final uuid = memo.uuid;
        final l10n = AppLocalizations.of(context)!;
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        final isArchive = direction == DismissDirection.startToEnd;

        if (isArchive) {
          await provider.archiveMemoStatus(uuid, true);
        } else {
          await provider.deleteMemo(uuid);
        }

        if (!mounted) return;

        scaffoldMessenger.hideCurrentSnackBar();

        final snackBarController = scaffoldMessenger.showSnackBar(
          buildAppSnackBar(
            context,
            message: isArchive
                ? l10n.noteArchived
                : trashMessage(
                    l10n,
                    retentionDays: Provider.of<ThemeProvider>(
                      context,
                      listen: false,
                    ).trashRetention.days,
                  ),
            duration: const Duration(seconds: 8),
            actionLabel: l10n.undo,
            onAction: () async {
              scaffoldMessenger.hideCurrentSnackBar();
              if (isArchive) {
                await provider.archiveMemoStatus(uuid, false);
              } else {
                await provider.restoreMultiple([uuid]);
              }
            },
          ),
        );

        Future.delayed(const Duration(seconds: 8), () {
          try {
            snackBarController.close();
          } catch (_) {}
        });
      },
      child: MemoCard(
        memo: memo,
        tags: context.read<MemoProvider>().tagsFor(memo.uuid),
        isSelected: isSelected,
        searchQuery: _isSearching ? _searchQuery : '',
        // In the reorder view, long-press + drag reorders and a
        // long-press released without dragging toggles selection.
        onLongPress: reorderableView ? null : () => _toggleSelection(memo.uuid),
        onTap: () {
          if (isSelectionMode) {
            _toggleSelection(memo.uuid);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MemoDetailScreen(memo: memo),
              ),
            ).then((_) {
              if (mounted) setState(() {});
            });
          }
        },
      ),
    );

    if (reorderableView) {
      // Always enabled: long-press + drag starts a reorder (1 gesture).
      // Selection comes from the list-level onReorderStart/onReorderEnd.
      card = ReorderableDelayedDragStartListener(
        index: index,
        enabled: true,
        child: card,
      );
    }

    return KeyedSubtree(key: ValueKey(memo.uuid), child: card);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MemoProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final activeTag = provider.activeTag;
    final isSelectionMode = _selectedUuids.isNotEmpty;
    final activeMemos = _visibleMemos(provider);
    final selectedMemos = _selectedMemos(provider);
    final allSelectedPinned =
        selectedMemos.isNotEmpty && selectedMemos.every((m) => m.isPinned);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // The warnings float over the list: read their height after layout so the
    // list reserves exactly that much (and gives it back when they go).
    final hasBanner =
        provider.syncBlockedNoPassphrase ||
        provider.undecryptableNotes > 0 ||
        provider.newerPayloadNotes > 0 ||
        (provider.overwritePending > 0 && !_isSyncing);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (hasBanner) {
        _measureBanner();
      } else if (_bannerHeight != 0) {
        setState(() => _bannerHeight = 0);
      }
    });

    return PopScope(
      // The system back button closes the search or clears the tag filter
      // before leaving the app.
      canPop: !_isSearching && provider.activeTag == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isSearching) {
          _closeSearch();
        } else if (provider.activeTag != null) {
          _applyTagFilter(provider, null);
        }
      },
      child: Scaffold(
        onDrawerChanged: (isOpened) {
          if (isOpened) {
            unawaited(_loadDrawerTags());
          } else if (_tagsExpanded) {
            setState(() => _tagsExpanded = false);
          }
        },
        appBar: isSelectionMode
            ? AppBar(
                backgroundColor: isDarkMode
                    ? Color(0xFF3B2E1E)
                    : Colors.amber.shade100,
                leading: IconButton(
                  icon: Icon(
                    Icons.close,
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                  onPressed: _clearSelection,
                ),
                title: Text(
                  '${_selectedUuids.length}',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: allSelectedPinned ? l10n.unpin : l10n.pin,
                    icon: Icon(
                      allSelectedPinned
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                    onPressed: () async {
                      final uuids = List<String>.from(_selectedUuids);
                      final pinned = !allSelectedPinned;
                      _clearSelection();
                      await provider.setPinnedMultiple(uuids, pinned);
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.palette_outlined,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                    onPressed: () => _showStyleMenu(context),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                    onSelected: (value) async {
                      final memoProvider = context.read<MemoProvider>();
                      if (value == 'archive') {
                        final uuidsToArchive = List<String>.from(
                          _selectedUuids,
                        );
                        _clearSelection();

                        await memoProvider.archiveMultiple(uuidsToArchive);

                        if (!context.mounted) return;

                        final scaffoldMessenger = ScaffoldMessenger.of(context);
                        scaffoldMessenger.hideCurrentSnackBar();

                        final snackBarController = scaffoldMessenger
                            .showSnackBar(
                              buildAppSnackBar(
                                context,
                                message: uuidsToArchive.length > 1
                                    ? AppLocalizations.of(
                                        context,
                                      )!.notesArchivedCount(
                                        '${uuidsToArchive.length}',
                                      )
                                    : AppLocalizations.of(
                                        context,
                                      )!.noteArchived,
                                duration: Duration(seconds: 8),
                                actionLabel: AppLocalizations.of(context)!.undo,
                                onAction: () async {
                                  scaffoldMessenger.hideCurrentSnackBar();
                                  for (var uuid in uuidsToArchive) {
                                    await memoProvider.archiveMemoStatus(
                                      uuid,
                                      false,
                                    );
                                  }
                                },
                              ),
                            );

                        Future.delayed(Duration(seconds: 8), () {
                          try {
                            snackBarController.close();
                          } catch (_) {}
                        });
                      } else if (value == 'delete') {
                        final uuidsToDelete = List<String>.from(_selectedUuids);
                        _clearSelection();

                        await memoProvider.deleteMultiple(uuidsToDelete);

                        if (!context.mounted) return;

                        final scaffoldMessenger = ScaffoldMessenger.of(context);
                        scaffoldMessenger.hideCurrentSnackBar();

                        final snackBarController = scaffoldMessenger
                            .showSnackBar(
                              buildAppSnackBar(
                                context,
                                message: trashMessage(
                                  AppLocalizations.of(context)!,
                                  retentionDays: Provider.of<ThemeProvider>(
                                    context,
                                    listen: false,
                                  ).trashRetention.days,
                                  count: uuidsToDelete.length,
                                ),
                                duration: Duration(seconds: 8),
                                actionLabel: AppLocalizations.of(context)!.undo,
                                onAction: () async {
                                  scaffoldMessenger.hideCurrentSnackBar();
                                  await memoProvider.restoreMultiple(
                                    uuidsToDelete,
                                  );
                                },
                              ),
                            );

                        Future.delayed(Duration(seconds: 8), () {
                          try {
                            snackBarController.close();
                          } catch (_) {}
                        });
                      } else if (value == 'copy') {
                        await memoProvider.duplicateMultiple(_selectedUuids);
                        _clearSelection();
                      } else if (value == 'share') {
                        await _shareSelectedNotes();
                      } else if (value == 'cloud') {
                        await _exportSelectedNotesToRemoteStorage();
                      } else {
                        _clearSelection();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(AppLocalizations.of(context)!.archive),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(AppLocalizations.of(context)!.delete),
                      ),
                      PopupMenuItem(
                        value: 'copy',
                        child: Text(AppLocalizations.of(context)!.makeCopy2),
                      ),
                      PopupMenuItem(
                        value: 'share',
                        child: Text(AppLocalizations.of(context)!.send),
                      ),
                      PopupMenuItem(
                        value: 'cloud',
                        child: Text(
                          CloudExportLabels.of(
                            AppLocalizations.of(context)!,
                            context.read<MemoProvider>().storage,
                          ).action,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : AppBar(
                title: _isSearching
                    ? _buildSearchField(isDarkMode)
                    : activeTag == null
                    ? Text(
                        'kMemo',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sell,
                            size: 18,
                            color:
                                tagColorAt(activeTag.color) ??
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              activeTag.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                elevation: 0,
                backgroundColor: Colors.transparent,
                actions: [
                  if (!_isSearching)
                    IconButton(
                      tooltip: l10n.searchNotes,
                      icon: const Icon(Icons.search),
                      onPressed: _toggleSearch,
                    ),
                  // The search field replaces the title. The close button
                  // takes the place of the search icon, so the sync and
                  // sort/filter icons keep their positions; the tune icon
                  // stays the last action in both states.
                  if (_isSearching)
                    IconButton(
                      tooltip: l10n.cancel,
                      icon: const Icon(Icons.close),
                      onPressed: _closeSearch,
                    ),
                  // Manual sync. Pulling the list follows a drag: a finger on
                  // a touchscreen or a two-finger trackpad scroll drives it, a
                  // mouse cannot. Without either this is the only manual path,
                  // and it also works on Android. It sits before the filter
                  // and the sort icon, which must stay the last action in both
                  // search states.
                  IconButton(
                    tooltip: l10n.syncNowButton,
                    icon: _isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_sync_outlined),
                    onPressed: _isSyncing
                        ? null
                        : () => _syncFromButton(provider),
                  ),
                  // One action for the order and the tag filter. The sheet
                  // opens both and stays open while the user adjusts them. It
                  // replaces the old sort icon and keeps the last position in
                  // both search states.
                  IconButton(
                    key: const Key('home-sort-filter-button'),
                    tooltip: l10n.sortAndFilter,
                    icon: Badge(
                      isLabelVisible: activeTag != null,
                      label: const Text('1'),
                      child: Icon(
                        Icons.filter_list,
                        // A tag without a colour leaves the icon in the same
                        // colour as the other app bar actions; only a coloured
                        // tag tints it.
                        color: activeTag == null
                            ? null
                            : tagColorAt(activeTag.color),
                      ),
                    ),
                    onPressed: () {
                      unawaited(
                        showSortFilterSheet(
                          context,
                          onTagSelected: (tag) =>
                              _applyTagFilter(provider, tag),
                        ),
                      );
                    },
                  ),
                ],
              ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF3B2E1E) : Colors.amber,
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
              ListTile(
                leading: Icon(Icons.lightbulb_outline),
                title: Text(AppLocalizations.of(context)!.notes),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: Icon(Icons.archive_outlined),
                title: Text(AppLocalizations.of(context)!.archiveScreen),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ArchiveScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.sell_outlined),
                title: Text(AppLocalizations.of(context)!.tags),
                trailing: IconButton(
                  tooltip: _tagsExpanded
                      ? AppLocalizations.of(context)!.hideTags
                      : AppLocalizations.of(context)!.showTags,
                  icon: Icon(
                    _tagsExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: _toggleTagsExpanded,
                ),
                onLongPress: _toggleTagsExpanded,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TagsScreen()),
                  );
                },
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: _tagsExpanded
                    ? _buildDrawerTags(provider)
                    : const SizedBox.shrink(),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline),
                title: Text(AppLocalizations.of(context)!.trash),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TrashScreen()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.settings_outlined),
                title: Text(AppLocalizations.of(context)!.settings),
                // SettingsScreen
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsScreen()),
                  );
                },
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  // The hint is driven by the list scroll, so the listener
                  // sits above the body (and above the refresh indicator).
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) =>
                        _handleScrollNotification(notification, provider),
                    child: _buildBody(
                      provider,
                      activeMemos,
                      isDarkMode,
                      isSelectionMode,
                    ),
                  ),
                ),
              ],
            ),
            // The warnings float over the list: the list reserves their
            // height, so at rest the first note starts below them and scrolling
            // moves it under the opaque card. The replacement one is hidden
            // while it runs: the progress card already says what is happening,
            // and a second "Substituir" would start another pass.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Column(
                key: _bannerKey,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (provider.syncBlockedNoPassphrase)
                    _buildSyncBlockedBanner(isDarkMode),
                  if (provider.undecryptableNotes > 0)
                    _buildUndecryptableBanner(
                      provider.undecryptableNotes,
                      isDarkMode,
                    ),
                  if (provider.newerPayloadNotes > 0)
                    _buildNewerPayloadBanner(provider.newerPayloadNotes),
                  if (provider.overwritePending > 0 && !_isSyncing)
                    _buildOverwriteBanner(
                      provider.overwritePending,
                      isDarkMode,
                      provider,
                    ),
                ],
              ),
            ),
            // Hint shown while the list is pulled down. It is not part of the
            // measured banner strip: it only lives during the gesture and must
            // not move the notes under the finger.
            if (_showLastSync)
              Positioned(
                top: _bannerHeight,
                left: 0,
                right: 0,
                child: IgnorePointer(child: _buildLastSyncHint(provider)),
              ),
            // The "+" is not a Scaffold floating button on purpose: the
            // framework lifts that one when a SnackBar appears, and the button
            // has to stay put. The fixed offset leaves room for the progress
            // card underneath.
            if (!isSelectionMode)
              Positioned(
                right: 16,
                bottom: _kFabBottomOffset,
                child: FloatingActionButton(
                  backgroundColor: isDarkMode
                      ? Color(0xFF3B2E1E)
                      : Colors.amber,
                  onPressed: () async {
                    final newMemo = await provider.createNewMemo();
                    // A note created while the home is filtered belongs to
                    // the tag being viewed; it would vanish otherwise.
                    final activeTag = provider.activeTag;
                    if (activeTag != null) {
                      await provider.setMemoTags(newMemo.uuid, [activeTag.id]);
                    }
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MemoDetailScreen(memo: newMemo, isNew: true),
                        ),
                      );
                    }
                  },
                  child: Icon(
                    Icons.add,
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
            // The card floats over the list so the notes underneath stay
            // visible: it is translucent on purpose.
            if (_isSyncing)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SyncProgressBar(
                  title: switch (provider.syncPhase) {
                    SyncPhase.reading => AppLocalizations.of(
                      context,
                    )!.syncPhaseReading,
                    SyncPhase.publishingDeletions => AppLocalizations.of(
                      context,
                    )!.syncPhasePublishingDeletions,
                    SyncPhase.uploading => AppLocalizations.of(
                      context,
                    )!.syncPhaseUploading,
                    SyncPhase.downloadingImages => AppLocalizations.of(
                      context,
                    )!.syncPhaseReceivingImages,
                    SyncPhase.uploadingImages => AppLocalizations.of(
                      context,
                    )!.syncPhaseSendingImages,
                    SyncPhase.idle => AppLocalizations.of(context)!.syncingNow,
                  },
                  done: _syncDone,
                  total: _syncTotal,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
