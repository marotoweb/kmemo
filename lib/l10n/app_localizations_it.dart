// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get discoveringDrives => 'Ricerca drive in corso...';

  @override
  String get discoveringFolders => 'Ricerca cartelle in corso...';

  @override
  String get add => 'Aggiungi';

  @override
  String get addLink => 'Aggiungi link';

  @override
  String get addImageFromGallery => 'Aggiungi immagini dalla galleria';

  @override
  String get addLinkLower => 'Aggiungi link';

  @override
  String get toggleCheckboxes => 'Attiva/disattiva caselle';

  @override
  String get remoteStorage => 'Archiviazione remota';

  @override
  String get archive => 'Archivia';

  @override
  String get archiveScreen => 'Archivio';

  @override
  String get passphrasesDoNotMatch => 'Le passphrases non coincidono';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get exportDocxToKdrive => 'Esporta .docx su kDrive';

  @override
  String get create => 'Crea';

  @override
  String get createNewFolder => 'Crea nuova cartella';

  @override
  String get settings => 'Impostazioni';

  @override
  String get generalTitle => 'Generale';

  @override
  String get generalTitleSubtitle => 'Lingua, date e cestino';

  @override
  String get syncTitleSubtitle => 'Archiviazione remota e registro';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get appearanceTitleSubtitle => 'Tema e trasparenza del widget';

  @override
  String get editorTitle => 'Editor e note';

  @override
  String get editorTitleSubtitle => 'Editor, immagini e pulizia';

  @override
  String get dateFormat => 'Formato data';

  @override
  String get dateFormatSubtitle =>
      'Si applica alle schede delle note, all’editor e allo stato della sincronizzazione.';

  @override
  String get timeFormat => 'Formato ora';

  @override
  String get timeFormatSubtitle =>
      'Si applica alle schede delle note, all’editor e allo stato della sincronizzazione.';

  @override
  String get formatAutomatic => 'Automatico';

  @override
  String get dateDayMonthYear => 'GG/MM/AAAA';

  @override
  String get dateMonthDayYear => 'MM/GG/AAAA';

  @override
  String get dateYearMonthDay => 'AAAA-MM-GG';

  @override
  String get time24h => '24 ore';

  @override
  String get time12h => '12 ore';

  @override
  String get disableSync => 'Disattiva sincronizzazione';

  @override
  String get kdriveDrive => 'Drive kDrive';

  @override
  String get delete => 'Elimina';

  @override
  String get deletePermanently => 'Elimina definitivamente';

  @override
  String get deleteNote => 'Elimina nota';

  @override
  String get cannotBeUndone => 'Questa azione non può essere annullata.';

  @override
  String get encryptNotes => 'Cifra le note';

  @override
  String get send => 'Invia';

  @override
  String get sendFeedback => 'Invia feedback';

  @override
  String get chooseKdriveDrive => 'Scegli drive kDrive';

  @override
  String get noteWillBeMovedToTrash =>
      'Questa nota verrà spostata nel cestino. Continuare?';

  @override
  String get makeCopy => 'Crea copia';

  @override
  String get makeCopy2 => 'Crea copia';

  @override
  String get recordAudioNote => 'Registra nota audio';

  @override
  String get ignore => 'Ignora';

  @override
  String get enterFolderName => 'Inserisci un nome per la cartella';

  @override
  String get enterPassphrase => 'Inserisci una passphrase';

  @override
  String get clearCheckboxes => 'Cancella caselle';

  @override
  String get trash => 'Cestino';

  @override
  String get findInNote => 'Trova nella nota';

  @override
  String get noteArchived => 'Nota archiviata';

  @override
  String get noteEncryptedInCloud => 'Nota cifrata nel cloud';

  @override
  String get noteRestored => 'Nota ripristinata';

  @override
  String get notes => 'Note';

  @override
  String get couldNotDecrypt => 'Impossibile decifrare';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Open source';

  @override
  String get tags => 'Tag';

  @override
  String get addTag => 'Aggiungi tag';

  @override
  String get createTag => 'Crea';

  @override
  String get searchTags => 'Cerca tag…';

  @override
  String get newTag => 'Nuovo tag';

  @override
  String get editTag => 'Modifica tag';

  @override
  String get tagName => 'Nome';

  @override
  String get tagNameHint => 'Nome del tag';

  @override
  String get tagColor => 'Colore';

  @override
  String get noColor => 'Senza colore';

  @override
  String get noTags => 'Ancora nessun tag.';

  @override
  String get allNotes => 'Tutte le note';

  @override
  String get filterByTag => 'Filtra per etichetta';

  @override
  String noNotesWithTag(String name) {
    return 'Nessuna nota con l\'etichetta $name.';
  }

  @override
  String get showTags => 'Mostra etichette';

  @override
  String get hideTags => 'Nascondi etichette';

  @override
  String get deleteTag => 'Elimina tag';

  @override
  String get tagExists => 'Questo tag esiste già.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note',
      one: '1 nota',
      zero: 'Nessuna nota',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Questo tag verrà rimosso da $count note.',
      one: 'Questo tag verrà rimosso da 1 nota.',
      zero: 'Questo tag non è su nessuna nota.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Licenze';

  @override
  String get licensesPageTitle => 'Licenze open source';

  @override
  String get searchLicenses => 'Cerca licenze…';

  @override
  String get noLicensesFound => 'Nessuna licenza trovata.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count librerie',
      one: '1 libreria',
      zero: 'Nessuna libreria',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licenze',
      one: '1 licenza',
      zero: 'Nessuna licenza',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Passphrase di cifratura';

  @override
  String get folderCreatedSuccessfully => 'Cartella creata con successo';

  @override
  String get removeFromArchive => 'Rimuovi dall\'archivio';

  @override
  String get sync => 'Sincronizza';

  @override
  String get syncTitle => 'Sincronizzazione';

  @override
  String syncCompletedWithCount(int count) {
    return 'Sincronizzazione completata: $count nota/note sincronizzate.';
  }

  @override
  String get syncUpToDate => 'Tutto aggiornato.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Sincronizzazione completata: $count nota/note eliminate.';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Sincronizzazione completata: $synced sincronizzate, $deleted eliminate.';
  }

  @override
  String get theme => 'Tema';

  @override
  String get takePhoto => 'Scatta foto';

  @override
  String get infomaniakToken => 'Token Infomaniak';

  @override
  String get version => 'Versione';

  @override
  String get lastEdited => 'Ultima modifica';

  @override
  String get undo => 'Annulla';

  @override
  String get pasteTokenHere => 'Incolla il token qui';

  @override
  String get confirmPassphrase => 'Conferma passphrase';

  @override
  String get listItem => 'Elemento elenco';

  @override
  String get findText => 'Trova testo';

  @override
  String get newFolderName => 'Nome nuova cartella';

  @override
  String get folderName => 'Nome cartella';

  @override
  String get note => 'Nota';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Titolo';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'Questa nota è cifrata nel cloud. Inserisci la passphrase usata.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'La configurazione condivisa delle etichette è cifrata nel cloud. Inserisci la passphrase usata.';

  @override
  String get tagConfigEncryptedInCloud => 'Configurazione cifrata nel cloud';

  @override
  String get afterTwoAttempts =>
      'Dopo due tentativi la nota non è stata decifrata. Eliminare la nota remota?';

  @override
  String get drive => 'Drive';

  @override
  String get destinationFolder => 'Cartella di destinazione';

  @override
  String get encryption => 'Cifratura';

  @override
  String get active => 'Attiva';

  @override
  String get inactive => 'Inattiva';

  @override
  String get lastSync => 'Ultima sincronizzazione';

  @override
  String get configureRemoteStorage =>
      'Configura un archivio remoto per sincronizzare le note.';

  @override
  String get generateTokenAtManager =>
      'Genera un token su manager.infomaniak.com';

  @override
  String get noKdriveInAccount =>
      'Nessun drive kDrive in questo account. Attiva kDrive su manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Cifra le note lato client prima dell\'invio al cloud';

  @override
  String get stepsToConfigure => 'Passi per la configurazione:';

  @override
  String get step1EnterToken => '1. Inserisci il token Infomaniak';

  @override
  String get step2SelectDrive => '2. Seleziona il drive kDrive';

  @override
  String get step3SelectFolder => '3. Seleziona la cartella di destinazione';

  @override
  String get step4ClickSync =>
      '4. Clicca su \"Sincronizza ora\" per salvare la configurazione e sincronizzare le note';

  @override
  String get generateTokenWithScopes =>
      'Genera un token su manager.infomaniak.com con gli scope seguenti:';

  @override
  String get definePassphrase =>
      'Imposta una passphrase per cifrare le note. Senza di essa i dati non sono recuperabili.';

  @override
  String get emptyFolder => 'Cartella vuota';

  @override
  String get trashIsEmpty => 'Il cestino è vuoto.';

  @override
  String get language => 'LINGUA';

  @override
  String get reportProblem => 'SEGNALARE';

  @override
  String get about => 'INFO';

  @override
  String get noArchivedNotes => 'Nessuna nota archiviata.';

  @override
  String get noteRemovedFromArchive => 'Nota rimossa dall\'archivio';

  @override
  String get noActiveNotes => 'Nessuna nota attiva';

  @override
  String get onboardingWelcomeTitle => 'Benvenuto in kMemo';

  @override
  String get onboardingWelcomeBody =>
      'Le note restano su questo dispositivo. La sincronizzazione con kDrive o WebDAV è opzionale, ma senza backup né sincronizzazione, disinstallare l\'app le elimina.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'Le note restano su questo dispositivo. La sincronizzazione con kDrive o WebDAV è opzionale e, su Linux, disinstallare l\'app non le elimina.';

  @override
  String get onboardingCreateTitle => 'Creare e condividere note';

  @override
  String get onboardingCreateBody =>
      'Scrivi testo ed elenchi di attività e aggiungi immagini. Tutto viene salvato automaticamente.';

  @override
  String get onboardingShareBody =>
      'Condividi note e immagini con altre applicazioni e condividi testi e immagini con kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'Su Linux, Invia copia il testo della nota negli appunti. Ricevere contenuti condivisi e usare il widget sono disponibili solo su Android.';

  @override
  String get onboardingOrganizeTitle => 'Organizzare e personalizzare';

  @override
  String get onboardingOrganizeBody =>
      'Filtra le note per etichetta e scegli un colore o un\'immagine di sfondo per ciascuna.';

  @override
  String get onboardingWidgetTitle => 'Note nella schermata principale';

  @override
  String get onboardingWidgetBody =>
      'Su Android, aggiungi il widget kMemo alla schermata principale. Così apri una nota o ne crei una nuova con un tocco.';

  @override
  String get onboardingProtectTitle => 'Proteggere le note';

  @override
  String get onboardingProtectBody =>
      'Con la sincronizzazione attiva, le modifiche vengono inviate automaticamente. Per sincronizzare tutto subito, tocca l\'icona della nuvola o trascina la lista verso il basso. Puoi anche attivare “Sincronizza all\'apertura”.';

  @override
  String get onboardingBackupBody =>
      'Puoi attivare la crittografia end-to-end con una passphrase: le note sono protette prima di lasciare il dispositivo. Per un backup completo, esporta un file .kmbak con note, etichette e immagini, protetto con una passphrase se vuoi.';

  @override
  String get onboardingFeedbackTitle => 'Dicci cosa ne pensi';

  @override
  String get onboardingFeedbackBody =>
      'Hai un\'idea, hai trovato un problema o vuoi lasciare un commento? Vai su Impostazioni → Invia feedback per farcelo sapere. I tuoi suggerimenti aiutano a migliorare kMemo.';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingContinue => 'Continua';

  @override
  String get onboardingStart => 'Inizia a scrivere';

  @override
  String get onboardingClose => 'Chiudi';

  @override
  String get onboardingBack => 'Indietro';

  @override
  String get howItWorks => 'Come funziona kMemo';

  @override
  String get howItWorksSubtitle => 'Rivedi le funzioni principali';

  @override
  String get emptyHomeTitle => 'Ancora nessuna nota';

  @override
  String get emptyHomeBody => 'Tocca Nuova nota per scrivere la prima.';

  @override
  String get newNote => 'Nuova nota';

  @override
  String get voiceRecording => 'Registrazione vocale';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle => 'Sincronizza le tue note con kDrive o WebDAV';

  @override
  String get syncAutomaticHint =>
      'Le note vengono inviate automaticamente dopo ogni modifica. Le modifiche fatte su altri dispositivi non vengono scaricate automaticamente: trascina l\'elenco delle note verso il basso o usa il pulsante di sincronizzazione nella schermata principale per riceverle.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubtitle =>
      'Salva tutte le note in un file, o ripristina una copia';

  @override
  String get backupIntro =>
      'Una copia locale delle note in un solo file. Non è una sincronizzazione.';

  @override
  String get backupExport => 'Esporta una copia';

  @override
  String get backupExportSubtitle => 'Scegli cosa includere e dove salvarla';

  @override
  String get backupImport => 'Importa una copia';

  @override
  String get backupImportSubtitle => 'Ripristina da un file .kmbak';

  @override
  String get backupIncludeImages => 'Includi le immagini';

  @override
  String get backupProtect => 'Proteggi con una passphrase';

  @override
  String get backupPassphrase => 'Passphrase';

  @override
  String get backupPassphraseConfirm => 'Ripeti la passphrase';

  @override
  String get backupPassphraseEmpty => 'La passphrase non può essere vuota.';

  @override
  String get backupPassphraseMismatch => 'Le passphrase non coincidono.';

  @override
  String get backupPassphraseRequired =>
      'Questa copia è cifrata. Inserisci la sua passphrase.';

  @override
  String get backupWrongPassphrase =>
      'La passphrase è errata o il file è danneggiato.';

  @override
  String get backupInvalidFile => 'Questo file non è un backup di kMemo.';

  @override
  String get backupNewerVersion =>
      'Questa copia è stata creata da una versione più recente di kMemo.';

  @override
  String get backupTooLarge => 'Il file è troppo grande per essere aperto.';

  @override
  String get backupEmpty => 'La copia non contiene note.';

  @override
  String get backupExportDone => 'Copia creata.';

  @override
  String get backupExportFailed => 'Impossibile creare la copia.';

  @override
  String get backupImportTitle => 'Importare la copia?';

  @override
  String get backupImportMerge => 'Aggiungi alle note attuali';

  @override
  String get backupImportMergeHint =>
      'Le note attuali restano. Una nota ripetuta viene aggiunta come copia.';

  @override
  String get backupImportReplace => 'Sostituisci le note di questo dispositivo';

  @override
  String get backupImportReplaceHint =>
      'Le note di questo dispositivo vengono eliminate e sostituite dalla copia.';

  @override
  String get backupImportReplaceConfirm => 'Sostituire tutte le note?';

  @override
  String get backupImportReplaceConfirmBody =>
      'Le note di questo dispositivo vengono eliminate. Archivio, cestino ed etichette della copia diventano quelli di questa installazione.';

  @override
  String get backupImportSyncWarning =>
      'Le note importate verranno caricate alla prossima sincronizzazione.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note',
      one: '1 nota',
      zero: 'Nessuna nota',
    );
    return '$_temp0';
  }

  @override
  String backupCountImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini',
      one: '1 immagine',
      zero: 'Nessuna immagine',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Importazione completata';

  @override
  String get backupImportFailed => 'Impossibile importare la copia.';

  @override
  String get backupNotesLabel => 'Note';

  @override
  String get backupCopiesLabel => 'Copie';

  @override
  String get backupImagesLabel => 'Immagini';

  @override
  String get backupShareTitle => 'Copia kMemo';

  @override
  String get backupExportProgress => 'Creazione della copia…';

  @override
  String get backupImportProgress => 'Importazione della copia…';

  @override
  String remoteOverwritePending(int count) {
    return '$count nota/e nella cartella di destinazione non è mai stata letta da questo dispositivo.';
  }

  @override
  String get remoteOverwriteTitle =>
      'Sostituire le note nella cartella di destinazione?';

  @override
  String remoteOverwriteBody(int count) {
    return 'Questo dispositivo non ha mai letto $count nota/e nella cartella di destinazione. Sostituirle carica la versione di questo dispositivo sopra quelle copie; su kDrive le precedenti restano nella cronologia del file. Se le copie remote sono cifrate, kMemo chiede prima la passphrase e continua a caricare cifrato.';
  }

  @override
  String get remoteOverwriteConfirm => 'Sostituisci';

  @override
  String get syncPhaseReading => 'Lettura delle note';

  @override
  String get syncPhasePublishingDeletions => 'Pubblicazione delle eliminazioni';

  @override
  String get syncPhaseUploading => 'Invio delle note';

  @override
  String get syncPhaseReceivingImages => 'Ricezione delle immagini';

  @override
  String get syncPhaseSendingImages => 'Invio delle immagini';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Alcune note non sono state decifrate ($count). Controlla la passphrase nelle impostazioni di sincronizzazione.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return '$count nota/e creata/e da una versione più recente di kMemo. Aggiorna l\'app per sincronizzarle.';
  }

  @override
  String get secretStoreUnavailable =>
      'Impossibile salvare la password nel portachiavi di sistema. Sblocca gnome-keyring o KWallet e riprova.';

  @override
  String get syncBlockedNoPassphrase =>
      'La sincronizzazione è bloccata: la cifratura è attiva ma manca la passphrase. Le nuove note restano solo su questo dispositivo.';

  @override
  String get syncLog => 'Registro di sincronizzazione';

  @override
  String get syncLogSubtitle =>
      'Copia il registro della sincronizzazione, senza il contenuto delle note.';

  @override
  String get syncLogEmpty => 'Il registro è vuoto. Sincronizza prima.';

  @override
  String get reportBugSubtitle =>
      'Segnala un bug, suggerisci una funzionalità o lascia un commento';

  @override
  String get sharedNote => 'Nota condivisa';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get colorsTab => 'Colori';

  @override
  String get imagesTab => 'Immagini';

  @override
  String get noteSentToTrash => 'Nota spostata nel cestino';

  @override
  String get trashRetention => 'Eliminazione automatica';

  @override
  String get trashRetentionSubtitle =>
      'Le note nel cestino vengono eliminate definitivamente dopo il tempo scelto.';

  @override
  String get trashRetentionNever => 'Mai';

  @override
  String get trashRetentionWeek => '7 giorni';

  @override
  String get trashRetentionMonth => '30 giorni';

  @override
  String get trashRetentionQuarter => '90 giorni';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Nota spostata nel cestino. Viene eliminata tra $days giorni.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count note spostate nel cestino. Vengono eliminate tra $days giorni.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'Le note nel cestino vengono eliminate automaticamente dopo $days giorni.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count note archiviate';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count note spostate nel cestino';
  }

  @override
  String get lastSyncJustNow => 'Poco fa';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return '$minutes min fa';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return '$hours h fa';
  }

  @override
  String get lastSyncNever => 'Mai';

  @override
  String syncErrorWithDetail(String error) {
    return 'Errore di sincronizzazione: $error';
  }

  @override
  String configSaveError(String error) {
    return 'Errore nel salvataggio della configurazione: $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Sincronizzazione completata, ma $count file non è stato possibile decifrare. Verifica che la passphrase sia corretta.';
  }

  @override
  String get activeSyncTitle => 'Sincronizzazione attiva';

  @override
  String get inactiveSyncTitle => 'Sincronizzazione disattivata';

  @override
  String get configureRemoteSection => 'CONFIGURA L’ARCHIVIAZIONE REMOTA';

  @override
  String get selectDrive => 'Seleziona un drive';

  @override
  String get syncingNow => 'Sincronizzazione...';

  @override
  String get syncNowButton => 'Sincronizza ora';

  @override
  String selectedFolder(String name) {
    return 'Cartella selezionata: $name';
  }

  @override
  String get selectFolderToStoreNotes =>
      'Seleziona una cartella per salvare le note';

  @override
  String get folderWord => 'Cartella';

  @override
  String get itemWord => 'Elemento';

  @override
  String folderIdLabel(String id) {
    return 'Cartella (ID: $id)';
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
    return 'Impossibile creare una cartella all’interno di un file (tipo: $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Errore nell’elenco della cartella: $error';
  }

  @override
  String createInFolder(String name) {
    return 'Crea dentro: $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Errore nella creazione della cartella in \"$folder\": $error';
  }

  @override
  String get scopeDrive => 'Prodotti kDrive';

  @override
  String get scopeUserInfo => 'Informazioni del profilo';

  @override
  String get scopeAccounts => 'Elenca gli account';

  @override
  String get noValidAccount =>
      'Nessun account Infomaniak valido trovato per questo token.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Errore nella ricerca di account/drive: $error';
  }

  @override
  String get privateFolderEmpty => 'La cartella Private è vuota.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Errore nell’elenco della cartella Private: $error';
  }

  @override
  String get restore => 'Ripristina';

  @override
  String updatedOn(String date) {
    return 'Aggiornato: $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count note rimosse dall’archivio';
  }

  @override
  String notesRestoredCount(String count) {
    return '$count note ripristinate';
  }

  @override
  String searchCounter(String current, String total) {
    return '$current di $total';
  }

  @override
  String decryptionFailuresCount(String count) {
    return '$count file non è stato possibile decifrare. Verifica la passphrase.';
  }

  @override
  String get widgetUntitled => 'Senza titolo';

  @override
  String get widgetEmptyNote => 'Nota vuota';

  @override
  String get widgetMore => 'Vedi altro';

  @override
  String get emptyNoteRejected => 'Nota vuota rifiutata';

  @override
  String get languageSetting => 'Lingua';

  @override
  String get system => 'Sistema';

  @override
  String get editor => 'EDITOR';

  @override
  String get autoWrapLines => 'A capo automatico';

  @override
  String get autoWrapLinesSubtitle =>
      'Disattivata, ogni riga resta su una sola e scorre in orizzontale.';

  @override
  String get strikethroughChecked => 'Barrare gli elementi spuntati';

  @override
  String get strikethroughCheckedSubtitle =>
      'Si applica agli elementi segnati come completati.';

  @override
  String get previewLink => 'Anteprima';

  @override
  String get linkCopied => 'Link copiato';

  @override
  String get linkPreviewRemoved => 'Anteprima rimossa';

  @override
  String get openLink => 'Apri URL';

  @override
  String get copyLink => 'Copia URL';

  @override
  String get removePreview => 'Rimuovi';

  @override
  String get openLinkShort => 'Apri';

  @override
  String get editLink => 'Modifica';

  @override
  String get exportedToKdrive => 'Esportato su kDrive';

  @override
  String get exportDocxToKdriveFailed =>
      'Errore durante l\'esportazione su kDrive';

  @override
  String get exportDocxToCloud => 'Esporta .docx sul cloud';

  @override
  String get exportDocxToWebdav => 'Esporta .docx su WebDAV';

  @override
  String get exportedToCloud => 'Esportato sul cloud';

  @override
  String get exportedToWebdav => 'Esportato su WebDAV';

  @override
  String get exportDocxToCloudFailed =>
      'Errore durante l\'esportazione sul cloud';

  @override
  String get exportDocxToWebdavFailed =>
      'Errore durante l\'esportazione su WebDAV';

  @override
  String get cloudNotConfigured => 'Nessun archivio remoto configurato';

  @override
  String get docxNotEncrypted => 'Il file .docx non è cifrato.';

  @override
  String get checkForUpdates => 'Verifica aggiornamenti';

  @override
  String currentVersion(String version) {
    return 'Versione attuale: $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'Stai usando la versione più recente ($version).';
  }

  @override
  String get newVersionAvailable => 'Nuova versione disponibile';

  @override
  String newVersionMessage(String version, String current) {
    return 'La versione $version è disponibile. Stai usando $current.';
  }

  @override
  String get downloadUpdate => 'Scarica';

  @override
  String get viewReleasePage => 'Vedi pagina release';

  @override
  String get later => 'Più tardi';

  @override
  String get updateCheckFailed => 'Impossibile verificare gli aggiornamenti';

  @override
  String get releaseNotes => 'Note di rilascio';

  @override
  String get showLinkPreviews => 'Mostra anteprime dei link';

  @override
  String get showLinkPreviewsSubtitle =>
      'Le schede vengono scaricate solo quando chiedi l\'anteprima di un link.';

  @override
  String get enableEncryptionTitle => 'Attiva crittografia';

  @override
  String get enableEncryptionMessage =>
      'Le note locali verranno crittografate con la nuova passphrase e ricaricate, sostituendo le copie remote. Le note remote verranno scaricate e decrittografate.';

  @override
  String get disableEncryptionTitle => 'Disattiva crittografia';

  @override
  String get disableEncryptionMessage =>
      'Le note locali verranno ricaricate SENZA crittografia, sostituendo le copie remote crittografate. Le note remote verranno scaricate e salvate localmente.';

  @override
  String get searchNotes => 'Cerca note…';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get sortBy => 'Ordina per';

  @override
  String get sortAndFilter => 'Ordina e filtra';

  @override
  String get sortByUpdated => 'Ultima modifica';

  @override
  String get sortByCreated => 'Data di creazione';

  @override
  String get sortByCustom => 'Ordine personalizzato';

  @override
  String get ascending => 'Crescente';

  @override
  String get descending => 'Decrescente';

  @override
  String get pin => 'Fissa';

  @override
  String get unpin => 'Rimuovi fissaggio';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency =>
      'Trasparenza dello sfondo del widget';

  @override
  String get widgetCardTransparency => 'Trasparenza delle schede';

  @override
  String transparencyPercent(int value) {
    return '$value%';
  }

  @override
  String get maintenanceSection => 'MANUTENZIONE';

  @override
  String get clearOldVersions => 'Elimina versioni precedenti';

  @override
  String get clearOldVersionsSubtitle =>
      'Elimina la cronologia delle versioni salvata su kDrive. La versione attuale di ogni nota viene mantenuta.';

  @override
  String get clearOldVersionsTitle => 'Eliminare le versioni precedenti?';

  @override
  String get clearOldVersionsMessage =>
      'Ogni modifica conserva il contenuto precedente come versione su kDrive. Le versioni precedenti mantengono il contenuto con cui sono state scritte, incluso il testo in chiaro salvato prima di attivare la crittografia. Questa operazione rimuove la cronologia di tutte le note nella cartella selezionata e mantiene solo la versione attuale. Non può essere annullata in kMemo né nell\'app web di kDrive.';

  @override
  String get clearingVersions => 'Eliminazione delle versioni precedenti…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Versioni precedenti rimosse da $count nota/e.';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'Impossibile eliminare le versioni: $error';
  }

  @override
  String get webdavServerUrl => 'URL del server';

  @override
  String get webdavUsername => 'Nome utente';

  @override
  String get webdavPassword => 'Password';

  @override
  String get webdavPasswordKeepHint =>
      'Lascia vuoto per mantenere la password salvata';

  @override
  String get webdavFolderLabel => 'Cartella di destinazione';

  @override
  String get webdavFolderHint =>
      'Percorso nel server, scelto da te. Esempio: kmemo/notes.';

  @override
  String get webdavTestConnection => 'Verifica connessione';

  @override
  String get webdavConnectionOk => 'Connessione riuscita';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'Il server non ha risposto entro $seconds secondi. Controlla l\'indirizzo, la porta e che il servizio sia raggiungibile.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'Impossibile connettersi: $error';
  }

  @override
  String get webdavConfigurationSaved => 'Configurazione salvata';

  @override
  String get webdavRemoveConfiguration => 'Rimuovi configurazione';

  @override
  String get webdavMissingFields =>
      'Compila URL, utente, parola d\'ordine e cartella di destinazione.';

  @override
  String get save => 'Salva';

  @override
  String get dangerZone => 'ZONA PERICOLOSA';

  @override
  String get deleteAllNotes => 'Elimina tutte le note';

  @override
  String get deleteAllNotesSubtitle =>
      'Rimuove definitivamente tutte le note da questo dispositivo. Sul server non viene eliminato nulla.';

  @override
  String get deleteAllNotesConfirmTitle => 'Eliminare tutte le note?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Tutte le note di questo dispositivo vengono rimosse, comprese quelle archiviate e quelle nel cestino. Non viene inviato nulla al server: le note già sincronizzate restano lì e tornano alla prossima sincronizzazione. Non può essere annullata.';

  @override
  String get deleteAllNotesConfirmAction => 'Elimina tutto';

  @override
  String get allNotesDeleted => 'Tutte le note sono state eliminate.';

  @override
  String get deleteAllData => 'Elimina tutti i dati dell\'app';

  @override
  String get deleteAllDataSubtitle =>
      'Rimuove le note, le impostazioni, la configurazione della sincronizzazione e le cache da questo dispositivo.';

  @override
  String get deleteAllDataConfirmTitle => 'Eliminare tutti i dati dell\'app?';

  @override
  String get deleteAllDataConfirmBody =>
      'Rimuove tutte le note, le impostazioni dell\'app, la configurazione della sincronizzazione (token e passphrase) e le cache locali da questo dispositivo. Le note già sincronizzate restano sul server. Non può essere annullata.';

  @override
  String get deleteAllDataConfirmAction => 'Elimina tutto';

  @override
  String get allDataDeleted => 'Dati dell\'app eliminati.';

  @override
  String get showLastSyncHint =>
      'Mostra l\'ultima sincronizzazione trascinando';

  @override
  String get showLastSyncHintSubtitle =>
      'Compare mentre trascini la lista e scompare quando la rilasci.';

  @override
  String get syncOnOpen => 'Sincronizza all\'apertura';

  @override
  String get syncOnOpenSubtitle =>
      'Sincronizza all\'avvio o al ritorno in primo piano. Non chiede la passphrase.';

  @override
  String get images => 'IMMAGINI';

  @override
  String get imageMaxSize => 'Dimensione massima delle immagini';

  @override
  String get imageMaxSizeSubtitle =>
      'Le immagini più grandi vengono ridimensionate prima di essere allegate.';

  @override
  String get imageResizeMode => 'Ridurre le immagini grandi';

  @override
  String get imageResizeModeSubtitle =>
      'Ridimensiona le immagini grandi prima di aggiungerle alle note, per ridurre la dimensione dei file salvati.';

  @override
  String get imageResizeAsk => 'Chiedi';

  @override
  String get imageResizeAlways => 'Riduci';

  @override
  String get imageResizeNever => 'Mai';

  @override
  String get imageOrphanRetention => 'Elimina le immagini non usate';

  @override
  String get imageOrphanRetentionSubtitle =>
      'Le immagini che nessuna nota usa vengono eliminate dal server dopo questo tempo, al termine di una sincronizzazione completa.';

  @override
  String get imageOrphanRetentionNever => 'Mai';

  @override
  String get imageOrphanRetentionDay => '24 ore';

  @override
  String get imageOrphanRetentionWeek => '7 giorni';

  @override
  String get imageOrphanRetentionMonth => '30 giorni';

  @override
  String get imageCleanupNow => 'Elimina subito le immagini non usate';

  @override
  String get imageCleanupNowSubtitle =>
      'Elimina subito le immagini che nessuna nota usa, senza attendere il tempo.';

  @override
  String get imageCleanupConfirmTitle => 'Eliminare le immagini non usate?';

  @override
  String get imageCleanupConfirmBody =>
      'Le immagini che nessuna nota usa vengono rimosse dal server e dal dispositivo. L\'operazione non può essere annullata.';

  @override
  String imageCleanupDone(int count) {
    return 'Immagini eliminate: $count.';
  }

  @override
  String get imageCleanupNothing => 'Non c\'è nulla da eliminare.';

  @override
  String get imageCleanupBlocked =>
      'Alcune note non sono state lette da questo dispositivo. Risolvi la sincronizzazione prima di eliminare le immagini.';

  @override
  String get resizeImageTitle => 'Immagine grande';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'Stai per allegare un\'immagine grande (${width}x$height pixel). Vuoi ridurla a $max pixel prima di allegarla?';
  }

  @override
  String get resizeImagesTitle => 'Immagini grandi';

  @override
  String resizeImagesBody(String count, String max) {
    return 'Stai per allegare $count immagini grandi. Vuoi ridurle tutte a $max pixel prima di allegarle?';
  }

  @override
  String imagesAttachFailed(String count) {
    return 'Impossibile allegare $count immagini.';
  }

  @override
  String get resizeImageConfirm => 'Riduci';

  @override
  String get resizeImageKeep => 'Mantieni originale';

  @override
  String get imageAttachFailed => 'Impossibile allegare l\'immagine.';

  @override
  String get imageUnsupported => 'Formato immagine non supportato.';

  @override
  String get imageTooLarge => 'L\'immagine è troppo grande.';
}
