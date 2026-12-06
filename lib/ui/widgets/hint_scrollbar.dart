// lib/ui/widgets/hint_scrollbar.dart

import 'dart:async';

import 'package:flutter/material.dart';

/// The muted scrollbar thumb, shared by the drawer and every page.
///
/// The default light grey stands out on the dark background; a low-alpha
/// surface colour blends with either theme.
ScrollbarThemeData appScrollbarTheme(ThemeData theme) {
  return ScrollbarThemeData(
    thumbColor: WidgetStatePropertyAll(
      theme.colorScheme.onSurface.withValues(alpha: 0.25),
    ),
  );
}

/// The scroll behavior used by the whole app.
///
/// Every vertical scroll view gets a scrollbar that appears for a moment when
/// it is first laid out, only when there is something to scroll, and then
/// fades. Android shows no scrollbar by default, so the pages gave no sign that
/// they scroll.
///
/// The drawer keeps its own scrollbar, because it flashes again every time the
/// drawer opens instead of only when the list is built. Text fields keep their
/// own scrollable, so a scrollbar is never added inside them. Horizontal
/// scroll views are left alone: a bar across the bottom is not the hint the
/// app needs.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) != Axis.vertical) {
      return child;
    }
    if (context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return child;
    }
    if (context.findAncestorWidgetOfExactType<Drawer>() != null) {
      return child;
    }
    final controller = details.controller;
    if (controller == null) return child;
    return HintScrollbar(controller: controller, child: child);
  }
}

/// A scrollbar that shows its thumb briefly when it is built, then fades.
///
/// The hint is skipped when the scroll view fits, so an irrelevant bar never
/// appears. Once the flash ends the scrollbar keeps the default behavior: it
/// shows while the user scrolls and fades when they stop.
class HintScrollbar extends StatefulWidget {
  const HintScrollbar({
    super.key,
    required this.controller,
    required this.child,
  });

  final ScrollController controller;
  final Widget child;

  @override
  State<HintScrollbar> createState() => _HintScrollbarState();
}

class _HintScrollbarState extends State<HintScrollbar> {
  static const Duration _hintDuration = Duration(milliseconds: 1500);
  bool _show = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _flash();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _flash() {
    _hideTimer?.cancel();
    _scheduleHint(0);
  }

  void _scheduleHint(int attempt) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = widget.controller.hasClients
          ? widget.controller.position
          : null;
      if (position == null || position.maxScrollExtent <= 0) {
        // A list can be empty on the first frame and fill on a later one; the
        // metrics notification tries again when that happens.
        if (attempt < 3) {
          _scheduleHint(attempt + 1);
        } else if (_show) {
          setState(() => _show = false);
        }
        return;
      }
      if (!_show) setState(() => _show = true);
      _hideTimer = Timer(_hintDuration, () {
        if (mounted) setState(() => _show = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        // The content became scrollable after the first frame (a load, a
        // rotation or a longer note); show the hint again.
        if (notification.metrics.maxScrollExtent > 0) _flash();
        return false;
      },
      child: ScrollbarTheme(
        data: appScrollbarTheme(theme),
        child: Scrollbar(
          controller: widget.controller,
          thumbVisibility: _show,
          // The content stays the way to scroll; a draggable thumb on every
          // list would compete with the card swipes and the reorder drag.
          interactive: false,
          child: widget.child,
        ),
      ),
    );
  }
}
