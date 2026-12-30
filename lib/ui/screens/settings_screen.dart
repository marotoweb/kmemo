// lib/ui/screens/settings_screen.dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/encryption_service.dart';
import '../../services/image_attachment_service.dart';
import '../../services/kdrive_storage.dart';
import '../../services/webdav_storage.dart';
import '../../providers/memo_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/update_service.dart';
import '../../services/sync_debug_log.dart';
import '../../services/widget_debug_log.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/simple_markdown.dart';
import 'appearance_settings_screen.dart';
import 'backup_settings_screen.dart';
import 'general_settings_screen.dart';
import 'licenses_screen.dart';
import 'notes_settings_screen.dart';
import 'onboarding_screen.dart';
import 'sync_section_screen.dart';
import '../widgets/settings_widgets.dart';
import 'package:kmemo/l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = 'Loading...';
  bool _isCheckingUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = packageInfo.version;
    });
  }

  Future<void> _checkForUpdate() async {
    setState(() => _isCheckingUpdate = true);
    final info = await UpdateService().checkForUpdate();
    if (!mounted) return;
    setState(() => _isCheckingUpdate = false);

    if (info.error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(
          context,
          message: AppLocalizations.of(context)!.updateCheckFailed,
        ),
      );
      return;
    }

    if (!info.hasUpdate) {
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(
          context,
          message: AppLocalizations.of(context)!.upToDateMessage(
            info.latestVersion,
          ),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          // The release notes are prose: the default dialog width turned them
          // into a narrow column. They now use almost the whole screen, with a
          // readable cap on wide windows.
          insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
          contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          title: Text(AppLocalizations.of(ctx)!.newVersionAvailable),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(ctx)!.newVersionMessage(
                        info.latestVersion,
                        info.currentVersion,
                      ),
                    ),
                    if (info.releaseNotes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(ctx)!.releaseNotes,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      SimpleMarkdown(
                        UpdateService.withoutPlatformTags(info.releaseNotes),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(AppLocalizations.of(ctx)!.later),
            ),
            if (info.releaseUrl.isNotEmpty)
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _launchUrl(info.releaseUrl);
                },
                child: Text(AppLocalizations.of(ctx)!.viewReleasePage),
              ),
            if (info.downloadUrl.isNotEmpty)
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _launchUrl(info.downloadUrl);
                },
                child: Text(AppLocalizations.of(ctx)!.downloadUpdate),
              ),
          ],
        );
      },
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  /// Copies the debug-only widget log so it can be pasted into a report when
  /// ADB/wireless debugging is not available.
  Future<void> _copyWidgetDebugLog() async {
    final log = await WidgetDebugLog.read();
    if (!mounted) return;
    if (log.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        buildAppSnackBar(
          context,
          message: 'Widget log is empty. Reproduce the issue first.',
        ),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: log));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      buildAppSnackBar(
        context,
        message: 'Widget log copied to the clipboard.',
      ),
    );
  }

  /// Confirmation shared by the two destructive actions: the consequence is
  /// spelled out, the safe choice is Cancel and the action itself is red.
  Future<bool> _confirmDestructive({
    required String title,
    required String body,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 32,
        ),
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(ctx)!.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  /// Removes every note from this device (active, archived and in the trash).
  /// The server is not touched.
  Future<void> _deleteAllNotes() async {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<MemoProvider>(context, listen: false);
    final confirmed = await _confirmDestructive(
      title: l10n.deleteAllNotesConfirmTitle,
      body: l10n.deleteAllNotesConfirmBody,
      action: l10n.deleteAllNotesConfirmAction,
    );
    if (!confirmed) return;
    await provider.deleteAllNotesLocally();
    // Every local note is gone, so their files are orphaned: remove them.
    await ImageAttachmentService().clearAll();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      buildAppSnackBar(context, message: l10n.allNotesDeleted),
    );
  }

  /// Factory reset of this device: notes, settings, sync configuration and
  /// caches. The copies already uploaded stay on the server.
  Future<void> _deleteAllAppData() async {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<MemoProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    // The storages are captured before the first await: they are the instances
    // the app is using, so clearing them also clears their in-memory state.
    KDriveStorage? kdrive;
    WebDAVStorage? webdav;
    try {
      kdrive = Provider.of<KDriveStorage>(context, listen: false);
    } catch (_) {
      // Not registered (tests).
    }
    try {
      webdav = Provider.of<WebDAVStorage>(context, listen: false);
    } catch (_) {
      // Not registered (tests).
    }

    final confirmed = await _confirmDestructive(
      title: l10n.deleteAllDataConfirmTitle,
      body: l10n.deleteAllDataConfirmBody,
      action: l10n.deleteAllDataConfirmAction,
    );
    if (!confirmed) return;

    await provider.wipeAllData();
    await (kdrive ?? KDriveStorage()).clearConfiguration();
    await (webdav ?? WebDAVStorage()).clearConfiguration();
    EncryptionService.instance.disable();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // The diagnostics belong to the local data as well: a fresh install has no
    // sync log and no widget log, and the action promises exactly that. They
    // are removed in the background: deleting a log must never delay the reset
    // or fail it.
    unawaited(SyncDebugLog.clear());
    unawaited(WidgetDebugLog.clear());
    unawaited(ImageAttachmentService().clearAll());

    // Every setting goes back to what a fresh install has. The reset does not
    // write the defaults back, so the stored state stays empty and the next
    // start reads the same defaults.
    themeProvider.resetToDefaults();
    provider.refreshWidget();

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      buildAppSnackBar(context, message: l10n.allDataDeleted),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        // Extra bottom padding so the danger zone is not covered by the
        // system navigation bar.
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        children: [
          SettingsDestinationCard(
            icon: Icons.tune,
            title: l10n.generalTitle,
            subtitle: l10n.generalTitleSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GeneralSettingsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          SettingsDestinationCard(
            icon: Icons.cloud_sync_outlined,
            title: l10n.syncTitle,
            subtitle: l10n.syncTitleSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SyncSectionScreen()),
            ),
          ),
          const SizedBox(height: 12),
          SettingsDestinationCard(
            icon: Icons.palette_outlined,
            title: l10n.appearanceTitle,
            subtitle: l10n.appearanceTitleSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AppearanceSettingsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SettingsDestinationCard(
            icon: Icons.edit_note,
            title: l10n.editorTitle,
            subtitle: l10n.editorTitleSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotesSettingsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          SettingsDestinationCard(
            icon: Icons.backup_outlined,
            title: l10n.backupTitle,
            subtitle: l10n.backupSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BackupSettingsScreen()),
            ),
          ),
          const SizedBox(height: 24),

          // SECTION: ISSUE REPORTING
          SettingsSectionTitle(l10n.reportProblem),
          SettingsCard(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.sendFeedback),
                  subtitle: Text(
                    l10n.reportBugSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _launchUrl(
                    'https://github.com/marotoweb/kmemo/issues/new',
                  ),
                ),
                // Debug-only: there is no ADB on devices without wireless
                // debugging, so the widget log is copied from here.
                if (kDebugMode) ...[
                  Divider(
                    height: 1,
                    color: isDarkMode
                        ? Colors.grey.shade800
                        : Colors.grey.shade300,
                  ),
                  ListTile(
                    title: const Text('Widget debug log'),
                    subtitle: const Text(
                      'Copy the recent widget events to the clipboard',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    trailing: const Icon(Icons.copy),
                    onTap: _copyWidgetDebugLog,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // SECTION: ABOUT
          SettingsSectionTitle(l10n.about),
          SettingsCard(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.howItWorks),
                  subtitle: Text(
                    l10n.howItWorksSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OnboardingScreen(firstRun: false),
                    ),
                  ),
                ),
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade300,
                ),
                // The version is the subtitle of the update check on purpose:
                // a separate row repeated the same number.
                ListTile(
                  title: Text(l10n.checkForUpdates),
                  subtitle: Text(
                    l10n.currentVersion(_appVersion),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: _isCheckingUpdate
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _isCheckingUpdate ? null : _checkForUpdate,
                ),
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade300,
                ),
                ListTile(
                  title: Text(l10n.openSource),
                  trailing: const Icon(Icons.north_east, size: 18),
                  onTap: () => _launchUrl('https://github.com/marotoweb/kmemo'),
                ),
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade300,
                ),
                ListTile(
                  title: Text(l10n.licenses),
                  trailing: const Icon(Icons.description_outlined, size: 18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LicensesScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // SECTION: DANGER ZONE
          // Deliberately last: neither action can be undone, but both stay on
          // this page so they are easy to find when they are the reason the
          // user opened the settings.
          SettingsSectionTitle(l10n.dangerZone, color: Colors.red),
          SettingsCard(
            borderColor: Colors.red.withValues(alpha: 0.6),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    color: Colors.red,
                  ),
                  title: Text(
                    l10n.deleteAllNotes,
                    style: const TextStyle(color: Colors.red),
                  ),
                  subtitle: Text(
                    l10n.deleteAllNotesSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.red),
                  onTap: _deleteAllNotes,
                ),
                Divider(
                  height: 1,
                  color: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade300,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                  ),
                  title: Text(
                    l10n.deleteAllData,
                    style: const TextStyle(color: Colors.red),
                  ),
                  subtitle: Text(
                    l10n.deleteAllDataSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.red),
                  onTap: _deleteAllAppData,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
