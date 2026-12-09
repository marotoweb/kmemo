// lib/ui/screens/licenses_screen.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/settings_widgets.dart';

/// Open source licenses, grouped by package.
///
/// The list comes from [LicenseRegistry], so it covers the Dart and Flutter
/// packages of the build. The Android Gradle dependencies are not part of it:
/// listing those needs the native build metadata, not the Flutter registry.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final Future<Map<String, List<LicenseEntry>>> _licenses =
      _collectLicenses();
  String _query = '';
  bool _isSearching = false;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Groups every registry entry under each package it names.
  ///
  /// One entry can cover several packages, so the same license text may appear
  /// under more than one card. That is how the registry models a shared license.
  static Future<Map<String, List<LicenseEntry>>> _collectLicenses() async {
    final byPackage = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        final name = package.trim();
        if (name.isEmpty) continue;
        byPackage.putIfAbsent(name, () => []).add(entry);
      }
    }
    return byPackage;
  }

  void _toggleSearch() {
    if (_isSearching) {
      _closeSearch();
      return;
    }
    setState(() => _isSearching = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _search.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearching = false;
      _query = '';
    });
  }

  /// Fully rounded field that replaces the title while searching, the same
  /// shape the home screen uses.
  Widget _buildSearchField(bool isDarkMode) {
    final l10n = AppLocalizations.of(context)!;
    final hintColor = isDarkMode ? Colors.white54 : Colors.black45;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide.none,
    );

    return SizedBox(
      height: 40,
      child: TextField(
        controller: _search,
        focusNode: _searchFocus,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: (value) => setState(() => _query = value),
        style: TextStyle(fontSize: 15, color: textColor),
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.searchLicenses,
          hintStyle: TextStyle(fontSize: 15, color: hintColor),
          prefixIcon: Icon(Icons.search, size: 20, color: hintColor),
          filled: true,
          fillColor: isDarkMode
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.black.withValues(alpha: 0.06),
          contentPadding: EdgeInsets.zero,
          border: fieldBorder,
          enabledBorder: fieldBorder,
          focusedBorder: fieldBorder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      // The system back button closes the search before leaving the page.
      canPop: !_isSearching,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _isSearching) _closeSearch();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? _buildSearchField(isDarkMode)
              : Text(l10n.licensesPageTitle),
          actions: [
            IconButton(
              tooltip: _isSearching ? l10n.cancel : l10n.searchLicenses,
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: _toggleSearch,
            ),
          ],
        ),
        body: FutureBuilder<Map<String, List<LicenseEntry>>>(
          future: _licenses,
          builder: (context, snapshot) {
            final byPackage = snapshot.data;
            if (byPackage == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final query = _query.trim().toLowerCase();
            final names =
                byPackage.keys
                    .where(
                      (name) =>
                          query.isEmpty || name.toLowerCase().contains(query),
                    )
                    .toList()
                  ..sort();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    l10n.licensesCount(byPackage.length),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  child: names.isEmpty
                      ? Center(child: Text(l10n.noLicensesFound))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: names.length,
                          itemBuilder: (context, index) {
                            final name = names[index];
                            final entries = byPackage[name]!;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SettingsCard(
                                child: ListTile(
                                  title: Text(name),
                                  subtitle: Text(
                                    l10n.licenseCount(entries.length),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? Colors.grey.shade400
                                          : Colors.grey,
                                    ),
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => LicenseDetailScreen(
                                        packageName: name,
                                        entries: entries,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The full text of one package's license.
class LicenseDetailScreen extends StatelessWidget {
  const LicenseDetailScreen({
    super.key,
    required this.packageName,
    required this.entries,
  });

  final String packageName;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final paragraphs = [
      for (final entry in entries)
        for (final paragraph in entry.paragraphs) paragraph,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(packageName)),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: paragraphs.length,
        itemBuilder: (context, index) {
          final paragraph = paragraphs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SelectableText(
              paragraph.text,
              style: const TextStyle(fontSize: 13, height: 1.45),
            ),
          );
        },
      ),
    );
  }
}
