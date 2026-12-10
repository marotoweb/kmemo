// test/backup_settings_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/ui/screens/backup_settings_screen.dart';
import 'package:kmemo/ui/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSettings(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    late AppDatabase db;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });
    addTearDown(db.close);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider(create: (_) => MemoProvider(db)),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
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
  }

  testWidgets('the settings index opens the backup page', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Backup'), findsOneWidget);
    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();

    expect(find.byType(BackupSettingsScreen), findsOneWidget);
    expect(find.text('Export a copy'), findsOneWidget);
    expect(find.text('Import a copy'), findsOneWidget);
  });

  testWidgets('the export dialog offers images and a passphrase', (
    tester,
  ) async {
    await pumpSettings(tester);
    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Export a copy'));
    await tester.pumpAndSettle();

    expect(find.text('Include images'), findsOneWidget);
    expect(find.text('Protect with a passphrase'), findsOneWidget);
    expect(find.text('Passphrase'), findsNothing);

    await tester.tap(find.text('Protect with a passphrase'));
    await tester.pumpAndSettle();

    // The two fields appear once the protection is on.
    expect(find.text('Passphrase'), findsOneWidget);
    expect(find.text('Repeat the passphrase'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Include images'), findsNothing);
  });
}
