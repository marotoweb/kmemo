import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @discoveringDrives.
  ///
  /// In pt, this message translates to:
  /// **'A descobrir drives...'**
  String get discoveringDrives;

  /// No description provided for @discoveringFolders.
  ///
  /// In pt, this message translates to:
  /// **'A descobrir pastas...'**
  String get discoveringFolders;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @addLink.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Link'**
  String get addLink;

  /// No description provided for @addImageFromGallery.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagens da galeria'**
  String get addImageFromGallery;

  /// No description provided for @addLinkLower.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar link'**
  String get addLinkLower;

  /// No description provided for @toggleCheckboxes.
  ///
  /// In pt, this message translates to:
  /// **'Alternar para Caixas de verificação'**
  String get toggleCheckboxes;

  /// No description provided for @remoteStorage.
  ///
  /// In pt, this message translates to:
  /// **'Armazenamento remoto'**
  String get remoteStorage;

  /// No description provided for @archive.
  ///
  /// In pt, this message translates to:
  /// **'Arquivar'**
  String get archive;

  /// No description provided for @archiveScreen.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo'**
  String get archiveScreen;

  /// No description provided for @passphrasesDoNotMatch.
  ///
  /// In pt, this message translates to:
  /// **'As passphrases não coincidem'**
  String get passphrasesDoNotMatch;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @exportDocxToKdrive.
  ///
  /// In pt, this message translates to:
  /// **'Exportar .docx para o kDrive'**
  String get exportDocxToKdrive;

  /// No description provided for @create.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get create;

  /// No description provided for @createNewFolder.
  ///
  /// In pt, this message translates to:
  /// **'Criar nova pasta'**
  String get createNewFolder;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Definições'**
  String get settings;

  /// No description provided for @generalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get generalTitle;

  /// No description provided for @generalTitleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Idioma, datas e lixeira'**
  String get generalTitleSubtitle;

  /// No description provided for @syncTitleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Armazenamento remoto e registo'**
  String get syncTitleSubtitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearanceTitle;

  /// No description provided for @appearanceTitleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tema e transparência do widget'**
  String get appearanceTitleSubtitle;

  /// No description provided for @editorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editor e notas'**
  String get editorTitle;

  /// No description provided for @editorTitleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Editor, imagens e limpeza'**
  String get editorTitleSubtitle;

  /// No description provided for @dateFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato de data'**
  String get dateFormat;

  /// No description provided for @dateFormatSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aplica-se aos cartões das notas, ao editor e ao estado da sincronização.'**
  String get dateFormatSubtitle;

  /// No description provided for @timeFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato de hora'**
  String get timeFormat;

  /// No description provided for @timeFormatSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aplica-se aos cartões das notas, ao editor e ao estado da sincronização.'**
  String get timeFormatSubtitle;

  /// No description provided for @formatAutomatic.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get formatAutomatic;

  /// No description provided for @dateDayMonthYear.
  ///
  /// In pt, this message translates to:
  /// **'DD/MM/AAAA'**
  String get dateDayMonthYear;

  /// No description provided for @dateMonthDayYear.
  ///
  /// In pt, this message translates to:
  /// **'MM/DD/AAAA'**
  String get dateMonthDayYear;

  /// No description provided for @dateYearMonthDay.
  ///
  /// In pt, this message translates to:
  /// **'AAAA-MM-DD'**
  String get dateYearMonthDay;

  /// No description provided for @time24h.
  ///
  /// In pt, this message translates to:
  /// **'24 horas'**
  String get time24h;

  /// No description provided for @time12h.
  ///
  /// In pt, this message translates to:
  /// **'12 horas'**
  String get time12h;

  /// No description provided for @disableSync.
  ///
  /// In pt, this message translates to:
  /// **'Desativar sincronização'**
  String get disableSync;

  /// No description provided for @kdriveDrive.
  ///
  /// In pt, this message translates to:
  /// **'Drive kDrive'**
  String get kdriveDrive;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @deletePermanently.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar definitivamente'**
  String get deletePermanently;

  /// No description provided for @deleteNote.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar nota'**
  String get deleteNote;

  /// No description provided for @cannotBeUndone.
  ///
  /// In pt, this message translates to:
  /// **'Esta ação não pode ser anulada.'**
  String get cannotBeUndone;

  /// No description provided for @encryptNotes.
  ///
  /// In pt, this message translates to:
  /// **'Encriptar notas'**
  String get encryptNotes;

  /// No description provided for @send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @sendFeedback.
  ///
  /// In pt, this message translates to:
  /// **'Enviar feedback'**
  String get sendFeedback;

  /// No description provided for @chooseKdriveDrive.
  ///
  /// In pt, this message translates to:
  /// **'Escolher drive kDrive'**
  String get chooseKdriveDrive;

  /// No description provided for @noteWillBeMovedToTrash.
  ///
  /// In pt, this message translates to:
  /// **'Esta nota será movida para a lixeira. Deseja continuar?'**
  String get noteWillBeMovedToTrash;

  /// No description provided for @makeCopy.
  ///
  /// In pt, this message translates to:
  /// **'Fazer copia'**
  String get makeCopy;

  /// No description provided for @makeCopy2.
  ///
  /// In pt, this message translates to:
  /// **'Fazer cópia'**
  String get makeCopy2;

  /// No description provided for @recordAudioNote.
  ///
  /// In pt, this message translates to:
  /// **'Gravar nota de áudio'**
  String get recordAudioNote;

  /// No description provided for @ignore.
  ///
  /// In pt, this message translates to:
  /// **'Ignorar'**
  String get ignore;

  /// No description provided for @enterFolderName.
  ///
  /// In pt, this message translates to:
  /// **'Insira um nome para a pasta'**
  String get enterFolderName;

  /// No description provided for @enterPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'Insira uma passphrase'**
  String get enterPassphrase;

  /// No description provided for @clearCheckboxes.
  ///
  /// In pt, this message translates to:
  /// **'Limpar caixas de verificação'**
  String get clearCheckboxes;

  /// No description provided for @trash.
  ///
  /// In pt, this message translates to:
  /// **'Lixeira'**
  String get trash;

  /// No description provided for @findInNote.
  ///
  /// In pt, this message translates to:
  /// **'Localizar na nota'**
  String get findInNote;

  /// No description provided for @noteArchived.
  ///
  /// In pt, this message translates to:
  /// **'Nota arquivada'**
  String get noteArchived;

  /// No description provided for @noteEncryptedInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Nota encriptada na nuvem'**
  String get noteEncryptedInCloud;

  /// No description provided for @noteRestored.
  ///
  /// In pt, this message translates to:
  /// **'Nota restaurada'**
  String get noteRestored;

  /// No description provided for @notes.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @couldNotDecrypt.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível desencriptar'**
  String get couldNotDecrypt;

  /// No description provided for @ok.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @openSource.
  ///
  /// In pt, this message translates to:
  /// **'Open source'**
  String get openSource;

  /// No description provided for @tags.
  ///
  /// In pt, this message translates to:
  /// **'Etiquetas'**
  String get tags;

  /// No description provided for @addTag.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar etiqueta'**
  String get addTag;

  /// No description provided for @createTag.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get createTag;

  /// No description provided for @searchTags.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar etiquetas…'**
  String get searchTags;

  /// No description provided for @newTag.
  ///
  /// In pt, this message translates to:
  /// **'Nova etiqueta'**
  String get newTag;

  /// No description provided for @editTag.
  ///
  /// In pt, this message translates to:
  /// **'Editar etiqueta'**
  String get editTag;

  /// No description provided for @tagName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get tagName;

  /// No description provided for @tagNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome da etiqueta'**
  String get tagNameHint;

  /// No description provided for @tagColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get tagColor;

  /// No description provided for @noColor.
  ///
  /// In pt, this message translates to:
  /// **'Sem cor'**
  String get noColor;

  /// No description provided for @noTags.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há etiquetas.'**
  String get noTags;

  /// No description provided for @allNotes.
  ///
  /// In pt, this message translates to:
  /// **'Todas as notas'**
  String get allNotes;

  /// No description provided for @filterByTag.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar por etiqueta'**
  String get filterByTag;

  /// No description provided for @noNotesWithTag.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma nota com a etiqueta {name}.'**
  String noNotesWithTag(String name);

  /// No description provided for @showTags.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar etiquetas'**
  String get showTags;

  /// No description provided for @hideTags.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar etiquetas'**
  String get hideTags;

  /// No description provided for @deleteTag.
  ///
  /// In pt, this message translates to:
  /// **'Apagar etiqueta'**
  String get deleteTag;

  /// No description provided for @tagExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe essa etiqueta.'**
  String get tagExists;

  /// No description provided for @tagsNoteCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem notas} =1{1 nota} other{{count} notas}}'**
  String tagsNoteCount(int count);

  /// No description provided for @deleteTagMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Esta etiqueta não está em nenhuma nota.} =1{Esta etiqueta será removida de 1 nota.} other{Esta etiqueta será removida de {count} notas.}}'**
  String deleteTagMessage(int count);

  /// No description provided for @licenses.
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get licenses;

  /// No description provided for @licensesPageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Licenças de código aberto'**
  String get licensesPageTitle;

  /// No description provided for @searchLicenses.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar licenças…'**
  String get searchLicenses;

  /// No description provided for @noLicensesFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma licença encontrada.'**
  String get noLicensesFound;

  /// No description provided for @licensesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem bibliotecas} =1{1 biblioteca} other{{count} bibliotecas}}'**
  String licensesCount(int count);

  /// No description provided for @licenseCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem licenças} =1{1 licença} other{{count} licenças}}'**
  String licenseCount(int count);

  /// No description provided for @encryptionPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'Passphrase de encriptação'**
  String get encryptionPassphrase;

  /// No description provided for @folderCreatedSuccessfully.
  ///
  /// In pt, this message translates to:
  /// **'Pasta criada com sucesso'**
  String get folderCreatedSuccessfully;

  /// No description provided for @removeFromArchive.
  ///
  /// In pt, this message translates to:
  /// **'Remover do arquivo'**
  String get removeFromArchive;

  /// No description provided for @sync.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar'**
  String get sync;

  /// No description provided for @syncTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização'**
  String get syncTitle;

  /// No description provided for @syncCompletedWithCount.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização concluída: {count} nota(s) sincronizada(s).'**
  String syncCompletedWithCount(int count);

  /// No description provided for @syncUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em dia.'**
  String get syncUpToDate;

  /// No description provided for @syncCompletedDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização concluída: {count} nota(s) apagada(s).'**
  String syncCompletedDeleted(String count);

  /// No description provided for @syncCompletedMixed.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização concluída: {synced} sincronizada(s), {deleted} apagada(s).'**
  String syncCompletedMixed(String synced, String deleted);

  /// No description provided for @theme.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @takePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get takePhoto;

  /// No description provided for @infomaniakToken.
  ///
  /// In pt, this message translates to:
  /// **'Token da Infomaniak'**
  String get infomaniakToken;

  /// No description provided for @version.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get version;

  /// No description provided for @lastEdited.
  ///
  /// In pt, this message translates to:
  /// **'Última edição'**
  String get lastEdited;

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Anular'**
  String get undo;

  /// No description provided for @pasteTokenHere.
  ///
  /// In pt, this message translates to:
  /// **'Cole o token aqui'**
  String get pasteTokenHere;

  /// No description provided for @confirmPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar passphrase'**
  String get confirmPassphrase;

  /// No description provided for @listItem.
  ///
  /// In pt, this message translates to:
  /// **'Item de lista'**
  String get listItem;

  /// No description provided for @findText.
  ///
  /// In pt, this message translates to:
  /// **'Localizar texto'**
  String get findText;

  /// No description provided for @newFolderName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da nova pasta'**
  String get newFolderName;

  /// No description provided for @folderName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da pasta'**
  String get folderName;

  /// No description provided for @note.
  ///
  /// In pt, this message translates to:
  /// **'Nota'**
  String get note;

  /// No description provided for @passphrase.
  ///
  /// In pt, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @title.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get title;

  /// No description provided for @thisNoteIsEncryptedInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Esta nota está encriptada na nuvem. Insira a passphrase usada para a encriptar.'**
  String get thisNoteIsEncryptedInCloud;

  /// No description provided for @thisTagConfigIsEncryptedInCloud.
  ///
  /// In pt, this message translates to:
  /// **'A configuração partilhada das etiquetas está encriptada na nuvem. Insira a passphrase usada para a encriptar.'**
  String get thisTagConfigIsEncryptedInCloud;

  /// No description provided for @tagConfigEncryptedInCloud.
  ///
  /// In pt, this message translates to:
  /// **'Configuração encriptada na nuvem'**
  String get tagConfigEncryptedInCloud;

  /// No description provided for @afterTwoAttempts.
  ///
  /// In pt, this message translates to:
  /// **'Após duas tentativas, a nota não pôde ser desencriptada. Pretende eliminar a nota remota?'**
  String get afterTwoAttempts;

  /// No description provided for @drive.
  ///
  /// In pt, this message translates to:
  /// **'Drive'**
  String get drive;

  /// No description provided for @destinationFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta de destino'**
  String get destinationFolder;

  /// No description provided for @encryption.
  ///
  /// In pt, this message translates to:
  /// **'Encriptação'**
  String get encryption;

  /// No description provided for @active.
  ///
  /// In pt, this message translates to:
  /// **'Ativa'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In pt, this message translates to:
  /// **'Inativa'**
  String get inactive;

  /// No description provided for @lastSync.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização'**
  String get lastSync;

  /// No description provided for @configureRemoteStorage.
  ///
  /// In pt, this message translates to:
  /// **'Configure um armazenamento remoto para sincronizar as suas notas.'**
  String get configureRemoteStorage;

  /// No description provided for @generateTokenAtManager.
  ///
  /// In pt, this message translates to:
  /// **'Gere um token em manager.infomaniak.com'**
  String get generateTokenAtManager;

  /// No description provided for @noKdriveInAccount.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum drive kDrive nesta conta. Ative o kDrive em manager.infomaniak.com.'**
  String get noKdriveInAccount;

  /// No description provided for @encryptNotesOnClient.
  ///
  /// In pt, this message translates to:
  /// **'Encripta as notas no cliente antes de enviar para a nuvem'**
  String get encryptNotesOnClient;

  /// No description provided for @stepsToConfigure.
  ///
  /// In pt, this message translates to:
  /// **'Passos para configurar:'**
  String get stepsToConfigure;

  /// No description provided for @step1EnterToken.
  ///
  /// In pt, this message translates to:
  /// **'1. Insira o token da Infomaniak'**
  String get step1EnterToken;

  /// No description provided for @step2SelectDrive.
  ///
  /// In pt, this message translates to:
  /// **'2. Selecione o drive kDrive'**
  String get step2SelectDrive;

  /// No description provided for @step3SelectFolder.
  ///
  /// In pt, this message translates to:
  /// **'3. Selecione a pasta de destino'**
  String get step3SelectFolder;

  /// No description provided for @step4ClickSync.
  ///
  /// In pt, this message translates to:
  /// **'4. Carregue em \"Sincronizar agora\" para guardar a configuração e sincronizar as notas'**
  String get step4ClickSync;

  /// No description provided for @generateTokenWithScopes.
  ///
  /// In pt, this message translates to:
  /// **'Gere um token em manager.infomaniak.com com os seguintes scopes:'**
  String get generateTokenWithScopes;

  /// No description provided for @definePassphrase.
  ///
  /// In pt, this message translates to:
  /// **'Defina uma passphrase para encriptar as suas notas. Sem ela, não será possível recuperar os dados.'**
  String get definePassphrase;

  /// No description provided for @emptyFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta vazia'**
  String get emptyFolder;

  /// No description provided for @trashIsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'A lixeira está vazia.'**
  String get trashIsEmpty;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'IDIOMA'**
  String get language;

  /// No description provided for @reportProblem.
  ///
  /// In pt, this message translates to:
  /// **'REPORTAR'**
  String get reportProblem;

  /// No description provided for @about.
  ///
  /// In pt, this message translates to:
  /// **'SOBRE'**
  String get about;

  /// No description provided for @noArchivedNotes.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma nota arquivada.'**
  String get noArchivedNotes;

  /// No description provided for @noteRemovedFromArchive.
  ///
  /// In pt, this message translates to:
  /// **'Nota retirada do arquivo'**
  String get noteRemovedFromArchive;

  /// No description provided for @noActiveNotes.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma nota ativa'**
  String get noActiveNotes;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao kMemo'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In pt, this message translates to:
  /// **'As notas ficam guardadas neste dispositivo. A sincronização com kDrive ou WebDAV é opcional, mas sem cópia de segurança nem sincronização, desinstalar a app apaga-as.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingWelcomeBodyDesktop.
  ///
  /// In pt, this message translates to:
  /// **'As notas ficam guardadas neste dispositivo. A sincronização com kDrive ou WebDAV é opcional e, no Linux, desinstalar a aplicação não apaga as notas.'**
  String get onboardingWelcomeBodyDesktop;

  /// No description provided for @onboardingCreateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Criar e partilhar notas'**
  String get onboardingCreateTitle;

  /// No description provided for @onboardingCreateBody.
  ///
  /// In pt, this message translates to:
  /// **'Escreve textos, adiciona imagens ou cria listas de tarefas. Tudo fica guardado automaticamente.'**
  String get onboardingCreateBody;

  /// No description provided for @onboardingShareBody.
  ///
  /// In pt, this message translates to:
  /// **'Partilha notas e imagens com outras aplicações e partilha textos e imagens para o kMemo.'**
  String get onboardingShareBody;

  /// No description provided for @onboardingShareBodyDesktop.
  ///
  /// In pt, this message translates to:
  /// **'No Linux, Enviar copia o texto da nota para a área de transferência. Receber conteúdo partilhado e usar o widget só estão disponíveis no Android.'**
  String get onboardingShareBodyDesktop;

  /// No description provided for @onboardingOrganizeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Organiza e personaliza'**
  String get onboardingOrganizeTitle;

  /// No description provided for @onboardingOrganizeBody.
  ///
  /// In pt, this message translates to:
  /// **'Filtra as notas por etiqueta e escolhe uma cor ou imagem de fundo para cada uma.'**
  String get onboardingOrganizeBody;

  /// No description provided for @onboardingWidgetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Notas no ecrã principal'**
  String get onboardingWidgetTitle;

  /// No description provided for @onboardingWidgetBody.
  ///
  /// In pt, this message translates to:
  /// **'No Android, adiciona o widget do kMemo ao ecrã principal. Assim abres uma nota ou crias uma nova num toque.'**
  String get onboardingWidgetBody;

  /// No description provided for @onboardingProtectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Protege as notas'**
  String get onboardingProtectTitle;

  /// No description provided for @onboardingProtectBody.
  ///
  /// In pt, this message translates to:
  /// **'Com a sincronização ativa, as alterações são enviadas automaticamente. Para sincronizar tudo de imediato, toca no ícone da nuvem ou puxa a lista para baixo. Também podes ativar “Sincronizar ao abrir”.'**
  String get onboardingProtectBody;

  /// No description provided for @onboardingBackupBody.
  ///
  /// In pt, this message translates to:
  /// **'Podes ativar a encriptação ponta a ponta com uma passphrase: as notas são protegidas antes de saírem do dispositivo. Para uma salvaguarda completa, exporta um ficheiro .kmbak com as notas, etiquetas e imagens, protegido com uma passphrase se quiseres.'**
  String get onboardingBackupBody;

  /// No description provided for @onboardingFeedbackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Diz-nos o que achas'**
  String get onboardingFeedbackTitle;

  /// No description provided for @onboardingFeedbackBody.
  ///
  /// In pt, this message translates to:
  /// **'Tens uma ideia, encontraste um problema ou queres deixar um comentário? Em Definições → Enviar feedback podes contar-nos. As tuas sugestões ajudam a melhorar o kMemo.'**
  String get onboardingFeedbackBody;

  /// No description provided for @onboardingSkip.
  ///
  /// In pt, this message translates to:
  /// **'Saltar'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In pt, this message translates to:
  /// **'Seguinte'**
  String get onboardingNext;

  /// No description provided for @onboardingContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar a escrever'**
  String get onboardingStart;

  /// No description provided for @onboardingClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get onboardingClose;

  /// No description provided for @onboardingBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get onboardingBack;

  /// No description provided for @howItWorks.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona o kMemo'**
  String get howItWorks;

  /// No description provided for @howItWorksSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Rever as funcionalidades principais'**
  String get howItWorksSubtitle;

  /// No description provided for @emptyHomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tens notas'**
  String get emptyHomeTitle;

  /// No description provided for @emptyHomeBody.
  ///
  /// In pt, this message translates to:
  /// **'Toca em Nova nota para escrever a primeira.'**
  String get emptyHomeBody;

  /// No description provided for @newNote.
  ///
  /// In pt, this message translates to:
  /// **'Nova nota'**
  String get newNote;

  /// No description provided for @voiceRecording.
  ///
  /// In pt, this message translates to:
  /// **'Gravação de voz'**
  String get voiceRecording;

  /// No description provided for @light.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get dark;

  /// No description provided for @auto.
  ///
  /// In pt, this message translates to:
  /// **'Auto'**
  String get auto;

  /// No description provided for @syncSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronize as suas notas com kDrive ou WebDAV'**
  String get syncSubtitle;

  /// No description provided for @syncAutomaticHint.
  ///
  /// In pt, this message translates to:
  /// **'As notas são enviadas automaticamente após cada alteração. As alterações feitas noutros dispositivos não são recebidas automaticamente: puxe a lista de notas para baixo ou use o botão de sincronizar no ecrã principal para as receber.'**
  String get syncAutomaticHint;

  /// No description provided for @backupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cópia de segurança'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Guardar todas as notas num ficheiro, ou restaurar uma cópia'**
  String get backupSubtitle;

  /// No description provided for @backupIntro.
  ///
  /// In pt, this message translates to:
  /// **'Uma cópia local das notas num só ficheiro. Não é sincronização.'**
  String get backupIntro;

  /// No description provided for @backupExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar cópia'**
  String get backupExport;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolher o que incluir e onde guardar'**
  String get backupExportSubtitle;

  /// No description provided for @backupImport.
  ///
  /// In pt, this message translates to:
  /// **'Importar cópia'**
  String get backupImport;

  /// No description provided for @backupImportSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar de um ficheiro .kmbak'**
  String get backupImportSubtitle;

  /// No description provided for @backupIncludeImages.
  ///
  /// In pt, this message translates to:
  /// **'Incluir imagens'**
  String get backupIncludeImages;

  /// No description provided for @backupProtect.
  ///
  /// In pt, this message translates to:
  /// **'Proteger com passphrase'**
  String get backupProtect;

  /// No description provided for @backupPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'Passphrase'**
  String get backupPassphrase;

  /// No description provided for @backupPassphraseConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Repetir a passphrase'**
  String get backupPassphraseConfirm;

  /// No description provided for @backupPassphraseEmpty.
  ///
  /// In pt, this message translates to:
  /// **'A passphrase não pode estar vazia.'**
  String get backupPassphraseEmpty;

  /// No description provided for @backupPassphraseMismatch.
  ///
  /// In pt, this message translates to:
  /// **'As passphrases não coincidem.'**
  String get backupPassphraseMismatch;

  /// No description provided for @backupPassphraseRequired.
  ///
  /// In pt, this message translates to:
  /// **'Esta cópia está encriptada. Introduza a passphrase.'**
  String get backupPassphraseRequired;

  /// No description provided for @backupWrongPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'A passphrase está errada ou o ficheiro está danificado.'**
  String get backupWrongPassphrase;

  /// No description provided for @backupInvalidFile.
  ///
  /// In pt, this message translates to:
  /// **'Este ficheiro não é uma cópia do kMemo.'**
  String get backupInvalidFile;

  /// No description provided for @backupNewerVersion.
  ///
  /// In pt, this message translates to:
  /// **'Esta cópia foi criada por uma versão mais recente do kMemo.'**
  String get backupNewerVersion;

  /// No description provided for @backupTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'O ficheiro é demasiado grande para ser aberto.'**
  String get backupTooLarge;

  /// No description provided for @backupEmpty.
  ///
  /// In pt, this message translates to:
  /// **'A cópia não tem notas.'**
  String get backupEmpty;

  /// No description provided for @backupExportDone.
  ///
  /// In pt, this message translates to:
  /// **'Cópia criada.'**
  String get backupExportDone;

  /// No description provided for @backupExportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar a cópia.'**
  String get backupExportFailed;

  /// No description provided for @backupImportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Importar a cópia?'**
  String get backupImportTitle;

  /// No description provided for @backupImportMerge.
  ///
  /// In pt, this message translates to:
  /// **'Juntar às notas atuais'**
  String get backupImportMerge;

  /// No description provided for @backupImportMergeHint.
  ///
  /// In pt, this message translates to:
  /// **'As notas atuais ficam. Uma nota repetida entra como cópia.'**
  String get backupImportMergeHint;

  /// No description provided for @backupImportReplace.
  ///
  /// In pt, this message translates to:
  /// **'Substituir as notas deste dispositivo'**
  String get backupImportReplace;

  /// No description provided for @backupImportReplaceHint.
  ///
  /// In pt, this message translates to:
  /// **'As notas deste dispositivo são apagadas e substituídas pela cópia.'**
  String get backupImportReplaceHint;

  /// No description provided for @backupImportReplaceConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Substituir todas as notas?'**
  String get backupImportReplaceConfirm;

  /// No description provided for @backupImportReplaceConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'As notas deste dispositivo são apagadas. O arquivo, o lixo e as etiquetas da cópia passam a ser os desta instalação.'**
  String get backupImportReplaceConfirmBody;

  /// No description provided for @backupImportSyncWarning.
  ///
  /// In pt, this message translates to:
  /// **'As notas importadas serão enviadas na próxima sincronização.'**
  String get backupImportSyncWarning;

  /// No description provided for @backupCountNotes.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem notas} =1{1 nota} other{{count} notas}}'**
  String backupCountNotes(int count);

  /// No description provided for @backupCountImages.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Sem imagens} =1{1 imagem} other{{count} imagens}}'**
  String backupCountImages(int count);

  /// No description provided for @backupImportDone.
  ///
  /// In pt, this message translates to:
  /// **'Importação concluída'**
  String get backupImportDone;

  /// No description provided for @backupImportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar a cópia.'**
  String get backupImportFailed;

  /// No description provided for @backupNotesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get backupNotesLabel;

  /// No description provided for @backupCopiesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cópias'**
  String get backupCopiesLabel;

  /// No description provided for @backupImagesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Imagens'**
  String get backupImagesLabel;

  /// No description provided for @backupShareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cópia do kMemo'**
  String get backupShareTitle;

  /// No description provided for @backupExportProgress.
  ///
  /// In pt, this message translates to:
  /// **'A criar a cópia…'**
  String get backupExportProgress;

  /// No description provided for @backupImportProgress.
  ///
  /// In pt, this message translates to:
  /// **'A importar a cópia…'**
  String get backupImportProgress;

  /// No description provided for @remoteOverwritePending.
  ///
  /// In pt, this message translates to:
  /// **'Há {count} nota(s) na pasta de destino que este dispositivo nunca leu.'**
  String remoteOverwritePending(int count);

  /// No description provided for @remoteOverwriteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Substituir as notas da pasta de destino?'**
  String get remoteOverwriteTitle;

  /// No description provided for @remoteOverwriteBody.
  ///
  /// In pt, this message translates to:
  /// **'Este dispositivo nunca leu {count} nota(s) na pasta de destino. Substituí-las envia a versão deste dispositivo por cima dessas cópias; no kDrive as versões anteriores ficam no histórico do ficheiro. Se as cópias remotas estiverem encriptadas, o kMemo pede primeiro a passphrase e continua a enviar encriptado.'**
  String remoteOverwriteBody(int count);

  /// No description provided for @remoteOverwriteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get remoteOverwriteConfirm;

  /// No description provided for @syncPhaseReading.
  ///
  /// In pt, this message translates to:
  /// **'A ler as notas'**
  String get syncPhaseReading;

  /// No description provided for @syncPhasePublishingDeletions.
  ///
  /// In pt, this message translates to:
  /// **'A publicar eliminações'**
  String get syncPhasePublishingDeletions;

  /// No description provided for @syncPhaseUploading.
  ///
  /// In pt, this message translates to:
  /// **'A enviar as notas'**
  String get syncPhaseUploading;

  /// No description provided for @syncPhaseReceivingImages.
  ///
  /// In pt, this message translates to:
  /// **'A receber as imagens'**
  String get syncPhaseReceivingImages;

  /// No description provided for @syncPhaseSendingImages.
  ///
  /// In pt, this message translates to:
  /// **'A enviar as imagens'**
  String get syncPhaseSendingImages;

  /// No description provided for @syncUndecryptableNotes.
  ///
  /// In pt, this message translates to:
  /// **'Há notas que não foi possível decifrar ({count}). Verifica a passphrase nas definições de sincronização.'**
  String syncUndecryptableNotes(int count);

  /// No description provided for @syncNewerVersionNotes.
  ///
  /// In pt, this message translates to:
  /// **'Há {count} nota(s) criadas por uma versão mais recente do kMemo. Atualiza a aplicação para as sincronizar.'**
  String syncNewerVersionNotes(int count);

  /// No description provided for @secretStoreUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível guardar a palavra-passe no gestor de segredos do sistema. Desbloqueia o gnome-keyring ou o KWallet e tenta outra vez.'**
  String get secretStoreUnavailable;

  /// No description provided for @syncBlockedNoPassphrase.
  ///
  /// In pt, this message translates to:
  /// **'A sincronização está bloqueada: a cifra está ativa mas falta a passphrase. As notas novas ficam só neste dispositivo.'**
  String get syncBlockedNoPassphrase;

  /// No description provided for @syncLog.
  ///
  /// In pt, this message translates to:
  /// **'Registo de sincronização'**
  String get syncLog;

  /// No description provided for @syncLogSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Copia o registo da sincronização, sem o conteúdo das notas.'**
  String get syncLogSubtitle;

  /// No description provided for @syncLogEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O registo ainda está vazio. Faz uma sincronização primeiro.'**
  String get syncLogEmpty;

  /// No description provided for @reportBugSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Reporte um bug, sugira uma funcionalidade ou deixe um comentário'**
  String get reportBugSubtitle;

  /// No description provided for @sharedNote.
  ///
  /// In pt, this message translates to:
  /// **'Nota partilhada'**
  String get sharedNote;

  /// No description provided for @copiedToClipboard.
  ///
  /// In pt, this message translates to:
  /// **'Copiado para a área de transferência'**
  String get copiedToClipboard;

  /// No description provided for @colorsTab.
  ///
  /// In pt, this message translates to:
  /// **'Cores'**
  String get colorsTab;

  /// No description provided for @imagesTab.
  ///
  /// In pt, this message translates to:
  /// **'Imagens'**
  String get imagesTab;

  /// No description provided for @noteSentToTrash.
  ///
  /// In pt, this message translates to:
  /// **'Nota enviada para a lixeira'**
  String get noteSentToTrash;

  /// No description provided for @trashRetention.
  ///
  /// In pt, this message translates to:
  /// **'Eliminação automática'**
  String get trashRetention;

  /// No description provided for @trashRetentionSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'As notas na lixeira são eliminadas definitivamente depois do tempo escolhido.'**
  String get trashRetentionSubtitle;

  /// No description provided for @trashRetentionNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get trashRetentionNever;

  /// No description provided for @trashRetentionWeek.
  ///
  /// In pt, this message translates to:
  /// **'7 dias'**
  String get trashRetentionWeek;

  /// No description provided for @trashRetentionMonth.
  ///
  /// In pt, this message translates to:
  /// **'30 dias'**
  String get trashRetentionMonth;

  /// No description provided for @trashRetentionQuarter.
  ///
  /// In pt, this message translates to:
  /// **'90 dias'**
  String get trashRetentionQuarter;

  /// No description provided for @noteSentToTrashAutoDelete.
  ///
  /// In pt, this message translates to:
  /// **'Nota enviada para a lixeira. É eliminada em {days} dias.'**
  String noteSentToTrashAutoDelete(String days);

  /// No description provided for @notesSentToTrashAutoDelete.
  ///
  /// In pt, this message translates to:
  /// **'{count} notas enviadas para a lixeira. São eliminadas em {days} dias.'**
  String notesSentToTrashAutoDelete(String count, String days);

  /// No description provided for @trashAutoDeleteHint.
  ///
  /// In pt, this message translates to:
  /// **'As notas na lixeira são eliminadas automaticamente após {days} dias.'**
  String trashAutoDeleteHint(String days);

  /// No description provided for @notesArchivedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} notas arquivadas'**
  String notesArchivedCount(String count);

  /// No description provided for @notesSentToTrashCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} notas enviadas para a lixeira'**
  String notesSentToTrashCount(String count);

  /// No description provided for @lastSyncJustNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora há pouco'**
  String get lastSyncJustNow;

  /// No description provided for @lastSyncMinutesAgo.
  ///
  /// In pt, this message translates to:
  /// **'Há {minutes} min'**
  String lastSyncMinutesAgo(String minutes);

  /// No description provided for @lastSyncHoursAgo.
  ///
  /// In pt, this message translates to:
  /// **'Há {hours} h'**
  String lastSyncHoursAgo(String hours);

  /// No description provided for @lastSyncNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get lastSyncNever;

  /// No description provided for @syncErrorWithDetail.
  ///
  /// In pt, this message translates to:
  /// **'Erro de sincronização: {error}'**
  String syncErrorWithDetail(String error);

  /// No description provided for @configSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao guardar configuração: {error}'**
  String configSaveError(String error);

  /// No description provided for @syncPartialFailure.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização concluída, mas {count} ficheiro(s) não puderam ser desencriptados. Verifique se a passphrase está correta.'**
  String syncPartialFailure(String count);

  /// No description provided for @activeSyncTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização ativa'**
  String get activeSyncTitle;

  /// No description provided for @inactiveSyncTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização desativada'**
  String get inactiveSyncTitle;

  /// No description provided for @configureRemoteSection.
  ///
  /// In pt, this message translates to:
  /// **'CONFIGURAR ARMAZENAMENTO REMOTO'**
  String get configureRemoteSection;

  /// No description provided for @selectDrive.
  ///
  /// In pt, this message translates to:
  /// **'Selecione um drive'**
  String get selectDrive;

  /// No description provided for @syncingNow.
  ///
  /// In pt, this message translates to:
  /// **'A sincronizar...'**
  String get syncingNow;

  /// No description provided for @syncNowButton.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar agora'**
  String get syncNowButton;

  /// No description provided for @selectedFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta selecionada: {name}'**
  String selectedFolder(String name);

  /// No description provided for @selectFolderToStoreNotes.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma pasta para guardar as notas'**
  String get selectFolderToStoreNotes;

  /// No description provided for @folderWord.
  ///
  /// In pt, this message translates to:
  /// **'Pasta'**
  String get folderWord;

  /// No description provided for @itemWord.
  ///
  /// In pt, this message translates to:
  /// **'Item'**
  String get itemWord;

  /// No description provided for @folderIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pasta (ID: {id})'**
  String folderIdLabel(String id);

  /// No description provided for @fileIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ficheiro (ID: {id})'**
  String fileIdLabel(String id);

  /// No description provided for @idLabel.
  ///
  /// In pt, this message translates to:
  /// **'ID: {id}'**
  String idLabel(String id);

  /// No description provided for @cannotCreateInFile.
  ///
  /// In pt, this message translates to:
  /// **'Não é possível criar pasta dentro de um ficheiro (tipo: {type}).'**
  String cannotCreateInFile(String type);

  /// No description provided for @errorListingFolder.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao listar pasta: {error}'**
  String errorListingFolder(String error);

  /// No description provided for @createInFolder.
  ///
  /// In pt, this message translates to:
  /// **'Criar dentro de: {name}'**
  String createInFolder(String name);

  /// No description provided for @errorCreatingFolderIn.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao criar pasta em \"{folder}\": {error}'**
  String errorCreatingFolderIn(String folder, String error);

  /// No description provided for @scopeDrive.
  ///
  /// In pt, this message translates to:
  /// **'Produtos kDrive'**
  String get scopeDrive;

  /// No description provided for @scopeUserInfo.
  ///
  /// In pt, this message translates to:
  /// **'Informações do perfil'**
  String get scopeUserInfo;

  /// No description provided for @scopeAccounts.
  ///
  /// In pt, this message translates to:
  /// **'Listar contas'**
  String get scopeAccounts;

  /// No description provided for @noValidAccount.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conta Infomaniak válida encontrada para este token.'**
  String get noValidAccount;

  /// No description provided for @errorDiscoveringAccounts.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao descobrir contas/drives: {error}'**
  String errorDiscoveringAccounts(String error);

  /// No description provided for @privateFolderEmpty.
  ///
  /// In pt, this message translates to:
  /// **'A pasta Private está vazia.'**
  String get privateFolderEmpty;

  /// No description provided for @errorListingPrivateFolder.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao listar pasta Private: {error}'**
  String errorListingPrivateFolder(String error);

  /// No description provided for @restore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar'**
  String get restore;

  /// No description provided for @updatedOn.
  ///
  /// In pt, this message translates to:
  /// **'Atualizado: {date}'**
  String updatedOn(String date);

  /// No description provided for @notesUnarchivedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} notas retiradas do arquivo'**
  String notesUnarchivedCount(String count);

  /// No description provided for @notesRestoredCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} notas restauradas'**
  String notesRestoredCount(String count);

  /// No description provided for @searchCounter.
  ///
  /// In pt, this message translates to:
  /// **'{current} de {total}'**
  String searchCounter(String current, String total);

  /// No description provided for @decryptionFailuresCount.
  ///
  /// In pt, this message translates to:
  /// **'{count} ficheiro(s) não puderam ser desencriptados. Verifique a passphrase.'**
  String decryptionFailuresCount(String count);

  /// No description provided for @widgetUntitled.
  ///
  /// In pt, this message translates to:
  /// **'Sem título'**
  String get widgetUntitled;

  /// No description provided for @widgetEmptyNote.
  ///
  /// In pt, this message translates to:
  /// **'Nota vazia'**
  String get widgetEmptyNote;

  /// No description provided for @widgetMore.
  ///
  /// In pt, this message translates to:
  /// **'Ver mais'**
  String get widgetMore;

  /// No description provided for @emptyNoteRejected.
  ///
  /// In pt, this message translates to:
  /// **'Nota vazia rejeitada'**
  String get emptyNoteRejected;

  /// No description provided for @languageSetting.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageSetting;

  /// No description provided for @system.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @editor.
  ///
  /// In pt, this message translates to:
  /// **'EDITOR'**
  String get editor;

  /// No description provided for @autoWrapLines.
  ///
  /// In pt, this message translates to:
  /// **'Quebra de linha automática'**
  String get autoWrapLines;

  /// No description provided for @autoWrapLinesSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desligada, cada linha fica numa só e desliza na horizontal.'**
  String get autoWrapLinesSubtitle;

  /// No description provided for @strikethroughChecked.
  ///
  /// In pt, this message translates to:
  /// **'Rasurar texto de itens marcados'**
  String get strikethroughChecked;

  /// No description provided for @strikethroughCheckedSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aplica-se aos itens marcados como concluídos.'**
  String get strikethroughCheckedSubtitle;

  /// No description provided for @previewLink.
  ///
  /// In pt, this message translates to:
  /// **'Pré-visualizar'**
  String get previewLink;

  /// No description provided for @linkCopied.
  ///
  /// In pt, this message translates to:
  /// **'Link copiado'**
  String get linkCopied;

  /// No description provided for @linkPreviewRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Pré-visualização removida'**
  String get linkPreviewRemoved;

  /// No description provided for @openLink.
  ///
  /// In pt, this message translates to:
  /// **'Abrir URL'**
  String get openLink;

  /// No description provided for @copyLink.
  ///
  /// In pt, this message translates to:
  /// **'Copiar URL'**
  String get copyLink;

  /// No description provided for @removePreview.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get removePreview;

  /// No description provided for @openLinkShort.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get openLinkShort;

  /// No description provided for @editLink.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get editLink;

  /// No description provided for @exportedToKdrive.
  ///
  /// In pt, this message translates to:
  /// **'Exportado para o kDrive'**
  String get exportedToKdrive;

  /// No description provided for @exportDocxToKdriveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao exportar para o kDrive'**
  String get exportDocxToKdriveFailed;

  /// No description provided for @exportDocxToCloud.
  ///
  /// In pt, this message translates to:
  /// **'Exportar .docx para a nuvem'**
  String get exportDocxToCloud;

  /// No description provided for @exportDocxToWebdav.
  ///
  /// In pt, this message translates to:
  /// **'Exportar .docx para o WebDAV'**
  String get exportDocxToWebdav;

  /// No description provided for @exportedToCloud.
  ///
  /// In pt, this message translates to:
  /// **'Exportado para a nuvem'**
  String get exportedToCloud;

  /// No description provided for @exportedToWebdav.
  ///
  /// In pt, this message translates to:
  /// **'Exportado para o WebDAV'**
  String get exportedToWebdav;

  /// No description provided for @exportDocxToCloudFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao exportar para a nuvem'**
  String get exportDocxToCloudFailed;

  /// No description provided for @exportDocxToWebdavFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao exportar para o WebDAV'**
  String get exportDocxToWebdavFailed;

  /// No description provided for @cloudNotConfigured.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum armazenamento remoto está configurado'**
  String get cloudNotConfigured;

  /// No description provided for @docxNotEncrypted.
  ///
  /// In pt, this message translates to:
  /// **'O ficheiro .docx não é cifrado.'**
  String get docxNotEncrypted;

  /// No description provided for @checkForUpdates.
  ///
  /// In pt, this message translates to:
  /// **'Verificar atualizações'**
  String get checkForUpdates;

  /// No description provided for @currentVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão atual: {version}'**
  String currentVersion(String version);

  /// No description provided for @upToDateMessage.
  ///
  /// In pt, this message translates to:
  /// **'Está a usar a versão mais recente ({version}).'**
  String upToDateMessage(String version);

  /// No description provided for @newVersionAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Nova versão disponível'**
  String get newVersionAvailable;

  /// No description provided for @newVersionMessage.
  ///
  /// In pt, this message translates to:
  /// **'A versão {version} está disponível. Está a usar a {current}.'**
  String newVersionMessage(String version, String current);

  /// No description provided for @downloadUpdate.
  ///
  /// In pt, this message translates to:
  /// **'Transferir'**
  String get downloadUpdate;

  /// No description provided for @viewReleasePage.
  ///
  /// In pt, this message translates to:
  /// **'Ver página da release'**
  String get viewReleasePage;

  /// No description provided for @later.
  ///
  /// In pt, this message translates to:
  /// **'Mais tarde'**
  String get later;

  /// No description provided for @updateCheckFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível verificar atualizações'**
  String get updateCheckFailed;

  /// No description provided for @releaseNotes.
  ///
  /// In pt, this message translates to:
  /// **'Notas da release'**
  String get releaseNotes;

  /// No description provided for @showLinkPreviews.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar pré-visualizações de links'**
  String get showLinkPreviews;

  /// No description provided for @showLinkPreviewsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Os cartões só são obtidos quando pedes a pré-visualização de um link.'**
  String get showLinkPreviewsSubtitle;

  /// No description provided for @enableEncryptionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ativar encriptação'**
  String get enableEncryptionTitle;

  /// No description provided for @enableEncryptionMessage.
  ///
  /// In pt, this message translates to:
  /// **'As notas locais serão encriptadas com a nova passphrase e reenviadas, substituindo as cópias remotas. As notas remotas serão descarregadas e desencriptadas.'**
  String get enableEncryptionMessage;

  /// No description provided for @disableEncryptionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desativar encriptação'**
  String get disableEncryptionTitle;

  /// No description provided for @disableEncryptionMessage.
  ///
  /// In pt, this message translates to:
  /// **'As notas locais serão reenviadas SEM encriptação, substituindo as cópias remotas encriptadas. As notas remotas serão descarregadas e guardadas localmente.'**
  String get disableEncryptionMessage;

  /// No description provided for @searchNotes.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar notas…'**
  String get searchNotes;

  /// No description provided for @noResults.
  ///
  /// In pt, this message translates to:
  /// **'Sem resultados'**
  String get noResults;

  /// No description provided for @sortBy.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por'**
  String get sortBy;

  /// No description provided for @sortAndFilter.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar e filtrar'**
  String get sortAndFilter;

  /// No description provided for @sortByUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Última alteração'**
  String get sortByUpdated;

  /// No description provided for @sortByCreated.
  ///
  /// In pt, this message translates to:
  /// **'Data de criação'**
  String get sortByCreated;

  /// No description provided for @sortByCustom.
  ///
  /// In pt, this message translates to:
  /// **'Ordem personalizada'**
  String get sortByCustom;

  /// No description provided for @ascending.
  ///
  /// In pt, this message translates to:
  /// **'Ascendente'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In pt, this message translates to:
  /// **'Descendente'**
  String get descending;

  /// No description provided for @pin.
  ///
  /// In pt, this message translates to:
  /// **'Fixar'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In pt, this message translates to:
  /// **'Desafixar'**
  String get unpin;

  /// No description provided for @widget.
  ///
  /// In pt, this message translates to:
  /// **'WIDGETS'**
  String get widget;

  /// No description provided for @widgetBackgroundTransparency.
  ///
  /// In pt, this message translates to:
  /// **'Transparência do fundo do widget'**
  String get widgetBackgroundTransparency;

  /// No description provided for @widgetCardTransparency.
  ///
  /// In pt, this message translates to:
  /// **'Transparência dos cards'**
  String get widgetCardTransparency;

  /// No description provided for @transparencyPercent.
  ///
  /// In pt, this message translates to:
  /// **'{value}%'**
  String transparencyPercent(int value);

  /// No description provided for @maintenanceSection.
  ///
  /// In pt, this message translates to:
  /// **'MANUTENÇÃO'**
  String get maintenanceSection;

  /// No description provided for @clearOldVersions.
  ///
  /// In pt, this message translates to:
  /// **'Limpar versões antigas'**
  String get clearOldVersions;

  /// No description provided for @clearOldVersionsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Apaga o histórico de versões guardado no kDrive. A versão atual de cada nota é mantida.'**
  String get clearOldVersionsSubtitle;

  /// No description provided for @clearOldVersionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Limpar versões antigas?'**
  String get clearOldVersionsTitle;

  /// No description provided for @clearOldVersionsMessage.
  ///
  /// In pt, this message translates to:
  /// **'Cada alteração guarda o conteúdo anterior como uma versão no kDrive. As versões antigas mantêm o conteúdo com que foram escritas, incluindo texto simples guardado antes de ativar a encriptação. Esta operação remove o histórico de todas as notas da pasta selecionada e mantém apenas a versão atual. Não pode ser desfeita no kMemo nem na aplicação web do kDrive.'**
  String get clearOldVersionsMessage;

  /// No description provided for @clearingVersions.
  ///
  /// In pt, this message translates to:
  /// **'A limpar versões antigas…'**
  String get clearingVersions;

  /// No description provided for @clearOldVersionsDone.
  ///
  /// In pt, this message translates to:
  /// **'Versões antigas removidas de {count} nota(s).'**
  String clearOldVersionsDone(int count);

  /// No description provided for @clearOldVersionsError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível limpar as versões: {error}'**
  String clearOldVersionsError(String error);

  /// No description provided for @webdavServerUrl.
  ///
  /// In pt, this message translates to:
  /// **'URL do servidor'**
  String get webdavServerUrl;

  /// No description provided for @webdavUsername.
  ///
  /// In pt, this message translates to:
  /// **'Utilizador'**
  String get webdavUsername;

  /// No description provided for @webdavPassword.
  ///
  /// In pt, this message translates to:
  /// **'Palavra-passe'**
  String get webdavPassword;

  /// No description provided for @webdavPasswordKeepHint.
  ///
  /// In pt, this message translates to:
  /// **'Deixe vazio para manter a palavra-passe guardada'**
  String get webdavPasswordKeepHint;

  /// No description provided for @webdavFolderLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pasta de destino'**
  String get webdavFolderLabel;

  /// No description provided for @webdavFolderHint.
  ///
  /// In pt, this message translates to:
  /// **'Caminho dentro do servidor, escolhido por ti. Exemplo: kmemo/notes.'**
  String get webdavFolderHint;

  /// No description provided for @webdavTestConnection.
  ///
  /// In pt, this message translates to:
  /// **'Testar ligação'**
  String get webdavTestConnection;

  /// No description provided for @webdavConnectionOk.
  ///
  /// In pt, this message translates to:
  /// **'Ligação estabelecida'**
  String get webdavConnectionOk;

  /// No description provided for @webdavConnectionTimeout.
  ///
  /// In pt, this message translates to:
  /// **'O servidor não respondeu em {seconds} segundos. Confirma o endereço, a porta e se o serviço está acessível.'**
  String webdavConnectionTimeout(int seconds);

  /// No description provided for @webdavConnectionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ligar: {error}'**
  String webdavConnectionFailed(String error);

  /// No description provided for @webdavConfigurationSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configuração guardada'**
  String get webdavConfigurationSaved;

  /// No description provided for @webdavRemoveConfiguration.
  ///
  /// In pt, this message translates to:
  /// **'Remover configuração'**
  String get webdavRemoveConfiguration;

  /// No description provided for @webdavMissingFields.
  ///
  /// In pt, this message translates to:
  /// **'Preenche a URL, o utilizador, a palavra-passe e a pasta de destino.'**
  String get webdavMissingFields;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @dangerZone.
  ///
  /// In pt, this message translates to:
  /// **'ZONA DE PERIGO'**
  String get dangerZone;

  /// No description provided for @deleteAllNotes.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar todas as notas'**
  String get deleteAllNotes;

  /// No description provided for @deleteAllNotesSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Remove definitivamente todas as notas deste dispositivo. Nada é eliminado no servidor.'**
  String get deleteAllNotesSubtitle;

  /// No description provided for @deleteAllNotesConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar todas as notas?'**
  String get deleteAllNotesConfirmTitle;

  /// No description provided for @deleteAllNotesConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Todas as notas deste dispositivo são removidas, incluindo as arquivadas e as da lixeira. Nada é enviado para o servidor: as notas já sincronizadas ficam lá e voltam na próxima sincronização. Isto não pode ser anulado.'**
  String get deleteAllNotesConfirmBody;

  /// No description provided for @deleteAllNotesConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar todas'**
  String get deleteAllNotesConfirmAction;

  /// No description provided for @allNotesDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Todas as notas foram eliminadas.'**
  String get allNotesDeleted;

  /// No description provided for @deleteAllData.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar todos os dados da aplicação'**
  String get deleteAllData;

  /// No description provided for @deleteAllDataSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Remove as notas, as definições, a configuração de sincronização e as caches deste dispositivo.'**
  String get deleteAllDataSubtitle;

  /// No description provided for @deleteAllDataConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar todos os dados?'**
  String get deleteAllDataConfirmTitle;

  /// No description provided for @deleteAllDataConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Remove todas as notas, as definições da aplicação, a configuração de sincronização (token e frase-passe) e as caches deste dispositivo. As notas já sincronizadas ficam no servidor. Isto não pode ser anulado.'**
  String get deleteAllDataConfirmBody;

  /// No description provided for @deleteAllDataConfirmAction.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar tudo'**
  String get deleteAllDataConfirmAction;

  /// No description provided for @allDataDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Dados da aplicação eliminados.'**
  String get allDataDeleted;

  /// No description provided for @showLastSyncHint.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar a última sincronização ao puxar'**
  String get showLastSyncHint;

  /// No description provided for @showLastSyncHintSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparece enquanto puxas a lista e desaparece ao largar.'**
  String get showLastSyncHintSubtitle;

  /// No description provided for @syncOnOpen.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar ao abrir'**
  String get syncOnOpen;

  /// No description provided for @syncOnOpenSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincroniza quando a app arranca ou volta ao primeiro plano. Não pede a passphrase.'**
  String get syncOnOpenSubtitle;

  /// No description provided for @images.
  ///
  /// In pt, this message translates to:
  /// **'IMAGENS'**
  String get images;

  /// No description provided for @imageMaxSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho máximo das imagens'**
  String get imageMaxSize;

  /// No description provided for @imageMaxSizeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'As imagens maiores são reduzidas antes de serem anexadas.'**
  String get imageMaxSizeSubtitle;

  /// No description provided for @imageResizeMode.
  ///
  /// In pt, this message translates to:
  /// **'Reduzir imagens grandes'**
  String get imageResizeMode;

  /// No description provided for @imageResizeModeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Redimensionar imagens grandes antes de as adicionar às notas, reduzindo o tamanho dos ficheiros armazenados.'**
  String get imageResizeModeSubtitle;

  /// No description provided for @imageResizeAsk.
  ///
  /// In pt, this message translates to:
  /// **'Perguntar'**
  String get imageResizeAsk;

  /// No description provided for @imageResizeAlways.
  ///
  /// In pt, this message translates to:
  /// **'Reduzir'**
  String get imageResizeAlways;

  /// No description provided for @imageResizeNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get imageResizeNever;

  /// No description provided for @imageOrphanRetention.
  ///
  /// In pt, this message translates to:
  /// **'Apagar imagens não usadas'**
  String get imageOrphanRetention;

  /// No description provided for @imageOrphanRetentionSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'As imagens que nenhuma nota usa são apagadas do servidor depois deste prazo, no fim de uma sincronização completa.'**
  String get imageOrphanRetentionSubtitle;

  /// No description provided for @imageOrphanRetentionNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get imageOrphanRetentionNever;

  /// No description provided for @imageOrphanRetentionDay.
  ///
  /// In pt, this message translates to:
  /// **'24 horas'**
  String get imageOrphanRetentionDay;

  /// No description provided for @imageOrphanRetentionWeek.
  ///
  /// In pt, this message translates to:
  /// **'7 dias'**
  String get imageOrphanRetentionWeek;

  /// No description provided for @imageOrphanRetentionMonth.
  ///
  /// In pt, this message translates to:
  /// **'30 dias'**
  String get imageOrphanRetentionMonth;

  /// No description provided for @imageCleanupNow.
  ///
  /// In pt, this message translates to:
  /// **'Limpar imagens não usadas agora'**
  String get imageCleanupNow;

  /// No description provided for @imageCleanupNowSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Apaga já as imagens que nenhuma nota usa, sem esperar pelo prazo.'**
  String get imageCleanupNowSubtitle;

  /// No description provided for @imageCleanupConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Limpar imagens não usadas?'**
  String get imageCleanupConfirmTitle;

  /// No description provided for @imageCleanupConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'As imagens que nenhuma nota usa são apagadas do servidor e do dispositivo. Esta ação não pode ser anulada.'**
  String get imageCleanupConfirmBody;

  /// No description provided for @imageCleanupDone.
  ///
  /// In pt, this message translates to:
  /// **'Imagens apagadas: {count}.'**
  String imageCleanupDone(int count);

  /// No description provided for @imageCleanupNothing.
  ///
  /// In pt, this message translates to:
  /// **'Não há imagens para apagar.'**
  String get imageCleanupNothing;

  /// No description provided for @imageCleanupBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Há notas que este dispositivo não conseguiu ler. Resolve a sincronização antes de apagar imagens.'**
  String get imageCleanupBlocked;

  /// No description provided for @resizeImageTitle.
  ///
  /// In pt, this message translates to:
  /// **'Imagem grande'**
  String get resizeImageTitle;

  /// No description provided for @resizeImageBody.
  ///
  /// In pt, this message translates to:
  /// **'Está prestes a anexar uma imagem grande ({width}x{height} pixels). Quer reduzi-la para {max} pixels antes de anexar?'**
  String resizeImageBody(String width, String height, String max);

  /// No description provided for @resizeImagesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Imagens grandes'**
  String get resizeImagesTitle;

  /// No description provided for @resizeImagesBody.
  ///
  /// In pt, this message translates to:
  /// **'Está prestes a anexar {count} imagens grandes. Quer reduzi-las todas para {max} pixels antes de anexar?'**
  String resizeImagesBody(String count, String max);

  /// No description provided for @imagesAttachFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível anexar {count} imagens.'**
  String imagesAttachFailed(String count);

  /// No description provided for @resizeImageConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Reduzir'**
  String get resizeImageConfirm;

  /// No description provided for @resizeImageKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter original'**
  String get resizeImageKeep;

  /// No description provided for @imageAttachFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível anexar a imagem.'**
  String get imageAttachFailed;

  /// No description provided for @imageUnsupported.
  ///
  /// In pt, this message translates to:
  /// **'Formato de imagem não suportado.'**
  String get imageUnsupported;

  /// No description provided for @imageTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'Imagem demasiado grande.'**
  String get imageTooLarge;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
