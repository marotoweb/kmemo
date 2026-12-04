// test/general_settings_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/models/date_time_format.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/ui/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the general page holds the language, the formats and the trash', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    late AppDatabase db;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });
    addTearDown(db.close);

    final themeProvider = ThemeProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider(create: (_) => MemoProvider(db)),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('General'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Date format'), findsOneWidget);
    expect(find.text('Time format'), findsOneWidget);
    // The section title reuses the trash name and must match the uppercase
    // style of the other pages.
    expect(find.text('TRASH'), findsOneWidget);
    expect(find.text('Automatic deletion'), findsOneWidget);
    expect(find.text('30 days'), findsOneWidget);

    // Date format first: the two "Automatic" labels are the date and the time.
    await tester.tap(find.text('Automatic').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('DD/MM/YYYY').last);
    await tester.pumpAndSettle();
    expect(themeProvider.dateFormat, DateFormatChoice.dayMonthYear);

    // Only the time dropdown still says "Automatic".
    await tester.tap(find.text('Automatic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24 hours').last);
    await tester.pumpAndSettle();
    expect(themeProvider.timeFormat, TimeFormatChoice.h24);

    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 days').last);
    await tester.pumpAndSettle();
    expect(themeProvider.trashRetention, TrashRetention.week);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(kDateFormatKey), 'dayMonthYear');
    expect(prefs.getString(kTimeFormatKey), 'h24');
    expect(prefs.getInt(kTrashRetentionDaysKey), 7);
  });
}
