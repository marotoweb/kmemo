// lib/ui/widgets/markdown_editor_prototype.dart

import 'package:flutter/material.dart';

import 'markdown_editor_controller.dart';

/// Isolated prototype of the Markdown editor.
///
/// It has no database, note payload or navigation dependency. Wide windows
/// show the Markdown and styled views side by side, both editable. Narrow
/// windows show one view and a toggle between the two. The prototype exists to
/// validate caret, selection, undo, focus switching and two-way syncing before
/// the editor is wired into the notes screen.
class MarkdownEditorPrototype extends StatefulWidget {
  const MarkdownEditorPrototype({super.key, this.initialMarkdown = ''});

  final String initialMarkdown;

  @override
  State<MarkdownEditorPrototype> createState() =>
      _MarkdownEditorPrototypeState();
}

class _MarkdownEditorPrototypeState extends State<MarkdownEditorPrototype> {
  static const double _splitBreakpoint = 700;
  static const double _minSplit = 0.25;
  static const double _maxSplit = 0.75;

  late final MarkdownEditorController _controller;
  final FocusNode _rawFocus = FocusNode(debugLabel: 'prototype-raw');
  final FocusNode _styledFocus = FocusNode(debugLabel: 'prototype-styled');
  double _splitRatio = 0.5;

  @override
  void initState() {
    super.initState();
    _controller = MarkdownEditorController(
      initialMarkdown: widget.initialMarkdown,
    );
    _controller.addListener(_onControllerChanged);
    _rawFocus.addListener(_onRawFocus);
    _styledFocus.addListener(_onStyledFocus);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _onRawFocus() {
    if (_rawFocus.hasFocus) {
      _controller.setActivePane(MarkdownEditorPane.markdown);
    }
  }

  void _onStyledFocus() {
    if (_styledFocus.hasFocus) {
      _controller.setActivePane(MarkdownEditorPane.styled);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _rawFocus.removeListener(_onRawFocus);
    _styledFocus.removeListener(_onStyledFocus);
    _rawFocus.dispose();
    _styledFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          _buildToolbar(context),
          const Divider(height: 1),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= _splitBreakpoint) {
                  return _buildSplit(context, constraints.maxWidth);
                }
                return _buildSingle(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final narrow = MediaQuery.sizeOf(context).width < _splitBreakpoint;
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('prototype-undo'),
                  onPressed: _controller.canUndo ? _controller.undo : null,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  key: const ValueKey('prototype-redo'),
                  onPressed: _controller.canRedo ? _controller.redo : null,
                  icon: const Icon(Icons.redo),
                ),
                const VerticalDivider(width: 8),
                _formatButton('bold', Icons.format_bold, MarkdownFormat.bold),
                _formatButton(
                  'italic',
                  Icons.format_italic,
                  MarkdownFormat.italic,
                ),
                _formatButton('code', Icons.code, MarkdownFormat.code),
                _formatButton(
                  'heading1',
                  Icons.looks_one_outlined,
                  MarkdownFormat.heading1,
                ),
                _formatButton(
                  'heading2',
                  Icons.looks_two_outlined,
                  MarkdownFormat.heading2,
                ),
                _formatButton(
                  'bullet',
                  Icons.format_list_bulleted,
                  MarkdownFormat.bulletList,
                ),
                _formatButton(
                  'numbered',
                  Icons.format_list_numbered,
                  MarkdownFormat.numberedList,
                ),
                _formatButton(
                  'task',
                  Icons.check_box_outlined,
                  MarkdownFormat.taskList,
                ),
              ],
            ),
          ),
        ),
        if (narrow)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: const ValueKey('prototype-mode-styled'),
                isSelected: _controller.activePane == MarkdownEditorPane.styled,
                style: IconButton.styleFrom(
                  backgroundColor:
                      _controller.activePane == MarkdownEditorPane.styled
                      ? scheme.secondaryContainer
                      : null,
                ),
                onPressed: () {
                  _controller.setActivePane(MarkdownEditorPane.styled);
                },
                icon: const Icon(Icons.text_fields),
              ),
              IconButton(
                key: const ValueKey('prototype-mode-markdown'),
                isSelected:
                    _controller.activePane == MarkdownEditorPane.markdown,
                style: IconButton.styleFrom(
                  backgroundColor:
                      _controller.activePane == MarkdownEditorPane.markdown
                      ? scheme.secondaryContainer
                      : null,
                ),
                onPressed: () {
                  _controller.setActivePane(MarkdownEditorPane.markdown);
                },
                icon: const Icon(Icons.code),
              ),
            ],
          ),
      ],
    );
  }

  Widget _formatButton(String name, IconData icon, MarkdownFormat format) {
    return IconButton(
      key: ValueKey('prototype-$name'),
      onPressed: () => _controller.applyFormat(format),
      icon: Icon(icon),
    );
  }

  Widget _buildSplit(BuildContext context, double maxWidth) {
    final leftFlex = (_splitRatio * 1000).round().clamp(1, 999);
    return Actions(
      actions: {
        UndoTextIntent: CallbackAction<UndoTextIntent>(
          onInvoke: (_) {
            _controller.undo();
            return null;
          },
        ),
        RedoTextIntent: CallbackAction<RedoTextIntent>(
          onInvoke: (_) {
            _controller.redo();
            return null;
          },
        ),
      },
      child: Row(
        children: [
          Expanded(
            flex: leftFlex,
            child: _buildPane(
              context,
              raw: true,
              active: _controller.activePane == MarkdownEditorPane.markdown,
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.resizeColumn,
            child: GestureDetector(
              key: const ValueKey('prototype-divider'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _splitRatio = (_splitRatio + details.delta.dx / maxWidth)
                      .clamp(_minSplit, _maxSplit);
                });
              },
              child: const SizedBox(
                width: 8,
                child: Center(child: VerticalDivider(width: 1)),
              ),
            ),
          ),
          Expanded(
            flex: 1000 - leftFlex,
            child: _buildPane(
              context,
              raw: false,
              active: _controller.activePane == MarkdownEditorPane.styled,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingle(BuildContext context) {
    final raw = _controller.activePane == MarkdownEditorPane.markdown;
    return _buildPane(context, raw: raw, active: true);
  }

  Widget _buildPane(
    BuildContext context, {
    required bool raw,
    required bool active,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final controller = raw
        ? _controller.rawController
        : _controller.styledController;
    final focusNode = raw ? _rawFocus : _styledFocus;
    final field = TextField(
      key: ValueKey(raw ? 'prototype-raw-field' : 'prototype-styled-field'),
      controller: controller,
      focusNode: focusNode,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: TextInputType.multiline,
      style: raw
          ? const TextStyle(fontFamily: 'monospace', fontSize: 14, height: 1.45)
          : const TextStyle(fontSize: 16, height: 1.45),
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(14),
      ),
      onChanged: (text) {
        if (raw) {
          _controller.handleRawChanged(text, controller.selection);
        } else {
          _controller.handleStyledChanged(text, controller.selection);
        }
      },
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: active ? scheme.primary : Colors.transparent,
          width: 1,
        ),
      ),
      child: field,
    );
  }
}
