// test/licenses_page_test.dart

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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

  testWidgets('the licenses tile opens the grouped list and can search', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks([
        'kmemo_test_package',
      ], 'Test license text');
    });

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

    await tester.scrollUntilVisible(find.text('Licenses'), 300);
    await tester.ensureVisible(find.text('Licenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Licenses'));
    await tester.pumpAndSettle();

    // The page groups the registry by package and shows the count.
    expect(find.text('Open source licenses'), findsOneWidget);
    expect(find.text('kmemo_test_package'), findsOneWidget);

    // The search field replaces the title, like the home screen.
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    // The search filters the list, and an empty result says so.
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No licenses found.'), findsOneWidget);
    expect(find.text('kmemo_test_package'), findsNothing);

    await tester.enterText(find.byType(TextField), 'kmemo');
    await tester.pump();
    expect(find.text('kmemo_test_package'), findsOneWidget);

    // The close button restores the title and the full list.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Open source licenses'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // A card opens the full text.
    await tester.tap(find.text('kmemo_test_package'));
    await tester.pumpAndSettle();
    expect(find.text('Test license text'), findsOneWidget);
  });
}
