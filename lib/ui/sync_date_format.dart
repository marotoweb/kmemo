// lib/ui/sync_date_format.dart

import 'package:flutter/widgets.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../models/date_time_format.dart';
import '../providers/theme_provider.dart';

/// Absolute date and time of a sync, for the places where the exact moment
/// matters (the home card shown while pulling the list).
///
/// The date and time formats follow the choices in Settings, General.
String formatSyncAbsolute(BuildContext context, DateTime last) {
  final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
  return formatNoteDateTime(
    last,
    dateChoice: themeProvider.dateFormat,
    timeChoice: themeProvider.timeFormat,
    languageCode: Localizations.localeOf(context).languageCode,
  );
}

/// Last sync in the form the settings screen uses: relative under a day and
/// absolute after that, so the same note shows the same text in both places.
String formatSyncDate(BuildContext context, DateTime? last) {
  if (last == null) return AppLocalizations.of(context)!.lastSyncNever;
  final diff = DateTime.now().difference(last);
  final l10n = AppLocalizations.of(context)!;
  if (diff.inMinutes < 1) return l10n.lastSyncJustNow;
  if (diff.inHours < 1) return l10n.lastSyncMinutesAgo('${diff.inMinutes}');
  if (diff.inDays < 1) return l10n.lastSyncHoursAgo('${diff.inHours}');
  return formatSyncAbsolute(context, last);
}
