/// Minimum delay between two automatic sync-on-open attempts.
const Duration kSyncOnOpenMinInterval = Duration(minutes: 1);

/// Decides whether opening or resuming the app should start a background sync.
///
/// The automatic sync runs without UI and without asking for the passphrase.
/// It only starts with the setting enabled, a configured backend and the home
/// screen on top. [lastAttempt] is kept in memory by the caller so a burst of
/// app switches does not launch repeated cycles.
bool shouldSyncOnOpen({
  required bool enabled,
  required bool backendConfigured,
  required bool homeVisible,
  required DateTime now,
  DateTime? lastAttempt,
  Duration minInterval = kSyncOnOpenMinInterval,
}) {
  if (!enabled || !backendConfigured || !homeVisible) return false;
  if (lastAttempt == null) return true;
  return now.difference(lastAttempt) >= minInterval;
}
