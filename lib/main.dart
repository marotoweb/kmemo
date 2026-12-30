// lib/main.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database/database.dart';
import 'providers/memo_provider.dart';
import 'providers/theme_provider.dart';
import 'models/background_images.dart';
import 'services/kdrive_storage.dart';
import 'services/storage_repository.dart';
import 'services/webdav_storage.dart';
import 'services/image_attachment_service.dart';
import 'services/link_preview_service.dart';
import 'ui/screens/archive_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/tags_screen.dart';
import 'ui/screens/trash_screen.dart';
import 'ui/widgets/app_drawer.dart';
import 'ui/widgets/hint_scrollbar.dart';
import 'l10n/app_localizations.dart';

/// Vivid amber shared by both themes so accent controls (switches, buttons,
/// selected segments) keep the same yellow in light and dark mode.
const Color kVividAmber = Color(0xFFFFC107);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // No app logging in production builds. Logcat can be read by other apps and
  // tools, and one careless log line is enough to expose the kDrive token or a
  // note's content.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  // Discover bundled background images before the UI is built.
  await loadNoteBackgroundImages();
  // Warm the link preview cache so cards render previews synchronously.
  await LinkPreviewService.preload();
  // Publish the attachments folder before the first card is built: the home
  // cards resolve the image previews during layout and cannot wait for it.
  try {
    await ImageAttachmentService().ensureBaseDir();
  } catch (e) {
    debugPrint('[main] attachments folder unavailable: $e');
  }
  final database = AppDatabase();
  final kdriveStorage = KDriveStorage();
  final webdavStorage = WebDAVStorage();

  // Only the selected backend is initialised: it is the one that loads the
  // encryption passphrase into EncryptionService (both backends share it).
  final prefs = await SharedPreferences.getInstance();
  final onboardingSeenVersion = onboardingSeenVersionFromPrefs(prefs);
  final showOnboarding = shouldShowOnboarding(onboardingSeenVersion);
  final backend = prefs.getString(kSyncBackendKey) ?? kSyncBackendKDrive;
  final isWebDav = backend == kSyncBackendWebDav;
  // Both backends load their configuration (so the settings screens can show
  // it), but only the active one pushes the passphrase into EncryptionService.
  //
  // A failure here must not stop the app: the notes are local and readable
  // without sync. On Linux the keychain (libsecret) is the usual culprit — a
  // locked or missing keyring daemon throws PlatformException — and the sync
  // settings then explain that the credentials cannot be stored.
  try {
    await kdriveStorage.init(applyEncryption: !isWebDav);
  } catch (e) {
    debugPrint('[main] kDrive init failed: $e');
  }
  try {
    await webdavStorage.init(applyEncryption: isWebDav);
  } catch (e) {
    debugPrint('[main] WebDAV init failed: $e');
  }
  final storage = isWebDav ? webdavStorage : kdriveStorage;
  debugPrint('[main] sync backend: ${storage.storageName}');

  // The sync log persists across updates: record the version that produced
  // each cycle, loaded here so the sync itself never waits on a platform call.
  var appVersion = 'unknown';
  try {
    final info = await PackageInfo.fromPlatform();
    final version = info.version.trim();
    final build = info.buildNumber.trim();
    appVersion = build.isEmpty ? version : '$version+$build';
  } catch (e) {
    debugPrint('[main] app version unavailable: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        ChangeNotifierProvider(
          create: (_) => MemoProvider(
            database,
            storage: storage,
            appVersion: appVersion,
          ),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider<KDriveStorage>.value(value: kdriveStorage),
        Provider<WebDAVStorage>.value(value: webdavStorage),
      ],
      child: KMemoApp(
        showOnboarding: showOnboarding,
        onboardingSeenVersion: onboardingSeenVersion,
      ),
    ),
  );
}

class KMemoApp extends StatelessWidget {
  const KMemoApp({
    super.key,
    this.showOnboarding = false,
    this.onboardingSeenVersion = 0,
  });

  final bool showOnboarding;
  final int onboardingSeenVersion;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'kmemo',
      debugShowCheckedModeBanner: false,
      // Every vertical scroll view flashes a muted scrollbar when it opens,
      // then lets it fade; the drawer keeps its own copy because it flashes
      // again on every open.
      scrollBehavior: const AppScrollBehavior(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Vivid amber is the primary color in both themes so switches, buttons
      // and selected controls look the same in light and dark mode. The seed
      // alone produces a muted olive in light mode and a blue accent in dark
      // mode, so the primary/onPrimary pair is overridden explicitly.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          surface: Colors.white,
        ).copyWith(primary: kVividAmber, onPrimary: Colors.black87),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        // Vivid amber is too light for text/borders on a white surface, so
        // text and outlined buttons use a darker amber while filled buttons
        // keep the vivid background with dark text.
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.amber.shade900),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kVividAmber,
            foregroundColor: Colors.black87,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.amber.shade900,
            side: const BorderSide(color: kVividAmber),
          ),
        ),
      ),
      // Define the dark theme
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ).copyWith(primary: kVividAmber, onPrimary: Colors.black87),
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.amber.shade300),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kVividAmber,
            foregroundColor: Colors.black87,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.amber.shade300,
            side: BorderSide(color: Colors.amber.shade300),
          ),
        ),
      ),
      themeMode: themeProvider.themeMode,
      locale: themeProvider.locale,
      routes: {
        AppSection.archive.route: (_) => const ArchiveScreen(),
        AppSection.tags.route: (_) => const TagsScreen(),
        AppSection.trash.route: (_) => const TrashScreen(),
        AppSection.settings.route: (_) => const SettingsScreen(),
      },
      home: showOnboarding
          ? OnboardingScreen(newerThanVersion: onboardingSeenVersion)
          : const HomeScreen(),
    );
  }
}
