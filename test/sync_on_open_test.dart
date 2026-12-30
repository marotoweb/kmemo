import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/main.dart';
import 'package:kmemo/models/sync_on_open.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/kdrive_storage.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:kmemo/ui/screens/sync_section_screen.dart';
import 'package:kmemo/ui/widgets/sync_progress_bar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingStorage extends StorageRepository {
  @override
  bool get isConfigured => true;

  DateTime? lastSyncTime;
  int listCalls = 0;
  int uploads = 0;
  Completer<void>? listGate;

  @override
  String get backendId => kSyncBackendWebDav;

  @override
  String get storageName => 'WebDAV';

  @override
  DateTime? get lastSync => lastSyncTime;

  @override
  Future<void> init() async {}

  @override
  Future<void> clearConfiguration() async {}

  @override
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    uploads++;
    return 'kmemo/notes/${memo.uuid}.json';
  }

  @override
  Future<String?> uploadFile({
    required String fileName,
    required List<int> bytes,
  }) async => null;

  @override
  Future<void> deleteMemo(String remoteFileId) async {}

  @override
  Future<List<RemoteMemoInfo>> listRemoteMemos() async {
    listCalls++;
    final gate = listGate;
    if (gate != null) await gate.future;
    return [];
  }

  @override
  Future<RemoteMemo?> downloadMemo(String remoteFileId) async => null;
}

typedef _HomeHarness = ({
  _CountingStorage storage,
  ThemeProvider themeProvider,
  MemoProvider provider,
});

Future<_HomeHarness> _pumpHome(
  WidgetTester tester, {
  bool enabled = false,
}) async {
  SharedPreferences.setMockInitialValues({if (enabled) kSyncOnOpenKey: true});
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  final storage = _CountingStorage();
  final provider = MemoProvider(database, storage: storage);
  final themeProvider = ThemeProvider();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        ChangeNotifierProvider<MemoProvider>.value(value: provider),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        Provider<KDriveStorage>.value(value: KDriveStorage()),
      ],
      child: const KMemoApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  addTearDown(() async {
    provider.dispose();
    await database.close();
  });
  return (storage: storage, themeProvider: themeProvider, provider: provider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('shouldSyncOnOpen', () {
    final now = DateTime.utc(2026, 12, 30, 12, 0);

    test('requires the setting, a backend and the home in front', () {
      expect(
        shouldSyncOnOpen(
          enabled: false,
          backendConfigured: true,
          homeVisible: true,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: false,
          homeVisible: true,
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: false,
          now: now,
        ),
        isFalse,
      );
    });

    test('runs on the first attempt and throttles repeated resumes', () {
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: now,
        ),
        isTrue,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: now.add(const Duration(seconds: 30)),
          lastAttempt: now,
        ),
        isFalse,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: now.add(kSyncOnOpenMinInterval),
          lastAttempt: now,
        ),
        isTrue,
      );
    });

    test('also respects the last completed sync from another path', () {
      final lastSync = DateTime.utc(2026, 12, 30, 16, 24, 55);
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: DateTime.utc(2026, 12, 30, 16, 25, 0),
          lastSync: lastSync,
        ),
        isFalse,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: DateTime.utc(2026, 12, 30, 16, 25, 55),
          lastSync: lastSync,
        ),
        isTrue,
      );
      expect(
        shouldSyncOnOpen(
          enabled: true,
          backendConfigured: true,
          homeVisible: true,
          now: DateTime.utc(2026, 12, 30, 16, 25, 0),
          lastAttempt: DateTime.utc(2026, 12, 30, 16, 24, 30),
          lastSync: lastSync,
        ),
        isFalse,
      );
    });
  });

  testWidgets('the setting is off by default and persists when changed', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final themeProvider = ThemeProvider();
    await themeProvider.preferencesReady;
    expect(themeProvider.syncOnOpen, isFalse);

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SyncSectionScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Sync on app open'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();

    expect(themeProvider.syncOnOpen, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(kSyncOnOpenKey), isTrue);

    themeProvider.resetToDefaults();
    expect(themeProvider.syncOnOpen, isFalse);
  });

  testWidgets('the home does not sync on startup by default', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester);
    expect(home.storage.listCalls, 0);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the home syncs on startup when the setting is enabled', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester, enabled: true);
    expect(home.storage.listCalls, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('returning to the foreground runs the background sync', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester);
    expect(home.storage.listCalls, 0);

    await home.themeProvider.setSyncOnOpen(true);
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(home.storage.listCalls, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a recent sync on the backend skips a reopen cycle', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester);
    home.storage.lastSyncTime = DateTime.now().subtract(
      const Duration(seconds: 5),
    );
    await home.themeProvider.setSyncOnOpen(true);
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(home.storage.listCalls, 0);
    expect(home.provider.isSyncing, isFalse);
  });

  testWidgets('the sync icon shows a spinner without the progress card', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester);
    home.storage.listGate = Completer<void>();
    await home.themeProvider.setSyncOnOpen(true);
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(home.storage.listCalls, 1);
    expect(home.provider.isSyncing, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(SyncProgressBar), findsNothing);

    home.storage.listGate!.complete();
    home.storage.listGate = null;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(home.provider.isSyncing, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.cloud_sync_outlined), findsOneWidget);
  });

  testWidgets('pull to sync uses the app bar spinner, not a list overlay', (
    WidgetTester tester,
  ) async {
    final home = await _pumpHome(tester);
    home.storage.listGate = Completer<void>();

    await tester.drag(find.byType(RefreshIndicator), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(home.provider.isSyncing, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(RefreshProgressIndicator), findsNothing);

    home.storage.listGate!.complete();
    home.storage.listGate = null;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(home.provider.isSyncing, isFalse);
  });

  testWidgets('a local edit during a cycle schedules another cycle', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    late AppDatabase db;
    late _CountingStorage storage;
    late MemoProvider provider;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      storage = _CountingStorage();
      provider = MemoProvider(
        db,
        storage: storage,
        syncDebounceDelay: const Duration(milliseconds: 50),
      );
      storage.listGate = Completer<void>();
      final first = provider.performSync(force: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(storage.listCalls, 1);

      final memo = await provider.createNewMemo();
      await provider.saveMemo(memo.copyWith(title: 'Changed'), [
        Block(
          id: 0,
          uuid: 'block-edit',
          memoUuid: memo.uuid,
          type: BlockType.text,
          content: const {'text': 'edited during sync'},
          sortOrder: 0,
          isDeleted: false,
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      storage.listGate!.complete();
      storage.listGate = null;
      await first;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    // The first cycle listed once; the second listed to plan and again to
    // record the revision of the uploaded note.
    expect(storage.listCalls, 3);
    expect(storage.uploads, 1);
  });
}
