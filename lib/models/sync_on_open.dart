/// Minimum delay between two automatic sync-on-open attempts.
const Duration kSyncOnOpenMinInterval = Duration(minutes: 1);

/// Decides whether opening or resuming the app should start a background sync.
///
/// The automatic sync runs without UI and without asking for the passphrase.
/// It only starts with the setting enabled, a configured backend and the home
/// screen on top. [lastAttempt] is kept in memory by the caller, and [lastSync]
/// is the last completed cycle stored by the backend, so neither repeated app
/// switches nor a sync from another path starts a second cycle within the
/// interval.
bool shouldSyncOnOpen({
  required bool enabled,
  required bool backendConfigured,
  required bool homeVisible,
  required DateTime now,
  DateTime? lastAttempt,
  DateTime? lastSync,
  Duration minInterval = kSyncOnOpenMinInterval,
}) {
  if (!enabled || !backendConfigured || !homeVisible) return false;
  DateTime? latest;
  if (lastAttempt != null && lastSync != null) {
    latest = lastAttempt.isAfter(lastSync) ? lastAttempt : lastSync;
  } else {
    latest = lastAttempt ?? lastSync;
  }
  if (latest == null) return true;
  return now.difference(latest) >= minInterval;
}
