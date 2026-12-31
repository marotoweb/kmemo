// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get discoveringDrives => 'Drives werden gesucht...';

  @override
  String get discoveringFolders => 'Ordner werden gesucht...';

  @override
  String get add => 'Hinzufügen';

  @override
  String get addLink => 'Link hinzufügen';

  @override
  String get addImageFromGallery => 'Bilder aus der Galerie hinzufügen';

  @override
  String get addLinkLower => 'Link hinzufügen';

  @override
  String get toggleCheckboxes => 'Kontrollkästchen umschalten';

  @override
  String get remoteStorage => 'Remote-Speicher';

  @override
  String get archive => 'Archivieren';

  @override
  String get archiveScreen => 'Archiv';

  @override
  String get passphrasesDoNotMatch => 'Passphrases stimmen nicht überein';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get exportDocxToKdrive => '.docx nach kDrive exportieren';

  @override
  String get create => 'Erstellen';

  @override
  String get createNewFolder => 'Neuen Ordner erstellen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get generalTitle => 'Allgemein';

  @override
  String get generalTitleSubtitle => 'Sprache, Datumsformat und Papierkorb';

  @override
  String get syncTitleSubtitle => 'Cloud-Speicher und Protokoll';

  @override
  String get appearanceTitle => 'Erscheinungsbild';

  @override
  String get appearanceTitleSubtitle => 'Design und Widget-Transparenz';

  @override
  String get editorTitle => 'Editor und Notizen';

  @override
  String get editorTitleSubtitle => 'Editor, Bilder und Bereinigung';

  @override
  String get dateFormat => 'Datumsformat';

  @override
  String get dateFormatSubtitle =>
      'Gilt für die Notizkarten, den Editor und den Synchronisierungsstatus.';

  @override
  String get timeFormat => 'Zeitformat';

  @override
  String get timeFormatSubtitle =>
      'Gilt für die Notizkarten, den Editor und den Synchronisierungsstatus.';

  @override
  String get formatAutomatic => 'Automatisch';

  @override
  String get dateDayMonthYear => 'TT/MM/JJJJ';

  @override
  String get dateMonthDayYear => 'MM/TT/JJJJ';

  @override
  String get dateYearMonthDay => 'JJJJ-MM-TT';

  @override
  String get time24h => '24 Stunden';

  @override
  String get time12h => '12 Stunden';

  @override
  String get disableSync => 'Synchronisation deaktivieren';

  @override
  String get kdriveDrive => 'kDrive-Laufwerk';

  @override
  String get delete => 'Löschen';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get deleteNote => 'Notiz löschen';

  @override
  String get cannotBeUndone =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get encryptNotes => 'Notizen verschlüsseln';

  @override
  String get send => 'Senden';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get chooseKdriveDrive => 'kDrive-Laufwerk wählen';

  @override
  String get noteWillBeMovedToTrash =>
      'Diese Notiz wird in den Papierkorb verschoben. Fortfahren?';

  @override
  String get makeCopy => 'Kopie erstellen';

  @override
  String get makeCopy2 => 'Kopie erstellen';

  @override
  String get recordAudioNote => 'Audionotiz aufnehmen';

  @override
  String get ignore => 'Ignorieren';

  @override
  String get enterFolderName => 'Ordnernamen eingeben';

  @override
  String get enterPassphrase => 'Passphrase eingeben';

  @override
  String get clearCheckboxes => 'Kontrollkästchen löschen';

  @override
  String get trash => 'Papierkorb';

  @override
  String get findInNote => 'In Notiz suchen';

  @override
  String get noteArchived => 'Notiz archiviert';

  @override
  String get noteEncryptedInCloud => 'Notiz in der Cloud verschlüsselt';

  @override
  String get noteRestored => 'Notiz wiederhergestellt';

  @override
  String get notes => 'Notizen';

  @override
  String get couldNotDecrypt => 'Entschlüsselung fehlgeschlagen';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Open Source';

  @override
  String get tags => 'Tags';

  @override
  String get addTag => 'Tag hinzufügen';

  @override
  String get createTag => 'Erstellen';

  @override
  String get searchTags => 'Tags suchen…';

  @override
  String get newTag => 'Neuer Tag';

  @override
  String get editTag => 'Tag bearbeiten';

  @override
  String get tagName => 'Name';

  @override
  String get tagNameHint => 'Tag-Name';

  @override
  String get tagColor => 'Farbe';

  @override
  String get noColor => 'Ohne Farbe';

  @override
  String get noTags => 'Noch keine Tags.';

  @override
  String get allNotes => 'Alle Notizen';

  @override
  String get filterByTag => 'Nach Tag filtern';

  @override
  String noNotesWithTag(String name) {
    return 'Keine Notiz mit dem Tag $name.';
  }

  @override
  String get showTags => 'Etiketten anzeigen';

  @override
  String get hideTags => 'Etiketten ausblenden';

  @override
  String get deleteTag => 'Tag löschen';

  @override
  String get tagExists => 'Dieser Tag existiert bereits.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Notizen',
      one: '1 Notiz',
      zero: 'Keine Notizen',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dieser Tag wird von $count Notizen entfernt.',
      one: 'Dieser Tag wird von 1 Notiz entfernt.',
      zero: 'Dieser Tag ist auf keiner Notiz.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Lizenzen';

  @override
  String get licensesPageTitle => 'Open-Source-Lizenzen';

  @override
  String get searchLicenses => 'Lizenzen suchen…';

  @override
  String get noLicensesFound => 'Keine Lizenzen gefunden.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bibliotheken',
      one: '1 Bibliothek',
      zero: 'Keine Bibliotheken',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lizenzen',
      one: '1 Lizenz',
      zero: 'Keine Lizenzen',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Verschlüsselungs-Passphrase';

  @override
  String get folderCreatedSuccessfully => 'Ordner erfolgreich erstellt';

  @override
  String get removeFromArchive => 'Aus Archiv entfernen';

  @override
  String get sync => 'Synchronisieren';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String syncCompletedWithCount(int count) {
    return 'Synchronisierung abgeschlossen: $count Notiz(en) synchronisiert.';
  }

  @override
  String get syncUpToDate => 'Alles ist auf dem neuesten Stand.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Synchronisierung abgeschlossen: $count Notiz(en) gelöscht.';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Synchronisierung abgeschlossen: $synced synchronisiert, $deleted gelöscht.';
  }

  @override
  String get theme => 'Design';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get infomaniakToken => 'Infomaniak-Token';

  @override
  String get version => 'Version';

  @override
  String get lastEdited => 'Zuletzt bearbeitet';

  @override
  String get undo => 'Rückgängig';

  @override
  String get pasteTokenHere => 'Token hier einfügen';

  @override
  String get confirmPassphrase => 'Passphrase bestätigen';

  @override
  String get listItem => 'Listenelement';

  @override
  String get findText => 'Text suchen';

  @override
  String get newFolderName => 'Name des neuen Ordners';

  @override
  String get folderName => 'Ordnername';

  @override
  String get note => 'Notiz';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Titel';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'Diese Notiz ist in der Cloud verschlüsselt. Geben Sie die verwendete Passphrase ein.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'Die gemeinsame Etiketten-Konfiguration ist in der Cloud verschlüsselt. Geben Sie die verwendete Passphrase ein.';

  @override
  String get tagConfigEncryptedInCloud =>
      'Konfiguration in der Cloud verschlüsselt';

  @override
  String get afterTwoAttempts =>
      'Nach zwei Versuchen konnte die Notiz nicht entschlüsselt werden. Remote-Notiz löschen?';

  @override
  String get drive => 'Laufwerk';

  @override
  String get destinationFolder => 'Zielordner';

  @override
  String get encryption => 'Verschlüsselung';

  @override
  String get active => 'Aktiv';

  @override
  String get inactive => 'Inaktiv';

  @override
  String get lastSync => 'Letzte Synchronisation';

  @override
  String get configureRemoteStorage =>
      'Konfigurieren Sie einen Remote-Speicher, um Ihre Notizen zu synchronisieren.';

  @override
  String get generateTokenAtManager =>
      'Token auf manager.infomaniak.com generieren';

  @override
  String get noKdriveInAccount =>
      'Kein kDrive-Laufwerk in diesem Konto. Aktivieren Sie kDrive auf manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Notizen vor dem Senden an die Cloud clientseitig verschlüsseln';

  @override
  String get stepsToConfigure => 'Schritte zur Konfiguration:';

  @override
  String get step1EnterToken => '1. Infomaniak-Token eingeben';

  @override
  String get step2SelectDrive => '2. kDrive-Laufwerk wählen';

  @override
  String get step3SelectFolder => '3. Zielordner wählen';

  @override
  String get step4ClickSync =>
      '4. Klicke auf „Jetzt synchronisieren“, um die Konfiguration zu speichern und die Notizen zu synchronisieren';

  @override
  String get generateTokenWithScopes =>
      'Token auf manager.infomaniak.com mit folgenden Scopes generieren:';

  @override
  String get definePassphrase =>
      'Legen Sie eine Passphrase zum Verschlüsseln Ihrer Notizen fest. Ohne sie sind Daten nicht wiederherstellbar.';

  @override
  String get emptyFolder => 'Leerer Ordner';

  @override
  String get trashIsEmpty => 'Der Papierkorb ist leer.';

  @override
  String get language => 'SPRACHE';

  @override
  String get reportProblem => 'MELDEN';

  @override
  String get about => 'ÜBER';

  @override
  String get noArchivedNotes => 'Keine archivierten Notizen.';

  @override
  String get noteRemovedFromArchive => 'Notiz aus Archiv entfernt';

  @override
  String get noActiveNotes => 'Keine aktiven Notizen';

  @override
  String get onboardingWelcomeTitle => 'Willkommen bei kMemo';

  @override
  String get onboardingWelcomeBody =>
      'Deine Notizen bleiben auf diesem Gerät. Die Synchronisierung mit kDrive oder WebDAV ist optional, aber ohne Sicherung oder Synchronisierung werden sie beim Deinstallieren der App gelöscht.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'Deine Notizen bleiben auf diesem Gerät. Die Synchronisierung mit kDrive oder WebDAV ist optional, und unter Linux werden sie beim Deinstallieren der App nicht gelöscht.';

  @override
  String get onboardingCreateTitle => 'Notizen erstellen und teilen';

  @override
  String get onboardingCreateBody =>
      'Schreibe Text und Aufgabenlisten und füge Bilder hinzu. Alles wird automatisch gespeichert.';

  @override
  String get onboardingShareBody =>
      'Teile Notizen und Bilder mit anderen Anwendungen und teile Texte und Bilder mit kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'Unter Linux kopiert Senden den Notiztext in die Zwischenablage. Geteilte Inhalte empfangen und das Widget nutzen sind nur unter Android verfügbar.';

  @override
  String get onboardingOrganizeTitle => 'Organisieren und anpassen';

  @override
  String get onboardingOrganizeBody =>
      'Filtere Notizen nach Etikett und wähle für jede eine Farbe oder ein Hintergrundbild.';

  @override
  String get onboardingWidgetTitle => 'Notizen auf dem Startbildschirm';

  @override
  String get onboardingWidgetBody =>
      'Füge unter Android das kMemo-Widget zum Startbildschirm hinzu. Damit öffnest du eine Notiz oder erstellst mit einem Tippen eine neue.';

  @override
  String get onboardingProtectTitle => 'Notizen schützen';

  @override
  String get onboardingProtectBody =>
      'Bei aktiver Synchronisierung werden Änderungen automatisch gesendet. Um sofort alles zu synchronisieren, tippe auf das Cloud-Symbol oder ziehe die Liste nach unten. Du kannst auch „Beim Öffnen der App synchronisieren“ einschalten.';

  @override
  String get onboardingBackupBody =>
      'Du kannst die Ende-zu-Ende-Verschlüsselung mit einer Passphrase einschalten: Notizen werden geschützt, bevor sie das Gerät verlassen. Für eine vollständige Sicherung exportierst du eine .kmbak-Datei mit Notizen, Etiketten und Bildern, die du bei Bedarf mit einer Passphrase schützt.';

  @override
  String get onboardingFeedbackTitle => 'Sag uns, was du denkst';

  @override
  String get onboardingFeedbackBody =>
      'Hast du eine Idee, einen Fehler entdeckt oder möchtest du einen Kommentar hinterlassen? Unter Einstellungen → Feedback senden kannst du uns schreiben. Deine Vorschläge helfen, kMemo zu verbessern.';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingContinue => 'Fortfahren';

  @override
  String get onboardingStart => 'Schreiben starten';

  @override
  String get onboardingClose => 'Schließen';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get howItWorks => 'So funktioniert kMemo';

  @override
  String get howItWorksSubtitle => 'Die wichtigsten Funktionen ansehen';

  @override
  String get emptyHomeTitle => 'Noch keine Notizen';

  @override
  String get emptyHomeBody =>
      'Tippe auf Neue Notiz, um die erste zu schreiben.';

  @override
  String get newNote => 'Neue Notiz';

  @override
  String get voiceRecording => 'Sprachaufnahme';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle =>
      'Synchronisieren Sie Ihre Notizen mit kDrive oder WebDAV';

  @override
  String get syncAutomaticHint =>
      'Notizen werden nach jeder Änderung automatisch hochgeladen. Änderungen von anderen Geräten werden nicht automatisch heruntergeladen: Ziehen Sie die Notizliste nach unten oder verwenden Sie die Schaltfläche zum Synchronisieren auf dem Startbildschirm, um sie zu erhalten.';

  @override
  String get backupTitle => 'Sicherung';

  @override
  String get backupSubtitle =>
      'Alle Notizen in einer Datei speichern oder eine Kopie wiederherstellen';

  @override
  String get backupIntro =>
      'Eine lokale Kopie der Notizen in einer Datei. Das ist keine Synchronisierung.';

  @override
  String get backupExport => 'Kopie exportieren';

  @override
  String get backupExportSubtitle => 'Inhalt und Speicherort wählen';

  @override
  String get backupImport => 'Kopie importieren';

  @override
  String get backupImportSubtitle => 'Aus einer .kmbak-Datei wiederherstellen';

  @override
  String get backupIncludeImages => 'Bilder einschließen';

  @override
  String get backupProtect => 'Mit einer Passphrase schützen';

  @override
  String get backupPassphrase => 'Passphrase';

  @override
  String get backupPassphraseConfirm => 'Passphrase wiederholen';

  @override
  String get backupPassphraseEmpty => 'Die Passphrase darf nicht leer sein.';

  @override
  String get backupPassphraseMismatch =>
      'Die Passphrasen stimmen nicht überein.';

  @override
  String get backupPassphraseRequired =>
      'Diese Kopie ist verschlüsselt. Geben Sie ihre Passphrase ein.';

  @override
  String get backupWrongPassphrase =>
      'Die Passphrase ist falsch oder die Datei ist beschädigt.';

  @override
  String get backupInvalidFile => 'Diese Datei ist keine kMemo-Sicherung.';

  @override
  String get backupNewerVersion =>
      'Diese Kopie wurde von einer neueren Version von kMemo geschrieben.';

  @override
  String get backupTooLarge => 'Die Datei ist zu groß zum Öffnen.';

  @override
  String get backupEmpty => 'Die Kopie enthält keine Notizen.';

  @override
  String get backupExportDone => 'Kopie erstellt.';

  @override
  String get backupExportFailed => 'Die Kopie konnte nicht erstellt werden.';

  @override
  String get backupImportTitle => 'Kopie importieren?';

  @override
  String get backupImportMerge => 'Zu den aktuellen Notizen hinzufügen';

  @override
  String get backupImportMergeHint =>
      'Die aktuellen Notizen bleiben. Eine doppelte Notiz wird als Kopie hinzugefügt.';

  @override
  String get backupImportReplace => 'Die Notizen dieses Geräts ersetzen';

  @override
  String get backupImportReplaceHint =>
      'Die Notizen dieses Geräts werden gelöscht und durch die Kopie ersetzt.';

  @override
  String get backupImportReplaceConfirm => 'Alle Notizen ersetzen?';

  @override
  String get backupImportReplaceConfirmBody =>
      'Die Notizen dieses Geräts werden gelöscht. Archiv, Papierkorb und Etiketten der Kopie werden übernommen.';

  @override
  String get backupImportSyncWarning =>
      'Die importierten Notizen werden bei der nächsten Synchronisierung hochgeladen.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Notizen',
      one: '1 Notiz',
      zero: 'Keine Notizen',
    );
    return '$_temp0';
  }

  @override
  String backupCountImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder',
      one: '1 Bild',
      zero: 'Keine Bilder',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Import abgeschlossen';

  @override
  String get backupImportFailed => 'Die Kopie konnte nicht importiert werden.';

  @override
  String get backupNotesLabel => 'Notizen';

  @override
  String get backupCopiesLabel => 'Kopien';

  @override
  String get backupImagesLabel => 'Bilder';

  @override
  String get backupShareTitle => 'kMemo-Kopie';

  @override
  String get backupExportProgress => 'Kopie wird erstellt…';

  @override
  String get backupImportProgress => 'Kopie wird importiert…';

  @override
  String remoteOverwritePending(int count) {
    return '$count Notiz(en) im Zielordner wurden von diesem Gerät nie gelesen.';
  }

  @override
  String get remoteOverwriteTitle => 'Notizen im Zielordner ersetzen?';

  @override
  String remoteOverwriteBody(int count) {
    return 'Dieses Gerät hat $count Notiz(en) im Zielordner nie gelesen. Beim Ersetzen wird die Version dieses Geräts über diese Kopien hochgeladen; bei kDrive bleiben die vorherigen im Dateiverlauf. Sind die entfernten Kopien verschlüsselt, fragt kMemo zuerst nach der Passphrase und lädt weiter verschlüsselt hoch.';
  }

  @override
  String get remoteOverwriteConfirm => 'Ersetzen';

  @override
  String get syncPhaseReading => 'Notizen werden gelesen';

  @override
  String get syncPhasePublishingDeletions => 'Löschungen werden veröffentlicht';

  @override
  String get syncPhaseUploading => 'Notizen werden gesendet';

  @override
  String get syncPhaseReceivingImages => 'Bilder werden empfangen';

  @override
  String get syncPhaseSendingImages => 'Bilder werden gesendet';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Einige Notizen konnten nicht entschlüsselt werden ($count). Prüfe die Passphrase in den Synchronisierungseinstellungen.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return '$count Notiz(en) wurden von einer neueren Version von kMemo erstellt. Aktualisiere die App, um sie zu synchronisieren.';
  }

  @override
  String get secretStoreUnavailable =>
      'Das Passwort konnte nicht im Systemschlüsselbund gespeichert werden. Entsperre gnome-keyring oder KWallet und versuche es erneut.';

  @override
  String get syncBlockedNoPassphrase =>
      'Die Synchronisierung ist blockiert: Die Verschlüsselung ist aktiv, aber die Passphrase fehlt. Neue Notizen bleiben nur auf diesem Gerät.';

  @override
  String get syncLog => 'Synchronisierungsprotokoll';

  @override
  String get syncLogSubtitle =>
      'Kopiert das Synchronisierungsprotokoll, ohne den Inhalt der Notizen.';

  @override
  String get syncLogEmpty => 'Das Protokoll ist leer. Synchronisiere zuerst.';

  @override
  String get reportBugSubtitle =>
      'Melde einen Fehler, schlage eine Funktion vor oder hinterlasse einen Kommentar';

  @override
  String get sharedNote => 'Geteilte Notiz';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get colorsTab => 'Farben';

  @override
  String get imagesTab => 'Bilder';

  @override
  String get noteSentToTrash => 'Notiz in den Papierkorb verschoben';

  @override
  String get trashRetention => 'Automatisches Löschen';

  @override
  String get trashRetentionSubtitle =>
      'Notizen im Papierkorb werden nach der gewählten Zeit endgültig gelöscht.';

  @override
  String get trashRetentionNever => 'Nie';

  @override
  String get trashRetentionWeek => '7 Tage';

  @override
  String get trashRetentionMonth => '30 Tage';

  @override
  String get trashRetentionQuarter => '90 Tage';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Notiz in den Papierkorb verschoben. Sie wird in $days Tagen gelöscht.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count Notizen in den Papierkorb verschoben. Sie werden in $days Tagen gelöscht.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'Notizen im Papierkorb werden nach $days Tagen automatisch gelöscht.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count Notizen archiviert';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count Notizen in den Papierkorb verschoben';
  }

  @override
  String get lastSyncJustNow => 'Gerade eben';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return 'Vor $minutes Min.';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return 'Vor $hours Std.';
  }

  @override
  String get lastSyncNever => 'Nie';

  @override
  String syncErrorWithDetail(String error) {
    return 'Synchronisierungsfehler: $error';
  }

  @override
  String configSaveError(String error) {
    return 'Fehler beim Speichern der Konfiguration: $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Synchronisierung abgeschlossen, aber $count Datei(en) konnten nicht entschlüsselt werden. Prüfe, ob die Passphrase korrekt ist.';
  }

  @override
  String get activeSyncTitle => 'Synchronisierung aktiv';

  @override
  String get inactiveSyncTitle => 'Synchronisierung deaktiviert';

  @override
  String get configureRemoteSection => 'REMOTE-SPEICHER EINRICHTEN';

  @override
  String get selectDrive => 'Drive auswählen';

  @override
  String get syncingNow => 'Synchronisiere...';

  @override
  String get syncNowButton => 'Jetzt synchronisieren';

  @override
  String selectedFolder(String name) {
    return 'Ausgewählter Ordner: $name';
  }

  @override
  String get selectFolderToStoreNotes =>
      'Wähle einen Ordner zum Speichern deiner Notizen';

  @override
  String get folderWord => 'Ordner';

  @override
  String get itemWord => 'Element';

  @override
  String folderIdLabel(String id) {
    return 'Ordner (ID: $id)';
  }

  @override
  String fileIdLabel(String id) {
    return 'Datei (ID: $id)';
  }

  @override
  String idLabel(String id) {
    return 'ID: $id';
  }

  @override
  String cannotCreateInFile(String type) {
    return 'In einer Datei können keine Ordner erstellt werden (Typ: $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Fehler beim Auflisten des Ordners: $error';
  }

  @override
  String createInFolder(String name) {
    return 'Erstellen in: $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Fehler beim Erstellen des Ordners in „$folder“: $error';
  }

  @override
  String get scopeDrive => 'kDrive-Produkte';

  @override
  String get scopeUserInfo => 'Profilinformationen';

  @override
  String get scopeAccounts => 'Konten auflisten';

  @override
  String get noValidAccount =>
      'Für dieses Token wurde kein gültiges Infomaniak-Konto gefunden.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Fehler beim Ermitteln von Konten/Drives: $error';
  }

  @override
  String get privateFolderEmpty => 'Der Ordner Private ist leer.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Fehler beim Auflisten des Ordners Private: $error';
  }

  @override
  String get restore => 'Wiederherstellen';

  @override
  String updatedOn(String date) {
    return 'Aktualisiert: $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count Notizen aus dem Archiv entfernt';
  }

  @override
  String notesRestoredCount(String count) {
    return '$count Notizen wiederhergestellt';
  }

  @override
  String searchCounter(String current, String total) {
    return '$current von $total';
  }

  @override
  String decryptionFailuresCount(String count) {
    return '$count Datei(en) konnten nicht entschlüsselt werden. Prüfe die Passphrase.';
  }

  @override
  String get widgetUntitled => 'Ohne Titel';

  @override
  String get widgetEmptyNote => 'Leere Notiz';

  @override
  String get widgetMore => 'Mehr anzeigen';

  @override
  String get emptyNoteRejected => 'Leere Notiz abgelehnt';

  @override
  String get languageSetting => 'Sprache';

  @override
  String get system => 'System';

  @override
  String get editor => 'EDITOR';

  @override
  String get autoWrapLines => 'Automatischer Zeilenumbruch';

  @override
  String get autoWrapLinesSubtitle =>
      'Ausgeschaltet bleibt jede Zeile einzeilig und lässt sich seitlich scrollen.';

  @override
  String get strikethroughChecked =>
      'Durchgestrichener Text bei abgehakten Elementen';

  @override
  String get strikethroughCheckedSubtitle =>
      'Gilt für die als erledigt markierten Einträge.';

  @override
  String get previewLink => 'Vorschau';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get linkPreviewRemoved => 'Vorschau entfernt';

  @override
  String get openLink => 'URL öffnen';

  @override
  String get copyLink => 'URL kopieren';

  @override
  String get removePreview => 'Entfernen';

  @override
  String get openLinkShort => 'Öffnen';

  @override
  String get editLink => 'Bearbeiten';

  @override
  String get exportedToKdrive => 'Nach kDrive exportiert';

  @override
  String get exportDocxToKdriveFailed => 'Export nach kDrive fehlgeschlagen';

  @override
  String get exportDocxToCloud => '.docx in die Cloud exportieren';

  @override
  String get exportDocxToWebdav => '.docx nach WebDAV exportieren';

  @override
  String get exportedToCloud => 'In die Cloud exportiert';

  @override
  String get exportedToWebdav => 'Nach WebDAV exportiert';

  @override
  String get exportDocxToCloudFailed => 'Export in die Cloud fehlgeschlagen';

  @override
  String get exportDocxToWebdavFailed => 'Export nach WebDAV fehlgeschlagen';

  @override
  String get cloudNotConfigured => 'Kein Remote-Speicher konfiguriert';

  @override
  String get docxNotEncrypted => 'Die .docx-Datei wird nicht verschlüsselt.';

  @override
  String get checkForUpdates => 'Auf Updates prüfen';

  @override
  String currentVersion(String version) {
    return 'Aktuelle Version: $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'Sie verwenden die neueste Version ($version).';
  }

  @override
  String get newVersionAvailable => 'Neue Version verfügbar';

  @override
  String newVersionMessage(String version, String current) {
    return 'Version $version ist verfügbar. Sie verwenden $current.';
  }

  @override
  String get downloadUpdate => 'Herunterladen';

  @override
  String get viewReleasePage => 'Release-Seite anzeigen';

  @override
  String get later => 'Später';

  @override
  String get updateCheckFailed => 'Updates konnten nicht geprüft werden';

  @override
  String get releaseNotes => 'Versionshinweise';

  @override
  String get showLinkPreviews => 'Linkvorschauen anzeigen';

  @override
  String get showLinkPreviewsSubtitle =>
      'Karten werden nur geladen, wenn du eine Linkvorschau anforderst.';

  @override
  String get enableEncryptionTitle => 'Verschlüsselung aktivieren';

  @override
  String get enableEncryptionMessage =>
      'Ihre lokalen Notizen werden mit der neuen Passphrase verschlüsselt und erneut hochgeladen, wobei die Remote-Kopien ersetzt werden. Remote-Notizen werden heruntergeladen und entschlüsselt.';

  @override
  String get disableEncryptionTitle => 'Verschlüsselung deaktivieren';

  @override
  String get disableEncryptionMessage =>
      'Ihre lokalen Notizen werden OHNE Verschlüsselung erneut hochgeladen und ersetzen die verschlüsselten Remote-Kopien. Remote-Notizen werden heruntergeladen und lokal gespeichert.';

  @override
  String get searchNotes => 'Notizen durchsuchen…';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String get sortAndFilter => 'Sortieren und filtern';

  @override
  String get sortByUpdated => 'Zuletzt geändert';

  @override
  String get sortByCreated => 'Erstellungsdatum';

  @override
  String get sortByCustom => 'Benutzerdefinierte Reihenfolge';

  @override
  String get ascending => 'Aufsteigend';

  @override
  String get descending => 'Absteigend';

  @override
  String get pin => 'Anheften';

  @override
  String get unpin => 'Loslösen';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency =>
      'Transparenz des Widget-Hintergrunds';

  @override
  String get widgetCardTransparency => 'Transparenz der Karten';

  @override
  String transparencyPercent(int value) {
    return '$value %';
  }

  @override
  String get maintenanceSection => 'WARTUNG';

  @override
  String get clearOldVersions => 'Alte Versionen löschen';

  @override
  String get clearOldVersionsSubtitle =>
      'Löscht den in kDrive gespeicherten Versionsverlauf. Die aktuelle Version jeder Notiz bleibt erhalten.';

  @override
  String get clearOldVersionsTitle => 'Alte Versionen löschen?';

  @override
  String get clearOldVersionsMessage =>
      'Jede Änderung speichert den vorherigen Inhalt als Version in kDrive. Alte Versionen behalten den Inhalt, mit dem sie geschrieben wurden, einschließlich Klartext, der vor dem Aktivieren der Verschlüsselung gespeichert wurde. Dieser Vorgang entfernt den Verlauf aller Notizen im ausgewählten Ordner und behält nur die aktuelle Version. Er kann weder in kMemo noch in der kDrive-Web-App rückgängig gemacht werden.';

  @override
  String get clearingVersions => 'Alte Versionen werden gelöscht…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Alte Versionen von $count Notiz(en) entfernt.';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'Versionen konnten nicht gelöscht werden: $error';
  }

  @override
  String get webdavServerUrl => 'Server-URL';

  @override
  String get webdavUsername => 'Benutzername';

  @override
  String get webdavPassword => 'Passwort';

  @override
  String get webdavPasswordKeepHint =>
      'Leer lassen, um das gespeicherte Passwort zu behalten';

  @override
  String get webdavFolderLabel => 'Zielordner';

  @override
  String get webdavFolderHint =>
      'Pfad auf dem Server, von dir gewählt. Beispiel: kmemo/notes.';

  @override
  String get webdavTestConnection => 'Verbindung testen';

  @override
  String get webdavConnectionOk => 'Verbindung erfolgreich';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'Der Server hat nicht innerhalb von $seconds Sekunden geantwortet. Prüfe die Adresse, den Port und ob der Dienst erreichbar ist.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'Verbindung fehlgeschlagen: $error';
  }

  @override
  String get webdavConfigurationSaved => 'Konfiguration gespeichert';

  @override
  String get webdavRemoveConfiguration => 'Konfiguration entfernen';

  @override
  String get webdavMissingFields =>
      'Fülle URL, Benutzer, Passwort und Zielordner aus.';

  @override
  String get save => 'Speichern';

  @override
  String get dangerZone => 'GEFAHRENZONE';

  @override
  String get deleteAllNotes => 'Alle Notizen löschen';

  @override
  String get deleteAllNotesSubtitle =>
      'Löscht endgültig alle Notizen von diesem Gerät. Auf dem Server wird nichts gelöscht.';

  @override
  String get deleteAllNotesConfirmTitle => 'Alle Notizen löschen?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Alle Notizen auf diesem Gerät werden gelöscht, auch archivierte Notizen und der Papierkorb. Es wird nichts an den Server gesendet: bereits synchronisierte Notizen bleiben dort und kommen bei der nächsten Synchronisierung zurück. Das lässt sich nicht rückgängig machen.';

  @override
  String get deleteAllNotesConfirmAction => 'Alle löschen';

  @override
  String get allNotesDeleted => 'Alle Notizen wurden gelöscht.';

  @override
  String get deleteAllData => 'Alle App-Daten löschen';

  @override
  String get deleteAllDataSubtitle =>
      'Entfernt die Notizen, Einstellungen, Synchronisierungskonfiguration und Caches von diesem Gerät.';

  @override
  String get deleteAllDataConfirmTitle => 'Alle App-Daten löschen?';

  @override
  String get deleteAllDataConfirmBody =>
      'Dies entfernt alle Notizen, die App-Einstellungen, die Synchronisierungskonfiguration (Token und Passphrase) und die lokalen Caches von diesem Gerät. Bereits synchronisierte Notizen bleiben auf dem Server. Das lässt sich nicht rückgängig machen.';

  @override
  String get deleteAllDataConfirmAction => 'Alles löschen';

  @override
  String get allDataDeleted => 'App-Daten gelöscht.';

  @override
  String get showLastSyncHint => 'Letzte Synchronisierung beim Ziehen anzeigen';

  @override
  String get showLastSyncHintSubtitle =>
      'Erscheint, während du die Liste ziehst, und verschwindet beim Loslassen.';

  @override
  String get syncOnOpen => 'Beim Öffnen der App synchronisieren';

  @override
  String get syncOnOpenSubtitle =>
      'Synchronisiert beim Start oder bei der Rückkehr in den Vordergrund. Fragt nicht nach der Passphrase.';

  @override
  String get images => 'BILDER';

  @override
  String get imageMaxSize => 'Maximale Bildgröße';

  @override
  String get imageMaxSizeSubtitle =>
      'Größere Bilder werden vor dem Anhängen verkleinert.';

  @override
  String get imageResizeMode => 'Große Bilder verkleinern';

  @override
  String get imageResizeModeSubtitle =>
      'Große Bilder vor dem Hinzufügen zu einer Notiz verkleinern, damit die gespeicherten Dateien kleiner bleiben.';

  @override
  String get imageResizeAsk => 'Fragen';

  @override
  String get imageResizeAlways => 'Verkleinern';

  @override
  String get imageResizeNever => 'Nie';

  @override
  String get imageOrphanRetention => 'Ungenutzte Bilder löschen';

  @override
  String get imageOrphanRetentionSubtitle =>
      'Bilder, die keine Notiz mehr verwendet, werden nach dieser Zeit am Ende einer vollständigen Synchronisierung vom Server gelöscht.';

  @override
  String get imageOrphanRetentionNever => 'Nie';

  @override
  String get imageOrphanRetentionDay => '24 Stunden';

  @override
  String get imageOrphanRetentionWeek => '7 Tage';

  @override
  String get imageOrphanRetentionMonth => '30 Tage';

  @override
  String get imageCleanupNow => 'Ungenutzte Bilder jetzt löschen';

  @override
  String get imageCleanupNowSubtitle =>
      'Löscht die Bilder, die keine Notiz verwendet, sofort, ohne die Frist abzuwarten.';

  @override
  String get imageCleanupConfirmTitle => 'Ungenutzte Bilder löschen?';

  @override
  String get imageCleanupConfirmBody =>
      'Die Bilder, die keine Notiz nutzt, werden vom Server und vom Gerät entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String imageCleanupDone(int count) {
    return 'Gelöschte Bilder: $count.';
  }

  @override
  String get imageCleanupNothing => 'Nichts zu löschen.';

  @override
  String get imageCleanupBlocked =>
      'Einige Notizen konnten auf diesem Gerät nicht gelesen werden. Behebe die Synchronisierung, bevor du Bilder löschst.';

  @override
  String get resizeImageTitle => 'Großes Bild';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'Du bist dabei, ein großes Bild anzuhängen (${width}x$height Pixel). Möchtest du es vor dem Anhängen auf $max Pixel verkleinern?';
  }

  @override
  String get resizeImagesTitle => 'Große Bilder';

  @override
  String resizeImagesBody(String count, String max) {
    return 'Du fügst gleich $count große Bilder hinzu. Möchtest du sie alle vor dem Anhängen auf $max Pixel verkleinern?';
  }

  @override
  String imagesAttachFailed(String count) {
    return '$count Bilder konnten nicht angehängt werden.';
  }

  @override
  String get resizeImageConfirm => 'Verkleinern';

  @override
  String get resizeImageKeep => 'Original behalten';

  @override
  String get imageAttachFailed => 'Das Bild konnte nicht angehängt werden.';

  @override
  String get imageUnsupported => 'Nicht unterstütztes Bildformat.';

  @override
  String get imageTooLarge => 'Das Bild ist zu groß.';
}
