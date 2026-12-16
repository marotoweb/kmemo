# kMemo Privacy Policy

_Last updated: 16 December 2026_

kMemo does not collect, receive, sell or share your personal data. There is no
account, no analytics, no advertising and no crash reporting. Your notes,
images, tags and settings stay on your device.

There are no cookies, tracking pixels or third-party SDKs, and the app has no
web view. The developer keeps no copy of your data, so there is nothing to
retain, transfer or lose on the developer's side.

## Data kept on your device

kMemo stores your notes, blocks, tags, images, settings and the information it
needs to synchronize them in a local SQLite database and files in the app's
private storage. The kDrive token or WebDAV password and the optional encryption
passphrase are kept in the system's secure storage when it is available.

Local data is not encrypted at rest. Optional encryption protects only the
copies synchronized to a remote backend. Anyone with access to the device or
its files can read your notes. You can delete everything with "Delete all app
data" in Settings, or by uninstalling the app.

## Network connections you start

kMemo connects to the network only when you choose a feature:

- **Sync (kDrive or WebDAV).** When you configure a backend and synchronize,
  your notes, tags, images, settings, attachment records and records of
  permanently deleted notes are sent to the destination you chose: Infomaniak
  kDrive or a WebDAV server you specify. The provider sees your IP address and
  the credentials you configured. If you set a passphrase, the data is encrypted
  on the device before upload; the passphrase is never sent. The developer does
  not receive any of this data. Infomaniak's privacy policy applies to kDrive.
- **Link previews.** A link's metadata and image are fetched only when you
  choose to preview or open it. The website receives your IP address and the
  `kMemo` user agent. Previews are cached on the device and are not
  synchronized.
- **Update check.** "Check for updates" contacts GitHub's release API, which
  receives your IP address and the app version in the user agent.
- **Feedback and source code.** These entries open `github.com` in your browser,
  where GitHub's privacy statement applies.
- **Exports and sharing.** A `.docx` export uploaded to the configured backend
  is not encrypted; a `.kmbak` backup is encrypted only when you set a
  passphrase. A share goes to the app you choose.

No other data is transmitted. kMemo requests only the Internet permission;
pictures are picked through the system's gallery or camera.

## Your rights

Because the developer does not receive your data, there is nothing stored on
the developer's side to access, correct or delete. You can remove the data on
the device at any time in Settings or by uninstalling the app, and remove
synchronized copies from the backend you configured.

## Children

kMemo is not directed at children and does not collect data from them.

## Changes

If this policy changes, the date above is updated and the new version is
published at this address. Material changes are noted in the release notes.

## Contact

Questions about this policy: open an issue at
<https://github.com/marotoweb/kmemo/issues> or write to <kmemo@ik.me>.
