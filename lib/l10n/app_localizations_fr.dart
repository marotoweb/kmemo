// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get discoveringDrives => 'Découverte des drives...';

  @override
  String get discoveringFolders => 'Découverte des dossiers...';

  @override
  String get add => 'Ajouter';

  @override
  String get addLink => 'Ajouter un lien';

  @override
  String get addImageFromGallery => 'Ajouter des images depuis la galerie';

  @override
  String get addLinkLower => 'Ajouter un lien';

  @override
  String get toggleCheckboxes => 'Basculer les cases à cocher';

  @override
  String get remoteStorage => 'Stockage distant';

  @override
  String get archive => 'Archiver';

  @override
  String get archiveScreen => 'Archives';

  @override
  String get passphrasesDoNotMatch => 'Les passphrases ne correspondent pas';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get exportDocxToKdrive => 'Exporter le .docx vers kDrive';

  @override
  String get create => 'Créer';

  @override
  String get createNewFolder => 'Créer un nouveau dossier';

  @override
  String get settings => 'Paramètres';

  @override
  String get generalTitle => 'Général';

  @override
  String get generalTitleSubtitle => 'Langue, dates et corbeille';

  @override
  String get syncTitleSubtitle => 'Stockage distant et journal';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceTitleSubtitle => 'Thème et transparence du widget';

  @override
  String get editorTitle => 'Éditeur et notes';

  @override
  String get editorTitleSubtitle => 'Éditeur, images et nettoyage';

  @override
  String get dateFormat => 'Format de date';

  @override
  String get dateFormatSubtitle =>
      'S\'applique aux cartes des notes, à l\'éditeur et à l\'état de la synchronisation.';

  @override
  String get timeFormat => 'Format de l\'heure';

  @override
  String get timeFormatSubtitle =>
      'S\'applique aux cartes des notes, à l\'éditeur et à l\'état de la synchronisation.';

  @override
  String get formatAutomatic => 'Automatique';

  @override
  String get dateDayMonthYear => 'JJ/MM/AAAA';

  @override
  String get dateMonthDayYear => 'MM/JJ/AAAA';

  @override
  String get dateYearMonthDay => 'AAAA-MM-JJ';

  @override
  String get time24h => '24 heures';

  @override
  String get time12h => '12 heures';

  @override
  String get disableSync => 'Désactiver la synchronisation';

  @override
  String get kdriveDrive => 'Drive kDrive';

  @override
  String get delete => 'Supprimer';

  @override
  String get deletePermanently => 'Supprimer définitivement';

  @override
  String get deleteNote => 'Supprimer la note';

  @override
  String get cannotBeUndone => 'Cette action est irréversible.';

  @override
  String get encryptNotes => 'Chiffrer les notes';

  @override
  String get send => 'Envoyer';

  @override
  String get sendFeedback => 'Envoyer un feedback';

  @override
  String get chooseKdriveDrive => 'Choisir un drive kDrive';

  @override
  String get noteWillBeMovedToTrash =>
      'Cette note sera déplacée dans la corbeille. Continuer ?';

  @override
  String get makeCopy => 'Faire une copie';

  @override
  String get makeCopy2 => 'Faire une copie';

  @override
  String get recordAudioNote => 'Enregistrer une note audio';

  @override
  String get ignore => 'Ignorer';

  @override
  String get enterFolderName => 'Entrez un nom de dossier';

  @override
  String get enterPassphrase => 'Entrez une passphrase';

  @override
  String get clearCheckboxes => 'Effacer les cases à cocher';

  @override
  String get trash => 'Corbeille';

  @override
  String get findInNote => 'Rechercher dans la note';

  @override
  String get noteArchived => 'Note archivée';

  @override
  String get noteEncryptedInCloud => 'Note chiffrée dans le cloud';

  @override
  String get noteRestored => 'Note restaurée';

  @override
  String get notes => 'Notes';

  @override
  String get couldNotDecrypt => 'Impossible de déchiffrer';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Open source';

  @override
  String get tags => 'Étiquettes';

  @override
  String get addTag => 'Ajouter une étiquette';

  @override
  String get createTag => 'Créer';

  @override
  String get searchTags => 'Rechercher des étiquettes…';

  @override
  String get newTag => 'Nouvelle étiquette';

  @override
  String get editTag => 'Modifier l’étiquette';

  @override
  String get tagName => 'Nom';

  @override
  String get tagNameHint => 'Nom de l’étiquette';

  @override
  String get tagColor => 'Couleur';

  @override
  String get noColor => 'Sans couleur';

  @override
  String get noTags => 'Aucune étiquette pour l’instant.';

  @override
  String get allNotes => 'Toutes les notes';

  @override
  String get filterByTag => 'Filtrer par étiquette';

  @override
  String noNotesWithTag(String name) {
    return 'Aucune note avec l\'étiquette $name.';
  }

  @override
  String get showTags => 'Afficher les étiquettes';

  @override
  String get hideTags => 'Masquer les étiquettes';

  @override
  String get deleteTag => 'Supprimer l’étiquette';

  @override
  String get tagExists => 'Cette étiquette existe déjà.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'Aucune note',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cette étiquette sera retirée de $count notes.',
      one: 'Cette étiquette sera retirée de 1 note.',
      zero: 'Cette étiquette n’est sur aucune note.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Licences';

  @override
  String get licensesPageTitle => 'Licences open source';

  @override
  String get searchLicenses => 'Rechercher des licences…';

  @override
  String get noLicensesFound => 'Aucune licence trouvée.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bibliothèques',
      one: '1 bibliothèque',
      zero: 'Aucune bibliothèque',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licences',
      one: '1 licence',
      zero: 'Aucune licence',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Passphrase de chiffrement';

  @override
  String get folderCreatedSuccessfully => 'Dossier créé avec succès';

  @override
  String get removeFromArchive => 'Retirer des archives';

  @override
  String get sync => 'Synchroniser';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String syncCompletedWithCount(int count) {
    return 'Synchronisation terminée : $count note(s) synchronisée(s).';
  }

  @override
  String get syncUpToDate => 'Tout est à jour.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Synchronisation terminée : $count note(s) supprimée(s).';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Synchronisation terminée : $synced synchronisée(s), $deleted supprimée(s).';
  }

  @override
  String get theme => 'Thème';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get infomaniakToken => 'Token Infomaniak';

  @override
  String get version => 'Version';

  @override
  String get lastEdited => 'Dernière modification';

  @override
  String get undo => 'Annuler';

  @override
  String get pasteTokenHere => 'Collez le token ici';

  @override
  String get confirmPassphrase => 'Confirmer la passphrase';

  @override
  String get listItem => 'Élément de liste';

  @override
  String get findText => 'Rechercher du texte';

  @override
  String get newFolderName => 'Nom du nouveau dossier';

  @override
  String get folderName => 'Nom du dossier';

  @override
  String get note => 'Note';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Titre';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'Cette note est chiffrée dans le cloud. Entrez la passphrase utilisée.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'La configuration partagée des étiquettes est chiffrée dans le cloud. Entrez la passphrase utilisée.';

  @override
  String get tagConfigEncryptedInCloud =>
      'Configuration chiffrée dans le cloud';

  @override
  String get afterTwoAttempts =>
      'Après deux tentatives, la note n\'a pas pu être déchiffrée. Supprimer la note distante ?';

  @override
  String get drive => 'Drive';

  @override
  String get destinationFolder => 'Dossier de destination';

  @override
  String get encryption => 'Chiffrement';

  @override
  String get active => 'Actif';

  @override
  String get inactive => 'Inactif';

  @override
  String get lastSync => 'Dernière synchronisation';

  @override
  String get configureRemoteStorage =>
      'Configurez un stockage distant pour synchroniser vos notes.';

  @override
  String get generateTokenAtManager =>
      'Générez un token sur manager.infomaniak.com';

  @override
  String get noKdriveInAccount =>
      'Aucun drive kDrive dans ce compte. Activez kDrive sur manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Chiffrer les notes côté client avant envoi au cloud';

  @override
  String get stepsToConfigure => 'Étapes de configuration :';

  @override
  String get step1EnterToken => '1. Entrez le token Infomaniak';

  @override
  String get step2SelectDrive => '2. Sélectionnez le drive kDrive';

  @override
  String get step3SelectFolder => '3. Sélectionnez le dossier de destination';

  @override
  String get step4ClickSync =>
      '4. Cliquez sur « Synchroniser maintenant » pour enregistrer la configuration et synchroniser les notes';

  @override
  String get generateTokenWithScopes =>
      'Générez un token sur manager.infomaniak.com avec les scopes suivants :';

  @override
  String get definePassphrase =>
      'Définissez une passphrase pour chiffrer vos notes. Sans elle, les données sont irrécupérables.';

  @override
  String get emptyFolder => 'Dossier vide';

  @override
  String get trashIsEmpty => 'La corbeille est vide.';

  @override
  String get language => 'LANGUE';

  @override
  String get reportProblem => 'SIGNALER';

  @override
  String get about => 'À PROPOS';

  @override
  String get noArchivedNotes => 'Aucune note archivée.';

  @override
  String get noteRemovedFromArchive => 'Note retirée de l\'archive';

  @override
  String get noActiveNotes => 'Aucune note active';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue dans kMemo';

  @override
  String get onboardingWelcomeBody =>
      'Tes notes restent sur cet appareil. La synchronisation avec kDrive ou WebDAV est facultative, mais sans sauvegarde ni synchronisation, désinstaller l\'application les supprime.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'Tes notes restent sur cet appareil. La synchronisation avec kDrive ou WebDAV est facultative et, sous Linux, désinstaller l\'application ne les supprime pas.';

  @override
  String get onboardingCreateTitle => 'Créer et partager des notes';

  @override
  String get onboardingCreateBody =>
      'Écris du texte et des listes de tâches et ajoute des images. Tout est enregistré automatiquement.';

  @override
  String get onboardingShareBody =>
      'Partage des notes et des images avec d\'autres applications et partage des textes et des images vers kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'Sous Linux, Envoyer copie le texte de la note dans le presse-papiers. Recevoir du contenu partagé et utiliser le widget ne sont disponibles que sur Android.';

  @override
  String get onboardingOrganizeTitle => 'Organiser et personnaliser';

  @override
  String get onboardingOrganizeBody =>
      'Filtre les notes par étiquette et choisis une couleur ou une image de fond pour chacune.';

  @override
  String get onboardingWidgetTitle => 'Notes sur l\'écran d\'accueil';

  @override
  String get onboardingWidgetBody =>
      'Sur Android, ajoute le widget kMemo à l\'écran d\'accueil. Tu peux alors ouvrir une note ou en créer une nouvelle en un geste.';

  @override
  String get onboardingProtectTitle => 'Protéger tes notes';

  @override
  String get onboardingProtectBody =>
      'Quand la synchronisation est active, les modifications sont envoyées automatiquement. Pour synchroniser immédiatement, touche l\'icône du nuage ou tire la liste vers le bas. Tu peux aussi activer “Synchroniser à l\'ouverture”.';

  @override
  String get onboardingBackupBody =>
      'Tu peux activer le chiffrement de bout en bout avec une phrase secrète : les notes sont protégées avant de quitter l\'appareil. Pour une sauvegarde complète, exporte un fichier .kmbak avec les notes, les étiquettes et les images, protégé avec une phrase secrète si tu veux.';

  @override
  String get onboardingFeedbackTitle => 'Dis-nous ce que tu en penses';

  @override
  String get onboardingFeedbackBody =>
      'Tu as une idée, un problème à signaler ou un commentaire à laisser ? Dans Paramètres → Envoyer un feedback, dis-nous tout. Tes suggestions aident à améliorer kMemo.';

  @override
  String get onboardingSkip => 'Ignorer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingStart => 'Commencer à écrire';

  @override
  String get onboardingClose => 'Fermer';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get howItWorks => 'Comment fonctionne kMemo';

  @override
  String get howItWorksSubtitle => 'Revoir les fonctionnalités principales';

  @override
  String get emptyHomeTitle => 'Aucune note pour l\'instant';

  @override
  String get emptyHomeBody =>
      'Appuie sur Nouvelle note pour écrire la première.';

  @override
  String get newNote => 'Nouvelle note';

  @override
  String get voiceRecording => 'Enregistrement vocal';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle => 'Synchronisez vos notes avec kDrive ou WebDAV';

  @override
  String get syncAutomaticHint =>
      'Les notes sont envoyées automatiquement après chaque modification. Les modifications faites sur d\'autres appareils ne sont pas téléchargées automatiquement : pour les recevoir, tirez la liste des notes vers le bas ou utilisez le bouton de synchronisation de l’écran principal.';

  @override
  String get backupTitle => 'Sauvegarde';

  @override
  String get backupSubtitle =>
      'Enregistrer toutes les notes dans un fichier, ou restaurer une copie';

  @override
  String get backupIntro =>
      'Une copie locale des notes dans un seul fichier. Ce n\'est pas une synchronisation.';

  @override
  String get backupExport => 'Exporter une copie';

  @override
  String get backupExportSubtitle => 'Choisir le contenu et l\'emplacement';

  @override
  String get backupImport => 'Importer une copie';

  @override
  String get backupImportSubtitle => 'Restaurer depuis un fichier .kmbak';

  @override
  String get backupIncludeImages => 'Inclure les images';

  @override
  String get backupProtect => 'Protéger par une phrase secrète';

  @override
  String get backupPassphrase => 'Phrase secrète';

  @override
  String get backupPassphraseConfirm => 'Répéter la phrase secrète';

  @override
  String get backupPassphraseEmpty =>
      'La phrase secrète ne peut pas être vide.';

  @override
  String get backupPassphraseMismatch =>
      'Les phrases secrètes ne correspondent pas.';

  @override
  String get backupPassphraseRequired =>
      'Cette copie est chiffrée. Saisissez sa phrase secrète.';

  @override
  String get backupWrongPassphrase =>
      'La phrase secrète est erronée ou le fichier est endommagé.';

  @override
  String get backupInvalidFile => 'Ce fichier n\'est pas une sauvegarde kMemo.';

  @override
  String get backupNewerVersion =>
      'Cette copie a été créée par une version plus récente de kMemo.';

  @override
  String get backupTooLarge =>
      'Le fichier est trop volumineux pour être ouvert.';

  @override
  String get backupEmpty => 'La copie ne contient aucune note.';

  @override
  String get backupExportDone => 'Copie créée.';

  @override
  String get backupExportFailed => 'Impossible de créer la copie.';

  @override
  String get backupImportTitle => 'Importer la copie ?';

  @override
  String get backupImportMerge => 'Ajouter aux notes actuelles';

  @override
  String get backupImportMergeHint =>
      'Les notes actuelles sont conservées. Une note en double est ajoutée comme copie.';

  @override
  String get backupImportReplace => 'Remplacer les notes de cet appareil';

  @override
  String get backupImportReplaceHint =>
      'Les notes de cet appareil sont supprimées et remplacées par la copie.';

  @override
  String get backupImportReplaceConfirm => 'Remplacer toutes les notes ?';

  @override
  String get backupImportReplaceConfirmBody =>
      'Les notes de cet appareil sont supprimées. L\'archive, la corbeille et les étiquettes de la copie deviennent celles de cette installation.';

  @override
  String get backupImportSyncWarning =>
      'Les notes importées seront envoyées à la prochaine synchronisation.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'Aucune note',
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
      zero: 'Aucune image',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Importation terminée';

  @override
  String get backupImportFailed => 'Impossible d\'importer la copie.';

  @override
  String get backupNotesLabel => 'Notes';

  @override
  String get backupCopiesLabel => 'Copies';

  @override
  String get backupImagesLabel => 'Images';

  @override
  String get backupShareTitle => 'Copie kMemo';

  @override
  String get backupExportProgress => 'Création de la copie…';

  @override
  String get backupImportProgress => 'Importation de la copie…';

  @override
  String remoteOverwritePending(int count) {
    return '$count note(s) du dossier de destination n\'ont jamais été lues par cet appareil.';
  }

  @override
  String get remoteOverwriteTitle =>
      'Remplacer les notes du dossier de destination ?';

  @override
  String remoteOverwriteBody(int count) {
    return 'Cet appareil n\'a jamais lu $count note(s) du dossier de destination. Les remplacer envoie la version de cet appareil par-dessus ces copies ; sur kDrive, les précédentes restent dans l\'historique du fichier. Si les copies distantes sont chiffrées, kMemo demande d\'abord la phrase secrète et continue d\'envoyer chiffré.';
  }

  @override
  String get remoteOverwriteConfirm => 'Remplacer';

  @override
  String get syncPhaseReading => 'Lecture des notes';

  @override
  String get syncPhasePublishingDeletions => 'Publication des suppressions';

  @override
  String get syncPhaseUploading => 'Envoi des notes';

  @override
  String get syncPhaseReceivingImages => 'Réception des images';

  @override
  String get syncPhaseSendingImages => 'Envoi des images';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Certaines notes n\'ont pas pu être déchiffrées ($count). Vérifie la phrase secrète dans les réglages de synchronisation.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return '$count note(s) ont été créées par une version plus récente de kMemo. Mets l\'application à jour pour les synchroniser.';
  }

  @override
  String get secretStoreUnavailable =>
      'Impossible d\'enregistrer le mot de passe dans le trousseau du système. Déverrouille gnome-keyring ou KWallet et réessaie.';

  @override
  String get syncBlockedNoPassphrase =>
      'La synchronisation est bloquée : le chiffrement est actif mais la phrase secrète manque. Les nouvelles notes restent sur cet appareil.';

  @override
  String get syncLog => 'Journal de synchronisation';

  @override
  String get syncLogSubtitle =>
      'Copie le journal de synchronisation, sans le contenu des notes.';

  @override
  String get syncLogEmpty =>
      'Le journal est vide. Lance une synchronisation d\'abord.';

  @override
  String get reportBugSubtitle =>
      'Signale un bug, propose une fonctionnalité ou laisse un commentaire';

  @override
  String get sharedNote => 'Note partagée';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get colorsTab => 'Couleurs';

  @override
  String get imagesTab => 'Images';

  @override
  String get noteSentToTrash => 'Note envoyée à la corbeille';

  @override
  String get trashRetention => 'Suppression automatique';

  @override
  String get trashRetentionSubtitle =>
      'Les notes dans la corbeille sont supprimées définitivement après le délai choisi.';

  @override
  String get trashRetentionNever => 'Jamais';

  @override
  String get trashRetentionWeek => '7 jours';

  @override
  String get trashRetentionMonth => '30 jours';

  @override
  String get trashRetentionQuarter => '90 jours';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Note déplacée dans la corbeille. Elle est supprimée dans $days jours.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count notes déplacées dans la corbeille. Elles sont supprimées dans $days jours.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'Les notes dans la corbeille sont supprimées automatiquement après $days jours.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count notes archivées';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count notes envoyées à la corbeille';
  }

  @override
  String get lastSyncJustNow => 'À l’instant';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return 'Il y a $minutes min';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return 'Il y a $hours h';
  }

  @override
  String get lastSyncNever => 'Jamais';

  @override
  String syncErrorWithDetail(String error) {
    return 'Erreur de synchronisation : $error';
  }

  @override
  String configSaveError(String error) {
    return 'Erreur lors de l’enregistrement de la configuration : $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Synchronisation terminée, mais $count fichier(s) n’ont pas pu être déchiffrés. Vérifiez que la phrase secrète est correcte.';
  }

  @override
  String get activeSyncTitle => 'Synchronisation active';

  @override
  String get inactiveSyncTitle => 'Synchronisation désactivée';

  @override
  String get configureRemoteSection => 'CONFIGURER LE STOCKAGE DISTANT';

  @override
  String get selectDrive => 'Sélectionnez un drive';

  @override
  String get syncingNow => 'Synchronisation...';

  @override
  String get syncNowButton => 'Synchroniser maintenant';

  @override
  String selectedFolder(String name) {
    return 'Dossier sélectionné : $name';
  }

  @override
  String get selectFolderToStoreNotes =>
      'Sélectionnez un dossier pour enregistrer vos notes';

  @override
  String get folderWord => 'Dossier';

  @override
  String get itemWord => 'Élément';

  @override
  String folderIdLabel(String id) {
    return 'Dossier (ID : $id)';
  }

  @override
  String fileIdLabel(String id) {
    return 'Fichier (ID : $id)';
  }

  @override
  String idLabel(String id) {
    return 'ID : $id';
  }

  @override
  String cannotCreateInFile(String type) {
    return 'Impossible de créer un dossier dans un fichier (type : $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Erreur lors de la lecture du dossier : $error';
  }

  @override
  String createInFolder(String name) {
    return 'Créer dans : $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Erreur lors de la création du dossier dans « $folder » : $error';
  }

  @override
  String get scopeDrive => 'Produits kDrive';

  @override
  String get scopeUserInfo => 'Informations du profil';

  @override
  String get scopeAccounts => 'Lister les comptes';

  @override
  String get noValidAccount =>
      'Aucun compte Infomaniak valide trouvé pour ce jeton.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Erreur lors de la recherche des comptes/drives : $error';
  }

  @override
  String get privateFolderEmpty => 'Le dossier Private est vide.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Erreur lors de la lecture du dossier Private : $error';
  }

  @override
  String get restore => 'Restaurer';

  @override
  String updatedOn(String date) {
    return 'Mis à jour : $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count notes retirées des archives';
  }

  @override
  String notesRestoredCount(String count) {
    return '$count notes restaurées';
  }

  @override
  String searchCounter(String current, String total) {
    return '$current sur $total';
  }

  @override
  String decryptionFailuresCount(String count) {
    return '$count fichier(s) n’ont pas pu être déchiffrés. Vérifiez la phrase secrète.';
  }

  @override
  String get widgetUntitled => 'Sans titre';

  @override
  String get widgetEmptyNote => 'Note vide';

  @override
  String get widgetMore => 'Voir plus';

  @override
  String get emptyNoteRejected => 'Note vide rejetée';

  @override
  String get languageSetting => 'Langue';

  @override
  String get system => 'Système';

  @override
  String get editor => 'ÉDITEUR';

  @override
  String get autoWrapLines => 'Retour à la ligne automatique';

  @override
  String get autoWrapLinesSubtitle =>
      'Désactivée, chaque ligne reste sur une seule ligne et défile horizontalement.';

  @override
  String get strikethroughChecked => 'Barrer les éléments cochés';

  @override
  String get strikethroughCheckedSubtitle =>
      'S’applique aux éléments marqués comme terminés.';

  @override
  String get previewLink => 'Aperçu';

  @override
  String get linkCopied => 'Lien copié';

  @override
  String get linkPreviewRemoved => 'Aperçu supprimé';

  @override
  String get openLink => 'Ouvrir l’URL';

  @override
  String get copyLink => 'Copier l’URL';

  @override
  String get removePreview => 'Supprimer';

  @override
  String get openLinkShort => 'Ouvrir';

  @override
  String get editLink => 'Modifier';

  @override
  String get exportedToKdrive => 'Exporté vers kDrive';

  @override
  String get exportDocxToKdriveFailed => 'Échec de l\'exportation vers kDrive';

  @override
  String get exportDocxToCloud => 'Exporter le .docx vers le cloud';

  @override
  String get exportDocxToWebdav => 'Exporter le .docx vers WebDAV';

  @override
  String get exportedToCloud => 'Exporté vers le cloud';

  @override
  String get exportedToWebdav => 'Exporté vers WebDAV';

  @override
  String get exportDocxToCloudFailed => 'Échec de l\'exportation vers le cloud';

  @override
  String get exportDocxToWebdavFailed => 'Échec de l\'exportation vers WebDAV';

  @override
  String get cloudNotConfigured => 'Aucun stockage distant n\'est configuré';

  @override
  String get docxNotEncrypted => 'Le fichier .docx n\'est pas chiffré.';

  @override
  String get checkForUpdates => 'Vérifier les mises à jour';

  @override
  String currentVersion(String version) {
    return 'Version actuelle : $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'Vous utilisez la dernière version ($version).';
  }

  @override
  String get newVersionAvailable => 'Nouvelle version disponible';

  @override
  String newVersionMessage(String version, String current) {
    return 'La version $version est disponible. Vous utilisez $current.';
  }

  @override
  String get downloadUpdate => 'Télécharger';

  @override
  String get viewReleasePage => 'Voir la page de release';

  @override
  String get later => 'Plus tard';

  @override
  String get updateCheckFailed => 'Impossible de vérifier les mises à jour';

  @override
  String get releaseNotes => 'Notes de version';

  @override
  String get showLinkPreviews => 'Afficher les aperçus de liens';

  @override
  String get showLinkPreviewsSubtitle =>
      'Les cartes ne sont récupérées que lorsque tu demandes un aperçu du lien.';

  @override
  String get enableEncryptionTitle => 'Activer le chiffrement';

  @override
  String get enableEncryptionMessage =>
      'Vos notes locales seront chiffrées avec la nouvelle phrase secrète et renvoyées, en remplaçant les copies distantes. Les notes distantes seront téléchargées et déchiffrées.';

  @override
  String get disableEncryptionTitle => 'Désactiver le chiffrement';

  @override
  String get disableEncryptionMessage =>
      'Vos notes locales seront renvoyées SANS chiffrement, en remplaçant les copies distantes chiffrées. Les notes distantes seront téléchargées et stockées localement.';

  @override
  String get searchNotes => 'Rechercher des notes…';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get sortBy => 'Trier par';

  @override
  String get sortAndFilter => 'Trier et filtrer';

  @override
  String get sortByUpdated => 'Dernière modification';

  @override
  String get sortByCreated => 'Date de création';

  @override
  String get sortByCustom => 'Ordre personnalisé';

  @override
  String get ascending => 'Croissant';

  @override
  String get descending => 'Décroissant';

  @override
  String get pin => 'Épingler';

  @override
  String get unpin => 'Désépingler';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency => 'Transparence du fond du widget';

  @override
  String get widgetCardTransparency => 'Transparence des cartes';

  @override
  String transparencyPercent(int value) {
    return '$value %';
  }

  @override
  String get maintenanceSection => 'MAINTENANCE';

  @override
  String get clearOldVersions => 'Supprimer les anciennes versions';

  @override
  String get clearOldVersionsSubtitle =>
      'Supprime l\'historique des versions stocké dans kDrive. La version actuelle de chaque note est conservée.';

  @override
  String get clearOldVersionsTitle => 'Supprimer les anciennes versions ?';

  @override
  String get clearOldVersionsMessage =>
      'Chaque modification conserve le contenu précédent comme version dans kDrive. Les anciennes versions gardent le contenu avec lequel elles ont été écrites, y compris le texte en clair enregistré avant l\'activation du chiffrement. Cette opération supprime l\'historique de toutes les notes du dossier sélectionné et ne garde que la version actuelle. Elle est irréversible dans kMemo et dans l\'application web kDrive.';

  @override
  String get clearingVersions => 'Suppression des anciennes versions…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Anciennes versions supprimées de $count note(s).';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'Impossible de supprimer les versions : $error';
  }

  @override
  String get webdavServerUrl => 'URL du serveur';

  @override
  String get webdavUsername => 'Nom d\'utilisateur';

  @override
  String get webdavPassword => 'Mot de passe';

  @override
  String get webdavPasswordKeepHint =>
      'Laissez vide pour conserver le mot de passe enregistré';

  @override
  String get webdavFolderLabel => 'Dossier de destination';

  @override
  String get webdavFolderHint =>
      'Chemin dans le serveur, choisi par toi. Exemple : kmemo/notes.';

  @override
  String get webdavTestConnection => 'Tester la connexion';

  @override
  String get webdavConnectionOk => 'Connexion réussie';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'Le serveur n\'a pas répondu en $seconds secondes. Vérifie l\'adresse, le port et que le service est joignable.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'Impossible de se connecter : $error';
  }

  @override
  String get webdavConfigurationSaved => 'Configuration enregistrée';

  @override
  String get webdavRemoveConfiguration => 'Supprimer la configuration';

  @override
  String get webdavMissingFields =>
      'Renseigne l\'URL, l\'utilisateur, le mot de passe et le dossier de destination.';

  @override
  String get save => 'Enregistrer';

  @override
  String get dangerZone => 'ZONE DE DANGER';

  @override
  String get deleteAllNotes => 'Supprimer toutes les notes';

  @override
  String get deleteAllNotesSubtitle =>
      'Supprime définitivement toutes les notes de cet appareil. Rien n\'est supprimé sur le serveur.';

  @override
  String get deleteAllNotesConfirmTitle => 'Supprimer toutes les notes ?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Toutes les notes de cet appareil sont supprimées, y compris les notes archivées et celles de la corbeille. Rien n\'est envoyé au serveur : les notes déjà synchronisées y restent et reviennent à la prochaine synchronisation. Cette action est irréversible.';

  @override
  String get deleteAllNotesConfirmAction => 'Tout supprimer';

  @override
  String get allNotesDeleted => 'Toutes les notes ont été supprimées.';

  @override
  String get deleteAllData => 'Supprimer toutes les données de l\'application';

  @override
  String get deleteAllDataSubtitle =>
      'Supprime les notes, les réglages, la configuration de synchronisation et les caches de cet appareil.';

  @override
  String get deleteAllDataConfirmTitle => 'Supprimer toutes les données ?';

  @override
  String get deleteAllDataConfirmBody =>
      'Cela supprime toutes les notes, les réglages de l\'application, la configuration de synchronisation (jeton et phrase secrète) et les caches de cet appareil. Les notes déjà synchronisées restent sur le serveur. Cette action est irréversible.';

  @override
  String get deleteAllDataConfirmAction => 'Tout supprimer';

  @override
  String get allDataDeleted => 'Données de l\'application supprimées.';

  @override
  String get showLastSyncHint => 'Afficher la dernière synchro en tirant';

  @override
  String get showLastSyncHintSubtitle =>
      'Apparaît pendant que tu tires la liste et disparaît quand tu relâches.';

  @override
  String get syncOnOpen => 'Synchroniser à l\'ouverture';

  @override
  String get syncOnOpenSubtitle =>
      'Synchronise quand l\'application démarre ou revient au premier plan. Ne demande pas la phrase secrète.';

  @override
  String get images => 'IMAGES';

  @override
  String get imageMaxSize => 'Taille maximale des images';

  @override
  String get imageMaxSizeSubtitle =>
      'Les images plus grandes sont réduites avant d\'être jointes.';

  @override
  String get imageResizeMode => 'Réduire les grandes images';

  @override
  String get imageResizeModeSubtitle =>
      'Redimensionner les grandes images avant de les ajouter aux notes, pour réduire la taille des fichiers enregistrés.';

  @override
  String get imageResizeAsk => 'Demander';

  @override
  String get imageResizeAlways => 'Réduire';

  @override
  String get imageResizeNever => 'Jamais';

  @override
  String get imageOrphanRetention => 'Supprimer les images inutilisées';

  @override
  String get imageOrphanRetentionSubtitle =>
      'Les images qu\'aucune note n\'utilise sont supprimées du serveur après ce délai, à la fin d\'une synchronisation complète.';

  @override
  String get imageOrphanRetentionNever => 'Jamais';

  @override
  String get imageOrphanRetentionDay => '24 heures';

  @override
  String get imageOrphanRetentionWeek => '7 jours';

  @override
  String get imageOrphanRetentionMonth => '30 jours';

  @override
  String get imageCleanupNow => 'Supprimer les images inutilisées maintenant';

  @override
  String get imageCleanupNowSubtitle =>
      'Supprime tout de suite les images qu\'aucune note n\'utilise, sans attendre le délai.';

  @override
  String get imageCleanupConfirmTitle => 'Supprimer les images inutilisées ?';

  @override
  String get imageCleanupConfirmBody =>
      'Les images qu\'aucune note n\'utilise sont supprimées du serveur et de l\'appareil. Cette action est irréversible.';

  @override
  String imageCleanupDone(int count) {
    return 'Images supprimées : $count.';
  }

  @override
  String get imageCleanupNothing => 'Rien à supprimer.';

  @override
  String get imageCleanupBlocked =>
      'Certaines notes n\'ont pas pu être lues sur cet appareil. Résous la synchronisation avant de supprimer des images.';

  @override
  String get resizeImageTitle => 'Image volumineuse';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'Vous êtes sur le point de joindre une image volumineuse (${width}x$height pixels). Voulez-vous la réduire à $max pixels avant de la joindre ?';
  }

  @override
  String get resizeImagesTitle => 'Images volumineuses';

  @override
  String resizeImagesBody(String count, String max) {
    return 'Vous êtes sur le point d\'ajouter $count images volumineuses. Voulez-vous les réduire toutes à $max pixels avant de les ajouter ?';
  }

  @override
  String imagesAttachFailed(String count) {
    return 'Impossible d\'ajouter $count images.';
  }

  @override
  String get resizeImageConfirm => 'Réduire';

  @override
  String get resizeImageKeep => 'Garder l\'original';

  @override
  String get imageAttachFailed => 'Impossible de joindre l\'image.';

  @override
  String get imageUnsupported => 'Format d\'image non pris en charge.';

  @override
  String get imageTooLarge => 'L\'image est trop volumineuse.';
}
