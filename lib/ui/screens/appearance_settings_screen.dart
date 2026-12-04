// lib/ui/screens/appearance_settings_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/memo_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/widget_service.dart';
import '../widgets/settings_widgets.dart';

/// Theme and widget transparency.
///
/// The widget options change nothing on desktop, so they are hidden there.
class AppearanceSettingsScreen extends StatefulWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  State<AppearanceSettingsScreen> createState() =>
      _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState extends State<AppearanceSettingsScreen> {
  /// Pending widget refresh after the user stops adjusting an opacity slider.
  Timer? _widgetRefreshDebounce;

  @override
  void dispose() {
    _widgetRefreshDebounce?.cancel();
    super.dispose();
  }

  /// Coalesces rapid opacity adjustments into a single widget refresh: each
  /// slider release reschedules the timer, so dragging back and forth only
  /// rebuilds the widget once the value settles.
  void _scheduleWidgetRefresh() {
    _widgetRefreshDebounce?.cancel();
    _widgetRefreshDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      Provider.of<MemoProvider>(context, listen: false).refreshWidget();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearanceTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        children: [
          SettingsCard(
            child: ListTile(
              title: Text(l10n.theme),
              trailing: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildThemeSegment(
                      context,
                      l10n.light,
                      ThemeMode.light,
                      themeProvider.themeMode == ThemeMode.light,
                    ),
                    _buildThemeSegment(
                      context,
                      l10n.dark,
                      ThemeMode.dark,
                      themeProvider.themeMode == ThemeMode.dark,
                    ),
                    _buildThemeSegment(
                      context,
                      l10n.auto,
                      ThemeMode.system,
                      themeProvider.themeMode == ThemeMode.system,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (WidgetService.isSupported) ...[
            const SizedBox(height: 24),
            SettingsSectionTitle(l10n.widget),
            SettingsCard(
              child: Column(
                children: [
                  _buildTransparencyTile(
                    context,
                    title: l10n.widgetBackgroundTransparency,
                    // The stored value is opacity; the slider shows transparency
                    // (0% = fully opaque, 100% = fully transparent).
                    transparency: 1 - themeProvider.widgetBgOpacity,
                    onChanged: (value) =>
                        themeProvider.setWidgetBgOpacity(1 - value),
                  ),
                  const Divider(height: 1),
                  _buildTransparencyTile(
                    context,
                    title: l10n.widgetCardTransparency,
                    transparency: 1 - themeProvider.widgetCardOpacity,
                    onChanged: (value) =>
                        themeProvider.setWidgetCardOpacity(1 - value),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Slider tile used by the widget transparency settings. [transparency] is
  /// 0.0 for fully opaque and 1.0 for fully transparent; the stored value is
  /// the inverse opacity. The widget payload is refreshed 300 ms after the
  /// user releases the slider, so dragging stays smooth.
  Widget _buildTransparencyTile(
    BuildContext context, {
    required String title,
    required double transparency,
    required Future<void> Function(double) onChanged,
  }) {
    final value = transparency.clamp(0.0, 1.0);
    final percent = (value * 100).round();
    final label = AppLocalizations.of(context)!.transparencyPercent(percent);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title)),
              Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
          Slider(
            value: value.clamp(0.0, 1.0),
            min: 0,
            max: 1,
            divisions: 20,
            label: label,
            onChanged: (newValue) => onChanged(newValue),
            onChangeEnd: (_) => _scheduleWidgetRefresh(),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSegment(
    BuildContext context,
    String label,
    ThemeMode mode,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: () {
        Provider.of<ThemeProvider>(context, listen: false).setThemeMode(mode);
        Provider.of<MemoProvider>(context, listen: false).refreshWidget();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          // Same vivid amber in both themes (theme primary), with a dark
          // foreground that stays readable on the yellow.
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? Theme.of(context).colorScheme.onPrimary
                : Colors.grey,
          ),
        ),
      ),
    );
  }
}
