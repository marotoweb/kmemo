// test/settings_order_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/ui/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the settings screen lists the categories in order', (
    WidgetTester tester,
  ) async {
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

    // The categories are destinations, in the order the settings are opened.
    // The sync is rarely touched after it is configured, so it comes after the
    // general options instead of first.
    final general = tester.getTopLeft(find.text('General')).dy;
    final sync = tester.getTopLeft(find.text('Sync')).dy;
    final appearance = tester.getTopLeft(find.text('Appearance')).dy;
    final editor = tester.getTopLeft(find.text('Editor and notes')).dy;

    expect(general, lessThan(sync));
    expect(sync, lessThan(appearance));
    expect(appearance, lessThan(editor));

    // Each card opens its own page.
    for (final (title, expected) in [
      ('General', 'Date format'),
      ('Sync', 'Remote storage'),
      ('Appearance', 'Theme'),
      ('Editor and notes', 'EDITOR'),
    ]) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    // The destructive actions stay on this page, below every category.
    await tester.scrollUntilVisible(find.text('DANGER ZONE'), 300);
    expect(find.text('DANGER ZONE'), findsOneWidget);
  });
}
