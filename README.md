[![GitHub Latest Release](https://img.shields.io/github/v/release/marotoweb/kmemo?style=popout)](https://github.com/marotoweb/kmemo/releases/latest)
[![GitHub All Releases](https://img.shields.io/github/downloads/marotoweb/kmemo/total)](https://github.com/marotoweb/kmemo/releases)
<a href="https://www.buymeacoffee.com/marotoweb" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="72" height="20"></a>

<p align="center">
  <img src="assets/icon/icon_orangebg.png" width="60" alt="kMemo Icon">
</p>

<h1 align="center">kMemo</h1>

<p align="center">
  <a href="https://f-droid.org/packages/com.marotoweb.kmemo/">
    <img src="https://f-droid.org/badge/get-it-on.png" alt="Get it on F-Droid" height="70">
  </a>
</p>

**kMemo** is an offline-first note-taking app for Android and Linux, built with Flutter. A note is a set of independent text and checklist blocks, so ideas, tasks and long notes live in the same place and can be reorganised without fighting the editor. Everything is stored on your device; remote sync is optional and only runs when you configure it.

> **Android installation note (from 2027):** Android devices with Google Play will block installs and updates of apps whose developer is not registered with Google. kMemo's signing keys are intentionally not registered: trust should come from reading and auditing the open-source code, not from handing identity documents to a store gatekeeper. You can still install and update kMemo via `adb install`, by enabling unverified apps in Android's developer settings (after a 24-hour waiting period), or on any Android system without Google Play services.

---

## 🚀 Key Features

- **Distraction-free writing:** a continuous editor with no borders between blocks, so the note reads as one page.
- **Block-based structure:** Each note's content is made of independent blocks (text and checklists) that can be manipulated individually.
- **Offline-first persistence:** every note lives in a local SQLite database (Drift). Nothing leaves the device unless you configure sync.
- **First-run guide:** a short, skippable guide with visual examples of notes, images, tags, colours, sharing, remote sync, end-to-end encryption and the complete backup. The last page points to Settings → Send feedback for ideas and bug reports. It adapts to the platform: Android adds a page for the home screen widget and explains system sharing, while Linux explains that Send copies the note text to the clipboard and system sharing and the widget are Android-only. It appears once on first start, can be reopened from Settings → How kMemo works, and later guide versions show only their new pages. The empty home expands the floating "+" into a New note button.
- **Light and dark themes:** the app follows the system theme, with its own note and card palettes in each.
- **Reactive ecosystem:** Uses `Provider` combined with native Drift streams for real-time updates in the UI and the home screen widget.
- **Home screen widget (4×3):** Native Android widget that shows the latest notes directly on the home screen, with a colored background per note, the note's image strip, text preview and checkbox icons for lists. It is limited to a preview of the first 30 notes; the full list is in the app. Background and card transparency can be adjusted in Settings → Appearance.
- **Internationalization:** Support for Portuguese, English, French, German, Italian and Spanish, with a "System" option to follow the device language.
- **Date and time formats:** choose between automatic (follows the language), day/month/year, month/day/year or year-month-day, and between the 24-hour and the 12-hour clock. The setting applies to the note cards, the editor and the sync status.
- **Text and image sharing:** receives text shared from other apps and creates a new note. Sharing one or several photos creates a note with them attached, and any text sent with them becomes the body. Notes can also be shared with other apps.
- **Trash cleanup:** a note sent to the trash is deleted for good after 7, 30 or 90 days, 30 by default. "Never" keeps it until you remove it by hand. The choice lives in Settings → General, and the message shown when a note goes to the trash tells you the deadline. A note opened from the trash is read-only: the menu only restores it or deletes it for good.
- **Empty note rejection:** Notes created but left empty are automatically deleted on exit, avoiding the accumulation of empty notes.
- **Tags:** create, rename, recolour and delete tags, with or without a colour, from the Tags page. Assign several to a note, filter the home by tag, and find notes by tag in the search; the chips show at the end of the note and the card. Tags sync through a small shared config, so renaming or recolouring one does not re-upload the notes.
- **Remote sync (kDrive or WebDAV):** Upload and download notes to kDrive (Infomaniak) or to any WebDAV server, with optional client-side AES encryption.
- **Local backup and restore (.kmbak):** Settings → Backup writes every note, the tags and optionally the images to one file, which can be protected with a passphrase, and reads it back on the same or another device. Importing adds the notes to the current ones (a repeated note becomes a copy) or replaces the notes on the device.
- **Sync button and pull to sync:** the cloud button in the top bar runs a manual sync from the home screen on any platform, and pulling the note list down does the same on a touch screen. Both report how many notes were synced or deleted. While the list is held, a card shows the date and time of the last sync; the card can be turned off in Settings → Sync. "Sync on app open" (off by default) also fetches changes when the app starts or returns to the foreground, at most once a minute since the last sync; the cloud sync icon shows a spinner while a cycle runs.
- **APP link:** Support for opening notes via APP link *kmemo://*
- **Editor options:** automatic line wrapping in titles and list items, and optional strikethrough for checked checklist items (Settings → Editor and notes). The home screen widget respects these options in the preview.
- **Images:** attach one or several from the camera or the gallery. The gallery takes a whole selection and asks the resize question once. Large images can be reduced to 1280 or 1920 pixels, and the size and the ask/resize/never behaviour live in Settings → Editor and notes. Every import is re-encoded to remove its metadata, stored with a thumbnail, and can be viewed full screen or removed.
- **Images travel with the note:** the files are encrypted when a passphrase is set and show at the top of the home card and in the Android widget. Settings → Editor and notes decides how long an unused image stays on the server, and "Delete unused images now" runs the cleanup at once. Both devices need a version that syncs images.
- **List reordering:** drag checklist items to reorder, with automatic persistence.
- **Home sorting and search:** sort notes by last modification, creation date or a custom order (ascending/descending for dates), and search by title, content and tag from the app bar. The filter icon and the tag counts keep the same colour whatever the tag.
- **Drawer on the main lists:** the notes, archive and trash pages share the drawer, with the current page highlighted. "Notes" returns to the home, and a tag in the drawer opens the home filtered. The tag list remembers whether it was expanded, the count keeps the same neutral colour for every tag, the list scrolls to the last entry above the system navigation bar.
- **Scrollbars on every page:** a subtle bar appears for a moment when a scrollable page opens, only when there is something to scroll, then fades. The thumb is muted so it blends with the dark theme.
- **Find in note:** the editor has its own search. Every match is highlighted while you type (the one in focus in a stronger colour), the caret stays in the field, and Enter or the arrows move between matches and scroll them into view. It also works with keyboards that need conversion, such as Japanese.
- **Pinned notes:** pin notes to keep them at the top of the home list and the widget; pinning is synced across devices.
- **Custom home order:** in custom-order mode, select a single note and drag it vertically to reorder the list.
- **Link previews:** URLs in the note body are underlined; tapping a link opens a menu to preview (thumbnail, title, domain), open or edit the URL. Previews are only fetched on user action (no automatic requests), are cached locally, can be removed with an "Undo" option, and are also shown at the bottom of the home card.
- **Export to the configured backend:** the note options menu exports a .docx (title, content and images) to the backend sync is configured with ("Copy to kDrive" or "Copy to WebDAV"). With no backend it reads "Copy to the cloud" and opens the sync Settings. The .docx is **not encrypted** even when note encryption is on: encryption protects the note payload, the document is a plain file. The confirmation says so, and the title becomes a safe file name.
- **Share and export (single or multiple notes):** "Send" in the editor shares the note and its images. On the home screen, selecting several notes offers "Send" (grouped text) and the same backend-aware export (a single .docx). Both include the images. If no remote storage is configured, a warning links to the sync Settings.
- **In-app update check:** Settings → "Check for updates" queries GitHub releases and reports a newer version, with the APK matching the device architecture on Android and the `.AppImage` on Linux. Stable builds only see stable releases; a beta build also sees newer betas and the next stable release.
- **Danger zone:** at the end of the Settings page, two destructive actions, each behind a confirmation that explains what it does. "Delete all notes" removes every note from this device (archive and trash included) and leaves the server untouched, so notes already synced come back on the next sync. "Delete all app data" clears the notes, the sync configuration, the caches and the diagnostic logs, and puts every setting back to a fresh install.

---

## 🛠️ Architecture and Technologies

- **Framework:** [Flutter](https://flutter.dev) (configured with Material Design 3).
- **Database:** [Drift (SQLite)](https://drift.simonbinder.eu/). It uses custom converters to serialize Enums (`BlockType`) and complex structures into JSON maps (`MapConverter`).
- **State management:** [Provider](https://pub.dev/packages/provider).
- **Internationalization:** `flutter_gen_l10n` with ARB files in `lib/l10n/`.
- **Native communication:** [home_widget](https://pub.dev/packages/home_widget) to feed the Android widget data.
- **Icons:** [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) for automatic icon generation on all platforms.
- **Security:** optional client-side AES encryption for the data sent to a remote backend and for protected `.kmbak` backups, with the passphrase kept in `flutter_secure_storage`. The local database and the image files are not encrypted (see "Local data is not encrypted at rest" below).

---

## 🗄️ Data Model (Drift)

The app organizes persistence through four tables. Notes and blocks cascade on delete; the tombstones and the attachment rows outlive a note on purpose.

### 1. Memos (Notes)
| Field | Type | Description |
|-------|------|-------------|
| `uuid` | String (PK) | Primary key |
| `title` | String | Note title |
| `createdAt` / `updatedAt` | DateTime | Time tracking |
| `isSynced` | Boolean | Remote sync state (local only) |
| `remoteFileId` | String | Optional remote file identifier (local only) |
| `remoteUpdatedAt` | DateTime | Payload timestamp of the remote copy this device last agreed with (local only) |
| `remoteRevision` | DateTime | Modified time of the remote file at the last listing (local only) |
| `remoteSchema` | Int | Payload format version of the remote copy; a higher number means a newer kMemo wrote it (local only) |
| `remoteExtras` | String (JSON) | Fields and block types of that payload this version does not know, written back on the next upload (local only) |
| `colorIndex` | Int | Background color index |
| `bgImageIndex` | Int | Background image index |
| `imageAttachments` | String (JSON) | Image attachment paths |
| `audioAttachments` | String (JSON) | Audio attachments |
| `linkAttachments` | String (JSON) | Associated links |
| `removedLinkPreviews` | String (JSON) | Link previews the user hid on this note (synced) |
| `isArchived` | Boolean | Archive state |
| `isDeleted` | Boolean | Trash state (soft delete) |
| `deletedAt` | DateTime | When the note entered this device's trash, which starts the cleanup countdown (local only) |
| `isPinned` | Boolean | Pinned to the top of the home list and widget (synced) |
| `sortIndex` | Int | Manual position used by the custom sort order (local only) |


### 2. Blocks (Dynamic Components)
| Field | Type | Description |
|-------|------|-------------|
| `id` | Int (PK) | Auto-increment |
| `uuid` | String | Unique block identifier |
| `memoUuid` | String (FK) | Link to the Memos table |
| `type` | Enum | `text` or `checklist` |
| `content` | Map<String, dynamic> | Flexible content (text, checked, etc.) |
| `sortOrder` | Int | Display order |
| `isDeleted` | Boolean | Soft delete inside the note |

### 3. SyncTombstones (permanent deletions)
| Field | Type | Description |
|-------|------|-------------|
| `uuid` | String (PK) | Note that was permanently deleted |
| `deletedAt` | DateTime | When it was deleted |
| `remoteFileId` / `remoteRevision` | String / DateTime | Remote file and its modified time (local only) |
| `isUploaded` | Boolean | Whether the deletion was published |

### 4. AttachmentSync (image files)
| Field | Type | Description |
|-------|------|-------------|
| `attachmentId` | String (PK) | File name shared by every note that uses it |
| `memoUuid` | String | Note the file was imported for |
| `relativePath` | String | Path relative to the app support folder |
| `remoteFileId` | String | Remote id, when known |
| `isUploaded` / `isEncrypted` | Boolean | Upload and encryption state |
| `firstUnreferencedAt` | DateTime | First cycle that found no note using it (cleanup countdown) |

> **Note on remote sync:** `isSynced`, `remoteFileId`, `remoteUpdatedAt`, `remoteRevision`, `remoteSchema`, `remoteExtras` and `deletedAt` are local Drift state and are not sent as such in the JSON payload (the parts stored in `remoteExtras` are merged back when the note is written).


---

## 📱 Home Screen Widget

The native Android widget shows active notes directly on the home screen:

- **Size:** 4×3 cells.
- **Content:** Note title, content preview and the note's image strip at the top of the card.
- **Ordering:** follows the home list order: pinned notes first, then the selected sort mode.
- **Limit:** a preview of the first 30 notes; the full list is in the app.
- **Colors:** Each card uses the background color defined for each note, respecting the color palette of each theme defined in Settings (Light and Dark). The widget window uses its own background color, so neutral cards never blend into it.
- **Transparency:** Settings → Appearance has two sliders for the widget window background and the cards (0% = fully opaque, 100% = fully transparent). Adjustments are debounced, so the widget is rebuilt once the value settles.
- **Editing:** Tapping a note in the widget opens the app in edit mode for the selected note.

---

## ☁️ Remote Sync (kDrive / Infomaniak)

Since version 0.1.3+, kMemo supports remote note sync through **kDrive**, Infomaniak's sovereign cloud storage service.

### Business model
1. **Enter token:** The user enters the Infomaniak API token.
2. **Discover drives:** The app tries to find available drives; if only one exists, it pre-selects that drive.
3. **Browse folders:** The user navigates the private folder where new folders can be created.
4. **Encryption:** The user decides whether to enable encryption.
5. **Sync:** The user taps "Sync now"; all settings are saved and the first cloud sync is attempted.
6. **Encrypted notes in the cloud:** If encrypted notes exist in the cloud, the user is informed and asked for the passphrase of that note in a new dialog. After two failed decryption attempts, the user may choose to ignore or delete the remote note.
7. **Re-encryption:** If a previously encrypted note can be decrypted, it is rewritten according to the global encryption configuration (no encryption if disabled, or with a new passphrase if enabled).
8. **Change encryption:** When the user disables/enables encryption, all notes are marked as not synced locally and the user is asked whether to re-upload all local notes to the cloud encrypted or decrypted according to the global configuration.

### How it works

- **Offline-first:** all notes are stored locally in SQLite. Uninstalling the app deletes them on Android unless a sync is configured or a `.kmbak` backup exists; on Linux, the app stores them in `~/.local/share/com.marotoweb.kmemo/` and removing the app leaves them in place. To erase them on Linux, use Settings → Danger zone → "Delete all app data". Sync is an asynchronous layer that does not block the UI and lets you keep a copy on a server you control.
- **Push:** Created, edited, archived or deleted notes are sent to kDrive, and a permanent deletion is published as a tombstone so the other devices remove their copy.
- **Images:** the files travel next to the notes, encrypted like them when a passphrase is set.
- **Pull:** Notes that exist in kDrive but not on the device are downloaded automatically.
- **Newer versions:** a note written by a newer kMemo is never overwritten by an older one. The older app keeps its edit local and asks for an update.
- **Conflicts:** Merged note by note. A note edited only on this device is uploaded; a note edited only on the other device is downloaded; a note edited on both sides keeps both versions: the local note stays as it is and the remote version is saved as a separate note titled "(Conflict)" (in your language), which is uploaded like any other note. The check does not rely on which clock is ahead: it compares what changed on each side since the last sync. Sending a note to the trash is not a conflict when the other device restored it, and switching backend re-uploads the whole local library instead of merging with the previous backend's copies.
- **Optional encryption:** You can enable client-side AES encryption with a passphrase you define. Without that passphrase, encrypted data cannot be recovered.
- **Local data is not encrypted at rest.** The SQLite database, the images in the app folder and the widget payload are plain files protected by the app sandbox and the device's disk encryption. The passphrase protects what leaves the device, not the local files. This is deliberate: the list opens, the search works and the widget updates without a passphrase, and background sync runs unattended. A copy of the app's data folder or a system backup can read the notes.
- **Destination folder:** Notes are stored inside a specific folder (not at the root), navigable hierarchically. The "Private" folder (id=5) is used as the effective root, since the kDrive API does not allow writing to the root (id=1).

### Resolving a conflict

When both devices edit the same note before either one syncs, the note on the device that syncs later keeps its title and the other version arrives as a separate note with "(Conflict)" added to the title. Both versions are kept.

1. Sync both devices so both show the original note and the "(Conflict)" copy.
2. Open the original note and the copy.
3. Copy any of the title, paragraphs or checklist items you want from the copy into the original. If the copy is the version to keep, copy all of those into the original.
4. Delete the "(Conflict)" copy. It goes to the trash and the original remains the note shared by all devices.
5. Sync once more from one device and wait for the other device to receive the result.

Keep the original note and delete the copy. If you delete the original and keep the copy, the note gets a new identity and does not replace the original on the other devices.

To avoid a conflict, sync before you start editing a note on another device. Pull the note list down, or use the sync button on the home screen, to fetch changes made elsewhere. Settings → Sync also has "Sync on app open" (off by default), which fetches changes when the app starts or returns to the foreground at most once a minute. A conflict still happens when both devices edit the same note before either one syncs. In that case both versions are kept and the steps above apply.

### Configuration

1. Go to **Settings → Sync → Remote storage**.
2. Generate an API token at [manager.infomaniak.com](https://manager.infomaniak.com/v3/ng/accounts/token/list) with the `drive`, `user_info`, `accounts` scopes.
3. Paste the token into the app.
4. Select the kDrive drive where you want to store notes; the drive is discovered and pre-selected if it is the only one.
5. Choose where you want to store notes; you can create new folders.
6. (Optional) Enable encryption and define a passphrase.
7. Tap **"Sync now"** to save the configuration and run the first sync.

### Known limitations

- The Infomaniak API rate limit is 60 requests per minute.
- Sync requires an internet connection.
- The destination folder must be selected before the first sync.

---

## ☁️ Remote Sync (WebDAV)

kMemo can also sync to any **WebDAV** server (Nextcloud, ownCloud, Synology, Box, a self-hosted server, …). The protocol selector at the top of **Settings → Sync → Remote storage** switches between kDrive and WebDAV.

### Configuration

1. Go to **Settings → Sync → Remote storage** and select **WebDAV**.
2. Enter the **server URL**, including the path where your files live. The scheme is optional: HTTPS is assumed, so `cloud.example.com/...` and `https://cloud.example.com/...` are the same (use `http://` only for a local server without TLS). Examples:
   - Nextcloud: `cloud.example.com/remote.php/dav/files/<username>/`
   - Synology: `nas.example.com:5006/`
3. Enter the **username** and **password** (or an app password, which is what Nextcloud and most servers recommend).
4. Enter the **destination folder**, a path under the server URL (for example `home/kmemo`). It has no default and the form refuses to save without it; the folder is created on the first sync.
5. (Optional) Enable encryption and define a passphrase.
6. Tap **Test connection** to check the URL and credentials, then **Save** and **Sync now**.

### How it works

- Notes are stored as `<uuid>.json`, using exactly the same payload as kDrive, so a note can be moved between the two backends.
- **Push / pull / conflicts** behave like kDrive: offline-first, merged note by note, with a separate "(Conflict)" copy when both sides edited the same note.
- **Images:** the files travel next to the notes in the same folder, like on kDrive.
- **No version history:** an upload overwrites the file. The "Clear old versions" action is therefore kDrive-only.
- **Only one backend may be configured at a time.** Saving the WebDAV configuration removes the kDrive token, drive, folder and passphrase, and saving kDrive removes the WebDAV server and credentials. The notes of the backend being activated are re-uploaded, so the new destination receives the whole library.

### Known limitations

- The server must accept HTTP Basic authentication. Use HTTPS (the default) except for a local server without TLS. Digest authentication and OAuth are not supported.
- The WebDAV server has no rate limit of its own, but some providers throttle requests; the app syncs one note at a time.
- Every request gives up after 20 seconds, so a server that does not answer is reported instead of waiting for minutes.

---

### ⚠️ Important Notice

kMemo **is not affiliated with, endorsed by or sponsored by Infomaniak**. The **kDrive** service is a trademark of **Infomaniak**. Use of the kDrive API is done through tokens generated by the user in the Infomaniak account manager, in accordance with that company's terms of service.

---

## 📦 Running the Project

### Prerequisites
- Flutter 3.38.6 or later (Dart 3.10.7); CI builds with 3.38.6.
- An Android device or emulator, or the Linux toolchain below for the desktop app.
- The Android SDK for the SDK Flutter selects.

> [See my Linux installation article](https://medium.com/@marotoweb/how-to-install-flutter-on-ubuntu-24-04-3-lts-without-android-studio-17a41ee29468)

### Startup steps

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd kmemo
   ```

2. **Get the Pub dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run code generation (Drift/Build Runner):**
   ```bash
   dart run build_runner build --force-jit --delete-conflicting-outputs
   ```

4. **Generate app icons (optional, if the icon changes):**
   ```bash
   flutter pub run flutter_launcher_icons
   ```

5. **Build and run the app:**
   ```bash
   flutter run
   ```

### Linux desktop

The notes, the editor, search, archive/trash, link previews, images, `.docx`
export and both sync backends also run as a Linux desktop app.

```bash
sudo apt install clang lld cmake ninja-build pkg-config libgtk-3-dev \
  libsecret-1-dev libjsoncpp-dev   # toolchain, GTK and the keyring bindings
flutter build linux --release
./build/linux/x64/release/bundle/kmemo
```

#### AppImage

Every release also publishes a portable AppImage (no installation, no root):

```bash
chmod +x kMemo-vX.Y.Z-x86_64.AppImage
./kMemo-vX.Y.Z-x86_64.AppImage
```

To build it yourself:

```bash
linux/package-appimage.sh          # builds the Flutter bundle too
linux/package-appimage.sh --no-build
```

`lld` is the linker Flutter's native assets build uses for sqlite3; without it
the build stops with `Failed to find any of [ld.lld, ld]`. The AppImage step
also needs `file` on the host.

The script assembles an AppDir (bundle under `usr/bin`, `.desktop`, icon,
`AppRun`) and runs `appimagetool`, which it downloads once to
`~/.cache/kmemo/`. The result is `build/appimage/kMemo-v<version>-x86_64.AppImage`
and its `.zsync` file (about 19 MB). The AppImage carries update information
for AppImageUpdate and similar tools; stable builds follow stable releases and
beta builds follow both beta and stable releases.

Notes and settings are stored outside the AppImage, in
`~/.local/share/com.marotoweb.kmemo/`, so replacing the file with a newer
version keeps everything.

#### Flatpak

Not packaged yet. AppImage is the supported desktop format for now, because it
needs no runtime installed on the user's machine and no Flatpak manifest to be
kept in sync with the SDK.

Two platform notes:

- **Home-screen widget:** Android only. The widget section of the Settings
  screen is hidden on the desktop.
- **Secrets:** the kDrive token, the WebDAV password and the encryption
  passphrase live in the desktop keyring (gnome-keyring or KWallet). A locked
  or missing keyring does not stop the app (the notes still open), but the
  sync settings refuse to save the credentials and say so. Sharing has no share
  sheet on Linux: share_plus opens a `mailto:` compose window, and when no mail
  handler is registered the note text is copied to the clipboard instead.

---

## 🧭 Quick Navigation

| File | Description |
|------|-------------|
| `lib/main.dart` | Entry point, MultiProvider, theme, locale |
| `lib/database/database.dart` | Drift schema (Memos + Blocks) |
| `lib/l10n/` | Localization files (PT, EN, FR, DE, IT, ES) |
| `lib/providers/memo_provider.dart` | Memo logic, streams, bulk actions, sync |
| `lib/providers/theme_provider.dart` | Theme, locale, editor and image settings |
| `lib/services/widget_service.dart` | Data sync for the widget |
| `lib/services/kdrive_storage.dart` | kDrive implementation (upload/download/list/delete) |
| `lib/services/webdav_storage.dart` | WebDAV implementation (PROPFIND/PUT/GET/DELETE, MKCOL) |
| `lib/services/memo_serialization.dart` | Remote payload shared by both backends (build, encrypt, parse) |
| `lib/services/sync_merge.dart` | Per-note merge rule (upload, download, conflict) |
| `lib/services/image_attachment_service.dart` | Image import, re-encode, thumbnails and storage |
| `lib/services/media_picker.dart` | Camera, gallery and file picker per platform |
| `lib/services/encryption_service.dart` | Optional client-side AES encryption |
| `lib/services/storage_repository.dart` | Abstract remote storage interface |
| `lib/services/link_preview_service.dart` | Link detection, Open Graph fetch, local cache |
| `lib/services/docx_export_service.dart` | Builds valid .docx exports |
| `lib/models/date_time_format.dart` | Date and time formatting for the lists, the editor and the sync status |
| `lib/ui/screens/memo_detail_screen.dart` | Note editor (text + checklist, saves only when changed) |
| `lib/ui/screens/home_screen.dart` | Home screen with the note lists, search and sharing |
| `lib/ui/screens/trash_screen.dart` | Trash (restore / permanently delete) |
| `lib/ui/screens/archive_screen.dart` | Archived notes |
| `lib/ui/screens/onboarding_screen.dart` | First-run guide and replayable feature overview |
| `lib/ui/screens/settings_screen.dart` | Settings index: the four category pages, report, about and danger zone |
| `lib/ui/screens/general_settings_screen.dart` | Language, date and time formats, trash cleanup |
| `lib/ui/screens/appearance_settings_screen.dart` | Theme and widget transparency |
| `lib/ui/screens/sync_section_screen.dart` | Remote storage, sync log, sync on app open and the last-sync hint |
| `lib/ui/screens/sync_settings_screen.dart` | Sync configuration: kDrive or WebDAV, folder, encryption |
| `lib/ui/screens/notes_settings_screen.dart` | Editor switches and the image options |
| `lib/ui/widgets/memo_card.dart` | Home card: image strip, text preview and link preview |
| `lib/ui/widgets/swipe_action_card.dart` | Swipe actions shared by the home, archive and trash lists |
| `android/app/src/main/kotlin/com/marotoweb/kmemo/MainActivity.kt` | Intent handling (widget, shared text and shared images) |
| `android/app/src/main/kotlin/com/marotoweb/kmemo/KMemoWidgetService.kt` | Native widget view factory |
| `android/app/src/main/kotlin/com/marotoweb/kmemo/KMemoWidgetProvider.kt` | AppWidget lifecycle |
| `assets/icon/icon.png` | App icon (transparent, used for generation) |
| `assets/icon/icon_foreground.png` | Adaptive icon foreground layer |
| `assets/icon/icon-672.png` | Full-colour master artwork, source for the generated icons |
| `assets/icon/icon_orangebg.png` | Icon with background, used in this README |
| `assets/backgrounds/` | Folder for note background images |

---

## 📥 Download & Distribution

- **GitHub Releases:** the signed APKs and the Linux AppImage are on the [Releases page](https://github.com/marotoweb/kmemo/releases/latest).
- **F-Droid:** kMemo is on F-Droid (app id `com.marotoweb.kmemo`), listed at [f-droid.org/packages/com.marotoweb.kmemo](https://f-droid.org/packages/com.marotoweb.kmemo/). Because the build is reproducible, the APK distributed by F-Droid comes from the same source and version as the one published on GitHub Releases.

---

## 🔒 Privacy and terms

kMemo does not collect, receive or share personal data. There is no account,
analytics, advertising or crash reporting, and local data is not encrypted at
rest.

- [Frequently asked questions](https://marotoweb.github.io/kmemo/faq.html)
- [Privacy policy](https://marotoweb.github.io/kmemo/privacy.html)
- [Terms and conditions](https://marotoweb.github.io/kmemo/terms.html)

---

## 📝 License

This project is distributed under the **GNU General Public License v3.0 (GPLv3)**.

## 📄 Disclaimer
The kMemo application is provided "AS IS", without warranties of any kind. The author is not responsible for any malfunction, data loss or errors that may arise from the use of this application.
