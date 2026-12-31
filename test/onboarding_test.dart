import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/main.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/ui/screens/home_screen.dart';
import 'package:kmemo/ui/screens/onboarding_screen.dart';
import 'package:kmemo/ui/screens/settings_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AppDatabase, MemoProvider)> _pumpApp(
  WidgetTester tester, {
  required bool showOnboarding,
  bool seedNote = false,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final provider = MemoProvider(db);
  if (seedNote) {
    await tester.runAsync(() => provider.createNewMemo());
  }
  addTearDown(() async {
    provider.dispose();
    await db.close();
  });
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider<MemoProvider>.value(value: provider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: KMemoApp(showOnboarding: showOnboarding),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return (db, provider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('a later onboarding version has new slides to show', () {
    expect(shouldShowOnboarding(0), isTrue);
    expect(shouldShowOnboarding(kOnboardingVersion), isFalse);
    expect(shouldShowOnboarding(1, currentVersion: 2), isTrue);
    expect(shouldShowOnboarding(2, currentVersion: 2), isFalse);
  });

  test('the legacy boolean flag counts as the current version', () async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    expect(onboardingSeenVersionFromPrefs(prefs), kOnboardingVersion);
  });

  testWidgets('the first-run guide ends on an empty home', (tester) async {
    final (db, _) = await _pumpApp(tester, showOnboarding: true);

    expect(find.text('Welcome to kMemo'), findsOneWidget);
    expect(
      find.text(
        'Your notes stay on this device. Sync with kDrive or WebDAV is '
        'optional, and on Linux uninstalling the app does not delete them.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Create and share notes'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-back')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Organise and personalise'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Protect your notes'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Tell us what you think'), findsOneWidget);
    expect(
      find.text(
        'Have an idea, found a problem or want to leave a comment? Go to '
        'Settings → Send feedback to let us know. Your suggestions help '
        'improve kMemo.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(kOnboardingSeenVersionKey), kOnboardingVersion);
    expect(await db.select(db.memos).get(), isEmpty);
  });

  testWidgets('skip marks the guide as seen and opens the home', (
    tester,
  ) async {
    await _pumpApp(tester, showOnboarding: true);

    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(kOnboardingSeenVersionKey), kOnboardingVersion);
  });

  testWidgets('an existing library survives the guide after an update', (
    tester,
  ) async {
    final (db, _) = await _pumpApp(
      tester,
      showOnboarding: true,
      seedNote: true,
    );

    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.text('No notes yet'), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('New note'), findsNothing);
    expect(await db.select(db.memos).get(), hasLength(1));
  });

  testWidgets('the desktop guide explains the clipboard share', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(firstRun: false),
      ),
    );
    await tester.pump();
    expect(
      find.text(
        'Your notes stay on this device. Sync with kDrive or WebDAV is '
        'optional, and on Linux uninstalling the app does not delete them.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      find.text(
        'On Linux, Send copies the note text to the clipboard. Receiving '
        'shared content and using the widget are only available on Android.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the Android guide warns that uninstalling deletes the notes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(firstRun: false, includeWidgetSlide: true),
      ),
    );
    await tester.pump();
    expect(
      find.text(
        'Your notes stay on this device. Sync with kDrive or WebDAV is '
        'optional, but without a backup or sync, uninstalling the app deletes '
        'them.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the Android guide explains sharing with the agreed wording', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(firstRun: false, includeWidgetSlide: true),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      find.text(
        'Partilha notas e imagens com outras aplicações e partilha textos e '
        'imagens para o kMemo.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Android includes the home screen widget slide', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(firstRun: false, includeWidgetSlide: true),
      ),
    );
    await tester.pump();
    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }
    expect(find.text('Notes on the home screen'), findsOneWidget);
    expect(
      find.text(
        'On Android, add the kMemo widget to your home screen. Then open a '
        'note or create a new one in one tap.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the guide can be reopened from Settings', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    PackageInfo.setMockInitialValues(
      appName: 'kMemo',
      packageName: 'com.marotoweb.kmemo',
      version: '0.5.2',
      buildNumber: '33',
      buildSignature: '',
    );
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

    await tester.tap(find.text('How kMemo works'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Welcome to kMemo'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('How kMemo works'), findsOneWidget);
  });

  testWidgets('the empty home button creates a note', (tester) async {
    final (db, _) = await _pumpApp(tester, showOnboarding: false);

    expect(find.text('No notes yet'), findsOneWidget);
    await tester.tap(find.text('New note'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(await db.select(db.memos).get(), hasLength(1));
    await tester.pump(const Duration(milliseconds: 400));
  });
}
