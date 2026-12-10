// lib/ui/screens/backup_settings_screen.dart

import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/memo_provider.dart';
import '../../services/backup_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/sync_progress_bar.dart';

/// Local backups: every note in one `.kmbak` file.
///
/// The page is deliberately outside the Sync settings: a copy is a file the
/// user keeps, not a folder that keeps the devices together, and mixing the two
/// is what made the first-run confusion that issue #3 describes.
class BackupSettingsScreen extends StatefulWidget {
  const BackupSettingsScreen({super.key});

  @override
  State<BackupSettingsScreen> createState() => _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends State<BackupSettingsScreen> {
  bool _busy = false;

  /// Title of the floating progress card while a copy is written or read.
  String? _progressTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.backupTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.backupIntro,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              SettingsCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.file_download_outlined),
                      title: Text(l10n.backupExport),
                      subtitle: Text(l10n.backupExportSubtitle),
                      enabled: !_busy,
                      onTap: _busy ? null : _export,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.file_upload_outlined),
                      title: Text(l10n.backupImport),
                      subtitle: Text(l10n.backupImportSubtitle),
                      enabled: !_busy,
                      onTap: _busy ? null : _import,
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Same floating card as the sync pages: the wave is the app's
          // progress language, and a backup has no total to count.
          if (_busy)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SyncProgressBar(
                title: _progressTitle ?? l10n.backupTitle,
                done: 0,
                total: 0,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    final options = await _showExportOptions(l10n);
    if (options == null || !mounted) return;

    setState(() {
      _busy = true;
      _progressTitle = l10n.backupExportProgress;
    });
    try {
      final bytes = await context.read<MemoProvider>().buildBackupFile(
        includeImages: options.images,
        passphrase: options.passphrase,
      );
      if (!mounted) return;
      final saved = await _saveFile(bytes, l10n);
      if (!mounted) return;
      _showMessage(saved ? l10n.backupExportDone : l10n.backupExportFailed);
    } catch (_) {
      if (mounted) _showMessage(l10n.backupExportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context)!;

    XFile? picked;
    try {
      picked = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(label: l10n.backupTitle, extensions: const ['kmbak']),
        ],
      );
    } catch (_) {
      picked = null;
    }
    if (picked == null || !mounted) return;

    Uint8List bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (_) {
      if (mounted) _showMessage(l10n.backupInvalidFile);
      return;
    }
    if (!mounted) return;

    BackupData? data;
    try {
      data = BackupService.decode(bytes);
    } on BackupException catch (e) {
      if (e.error != BackupError.passphraseRequired) {
        if (mounted) _showMessage(_errorText(l10n, e.error));
        return;
      }
    }
    if (data == null) {
      final passphrase = await _askPassphrase(l10n);
      if (passphrase == null || !mounted) return;
      try {
        data = BackupService.decode(bytes, passphrase: passphrase);
      } on BackupException catch (e) {
        if (mounted) _showMessage(_errorText(l10n, e.error));
        return;
      }
    }
    if (data.noteCount == 0) {
      _showMessage(l10n.backupEmpty);
      return;
    }
    if (!mounted) return;

    final replace = await _showImportOptions(data, l10n);
    if (replace == null || !mounted) return;
    if (replace) {
      final confirmed = await _confirmReplace(l10n);
      if (confirmed != true || !mounted) return;
    }

    setState(() {
      _busy = true;
      _progressTitle = l10n.backupImportProgress;
    });
    try {
      final summary = await context.read<MemoProvider>().importBackup(
        data,
        replace: replace,
      );
      if (!mounted) return;
      await _showSummary(summary, l10n);
    } catch (_) {
      if (mounted) _showMessage(l10n.backupImportFailed);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progressTitle = null;
        });
      }
    }
  }

  Future<({bool images, String? passphrase})?> _showExportOptions(
    AppLocalizations l10n,
  ) {
    return showDialog<({bool images, String? passphrase})>(
      context: context,
      builder: (context) {
        var images = true;
        var protect = false;
        String? error;
        final passphrase = TextEditingController();
        final confirmation = TextEditingController();
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(l10n.backupExport),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.backupIncludeImages),
                      value: images,
                      onChanged: (value) =>
                          setDialogState(() => images = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.backupProtect),
                      value: protect,
                      onChanged: (value) =>
                          setDialogState(() => protect = value),
                    ),
                    if (protect) ...[
                      TextField(
                        controller: passphrase,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.backupPassphrase,
                        ),
                      ),
                      TextField(
                        controller: confirmation,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.backupPassphraseConfirm,
                        ),
                      ),
                    ],
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    if (protect) {
                      if (passphrase.text.trim().isEmpty) {
                        setDialogState(
                          () => error = l10n.backupPassphraseEmpty,
                        );
                        return;
                      }
                      if (passphrase.text != confirmation.text) {
                        setDialogState(
                          () => error = l10n.backupPassphraseMismatch,
                        );
                        return;
                      }
                    }
                    Navigator.pop(context, (
                      images: images,
                      passphrase: protect ? passphrase.text : null,
                    ));
                  },
                  child: Text(l10n.backupExport),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Returns true for "replace", false for "merge", null when cancelled.
  Future<bool?> _showImportOptions(BackupData data, AppLocalizations l10n) {
    final hasSync = context.read<MemoProvider>().storage?.isConfigured ?? false;
    return showDialog<bool>(
      context: context,
      builder: (context) {
        var replace = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final date = MaterialLocalizations.of(
              context,
            ).formatCompactDate(data.exportedAt.toLocal());
            return AlertDialog(
              title: Text(l10n.backupImportTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.backupCountNotes(data.noteCount)} · '
                      '${l10n.backupCountImages(data.imageCount)} · $date',
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.backupImportMerge),
                          selected: !replace,
                          onSelected: (_) =>
                              setDialogState(() => replace = false),
                        ),
                        ChoiceChip(
                          label: Text(l10n.backupImportReplace),
                          selected: replace,
                          onSelected: (_) =>
                              setDialogState(() => replace = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      replace
                          ? l10n.backupImportReplaceHint
                          : l10n.backupImportMergeHint,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (hasSync) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.backupImportSyncWarning,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, replace),
                  child: Text(l10n.backupImport),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<bool?> _confirmReplace(AppLocalizations l10n) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupImportReplaceConfirm),
        content: Text(l10n.backupImportReplaceConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.backupImportReplace),
          ),
        ],
      ),
    );
  }

  Future<String?> _askPassphrase(AppLocalizations l10n) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupPassphrase),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.backupPassphrase,
            helperText: l10n.backupPassphraseRequired,
            helperMaxLines: 3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(context, controller.text);
            },
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _showSummary(
    BackupImportSummary summary,
    AppLocalizations l10n,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupImportDone),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryRow(l10n.backupNotesLabel, summary.notes),
            _summaryRow(l10n.backupCopiesLabel, summary.copies),
            _summaryRow(l10n.backupImagesLabel, summary.images),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text('$value')],
      ),
    );
  }

  Future<bool> _saveFile(Uint8List bytes, AppLocalizations l10n) async {
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final name = 'kmemo-backup-$stamp.kmbak';

    // Android and iOS have no save dialog: the share sheet lets the user put
    // the file in Files, Drive or send it somewhere, which covers the same
    // ground without a storage permission.
    if (Platform.isAndroid || Platform.isIOS) {
      final folder = await getTemporaryDirectory();
      final file = File(p.join(folder.path, name));
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
          title: l10n.backupShareTitle,
        ),
      );
      return true;
    }

    final location = await getSaveLocation(suggestedName: name);
    if (location == null) return false;
    final target = location.path.toLowerCase().endsWith('.kmbak')
        ? location.path
        : '${location.path}.kmbak';
    await File(target).writeAsBytes(bytes, flush: true);
    return true;
  }

  String _errorText(AppLocalizations l10n, BackupError error) {
    switch (error) {
      case BackupError.passphraseRequired:
        return l10n.backupPassphraseRequired;
      case BackupError.wrongPassphrase:
        return l10n.backupWrongPassphrase;
      case BackupError.notABackup:
        return l10n.backupInvalidFile;
      case BackupError.newerVersion:
        return l10n.backupNewerVersion;
      case BackupError.tooLarge:
        return l10n.backupTooLarge;
      case BackupError.corrupt:
        return l10n.backupWrongPassphrase;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(buildAppSnackBar(context, message: message));
  }
}
