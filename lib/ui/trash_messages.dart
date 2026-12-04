// lib/ui/trash_messages.dart

import '../l10n/app_localizations.dart';

/// Message shown when notes are sent to the trash.
///
/// The user learns the deadline at the moment it starts, so the automatic
/// deletion is never a surprise. [retentionDays] is `0` for "never", which
/// keeps the old wording without a deadline.
String trashMessage(
  AppLocalizations l10n, {
  required int retentionDays,
  int count = 1,
}) {
  if (retentionDays <= 0) {
    return count > 1
        ? l10n.notesSentToTrashCount('$count')
        : l10n.noteSentToTrash;
  }
  return count > 1
      ? l10n.notesSentToTrashAutoDelete('$count', '$retentionDays')
      : l10n.noteSentToTrashAutoDelete('$retentionDays');
}
