// lib/ui/screens/general_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/date_time_format.dart';
import '../../providers/memo_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/settings_widgets.dart';

/// Language, date and time formats, and the trash cleanup.
///
/// These are the options that apply to the whole app, not to the editor or to
/// the look. The date and time choices only change how the moments are shown;
/// the stored values are untouched.
class GeneralSettingsScreen extends StatelessWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.generalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        children: [
          SettingsCard(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.languageSetting),
                  trailing: DropdownButton<String?>(
                    value: themeProvider.locale?.languageCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.system),
                      ),
                      const DropdownMenuItem(
                        value: 'pt',
                        child: Text('Português'),
                      ),
                      const DropdownMenuItem(
                        value: 'en',
                        child: Text('English'),
                      ),
                      const DropdownMenuItem(
                        value: 'fr',
                        child: Text('Français'),
                      ),
                      const DropdownMenuItem(
                        value: 'de',
                        child: Text('Deutsch'),
                      ),
                      const DropdownMenuItem(
                        value: 'it',
                        child: Text('Italiano'),
                      ),
                      const DropdownMenuItem(
                        value: 'es',
                        child: Text('Español'),
                      ),
                    ],
                    onChanged: (code) {
                      themeProvider.setLocale(
                        code == null ? null : Locale(code),
                      );
                      // The widget payload carries the localized labels.
                      Provider.of<MemoProvider>(
                        context,
                        listen: false,
                      ).refreshWidget();
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.dateFormat),
                  subtitle: Text(
                    l10n.dateFormatSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: DropdownButton<DateFormatChoice>(
                    value: themeProvider.dateFormat,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: DateFormatChoice.automatic,
                        child: Text(l10n.formatAutomatic),
                      ),
                      DropdownMenuItem(
                        value: DateFormatChoice.dayMonthYear,
                        child: Text(l10n.dateDayMonthYear),
                      ),
                      DropdownMenuItem(
                        value: DateFormatChoice.monthDayYear,
                        child: Text(l10n.dateMonthDayYear),
                      ),
                      DropdownMenuItem(
                        value: DateFormatChoice.yearMonthDay,
                        child: Text(l10n.dateYearMonthDay),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) themeProvider.setDateFormat(value);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.timeFormat),
                  subtitle: Text(
                    l10n.timeFormatSubtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: DropdownButton<TimeFormatChoice>(
                    value: themeProvider.timeFormat,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: TimeFormatChoice.automatic,
                        child: Text(l10n.formatAutomatic),
                      ),
                      DropdownMenuItem(
                        value: TimeFormatChoice.h24,
                        child: Text(l10n.time24h),
                      ),
                      DropdownMenuItem(
                        value: TimeFormatChoice.h12,
                        child: Text(l10n.time12h),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) themeProvider.setTimeFormat(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SettingsSectionTitle(l10n.trash.toUpperCase()),
          SettingsCard(
            child: ListTile(
              title: Text(l10n.trashRetention),
              subtitle: Text(
                l10n.trashRetentionSubtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              trailing: DropdownButton<TrashRetention>(
                value: themeProvider.trashRetention,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(
                    value: TrashRetention.never,
                    child: Text(l10n.trashRetentionNever),
                  ),
                  DropdownMenuItem(
                    value: TrashRetention.week,
                    child: Text(l10n.trashRetentionWeek),
                  ),
                  DropdownMenuItem(
                    value: TrashRetention.month,
                    child: Text(l10n.trashRetentionMonth),
                  ),
                  DropdownMenuItem(
                    value: TrashRetention.quarter,
                    child: Text(l10n.trashRetentionQuarter),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) themeProvider.setTrashRetention(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
