// lib/ui/screens/sync_section_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/theme_provider.dart';
import '../../services/sync_debug_log.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/settings_widgets.dart';
import 'sync_settings_screen.dart';

/// Remote storage, the sync log and the pull hint.
///
/// Configuring the storage opens the page that owns the token, the folder and
/// the encryption; this page only gathers the sync options in one place.
class SyncSectionScreen extends StatelessWidget {
  const SyncSectionScreen({super.key});

  /// Copies the sync log (counts and decisions, no content) to the clipboard.
  Future<void> _copySyncLog(BuildContext context) async {
    final log = await SyncDebugLog.read();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (log.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(buildAppSnackBar(context, message: l10n.syncLogEmpty));
      return;
    }
    await Clipboard.setData(ClipboardData(text: log));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(buildAppSnackBar(context, message: l10n.copiedToClipboard));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        children: [
          SettingsCard(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.remoteStorage),
                  subtitle: Text(
                    l10n.syncSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SyncSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                // The sync log has no credential and no note content, so it can
                // be copied from a release build: it is how a problem with a
                // note that does not reach the other device gets diagnosed.
                ListTile(
                  title: Text(l10n.syncLog),
                  subtitle: Text(
                    l10n.syncLogSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(
                    Icons.copy,
                    size: 18,
                    color: Colors.grey,
                  ),
                  onTap: () => _copySyncLog(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.syncOnOpen),
                  subtitle: Text(
                    l10n.syncOnOpenSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: themeProvider.syncOnOpen,
                  onChanged: (value) => themeProvider.setSyncOnOpen(value),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.showLastSyncHint),
                  subtitle: Text(
                    l10n.showLastSyncHintSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: themeProvider.showLastSyncHint,
                  onChanged: (value) =>
                      themeProvider.setShowLastSyncHint(value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Uploads run after every edit, and the changes made on another
          // device arrive on the next pull or manual sync; the hint says so.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.syncAutomaticHint,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
