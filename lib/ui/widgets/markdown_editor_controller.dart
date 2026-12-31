// lib/ui/widgets/markdown_editor_controller.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Which editable view owns the caret and the formatting actions.
enum MarkdownEditorPane { styled, markdown }

/// Formatting actions available in the prototype toolbar.
enum MarkdownFormat {
  bold,
  italic,
  code,
  heading1,
  heading2,
  bulletList,
  numberedList,
  taskList,
}

enum _BlockKind { paragraph, heading1, heading2, bullet, numbered, task }

enum _InlineKind { bold, italic, code, link }

class _VisibleChar {
  const _VisibleChar(this.rawStart, this.rawEnd);

  final int rawStart;
  final int rawEnd;
}

class _InlineNode {
  const _InlineNode({
    required this.kind,
    required this.visibleStart,
    required this.visibleEnd,
    required this.rawStart,
    required this.rawEnd,
  });

  final _InlineKind kind;
  final int visibleStart;
  final int visibleEnd;
  final int rawStart;
  final int rawEnd;
}

class _StyleRange {
  const _StyleRange({
    required this.start,
    required this.end,
    this.bold = false,
    this.italic = false,
    this.code = false,
    this.link = false,
    this.headingLevel = 0,
  });

  final int start;
  final int end;
  final bool bold;
  final bool italic;
  final bool code;
  final bool link;
  final int headingLevel;
}

class _LineInfo {
  const _LineInfo({
    required this.visibleStart,
    required this.visibleContentStart,
    required this.visibleEnd,
    required this.rawLineStart,
    required this.rawContentStart,
    required this.rawLineEnd,
    required this.kind,
    required this.hasVisiblePrefix,
  });

  final int visibleStart;
  final int visibleContentStart;
  final int visibleEnd;
  final int rawLineStart;
  final int rawContentStart;
  final int rawLineEnd;
  final _BlockKind kind;
  final bool hasVisiblePrefix;
}

class _ParsedMarkdown {
  const _ParsedMarkdown({
    required this.raw,
    required this.visible,
    required this.chars,
    required this.lines,
    required this.inlineNodes,
    required this.styles,
  });

  final String raw;
  final String visible;
  final List<_VisibleChar> chars;
  final List<_LineInfo> lines;
  final List<_InlineNode> inlineNodes;
  final List<_StyleRange> styles;
}

class _Snapshot {
  const _Snapshot({
    required this.raw,
    required this.rawSelection,
    required this.styledSelection,
    required this.activePane,
  });

  final String raw;
  final TextSelection rawSelection;
  final TextSelection styledSelection;
  final MarkdownEditorPane activePane;
}

/// Text controller that paints the parsed Markdown styles over visible text.
class MarkdownStyledTextController extends TextEditingController {
  MarkdownStyledTextController(this.owner, {super.text});

  final MarkdownEditorController owner;

  /// Repaints the spans after a Markdown edit that leaves the visible text
  /// unchanged, such as adding or removing bold markers.
  void refreshStyle() {
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    return owner._buildStyledSpan(
      context,
      style: style,
      withComposing: withComposing,
    );
  }
}

/// Shared document controller for the isolated Markdown editor prototype.
///
/// The raw Markdown string is the source of truth. Both editable views are
/// derived from it: one shows the Markdown text, the other shows the visible
/// text with markers hidden and styles applied. Edits from either view update
/// the same string and the same undo history.
///
/// The prototype covers single-level inline markers, headings, lists, tasks
/// and links. Nested inline styles and reconciling arbitrary malformed markers
/// are still open before this controller can become the editor core.
class MarkdownEditorController extends ChangeNotifier {
  MarkdownEditorController({String initialMarkdown = ''}) {
    _parsed = _parse(initialMarkdown);
    rawController = TextEditingController(text: _parsed.raw);
    styledController = MarkdownStyledTextController(
      this,
      text: _parsed.visible,
    );
  }

  late _ParsedMarkdown _parsed;
  late final TextEditingController rawController;
  late final MarkdownStyledTextController styledController;

  final List<_Snapshot> _undoStack = [];
  final List<_Snapshot> _redoStack = [];

