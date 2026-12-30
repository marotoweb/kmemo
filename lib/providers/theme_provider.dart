// lib/providers/theme_provider.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/date_time_format.dart';

/// What to do with an image that is larger than the configured maximum.
enum ImageResizeMode { ask, always, never }

/// SharedPreferences key holding the delay, in days, before an image no note
/// references any more is deleted.
///
/// Written by [ThemeProvider] and read by the sync sweep, so the two never
/// disagree about the key name. `0` means "never delete".
const String kImageOrphanRetentionDaysKey = 'image_orphan_retention_days';

/// How long an unused image waits before it is deleted from the server and the
/// device.
///
/// The sweep builds its reference set from what this device can see, so an image
/// that looks unused here may still be used by a note another device has not
/// uploaded yet. The delay is what keeps that case from deleting the file.
enum ImageOrphanRetention {
  never(0),
  day(1),
  week(7),
  month(30);

  const ImageOrphanRetention(this.days);

  /// Days the file waits, `0` for "never".
  final int days;
}

/// SharedPreferences key holding the days a note may stay in the trash before
/// it is deleted for good. Written by [ThemeProvider] and read by
/// `MemoProvider.purgeExpiredTrash`, so the two never disagree about the name.
const String kTrashRetentionDaysKey = 'trash_retention_days';

/// SharedPreferences keys of the date and time format choices. Written by
/// [ThemeProvider] and read by the notes screens through it.
const String kDateFormatKey = 'date_format';
const String kTimeFormatKey = 'time_format';

/// SharedPreferences key of the "sync on app open" switch.
const String kSyncOnOpenKey = 'sync_on_open';

/// Days a note may stay in the trash when the preference was never set.
const int kTrashRetentionDefaultDays = 30;

/// How long a note stays in the trash before it is deleted for good.
///
/// [never] keeps the old behaviour: a trashed note stays until the user removes
/// it by hand.
enum TrashRetention {
  never(0),
  week(7),
  month(30),
  quarter(90);

  const TrashRetention(this.days);

  /// Days the note waits, `0` for "never".
  final int days;
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  bool _autoWrap = true;
  bool _strikethroughChecked = true;
  bool _showLinkPreviews = true;
  double _widgetBgOpacity = 1.0;
  double _widgetCardOpacity = 1.0;
  bool _showLastSyncHint = true;
  bool _syncOnOpen = false;
  int _imageMaxSide = 1920;
  ImageResizeMode _imageResizeMode = ImageResizeMode.ask;
  ImageOrphanRetention _imageOrphanRetention = ImageOrphanRetention.day;
  TrashRetention _trashRetention = TrashRetention.month;
  DateFormatChoice _dateFormat = DateFormatChoice.automatic;
  TimeFormatChoice _timeFormat = TimeFormatChoice.automatic;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;
  bool get autoWrap => _autoWrap;
  bool get strikethroughChecked => _strikethroughChecked;
  bool get showLinkPreviews => _showLinkPreviews;
  double get widgetBgOpacity => _widgetBgOpacity;
  double get widgetCardOpacity => _widgetCardOpacity;
  bool get showLastSyncHint => _showLastSyncHint;
  bool get syncOnOpen => _syncOnOpen;
  int get imageMaxSide => _imageMaxSide;
  ImageResizeMode get imageResizeMode => _imageResizeMode;
  ImageOrphanRetention get imageOrphanRetention => _imageOrphanRetention;
  TrashRetention get trashRetention => _trashRetention;
  DateFormatChoice get dateFormat => _dateFormat;
  TimeFormatChoice get timeFormat => _timeFormat;

  final Completer<void> _preferencesReady = Completer<void>();

  ThemeProvider() {
    _loadThemePreference();
  }

