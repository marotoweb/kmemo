// lib/ui/manual_sync.dart

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../providers/memo_provider.dart';
import 'widgets/app_snackbar.dart';
import 'widgets/sync_prompts.dart';
import 'screens/sync_settings_screen.dart';
import 'sync_message.dart';

/// Runs a manual sync cycle and reports the result.
///
/// The home screen uses this flow for its cloud button. [onProgress] lets the
/// caller draw its own progress card; the helper only owns the cycle and the
/// messages.
///
/// Returns false when no backend is configured. The snackbar already offers
/// the shortcut to the sync settings in that case.
Future<bool> runManualSync(
  BuildContext context,
  MemoProvider provider, {
  void Function(int done, int total)? onProgress,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final storage = provider.storage;
  if (storage == null || !storage.isConfigured) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      buildAppSnackBar(
        context,
        message: l10n.cloudNotConfigured,
        actionLabel: l10n.settings,
        onAction: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SyncSettingsScreen())),
      ),
    );
    return false;
  }

  try {
    final undecryptable = await provider.performSync(
      force: true,
      onProgress: onProgress,
      // An encrypted folder has to be readable from here too: asking for the
      // passphrase is how the app adopts the encryption of the folder.
      requestPassphrase: (file) async => context.mounted
          ? requestSyncPassphrase(context, remoteFileId: file)
          : null,
      confirmDeleteRemote: (_) async =>
          context.mounted ? confirmDeleteRemoteNote(context) : false,
    );
    if (!context.mounted) return true;
    final message = undecryptable > 0
        // The string declares `count` as text, unlike the others.
        ? l10n.syncPartialFailure('$undecryptable')
        : syncResultMessage(
            l10n,
            synced: provider.lastSyncNoteCount,
            deleted: provider.lastSyncDeletedCount,
          );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(buildAppSnackBar(context, message: message));
  } catch (e) {
    if (!context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      buildAppSnackBar(context, message: l10n.syncErrorWithDetail('$e')),
    );
  }
  return true;
}