  MarkdownEditorPane _activePane = MarkdownEditorPane.styled;
  MarkdownEditorPane get activePane => _activePane;

  String get markdown => _parsed.raw;
  String get visibleText => _parsed.visible;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void setActivePane(MarkdownEditorPane pane) {
    if (_activePane == pane) return;
    _activePane = pane;
    notifyListeners();
  }

  /// Text selected in the active view, used to prefill the link dialog.
  String selectedText() {
    final selection = activePane == MarkdownEditorPane.markdown
        ? rawController.selection
        : styledController.selection;
    final text = activePane == MarkdownEditorPane.markdown
        ? _parsed.raw
        : _parsed.visible;
    if (!selection.isValid || selection.isCollapsed) return '';
    final start = math.min(selection.start, selection.end);
    final end = math.max(selection.start, selection.end);
    if (start < 0 || end > text.length) return '';
    return text.substring(start, end);
  }

  void handleRawChanged(String text, TextSelection selection) {
    if (text == _parsed.raw) return;
    _pushUndo();
    if (rawController.text != text) {
      rawController.value = TextEditingValue(text: text, selection: selection);
    }
    _parsed = _parse(text);
    final visibleSelection = _rawSelectionToVisible(selection, _parsed);
    styledController.value = TextEditingValue(
      text: _parsed.visible,
      selection: visibleSelection,
    );
    notifyListeners();
  }

  void handleStyledChanged(String text, TextSelection selection) {
    if (text == _parsed.visible) return;
    _pushUndo();
    final oldVisible = _parsed.visible;
    final oldParsed = _parsed;
    final diff = _visibleDiff(oldVisible, text);
    final rawRange = _rawRangeForVisibleRange(
      oldParsed,
      diff.start,
      diff.oldEnd,
    );
    final newRaw =
        oldParsed.raw.substring(0, rawRange.start) +
        diff.inserted +
        oldParsed.raw.substring(rawRange.end);
    _parsed = _parse(newRaw);
    final rawCaret = rawRange.start + diff.inserted.length;
    rawController.value = TextEditingValue(
      text: newRaw,
      selection: TextSelection.collapsed(offset: rawCaret),
    );

    // The active field already owns the user's composing range. Keep its value
    // and only refresh the spans when the parsed visible text matches.
    final activeValue = styledController.value;
    if (_parsed.visible == text && activeValue.text == text) {
      if (_activePane == MarkdownEditorPane.styled) {
        styledController.refreshStyle();
      } else {
        final mapped = _rawSelectionToVisible(selection, _parsed);
        styledController.value = TextEditingValue(
          text: _parsed.visible,
          selection: mapped,
        );
      }
    } else {
      final mapped = _rawOffsetToVisible(rawCaret, _parsed);
      styledController.value = TextEditingValue(
        text: _parsed.visible,
        selection: TextSelection.collapsed(offset: mapped),
      );
    }
    notifyListeners();
  }

  void applyFormat(MarkdownFormat format) {
    switch (format) {
      case MarkdownFormat.bold:
        _toggleInlineFormat(_InlineKind.bold);
      case MarkdownFormat.italic:
        _toggleInlineFormat(_InlineKind.italic);
      case MarkdownFormat.code:
        _toggleInlineFormat(_InlineKind.code);
      case MarkdownFormat.heading1:
        _toggleBlockFormat(_BlockKind.heading1);
      case MarkdownFormat.heading2:
        _toggleBlockFormat(_BlockKind.heading2);
      case MarkdownFormat.bulletList:
        _toggleBlockFormat(_BlockKind.bullet);
      case MarkdownFormat.numberedList:
        _toggleBlockFormat(_BlockKind.numbered);
      case MarkdownFormat.taskList:
        _toggleBlockFormat(_BlockKind.task);
    }
  }