  /// Completes after the stored preferences have been read into memory.
  Future<void> get preferencesReady => _preferencesReady.future;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme_mode') ?? 0;
    final lang = prefs.getString('language_code');
    _autoWrap = prefs.getBool('auto_wrap') ?? true;
    _strikethroughChecked = prefs.getBool('strikethrough_checked') ?? true;
    _showLinkPreviews = prefs.getBool('show_link_previews') ?? true;
    _widgetBgOpacity = prefs.getDouble('widget_bg_opacity') ?? 1.0;
    _widgetCardOpacity = prefs.getDouble('widget_card_opacity') ?? 1.0;
    _showLastSyncHint = prefs.getBool('show_last_sync_hint') ?? true;
    _syncOnOpen = prefs.getBool(kSyncOnOpenKey) ?? false;
    _imageMaxSide = prefs.getInt('image_max_side') ?? 1920;
    _imageResizeMode = ImageResizeMode.values.firstWhere(
      (mode) => mode.name == prefs.getString('image_resize_mode'),
      orElse: () => ImageResizeMode.ask,
    );
    final retentionDays = prefs.getInt(kImageOrphanRetentionDaysKey);
    _imageOrphanRetention = ImageOrphanRetention.values.firstWhere(
      (mode) => mode.days == (retentionDays ?? 1),
      orElse: () => ImageOrphanRetention.day,
    );
    final trashDays = prefs.getInt(kTrashRetentionDaysKey);
    _trashRetention = TrashRetention.values.firstWhere(
      (mode) => mode.days == (trashDays ?? kTrashRetentionDefaultDays),
      orElse: () => TrashRetention.month,
    );
    _dateFormat = DateFormatChoice.values.firstWhere(
      (choice) => choice.name == prefs.getString(kDateFormatKey),
      orElse: () => DateFormatChoice.automatic,
    );
    _timeFormat = TimeFormatChoice.values.firstWhere(
      (choice) => choice.name == prefs.getString(kTimeFormatKey),
      orElse: () => TimeFormatChoice.automatic,
    );
    if (lang != null && lang.isNotEmpty) {
      _locale = Locale(lang);
    }
    if (themeIndex == 1) {
      _themeMode = ThemeMode.light;
    } else if (themeIndex == 2) {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    // The preferences load asynchronously: a provider disposed before they
    // arrive (a test, or a screen that replaced it) must not throw.
    if (!_disposed) notifyListeners();
    if (!_preferencesReady.isCompleted) _preferencesReady.complete();
  }

  /// Puts every setting back to the value of a fresh install.
  ///
  /// The caller clears the stored preferences (the "delete all app data"
  /// action); this only resets the in-memory state and writes nothing back, so
  /// the stored state stays empty like on a new install.
  void resetToDefaults() {
    _themeMode = ThemeMode.system;
    _locale = null;
    _autoWrap = true;
    _strikethroughChecked = true;
    _showLinkPreviews = true;
    _widgetBgOpacity = 1.0;
    _widgetCardOpacity = 1.0;
    _showLastSyncHint = true;
    _syncOnOpen = false;
    _imageMaxSide = 1920;
    _imageResizeMode = ImageResizeMode.ask;
    _imageOrphanRetention = ImageOrphanRetention.day;
    _trashRetention = TrashRetention.month;
    _dateFormat = DateFormatChoice.automatic;
    _timeFormat = TimeFormatChoice.automatic;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    int themeIndex = 0;
    if (mode == ThemeMode.light) themeIndex = 1;
    if (mode == ThemeMode.dark) themeIndex = 2;
    await prefs.setInt('theme_mode', themeIndex);
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove('language_code');
    } else {
      await prefs.setString('language_code', locale.languageCode);
    }
  }

  Future<void> setAutoWrap(bool value) async {
    _autoWrap = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_wrap', value);
  }

  Future<void> setStrikethroughChecked(bool value) async {
    _strikethroughChecked = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('strikethrough_checked', value);
  }

  Future<void> setShowLinkPreviews(bool value) async {
    _showLinkPreviews = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_link_previews', value);
  }

  Future<void> setWidgetBgOpacity(double value) async {
    _widgetBgOpacity = value.clamp(0.0, 1.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('widget_bg_opacity', _widgetBgOpacity);
  }

  Future<void> setImageMaxSide(int value) async {
    _imageMaxSide = value == 1280 ? 1280 : 1920;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('image_max_side', _imageMaxSide);
  }

  Future<void> setImageResizeMode(ImageResizeMode value) async {
    _imageResizeMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('image_resize_mode', value.name);
  }

  Future<void> setImageOrphanRetention(ImageOrphanRetention value) async {
    _imageOrphanRetention = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kImageOrphanRetentionDaysKey, value.days);
  }

  /// Changes how long a note stays in the trash before it is deleted for good.
  ///
  /// The cleanup runs on the next start, resume or trash screen visit, so the
  /// stored value is the only thing this setter has to do.
  Future<void> setTrashRetention(TrashRetention value) async {
    _trashRetention = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kTrashRetentionDaysKey, value.days);
  }

  /// Changes how dates are shown. The notes screens read this provider, so the
  /// lists are redrawn with the new format.
  Future<void> setDateFormat(DateFormatChoice value) async {
    _dateFormat = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kDateFormatKey, value.name);
  }

  /// Changes how times are shown.
  Future<void> setTimeFormat(TimeFormatChoice value) async {
    _timeFormat = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kTimeFormatKey, value.name);
  }

  Future<void> setShowLastSyncHint(bool value) async {
    _showLastSyncHint = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_last_sync_hint', value);
  }

  Future<void> setSyncOnOpen(bool value) async {
    _syncOnOpen = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kSyncOnOpenKey, value);
  }

  Future<void> setWidgetCardOpacity(double value) async {
    _widgetCardOpacity = value.clamp(0.0, 1.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('widget_card_opacity', _widgetCardOpacity);
  }
}
