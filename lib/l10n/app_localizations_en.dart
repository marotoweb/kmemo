// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get discoveringDrives => 'Discovering drives...';

  @override
  String get discoveringFolders => 'Discovering folders...';

  @override
  String get add => 'Add';

  @override
  String get addLink => 'Add Link';

  @override
  String get addImageFromGallery => 'Add images from the gallery';

  @override
  String get addLinkLower => 'Add link';

  @override
  String get toggleCheckboxes => 'Toggle checkboxes';

  @override
  String get remoteStorage => 'Remote storage';

  @override
  String get archive => 'Archive';

  @override
  String get archiveScreen => 'Archive';

  @override
  String get passphrasesDoNotMatch => 'Passphrases do not match';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get exportDocxToKdrive => 'Export .docx to kDrive';

  @override
  String get create => 'Create';

  @override
  String get createNewFolder => 'Create new folder';

  @override
  String get settings => 'Settings';

  @override
  String get generalTitle => 'General';

  @override
  String get generalTitleSubtitle => 'Language, dates and trash';

  @override
  String get syncTitleSubtitle => 'Remote storage and log';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceTitleSubtitle => 'Theme and widget transparency';

  @override
  String get editorTitle => 'Editor and notes';

  @override
  String get editorTitleSubtitle => 'Editor, images and cleanup';

  @override
  String get dateFormat => 'Date format';

  @override
  String get dateFormatSubtitle =>
      'Applies to the note cards, the editor and the sync status.';

  @override
  String get timeFormat => 'Time format';

  @override
  String get timeFormatSubtitle =>
      'Applies to the note cards, the editor and the sync status.';

  @override
  String get formatAutomatic => 'Automatic';

  @override
  String get dateDayMonthYear => 'DD/MM/YYYY';

  @override
  String get dateMonthDayYear => 'MM/DD/YYYY';

  @override
  String get dateYearMonthDay => 'YYYY-MM-DD';

  @override
  String get time24h => '24 hours';

  @override
  String get time12h => '12 hours';

  @override
  String get disableSync => 'Disable sync';

  @override
  String get kdriveDrive => 'kDrive drive';

  @override
  String get delete => 'Delete';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get cannotBeUndone => 'This action cannot be undone.';

  @override
  String get encryptNotes => 'Encrypt notes';

  @override
  String get send => 'Send';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get chooseKdriveDrive => 'Choose kDrive drive';

  @override
  String get noteWillBeMovedToTrash =>
      'This note will be moved to trash. Continue?';

  @override
  String get makeCopy => 'Make a copy';

  @override
  String get makeCopy2 => 'Make a copy';

  @override
  String get recordAudioNote => 'Record audio note';

  @override
  String get ignore => 'Ignore';

  @override
  String get enterFolderName => 'Enter a folder name';

  @override
  String get enterPassphrase => 'Enter a passphrase';

  @override
  String get clearCheckboxes => 'Clear checkboxes';

  @override
  String get trash => 'Trash';

  @override
  String get findInNote => 'Find in note';

  @override
  String get noteArchived => 'Note archived';

  @override
  String get noteEncryptedInCloud => 'Note encrypted in cloud';

  @override
  String get noteRestored => 'Note restored';

  @override
  String get notes => 'Notes';

  @override
  String get couldNotDecrypt => 'Could not decrypt';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Open source';

  @override
  String get tags => 'Tags';

  @override
  String get addTag => 'Add tag';

  @override
  String get createTag => 'Create';

  @override
  String get searchTags => 'Search tags…';

  @override
  String get newTag => 'New tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get tagName => 'Name';

  @override
  String get tagNameHint => 'Tag name';

  @override
  String get tagColor => 'Colour';

  @override
  String get noColor => 'No colour';

  @override
  String get noTags => 'No tags yet.';

  @override
  String get allNotes => 'All notes';

  @override
  String get filterByTag => 'Filter by tag';

  @override
  String noNotesWithTag(String name) {
    return 'No notes with the tag $name.';
  }

  @override
  String get showTags => 'Show tags';

  @override
  String get hideTags => 'Hide tags';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String get tagExists => 'That tag already exists.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This tag will be removed from $count notes.',
      one: 'This tag will be removed from 1 note.',
      zero: 'This tag is not on any note.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesPageTitle => 'Open source licenses';

  @override
  String get searchLicenses => 'Search licenses…';

  @override
  String get noLicensesFound => 'No licenses found.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libraries',
      one: '1 library',
      zero: 'No libraries',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licenses',
      one: '1 license',
      zero: 'No licenses',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Encryption passphrase';

  @override
  String get folderCreatedSuccessfully => 'Folder created successfully';

  @override
  String get removeFromArchive => 'Remove from archive';

  @override
  String get sync => 'Sync';

  @override
  String get syncTitle => 'Sync';

  @override
  String syncCompletedWithCount(int count) {
    return 'Sync completed: $count note(s) synced.';
  }

  @override
  String get syncUpToDate => 'Everything is up to date.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Sync completed: $count note(s) deleted.';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Sync completed: $synced synced, $deleted deleted.';
  }

  @override
  String get theme => 'Theme';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get infomaniakToken => 'Infomaniak token';

  @override
  String get version => 'Version';

  @override
  String get lastEdited => 'Last edited';

  @override
  String get undo => 'Undo';

  @override
  String get pasteTokenHere => 'Paste token here';

  @override
  String get confirmPassphrase => 'Confirm passphrase';

  @override
  String get listItem => 'List item';

  @override
  String get findText => 'Find text';

  @override
  String get newFolderName => 'New folder name';

  @override
  String get folderName => 'Folder name';

  @override
  String get note => 'Note';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Title';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'This note is encrypted in the cloud. Enter the passphrase used to encrypt it.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'The shared tag config is encrypted in the cloud. Enter the passphrase used to encrypt it.';

  @override
  String get tagConfigEncryptedInCloud => 'Config encrypted in cloud';

  @override
  String get afterTwoAttempts =>
      'After two attempts, the note could not be decrypted. Delete the remote note?';

  @override
  String get drive => 'Drive';

  @override
  String get destinationFolder => 'Destination folder';

  @override
  String get encryption => 'Encryption';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get lastSync => 'Last sync';

  @override
  String get configureRemoteStorage =>
      'Configure a remote storage to sync your notes.';

  @override
  String get generateTokenAtManager =>
      'Generate a token at manager.infomaniak.com';

  @override
  String get noKdriveInAccount =>
      'No kDrive drive in this account. Enable kDrive at manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Encrypt notes on the client before sending to the cloud';

  @override
  String get stepsToConfigure => 'Steps to configure:';

  @override
  String get step1EnterToken => '1. Enter the Infomaniak token';

  @override
  String get step2SelectDrive => '2. Select the kDrive drive';

  @override
  String get step3SelectFolder => '3. Select the destination folder';

  @override
  String get step4ClickSync =>
      '4. Click \"Sync now\" to save the configuration and sync notes';

  @override
  String get generateTokenWithScopes =>
      'Generate a token at manager.infomaniak.com with the following scopes:';

  @override
  String get definePassphrase =>
      'Set a passphrase to encrypt your notes. Without it, data cannot be recovered.';

  @override
  String get emptyFolder => 'Empty folder';

  @override
  String get trashIsEmpty => 'The trash is empty.';

  @override
  String get language => 'LANGUAGE';

  @override
  String get reportProblem => 'REPORT';

  @override
  String get about => 'ABOUT';

  @override
  String get noArchivedNotes => 'No archived notes.';

  @override
  String get noteRemovedFromArchive => 'Note removed from archive';

  @override
  String get noActiveNotes => 'No active notes';

  @override
  String get onboardingWelcomeTitle => 'Welcome to kMemo';

  @override
  String get onboardingWelcomeBody =>
      'Your notes stay on this device. Sync with kDrive or WebDAV is optional, but without a backup or sync, uninstalling the app deletes them.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'Your notes stay on this device. Sync with kDrive or WebDAV is optional, and on Linux uninstalling the app does not delete them.';

  @override
  String get onboardingCreateTitle => 'Create and share notes';

  @override
  String get onboardingCreateBody =>
      'Write text and task lists and add images. Everything is saved automatically.';

  @override
  String get onboardingShareBody =>
      'Share notes and images with other applications and share text and images to kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'On Linux, Send copies the note text to the clipboard. Receiving shared content and using the widget are only available on Android.';

  @override
  String get onboardingOrganizeTitle => 'Organise and personalise';

  @override
  String get onboardingOrganizeBody =>
      'Filter notes by tag and choose a colour or background image for each one.';

  @override
  String get onboardingWidgetTitle => 'Notes on the home screen';

  @override
  String get onboardingWidgetBody =>
      'On Android, add the kMemo widget to your home screen. Then open a note or create a new one in one tap.';

  @override
  String get onboardingProtectTitle => 'Protect your notes';

  @override
  String get onboardingProtectBody =>
      'When sync is on, changes are sent automatically. To sync everything now, tap the cloud icon or pull the list down. You can also turn on “Sync on app open”.';

  @override
  String get onboardingBackupBody =>
      'You can turn on end-to-end encryption with a passphrase: notes are protected before they leave the device. For a complete backup, export a .kmbak file with notes, tags and images, protected with a passphrase if you want.';

  @override
  String get onboardingFeedbackTitle => 'Tell us what you think';

  @override
  String get onboardingFeedbackBody =>
      'Have an idea, found a problem or want to leave a comment? Go to Settings → Send feedback to let us know. Your suggestions help improve kMemo.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingStart => 'Start writing';

  @override
  String get onboardingClose => 'Close';

  @override
  String get onboardingBack => 'Back';

  @override
  String get howItWorks => 'How kMemo works';

  @override
  String get howItWorksSubtitle => 'Review the main features';

  @override
  String get emptyHomeTitle => 'No notes yet';

  @override
  String get emptyHomeBody => 'Tap New note to write your first one.';

  @override
  String get newNote => 'New note';

  @override
  String get voiceRecording => 'Voice recording';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle => 'Sync your notes with kDrive or WebDAV';

  @override
  String get syncAutomaticHint =>
      'Notes are uploaded automatically after each change. Changes made on other devices are not downloaded automatically: pull the note list down or use the sync button on the home screen to get them.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubtitle => 'Save every note to a file, or restore a copy';

  @override
  String get backupIntro =>
      'A local copy of the notes in one file. It is not a sync.';

  @override
  String get backupExport => 'Export a copy';

  @override
  String get backupExportSubtitle =>
      'Choose what to include and where to save it';

  @override
  String get backupImport => 'Import a copy';

  @override
  String get backupImportSubtitle => 'Restore from a .kmbak file';

  @override
  String get backupIncludeImages => 'Include images';

  @override
  String get backupProtect => 'Protect with a passphrase';

  @override
  String get backupPassphrase => 'Passphrase';

  @override
  String get backupPassphraseConfirm => 'Repeat the passphrase';

  @override
  String get backupPassphraseEmpty => 'The passphrase cannot be empty.';

  @override
  String get backupPassphraseMismatch => 'The passphrases do not match.';

  @override
  String get backupPassphraseRequired =>
      'This copy is encrypted. Enter its passphrase.';

  @override
  String get backupWrongPassphrase =>
      'The passphrase is wrong or the file is damaged.';

  @override
  String get backupInvalidFile => 'This file is not a kMemo backup.';

  @override
  String get backupNewerVersion =>
      'This copy was written by a newer version of kMemo.';

  @override
  String get backupTooLarge => 'The file is too large to open.';

  @override
  String get backupEmpty => 'The copy has no notes.';

  @override
  String get backupExportDone => 'Copy created.';

  @override
  String get backupExportFailed => 'Could not create the copy.';

  @override
  String get backupImportTitle => 'Import the copy?';

  @override
  String get backupImportMerge => 'Add to the current notes';

  @override
  String get backupImportMergeHint =>
      'The current notes stay. A repeated note is added as a copy.';

  @override
  String get backupImportReplace => 'Replace the notes on this device';

  @override
  String get backupImportReplaceHint =>
      'The notes on this device are deleted and replaced by the copy.';

  @override
  String get backupImportReplaceConfirm => 'Replace all notes?';

  @override
  String get backupImportReplaceConfirmBody =>
      'The notes on this device are deleted. The archive, the trash and the tags from the copy become the ones on this install.';

  @override
  String get backupImportSyncWarning =>
      'The imported notes will be uploaded on the next sync.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String backupCountImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
      zero: 'No images',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Import finished';

  @override
  String get backupImportFailed => 'Could not import the copy.';

  @override
  String get backupNotesLabel => 'Notes';

  @override
  String get backupCopiesLabel => 'Copies';

  @override
  String get backupImagesLabel => 'Images';

  @override
  String get backupShareTitle => 'kMemo copy';

  @override
  String get backupExportProgress => 'Creating the copy…';

  @override
  String get backupImportProgress => 'Importing the copy…';

  @override
  String remoteOverwritePending(int count) {
    return '$count note(s) in the destination folder were never read by this device.';
  }

  @override
  String get remoteOverwriteTitle =>
      'Replace the notes in the destination folder?';

  @override
  String remoteOverwriteBody(int count) {
    return 'This device has never read $count note(s) in the destination folder. Replacing them uploads this device\'s version over those copies; on kDrive the previous ones stay in the file history. If the remote copies are encrypted, kMemo asks for the passphrase first and keeps uploading encrypted.';
  }

  @override
  String get remoteOverwriteConfirm => 'Replace them';

  @override
  String get syncPhaseReading => 'Reading the notes';

  @override
  String get syncPhasePublishingDeletions => 'Publishing deletions';

  @override
  String get syncPhaseUploading => 'Uploading the notes';

  @override
  String get syncPhaseReceivingImages => 'Receiving the images';

  @override
  String get syncPhaseSendingImages => 'Sending the images';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Some notes could not be decrypted ($count). Check the passphrase in the sync settings.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return '$count note(s) were created by a newer version of kMemo. Update the app to sync them.';
  }

  @override
  String get secretStoreUnavailable =>
      'Could not save the password in the system keyring. Unlock gnome-keyring or KWallet and try again.';

  @override
  String get syncBlockedNoPassphrase =>
      'Sync is blocked: encryption is on but the passphrase is missing. New notes stay on this device only.';

  @override
  String get syncLog => 'Sync log';

  @override
  String get syncLogSubtitle =>
      'Copies the sync log, without the note contents.';

  @override
  String get syncLogEmpty => 'The log is empty. Sync first.';

  @override
  String get reportBugSubtitle =>
      'Report a bug, suggest a feature or leave a comment';

  @override
  String get sharedNote => 'Shared note';

  @override
  String get copiedToClipboard => 'Copied to the clipboard';

  @override
  String get colorsTab => 'Colors';

  @override
  String get imagesTab => 'Images';

  @override
  String get noteSentToTrash => 'Note moved to trash';

  @override
  String get trashRetention => 'Automatic deletion';

  @override
  String get trashRetentionSubtitle =>
      'Notes in the trash are deleted for good after the chosen time.';

  @override
  String get trashRetentionNever => 'Never';

  @override
  String get trashRetentionWeek => '7 days';

  @override
  String get trashRetentionMonth => '30 days';

  @override
  String get trashRetentionQuarter => '90 days';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Note moved to trash. It is deleted in $days days.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count notes moved to trash. They are deleted in $days days.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'Notes in the trash are deleted automatically after $days days.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count notes archived';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count notes moved to trash';
  }

  @override
  String get lastSyncJustNow => 'Just now';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return '$minutes min ago';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return '$hours h ago';
  }

  @override
  String get lastSyncNever => 'Never';

  @override
  String syncErrorWithDetail(String error) {
    return 'Sync error: $error';
  }

  @override
  String configSaveError(String error) {
    return 'Error saving configuration: $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Sync completed, but $count file(s) could not be decrypted. Check that the passphrase is correct.';
  }

  @override
  String get activeSyncTitle => 'Sync active';

  @override
  String get inactiveSyncTitle => 'Sync disabled';

  @override
  String get configureRemoteSection => 'SET UP REMOTE STORAGE';

  @override
  String get selectDrive => 'Select a drive';

  @override
  String get syncingNow => 'Syncing...';

  @override
  String get syncNowButton => 'Sync now';

  @override
  String selectedFolder(String name) {
    return 'Selected folder: $name';
  }

  @override
  String get selectFolderToStoreNotes => 'Select a folder to store your notes';

  @override
  String get folderWord => 'Folder';

  @override
  String get itemWord => 'Item';

  @override
  String folderIdLabel(String id) {
    return 'Folder (ID: $id)';
  }

  @override
  String fileIdLabel(String id) {
    return 'File (ID: $id)';
  }

  @override
  String idLabel(String id) {
    return 'ID: $id';
  }

  @override
  String cannotCreateInFile(String type) {
    return 'Cannot create a folder inside a file (type: $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Error listing folder: $error';
  }

  @override
  String createInFolder(String name) {
    return 'Create inside: $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Error creating folder in \"$folder\": $error';
  }

  @override
  String get scopeDrive => 'kDrive products';

  @override
  String get scopeUserInfo => 'Profile information';

  @override
  String get scopeAccounts => 'List accounts';

  @override
  String get noValidAccount =>
      'No valid Infomaniak account found for this token.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Error discovering accounts/drives: $error';
  }

  @override
  String get privateFolderEmpty => 'The Private folder is empty.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Error listing Private folder: $error';
  }

  @override
  String get restore => 'Restore';

  @override
  String updatedOn(String date) {
    return 'Updated: $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count notes removed from archive';
  }

  @override
  String notesRestoredCount(String count) {
    return '$count notes restored';
  }

  @override
  String searchCounter(String current, String total) {
    return '$current of $total';
  }

  @override
  String decryptionFailuresCount(String count) {
    return '$count file(s) could not be decrypted. Check the passphrase.';
  }

  @override
  String get widgetUntitled => 'Untitled';

  @override
  String get widgetEmptyNote => 'Empty note';

  @override
  String get widgetMore => 'See more';

  @override
  String get emptyNoteRejected => 'Empty note rejected';

  @override
  String get languageSetting => 'Language';

  @override
  String get system => 'System';

  @override
  String get editor => 'EDITOR';

  @override
  String get autoWrapLines => 'Automatic line wrapping';

  @override
  String get autoWrapLinesSubtitle =>
      'When off, each line stays on one row and scrolls sideways.';

  @override
  String get strikethroughChecked => 'Strikethrough checked list items';

  @override
  String get strikethroughCheckedSubtitle =>
      'Applies to the items marked as done.';

  @override
  String get previewLink => 'Preview';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get linkPreviewRemoved => 'Preview removed';

  @override
  String get openLink => 'Open URL';

  @override
  String get copyLink => 'Copy URL';

  @override
  String get removePreview => 'Remove';

  @override
  String get openLinkShort => 'Open';

  @override
  String get editLink => 'Edit';

  @override
  String get exportedToKdrive => 'Exported to kDrive';

  @override
  String get exportDocxToKdriveFailed => 'Failed to export to kDrive';

  @override
  String get exportDocxToCloud => 'Export .docx to the cloud';

  @override
  String get exportDocxToWebdav => 'Export .docx to WebDAV';

  @override
  String get exportedToCloud => 'Exported to the cloud';

  @override
  String get exportedToWebdav => 'Exported to WebDAV';

  @override
  String get exportDocxToCloudFailed => 'Failed to export to the cloud';

  @override
  String get exportDocxToWebdavFailed => 'Failed to export to WebDAV';

  @override
  String get cloudNotConfigured => 'No remote storage is configured';

  @override
  String get docxNotEncrypted => 'The .docx file is not encrypted.';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String currentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'You\'re running the latest version ($version).';
  }

  @override
  String get newVersionAvailable => 'New version available';

  @override
  String newVersionMessage(String version, String current) {
    return 'Version $version is available. You\'re running $current.';
  }

  @override
  String get downloadUpdate => 'Download';

  @override
  String get viewReleasePage => 'View release page';

  @override
  String get later => 'Later';

  @override
  String get updateCheckFailed => 'Could not check for updates';

  @override
  String get releaseNotes => 'Release notes';

  @override
  String get showLinkPreviews => 'Show link previews';

  @override
  String get showLinkPreviewsSubtitle =>
      'Cards are only fetched when you ask for a link preview.';

  @override
  String get enableEncryptionTitle => 'Enable encryption';

  @override
  String get enableEncryptionMessage =>
      'Your local notes will be encrypted with the new passphrase and re-uploaded, replacing the remote copies. Remote notes will be downloaded and decrypted.';

  @override
  String get disableEncryptionTitle => 'Disable encryption';

  @override
  String get disableEncryptionMessage =>
      'Your local notes will be re-uploaded WITHOUT encryption, replacing the encrypted remote copies. Remote notes will be downloaded and stored locally.';

  @override
  String get searchNotes => 'Search notes…';

  @override
  String get noResults => 'No results';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortAndFilter => 'Sort and filter';

  @override
  String get sortByUpdated => 'Last modified';

  @override
  String get sortByCreated => 'Creation date';

  @override
  String get sortByCustom => 'Custom order';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency => 'Widget background transparency';

  @override
  String get widgetCardTransparency => 'Card transparency';

  @override
  String transparencyPercent(int value) {
    return '$value%';
  }

  @override
  String get maintenanceSection => 'MAINTENANCE';

  @override
  String get clearOldVersions => 'Clear old versions';

  @override
  String get clearOldVersionsSubtitle =>
      'Deletes the version history stored in kDrive. The current version of each note is kept.';

  @override
  String get clearOldVersionsTitle => 'Clear old versions?';

  @override
  String get clearOldVersionsMessage =>
      'Every change keeps the previous content as a version in kDrive. Old versions keep the content they were written with, including plain text saved before encryption was enabled. This removes the history of every note in the selected folder and keeps only the current version. It cannot be undone in kMemo or in the kDrive web app.';

  @override
  String get clearingVersions => 'Clearing old versions…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Old versions removed from $count note(s).';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'Could not clear versions: $error';
  }

  @override
  String get webdavServerUrl => 'Server URL';

  @override
  String get webdavUsername => 'Username';

  @override
  String get webdavPassword => 'Password';

  @override
  String get webdavPasswordKeepHint => 'Leave empty to keep the saved password';

  @override
  String get webdavFolderLabel => 'Destination folder';

  @override
  String get webdavFolderHint =>
      'Path inside the server, chosen by you. Example: kmemo/notes.';

  @override
  String get webdavTestConnection => 'Test connection';

  @override
  String get webdavConnectionOk => 'Connection successful';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'The server did not answer within $seconds seconds. Check the address, the port and that the service is reachable.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'Could not connect: $error';
  }

  @override
  String get webdavConfigurationSaved => 'Configuration saved';

  @override
  String get webdavRemoveConfiguration => 'Remove configuration';

  @override
  String get webdavMissingFields =>
      'Fill in the URL, the username, the password and the destination folder.';

  @override
  String get save => 'Save';

  @override
  String get dangerZone => 'DANGER ZONE';

  @override
  String get deleteAllNotes => 'Delete all notes';

  @override
  String get deleteAllNotesSubtitle =>
      'Permanently removes every note from this device. Nothing is deleted on the server.';

  @override
  String get deleteAllNotesConfirmTitle => 'Delete all notes?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Every note on this device is removed, including archived notes and the trash. Nothing is sent to the server: notes that were already synced stay there and come back on the next sync. This cannot be undone.';

  @override
  String get deleteAllNotesConfirmAction => 'Delete all';

  @override
  String get allNotesDeleted => 'All notes were deleted.';

  @override
  String get deleteAllData => 'Delete all app data';

  @override
  String get deleteAllDataSubtitle =>
      'Removes the notes, settings, sync configuration and caches from this device.';

  @override
  String get deleteAllDataConfirmTitle => 'Delete all app data?';

  @override
  String get deleteAllDataConfirmBody =>
      'This removes every note, the app settings, the sync configuration (token and passphrase) and the local caches from this device. Notes already synced stay on the server. This cannot be undone.';

  @override
  String get deleteAllDataConfirmAction => 'Delete everything';

  @override
  String get allDataDeleted => 'Application data deleted.';

  @override
  String get showLastSyncHint => 'Show the last sync while pulling';

  @override
  String get showLastSyncHintSubtitle =>
      'Appears while you pull the list and disappears when you let go.';

  @override
  String get syncOnOpen => 'Sync on app open';

  @override
  String get syncOnOpenSubtitle =>
      'Syncs when the app starts or returns to the foreground. It does not ask for the passphrase.';

  @override
  String get images => 'IMAGES';

  @override
  String get imageMaxSize => 'Maximum image size';

  @override
  String get imageMaxSizeSubtitle =>
      'Larger images are scaled down before they are attached.';

  @override
  String get imageResizeMode => 'Resize large images';

  @override
  String get imageResizeModeSubtitle =>
      'Resize large images before adding them to a note, which keeps the stored files smaller.';

  @override
  String get imageResizeAsk => 'Ask';

  @override
  String get imageResizeAlways => 'Resize';

  @override
  String get imageResizeNever => 'Never';

  @override
  String get imageOrphanRetention => 'Delete unused images';

  @override
  String get imageOrphanRetentionSubtitle =>
      'Images no note uses are deleted from the server after this time, at the end of a complete sync.';

  @override
  String get imageOrphanRetentionNever => 'Never';

  @override
  String get imageOrphanRetentionDay => '24 hours';

  @override
  String get imageOrphanRetentionWeek => '7 days';

  @override
  String get imageOrphanRetentionMonth => '30 days';

  @override
  String get imageCleanupNow => 'Delete unused images now';

  @override
  String get imageCleanupNowSubtitle =>
      'Deletes the images no note uses right away, without waiting for the time above.';

  @override
  String get imageCleanupConfirmTitle => 'Delete unused images?';

  @override
  String get imageCleanupConfirmBody =>
      'The images no note uses are removed from the server and the device. This cannot be undone.';

  @override
  String imageCleanupDone(int count) {
    return 'Images deleted: $count.';
  }

  @override
  String get imageCleanupNothing => 'Nothing to delete.';

  @override
  String get imageCleanupBlocked =>
      'There are notes this device could not read. Fix the synchronization before deleting unused images.';

  @override
  String get resizeImageTitle => 'Large image';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'You are about to attach a large image (${width}x$height pixels). Would you like to resize it to $max pixels before attaching it?';
  }

  @override
  String get resizeImagesTitle => 'Large images';

  @override
  String resizeImagesBody(String count, String max) {
    return 'You are about to attach $count large images. Would you like to resize them all to $max pixels before attaching them?';
  }

  @override
  String imagesAttachFailed(String count) {
    return 'Could not attach $count images.';
  }

  @override
  String get resizeImageConfirm => 'Resize';

  @override
  String get resizeImageKeep => 'Keep original';

  @override
  String get imageAttachFailed => 'Could not attach the image.';

  @override
  String get imageUnsupported => 'Unsupported image format.';

  @override
  String get imageTooLarge => 'Image is too large.';
}