  /// Inserts a link at the caret. A non-empty label stores `[label](url)` and
  /// an empty label stores the plain URL, as agreed for the first version.
  void insertLink({required String label, required String url}) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;
    final cleanLabel = label.trim();
    _pushUndo();
    final range = _activeRawSelectionRange();
    final replacement = cleanLabel.isEmpty
        ? cleanUrl
        : '[$cleanLabel]($cleanUrl)';
    final newRaw =
        _parsed.raw.substring(0, range.start) +
        replacement +
        _parsed.raw.substring(range.end);
    _parsed = _parse(newRaw);
    final rawCaret = range.start + replacement.length;
    rawController.value = TextEditingValue(
      text: newRaw,
      selection: TextSelection.collapsed(offset: rawCaret),
    );
    final visibleCaret = _rawOffsetToVisible(rawCaret, _parsed);
    styledController.value = TextEditingValue(
      text: _parsed.visible,
      selection: TextSelection.collapsed(offset: visibleCaret),
    );
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_currentSnapshot());
    _restore(_undoStack.removeLast());
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_currentSnapshot());
    _restore(_redoStack.removeLast());
  }

  @override
  void dispose() {
    rawController.dispose();
    styledController.dispose();
    super.dispose();
  }

  // ---------- Undo history ----------

  _Snapshot _currentSnapshot() {
    return _Snapshot(
      raw: _parsed.raw,
      rawSelection: _validSelection(
        rawController.selection,
        _parsed.raw.length,
      ),
      styledSelection: _validSelection(
        styledController.selection,
        _parsed.visible.length,
      ),
      activePane: _activePane,
    );
  }

  void _pushUndo() {
    _undoStack.add(_currentSnapshot());
    _redoStack.clear();
  }

  void _restore(_Snapshot snapshot) {
    _parsed = _parse(snapshot.raw);
    rawController.value = TextEditingValue(
      text: _parsed.raw,
      selection: _validSelection(snapshot.rawSelection, _parsed.raw.length),
    );
    styledController.value = TextEditingValue(
      text: _parsed.visible,
      selection: _validSelection(
        snapshot.styledSelection,
        _parsed.visible.length,
      ),
    );
    _activePane = snapshot.activePane;
    notifyListeners();
  }

  TextSelection _validSelection(TextSelection selection, int length) {
    if (!selection.isValid) {
      return TextSelection.collapsed(offset: length);
    }
    final base = selection.baseOffset.clamp(0, length);
    final extent = selection.extentOffset.clamp(0, length);
    return TextSelection(baseOffset: base, extentOffset: extent);
  }

  // ---------- Formatting ----------

  void _toggleInlineFormat(_InlineKind kind) {
    final selection = _activeRawSelectionRange();
    if (selection.start == selection.end) return;
    _pushUndo();

    final parsed = _parsed;
    _InlineNode? existing;
    for (final node in parsed.inlineNodes) {
      if (node.kind != kind) continue;
      final coversSelection =
          node.visibleStart <= _visibleStartForRaw(selection.start, parsed) &&
          _visibleEndForRaw(selection.end, parsed) <= node.visibleEnd;
      if (coversSelection) {
        existing = node;
        break;
      }
    }

    final markers = switch (kind) {
      _InlineKind.bold => '**',
      _InlineKind.italic => '*',
      _InlineKind.code => '`',
      _InlineKind.link => '',
    };

    late final String newRaw;
    late final int newRawStart;
    late final int newRawEnd;

    if (existing != null) {
      final markerLength = markers.length;
      final innerStart = existing.rawStart + markerLength;
      final innerEnd = existing.rawEnd - markerLength;
      newRaw =
          parsed.raw.substring(0, existing.rawStart) +
          parsed.raw.substring(innerStart, innerEnd) +
          parsed.raw.substring(existing.rawEnd);
      newRawStart = existing.rawStart;
      newRawEnd = existing.rawStart + (innerEnd - innerStart);
    } else {
      final selectedRaw = parsed.raw.substring(selection.start, selection.end);
      newRaw =
          parsed.raw.substring(0, selection.start) +
          markers +
          selectedRaw +
          markers +
          parsed.raw.substring(selection.end);
      newRawStart = selection.start + markers.length;
      newRawEnd = selection.end + markers.length;
    }

    _commitRawEdit(
      newRaw,
      rawStart: newRawStart,
      rawEnd: newRawEnd,
      keepStyledSelection: true,
    );
  }

  void _toggleBlockFormat(_BlockKind kind) {
    final selection = _activeRawSelectionRange();
    final parsed = _parsed;
    final selectedLines = _selectedLineIndices(
      parsed,
      selection.start,
      selection.end,
    );
    if (selectedLines.isEmpty) return;

    _pushUndo();
    final everyTarget = selectedLines.every(
      (index) => parsed.lines[index].kind == kind,
    );
    final replacementKind = everyTarget ? _BlockKind.paragraph : kind;

    final edits = <_RawEdit>[];
    var number = 1;
    for (final lineIndex in selectedLines) {
      final line = parsed.lines[lineIndex];
      final prefix = switch (replacementKind) {
        _BlockKind.paragraph => '',
        _BlockKind.heading1 => '# ',
        _BlockKind.heading2 => '## ',
        _BlockKind.bullet => '- ',
        _BlockKind.numbered => '${number++}. ',
        _BlockKind.task => '- [ ] ',
      };
      edits.add(
        _RawEdit(
          start: line.rawLineStart,
          end: line.rawContentStart,
          replacement: prefix,
        ),
      );
    }

    edits.sort((a, b) => b.start.compareTo(a.start));
    var newRaw = parsed.raw;
    for (final edit in edits) {
      newRaw =
          newRaw.substring(0, edit.start) +
          edit.replacement +
          newRaw.substring(edit.end);
    }
    final newSelectionStart = _adjustRawOffset(
      selection.start,
      edits,
      preferAfterReplacement: true,
    );
    final newSelectionEnd = _adjustRawOffset(
      selection.end,
      edits,
      preferAfterReplacement: true,
    );
    _commitRawEdit(
      newRaw,
      rawStart: newSelectionStart,
      rawEnd: newSelectionEnd,
      keepStyledSelection: false,
    );
  }

  void _commitRawEdit(
    String newRaw, {
    required int rawStart,
    required int rawEnd,
    required bool keepStyledSelection,
  }) {
    final previousStyledSelection = styledController.selection;
    _parsed = _parse(newRaw);
    rawController.value = TextEditingValue(
      text: newRaw,
      selection: TextSelection(baseOffset: rawStart, extentOffset: rawEnd),
    );
    final visibleStart = _rawOffsetToVisible(rawStart, _parsed);
    final visibleEnd = _rawOffsetToVisible(rawEnd, _parsed);
    final styledSelection =
        keepStyledSelection && previousStyledSelection.isValid
        ? previousStyledSelection
        : TextSelection(baseOffset: visibleStart, extentOffset: visibleEnd);
    styledController.value = TextEditingValue(
      text: _parsed.visible,
      selection: _validSelection(styledSelection, _parsed.visible.length),
    );
    notifyListeners();
  }

  List<int> _selectedLineIndices(
    _ParsedMarkdown parsed,
    int rawStart,
    int rawEnd,
  ) {
    if (parsed.lines.isEmpty) return const [];
    final startLine = _lineForRawOffset(parsed, rawStart);
    final endOffset = rawEnd > rawStart ? rawEnd - 1 : rawStart;
    final endLine = _lineForRawOffset(parsed, endOffset);
    final first = math.min(startLine, endLine);
    final last = math.max(startLine, endLine);
    return [for (var i = first; i <= last; i++) i];
  }

  int _lineForRawOffset(_ParsedMarkdown parsed, int offset) {
    for (var i = 0; i < parsed.lines.length; i++) {
      final line = parsed.lines[i];
      if (offset >= line.rawLineStart && offset <= line.rawLineEnd) {
        return i;
      }
    }
    return parsed.lines.length - 1;
  }

  int _adjustRawOffset(
    int offset,
    List<_RawEdit> edits, {
    required bool preferAfterReplacement,
  }) {
    final ordered = [...edits]..sort((a, b) => a.start.compareTo(b.start));
    var delta = 0;
    for (final edit in ordered) {
      if (offset < edit.start) break;
      if (offset <= edit.end) {
        return edit.start +
            delta +
            (preferAfterReplacement ? edit.replacement.length : 0);
      }
      delta += edit.replacement.length - (edit.end - edit.start);
    }
    return offset + delta;
  }

  // ---------- Selection and offset mapping ----------

  ({int start, int end}) _activeRawSelectionRange() {
    if (_activePane == MarkdownEditorPane.markdown) {
      final selection = rawController.selection;
      if (!selection.isValid) return (start: 0, end: 0);
      final start = math
          .min(selection.start, selection.end)
          .clamp(0, _parsed.raw.length);
      final end = math
          .max(selection.start, selection.end)
          .clamp(0, _parsed.raw.length);
      return (start: start, end: end);
    }

    final selection = styledController.selection;
    if (!selection.isValid) return (start: 0, end: 0);
    final visibleStart = math
        .min(selection.start, selection.end)
        .clamp(0, _parsed.visible.length);
    final visibleEnd = math
        .max(selection.start, selection.end)
        .clamp(0, _parsed.visible.length);
    return _rawRangeForVisibleRange(_parsed, visibleStart, visibleEnd);
  }

  int _visibleStartForRaw(int rawOffset, _ParsedMarkdown parsed) {
    return _rawOffsetToVisible(rawOffset, parsed);
  }

  int _visibleEndForRaw(int rawOffset, _ParsedMarkdown parsed) {
    return _rawOffsetToVisible(rawOffset, parsed);
  }

  ({int start, int end}) _rawRangeForVisibleRange(
    _ParsedMarkdown parsed,
    int start,
    int end,
  ) {
    if (start == end) {
      final offset = _rawOffsetForVisibleBoundary(parsed, start);
      return (start: offset, end: offset);
    }
    var rawStart = parsed.chars[start].rawStart;
    var rawEnd = parsed.chars[end - 1].rawEnd;
    for (final node in parsed.inlineNodes) {
      if (node.visibleStart >= start && node.visibleEnd <= end) {
        rawStart = math.min(rawStart, node.rawStart);
        rawEnd = math.max(rawEnd, node.rawEnd);
      }
    }
    return (start: rawStart, end: rawEnd);
  }

  int _rawOffsetForVisibleBoundary(_ParsedMarkdown parsed, int offset) {
    final visibleLength = parsed.visible.length;
    final p = offset.clamp(0, visibleLength);
    if (parsed.lines.isEmpty) return 0;

    _LineInfo? line;
    for (final candidate in parsed.lines) {
      if (p >= candidate.visibleStart && p <= candidate.visibleEnd) {
        line = candidate;
        break;
      }
    }
    line ??= parsed.lines.last;

    if (p == line.visibleStart) {
      return line.hasVisiblePrefix ? line.rawLineStart : line.rawContentStart;
    }
    if (p <= line.visibleEnd) {
      for (final node in parsed.inlineNodes) {
        if (node.kind == _InlineKind.link && node.visibleEnd == p) {
          return node.rawEnd;
        }
      }
      return parsed.chars[p - 1].rawEnd;
    }
    return parsed.raw.length;
  }

  int _rawOffsetToVisible(int rawOffset, _ParsedMarkdown parsed) {
    var visible = 0;
    for (final char in parsed.chars) {
      if (char.rawEnd <= rawOffset) {
        visible++;
      } else {
        break;
      }
    }
    return visible.clamp(0, parsed.visible.length);
  }

  TextSelection _rawSelectionToVisible(
    TextSelection selection,
    _ParsedMarkdown parsed,
  ) {
    if (!selection.isValid) {
      return TextSelection.collapsed(offset: parsed.visible.length);
    }
    return TextSelection(
      baseOffset: _rawOffsetToVisible(selection.baseOffset, parsed),
      extentOffset: _rawOffsetToVisible(selection.extentOffset, parsed),
    );
  }

  // ---------- Visible edit mapping ----------

  ({int start, int oldEnd, String inserted}) _visibleDiff(
    String oldText,
    String newText,
  ) {
    var start = 0;
    final minLength = math.min(oldText.length, newText.length);
    while (start < minLength && oldText[start] == newText[start]) {
      start++;
    }
    var oldEnd = oldText.length;
    var newEnd = newText.length;
    while (oldEnd > start &&
        newEnd > start &&
        oldText[oldEnd - 1] == newText[newEnd - 1]) {
      oldEnd--;
      newEnd--;
    }
    return (
      start: start,
      oldEnd: oldEnd,
      inserted: newText.substring(start, newEnd),
    );
  }

  // ---------- Rendering ----------

  TextSpan _buildStyledSpan(
    BuildContext context, {
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final text = _parsed.visible;
    if (text.isEmpty) {
      return TextSpan(style: base, text: '');
    }

    final scheme = Theme.of(context).colorScheme;
    final points = <int>{0, text.length};
    for (final range in _parsed.styles) {
      if (range.start >= 0 && range.start <= text.length) {
        points.add(range.start);
      }
      if (range.end >= 0 && range.end <= text.length) {
        points.add(range.end);
      }
    }
    final composing =
        withComposing && styledController.value.isComposingRangeValid
        ? styledController.value.composing
        : null;
    if (composing != null) {
      points.add(composing.start.clamp(0, text.length));
      points.add(composing.end.clamp(0, text.length));
    }

    final sorted = points.toList()..sort();
    final spans = <TextSpan>[];
    for (var i = 0; i < sorted.length - 1; i++) {
      final start = sorted[i];
      final end = sorted[i + 1];
      if (end <= start) continue;

      var bold = false;
      var italic = false;
      var code = false;
      var link = false;
      var heading = 0;
      for (final range in _parsed.styles) {
        if (range.start <= start && end <= range.end) {
          bold = bold || range.bold;
          italic = italic || range.italic;
          code = code || range.code;
          link = link || range.link;
          heading = math.max(heading, range.headingLevel);
        }
      }

      var spanStyle = base;
      if (heading == 1) {
        spanStyle = spanStyle.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1.25,
        );
      } else if (heading == 2) {
        spanStyle = spanStyle.copyWith(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          height: 1.3,
        );
      }
      if (bold) spanStyle = spanStyle.copyWith(fontWeight: FontWeight.bold);
      if (italic) spanStyle = spanStyle.copyWith(fontStyle: FontStyle.italic);
      if (code) {
        spanStyle = spanStyle.copyWith(
          fontFamily: 'monospace',
          backgroundColor: scheme.surfaceContainerHighest,
        );
      }
      if (link) {
        spanStyle = spanStyle.copyWith(
          color: scheme.primary,
          decoration: TextDecoration.underline,
        );
      }
      if (composing != null &&
          composing.start <= start &&
          end <= composing.end) {
        spanStyle = spanStyle.copyWith(decoration: TextDecoration.underline);
      }
      spans.add(TextSpan(text: text.substring(start, end), style: spanStyle));
    }
    return TextSpan(style: base, children: spans);
  }

  // ---------- Parsing ----------

  static final RegExp _taskPrefix = RegExp(
    r'^([ \t]*)([-*+])\s+\[([ xX])\]\s+',
  );
  static final RegExp _headingPrefix = RegExp(r'^(#{1,6})[ \t]+');
  static final RegExp _bulletPrefix = RegExp(r'^([ \t]*)([-*+])\s+');
  static final RegExp _numberedPrefix = RegExp(r'^([ \t]*)(\d+)[.)]\s+');
  static final RegExp _inlinePattern = RegExp(
    r'\*\*(.+?)\*\*|`([^`]+)`|\[([^\]]+)\]\(([^)]+)\)|\*(?!\*)(.+?)\*|_([^_]+)_',
  );

  _ParsedMarkdown _parse(String raw) {
    final visibleBuffer = StringBuffer();
    final chars = <_VisibleChar>[];
    final lines = <_LineInfo>[];
    final inlineNodes = <_InlineNode>[];
    final styles = <_StyleRange>[];

    final rawLines = raw.split('\n');
    var rawPos = 0;
    var visiblePos = 0;

    for (var lineIndex = 0; lineIndex < rawLines.length; lineIndex++) {
      final lineText = rawLines[lineIndex];
      final rawLineStart = rawPos;
      final rawLineEnd = rawLineStart + lineText.length;
      final visibleLineStart = visiblePos;

      var blockKind = _BlockKind.paragraph;
      var rawPrefixEnd = 0;
      var visiblePrefix = '';
      var hasVisiblePrefix = false;
      var headingLevel = 0;
      final task = _taskPrefix.firstMatch(lineText);
      final heading = _headingPrefix.firstMatch(lineText);
      final bullet = _bulletPrefix.firstMatch(lineText);
      final numbered = _numberedPrefix.firstMatch(lineText);

      if (task != null) {
        blockKind = _BlockKind.task;
        rawPrefixEnd = task.end;
        hasVisiblePrefix = true;
        final checked = task.group(3)!.toLowerCase() == 'x';
        visiblePrefix = '${task.group(1)}${checked ? '☑' : '☐'} ';
      } else if (heading != null) {
        final level = heading.group(1)!.length;
        blockKind = level == 1 ? _BlockKind.heading1 : _BlockKind.heading2;
        headingLevel = level == 1 ? 1 : 2;
        rawPrefixEnd = heading.end;
      } else if (bullet != null) {
        blockKind = _BlockKind.bullet;
        rawPrefixEnd = bullet.end;
        hasVisiblePrefix = true;
        visiblePrefix = '${bullet.group(1)}• ';
      } else if (numbered != null) {
        blockKind = _BlockKind.numbered;
        rawPrefixEnd = numbered.end;
        hasVisiblePrefix = true;
        visiblePrefix = '${numbered.group(1)}${numbered.group(2)}. ';
      }

      final rawContentStart = rawLineStart + rawPrefixEnd;
      final visibleLineContentStart = visiblePos + visiblePrefix.length;
      if (visiblePrefix.isNotEmpty) {
        _appendMappedPrefix(
          visibleBuffer,
          chars,
          visiblePrefix,
          rawLineStart,
          rawContentStart,
        );
        visiblePos += visiblePrefix.length;
      }

      final content = lineText.substring(rawPrefixEnd);
      _appendInline(
        content: content,
        rawOffset: rawContentStart,
        visibleBuffer: visibleBuffer,
        chars: chars,
        visiblePos: visiblePos,
        inlineNodes: inlineNodes,
        styles: styles,
      );
      final contentVisibleLength = content.isEmpty
          ? 0
          : _visibleLengthOfInline(content);
      visiblePos += contentVisibleLength;
      final visibleLineEnd = visiblePos;

      if (headingLevel > 0 && visibleLineEnd > visibleLineContentStart) {
        styles.add(
          _StyleRange(
            start: visibleLineContentStart,
            end: visibleLineEnd,
            headingLevel: headingLevel,
          ),
        );
      }

      lines.add(
        _LineInfo(
          visibleStart: visibleLineStart,
          visibleContentStart: visibleLineContentStart,
          visibleEnd: visibleLineEnd,
          rawLineStart: rawLineStart,
          rawContentStart: rawContentStart,
          rawLineEnd: rawLineEnd,
          kind: blockKind,
          hasVisiblePrefix: hasVisiblePrefix,
        ),
      );

      if (lineIndex < rawLines.length - 1) {
        visibleBuffer.write('\n');
        chars.add(_VisibleChar(rawLineEnd, rawLineEnd + 1));
        visiblePos++;
      }
      rawPos = rawLineEnd + 1;
    }

    return _ParsedMarkdown(
      raw: raw,
      visible: visibleBuffer.toString(),
      chars: chars,
      lines: lines,
      inlineNodes: inlineNodes,
      styles: styles,
    );
  }

  void _appendMappedPrefix(
    StringBuffer visibleBuffer,
    List<_VisibleChar> chars,
    String visiblePrefix,
    int rawStart,
    int rawEnd,
  ) {
    visibleBuffer.write(visiblePrefix);
    final rawLength = rawEnd - rawStart;
    final visibleLength = visiblePrefix.length;
    var previousBoundary = rawStart;
    for (var i = 0; i < visibleLength; i++) {
      final boundary = i == visibleLength - 1
          ? rawEnd
          : rawStart + (rawLength * (i + 1) ~/ visibleLength);
      chars.add(_VisibleChar(previousBoundary, boundary));
      previousBoundary = boundary;
    }
  }

  int _visibleLengthOfInline(String content) {
    var length = content.length;
    for (final match in _inlinePattern.allMatches(content)) {
      switch (match.group(1) != null
          ? 1
          : match.group(2) != null
          ? 2
          : match.group(3) != null
          ? 3
          : match.group(5) != null
          ? 5
          : 6) {
        case 1:
          length -= 4;
        case 2:
          length -= 2;
        case 3:
          length -= 4 + match.group(4)!.length;
        case 5:
        case 6:
          length -= 2;
      }
    }
    return length;
  }

  void _appendInline({
    required String content,
    required int rawOffset,
    required StringBuffer visibleBuffer,
    required List<_VisibleChar> chars,
    required int visiblePos,
    required List<_InlineNode> inlineNodes,
    required List<_StyleRange> styles,
  }) {
    var cursor = 0;
    var visibleCursor = visiblePos;
    for (final match in _inlinePattern.allMatches(content)) {
      if (match.start > cursor) {
        final plain = content.substring(cursor, match.start);
        visibleBuffer.write(plain);
        for (var i = 0; i < plain.length; i++) {
          final rawIndex = rawOffset + cursor + i;
          chars.add(_VisibleChar(rawIndex, rawIndex + 1));
          visibleCursor++;
        }
      }

      final bold = match.group(1);
      final code = match.group(2);
      final label = match.group(3);
      final url = match.group(4);
      final italicStar = match.group(5);
      final italicUnderscore = match.group(6);

      final matchRawStart = rawOffset + match.start;
      final matchRawEnd = rawOffset + match.end;
      final nodeVisibleStart = visibleCursor;

      if (bold != null || italicStar != null || italicUnderscore != null) {
        final text = bold ?? italicStar ?? italicUnderscore!;
        final markerLength = bold != null ? 2 : 1;
        final kind = bold != null ? _InlineKind.bold : _InlineKind.italic;
        final innerRawStart = matchRawStart + markerLength;
        visibleBuffer.write(text);
        for (var i = 0; i < text.length; i++) {
          chars.add(_VisibleChar(innerRawStart + i, innerRawStart + i + 1));
          visibleCursor++;
        }
        inlineNodes.add(
          _InlineNode(
            kind: kind,
            visibleStart: nodeVisibleStart,
            visibleEnd: visibleCursor,
            rawStart: matchRawStart,
            rawEnd: matchRawEnd,
          ),
        );
        styles.add(
          _StyleRange(
            start: nodeVisibleStart,
            end: visibleCursor,
            bold: kind == _InlineKind.bold,
            italic: kind == _InlineKind.italic,
          ),
        );
      } else if (code != null) {
        final innerRawStart = matchRawStart + 1;
        visibleBuffer.write(code);
        for (var i = 0; i < code.length; i++) {
          chars.add(_VisibleChar(innerRawStart + i, innerRawStart + i + 1));
          visibleCursor++;
        }
        inlineNodes.add(
          _InlineNode(
            kind: _InlineKind.code,
            visibleStart: nodeVisibleStart,
            visibleEnd: visibleCursor,
            rawStart: matchRawStart,
            rawEnd: matchRawEnd,
          ),
        );
        styles.add(
          _StyleRange(start: nodeVisibleStart, end: visibleCursor, code: true),
        );
      } else if (label != null && url != null) {
        final innerRawStart = matchRawStart + 1;
        visibleBuffer.write(label);
        for (var i = 0; i < label.length; i++) {
          chars.add(_VisibleChar(innerRawStart + i, innerRawStart + i + 1));
          visibleCursor++;
        }
        inlineNodes.add(
          _InlineNode(
            kind: _InlineKind.link,
            visibleStart: nodeVisibleStart,
            visibleEnd: visibleCursor,
            rawStart: matchRawStart,
            rawEnd: matchRawEnd,
          ),
        );
        styles.add(
          _StyleRange(start: nodeVisibleStart, end: visibleCursor, link: true),
        );
      }
      cursor = match.end;
    }

    if (cursor < content.length) {
      final plain = content.substring(cursor);
      visibleBuffer.write(plain);
      for (var i = 0; i < plain.length; i++) {
        final rawIndex = rawOffset + cursor + i;
        chars.add(_VisibleChar(rawIndex, rawIndex + 1));
        visibleCursor++;
      }
    }
  }
}

class _RawEdit {
  const _RawEdit({
    required this.start,
    required this.end,
    required this.replacement,
  });

  final int start;
  final int end;
  final String replacement;
}
