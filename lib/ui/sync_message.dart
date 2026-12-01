// lib/ui/sync_message.dart

import '../l10n/app_localizations.dart';

/// The text that reports a finished sync.
///
/// A note removed because another device published its tombstone is not a note
/// that arrived: counting it as synced made the report say "1 note synced"
/// after a cycle that only deleted one. [deleted] is the number of notes
/// removed here, [synced] the number uploaded or downloaded.
String syncResultMessage(
  AppLocalizations l10n, {
  required int synced,
  required int deleted,
}) {
  if (synced == 0 && deleted == 0) return l10n.syncUpToDate;
  if (deleted == 0) return l10n.syncCompletedWithCount(synced);
  if (synced == 0) return l10n.syncCompletedDeleted('$deleted');
  return l10n.syncCompletedMixed('$synced', '$deleted');
}
