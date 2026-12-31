// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get discoveringDrives => 'Descubriendo drives...';

  @override
  String get discoveringFolders => 'Descubriendo carpetas...';

  @override
  String get add => 'Añadir';

  @override
  String get addLink => 'Añadir enlace';

  @override
  String get addImageFromGallery => 'Añadir imágenes de la galería';

  @override
  String get addLinkLower => 'Añadir enlace';

  @override
  String get toggleCheckboxes => 'Alternar casillas';

  @override
  String get remoteStorage => 'Almacenamiento remoto';

  @override
  String get archive => 'Archivar';

  @override
  String get archiveScreen => 'Archivo';

  @override
  String get passphrasesDoNotMatch => 'Las passphrases no coinciden';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get exportDocxToKdrive => 'Exportar .docx a kDrive';

  @override
  String get create => 'Crear';

  @override
  String get createNewFolder => 'Crear nueva carpeta';

  @override
  String get settings => 'Ajustes';

  @override
  String get generalTitle => 'General';

  @override
  String get generalTitleSubtitle => 'Idioma, fechas y papelera';

  @override
  String get syncTitleSubtitle => 'Almacenamiento remoto y registro';

  @override
  String get appearanceTitle => 'Apariencia';

  @override
  String get appearanceTitleSubtitle => 'Tema y transparencia del widget';

  @override
  String get editorTitle => 'Editor y notas';

  @override
  String get editorTitleSubtitle => 'Editor, imágenes y limpieza';

  @override
  String get dateFormat => 'Formato de fecha';

  @override
  String get dateFormatSubtitle =>
      'Se aplica a las tarjetas de las notas, al editor y al estado de la sincronización.';

  @override
  String get timeFormat => 'Formato de hora';

  @override
  String get timeFormatSubtitle =>
      'Se aplica a las tarjetas de las notas, al editor y al estado de la sincronización.';

  @override
  String get formatAutomatic => 'Automático';

  @override
  String get dateDayMonthYear => 'DD/MM/AAAA';

  @override
  String get dateMonthDayYear => 'MM/DD/AAAA';

  @override
  String get dateYearMonthDay => 'AAAA-MM-DD';

  @override
  String get time24h => '24 horas';

  @override
  String get time12h => '12 horas';

  @override
  String get disableSync => 'Desactivar sincronización';

  @override
  String get kdriveDrive => 'Drive kDrive';

  @override
  String get delete => 'Eliminar';

  @override
  String get deletePermanently => 'Eliminar definitivamente';

  @override
  String get deleteNote => 'Eliminar nota';

  @override
  String get cannotBeUndone => 'Esta acción no se puede deshacer.';

  @override
  String get encryptNotes => 'Cifrar notas';

  @override
  String get send => 'Enviar';

  @override
  String get sendFeedback => 'Enviar comentarios';

  @override
  String get chooseKdriveDrive => 'Elegir drive kDrive';

  @override
  String get noteWillBeMovedToTrash =>
      'Esta nota se moverá a la papelera. ¿Continuar?';

  @override
  String get makeCopy => 'Hacer copia';

  @override
  String get makeCopy2 => 'Hacer copia';

  @override
  String get recordAudioNote => 'Grabar nota de audio';

  @override
  String get ignore => 'Ignorar';

  @override
  String get enterFolderName => 'Introduce un nombre de carpeta';

  @override
  String get enterPassphrase => 'Introduce una passphrase';

  @override
  String get clearCheckboxes => 'Limpiar casillas';

  @override
  String get trash => 'Papelera';

  @override
  String get findInNote => 'Buscar en la nota';

  @override
  String get noteArchived => 'Nota archivada';

  @override
  String get noteEncryptedInCloud => 'Nota cifrada en la nube';

  @override
  String get noteRestored => 'Nota restaurada';

  @override
  String get notes => 'Notas';

  @override
  String get couldNotDecrypt => 'No se pudo descifrar';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Código abierto';

  @override
  String get tags => 'Etiquetas';

  @override
  String get addTag => 'Añadir etiqueta';

  @override
  String get createTag => 'Crear';

  @override
  String get searchTags => 'Buscar etiquetas…';

  @override
  String get newTag => 'Nueva etiqueta';

  @override
  String get editTag => 'Editar etiqueta';

  @override
  String get tagName => 'Nombre';

  @override
  String get tagNameHint => 'Nombre de la etiqueta';

  @override
  String get tagColor => 'Color';

  @override
  String get noColor => 'Sin color';

  @override
  String get noTags => 'Aún no hay etiquetas.';

  @override
  String get allNotes => 'Todas las notas';

  @override
  String get filterByTag => 'Filtrar por etiqueta';

  @override
  String noNotesWithTag(String name) {
    return 'Ninguna nota con la etiqueta $name.';
  }

  @override
  String get showTags => 'Mostrar etiquetas';

  @override
  String get hideTags => 'Ocultar etiquetas';

  @override
  String get deleteTag => 'Eliminar etiqueta';

  @override
  String get tagExists => 'Esa etiqueta ya existe.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '1 nota',
      zero: 'Sin notas',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta etiqueta se quitará de $count notas.',
      one: 'Esta etiqueta se quitará de 1 nota.',
      zero: 'Esta etiqueta no está en ninguna nota.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Licencias';

  @override
  String get licensesPageTitle => 'Licencias de código abierto';

  @override
  String get searchLicenses => 'Buscar licencias…';

  @override
  String get noLicensesFound => 'No se encontraron licencias.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bibliotecas',
      one: '1 biblioteca',
      zero: 'Sin bibliotecas',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licencias',
      one: '1 licencia',
      zero: 'Sin licencias',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Passphrase de cifrado';

  @override
  String get folderCreatedSuccessfully => 'Carpeta creada con éxito';

  @override
  String get removeFromArchive => 'Quitar del archivo';

  @override
  String get sync => 'Sincronizar';

  @override
  String get syncTitle => 'Sincronización';

  @override
  String syncCompletedWithCount(int count) {
    return 'Sincronización completada: $count nota(s) sincronizada(s).';
  }

  @override
  String get syncUpToDate => 'Todo actualizado.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Sincronización completada: $count nota(s) eliminada(s).';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Sincronización completada: $synced sincronizada(s), $deleted eliminada(s).';
  }

  @override
  String get theme => 'Tema';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get infomaniakToken => 'Token de Infomaniak';

  @override
  String get version => 'Versión';

  @override
  String get lastEdited => 'Última edición';

  @override
  String get undo => 'Deshacer';

  @override
  String get pasteTokenHere => 'Pega el token aquí';

  @override
  String get confirmPassphrase => 'Confirmar passphrase';

  @override
  String get listItem => 'Elemento de lista';

  @override
  String get findText => 'Buscar texto';

  @override
  String get newFolderName => 'Nombre de la nueva carpeta';

  @override
  String get folderName => 'Nombre de carpeta';

  @override
  String get note => 'Nota';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Título';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'Esta nota está cifrada en la nube. Introduce la passphrase usada.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'La configuración compartida de las etiquetas está cifrada en la nube. Introduce la passphrase usada.';

  @override
  String get tagConfigEncryptedInCloud => 'Configuración cifrada en la nube';

  @override
  String get afterTwoAttempts =>
      'Tras dos intentos no se pudo descifrar la nota. ¿Eliminar la nota remota?';

  @override
  String get drive => 'Drive';

  @override
  String get destinationFolder => 'Carpeta de destino';

  @override
  String get encryption => 'Cifrado';

  @override
  String get active => 'Activa';

  @override
  String get inactive => 'Inactiva';

  @override
  String get lastSync => 'Última sincronización';

  @override
  String get configureRemoteStorage =>
      'Configura un almacenamiento remoto para sincronizar tus notas.';

  @override
  String get generateTokenAtManager =>
      'Genera un token en manager.infomaniak.com';

  @override
  String get noKdriveInAccount =>
      'No hay drive kDrive en esta cuenta. Activa kDrive en manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Cifra las notas en el cliente antes de enviarlas a la nube';

  @override
  String get stepsToConfigure => 'Pasos para configurar:';

  @override
  String get step1EnterToken => '1. Introduce el token de Infomaniak';

  @override
  String get step2SelectDrive => '2. Selecciona el drive kDrive';

  @override
  String get step3SelectFolder => '3. Selecciona la carpeta de destino';

  @override
  String get step4ClickSync =>
      '4. Haz clic en \"Sincronizar ahora\" para guardar la configuración y sincronizar las notas';

  @override
  String get generateTokenWithScopes =>
      'Genera un token en manager.infomaniak.com con los siguientes scopes:';

  @override
  String get definePassphrase =>
      'Define una passphrase para cifrar tus notas. Sin ella los datos no se pueden recuperar.';

  @override
  String get emptyFolder => 'Carpeta vacía';

  @override
  String get trashIsEmpty => 'La papelera está vacía.';

  @override
  String get language => 'IDIOMA';

  @override
  String get reportProblem => 'INFORMAR';

  @override
  String get about => 'ACERCA DE';

  @override
  String get noArchivedNotes => 'Ninguna nota archivada.';

  @override
  String get noteRemovedFromArchive => 'Nota retirada del archivo';

  @override
  String get noActiveNotes => 'Ninguna nota activa';

  @override
  String get onboardingWelcomeTitle => 'Bienvenido a kMemo';

  @override
  String get onboardingWelcomeBody =>
      'Tus notas se guardan en este dispositivo. La sincronización con kDrive o WebDAV es opcional, pero sin copia de seguridad ni sincronización, desinstalar la aplicación las elimina.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'Tus notas se guardan en este dispositivo. La sincronización con kDrive o WebDAV es opcional y, en Linux, desinstalar la aplicación no las elimina.';

  @override
  String get onboardingCreateTitle => 'Crear y compartir notas';

  @override
  String get onboardingCreateBody =>
      'Escribe texto y listas de tareas y añade imágenes. Todo se guarda automáticamente.';

  @override
  String get onboardingShareBody =>
      'Comparte notas e imágenes con otras aplicaciones y comparte textos e imágenes con kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'En Linux, Enviar copia el texto de la nota al portapapeles. Recibir contenido compartido y usar el widget solo están disponibles en Android.';

  @override
  String get onboardingOrganizeTitle => 'Organizar y personalizar';

  @override
  String get onboardingOrganizeBody =>
      'Filtra las notas por etiqueta y elige un color o una imagen de fondo para cada una.';

  @override
  String get onboardingWidgetTitle => 'Notas en la pantalla de inicio';

  @override
  String get onboardingWidgetBody =>
      'En Android, añade el widget de kMemo a la pantalla de inicio. Así abres una nota o creas una nueva con un toque.';

  @override
  String get onboardingProtectTitle => 'Proteger las notas';

  @override
  String get onboardingProtectBody =>
      'Con la sincronización activa, los cambios se envían automáticamente. Para sincronizarlo todo al momento, toca el icono de la nube o desliza la lista hacia abajo. También puedes activar “Sincronizar al abrir”.';

  @override
  String get onboardingBackupBody =>
      'Puedes activar el cifrado de extremo a extremo con una frase de contraseña: las notas se protegen antes de salir del dispositivo. Para una copia de seguridad completa, exporta un archivo .kmbak con las notas, etiquetas e imágenes, protegido con una frase de contraseña si quieres.';

  @override
  String get onboardingFeedbackTitle => 'Cuéntanos qué opinas';

  @override
  String get onboardingFeedbackBody =>
      '¿Tienes una idea, has encontrado un problema o quieres dejar un comentario? Ve a Ajustes → Enviar comentarios y cuéntanoslo. Tus sugerencias ayudan a mejorar kMemo.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingStart => 'Empezar a escribir';

  @override
  String get onboardingClose => 'Cerrar';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get howItWorks => 'Cómo funciona kMemo';

  @override
  String get howItWorksSubtitle => 'Repasar las funciones principales';

  @override
  String get emptyHomeTitle => 'Aún no tienes notas';

  @override
  String get emptyHomeBody => 'Toca Nueva nota para escribir la primera.';

  @override
  String get newNote => 'Nueva nota';

  @override
  String get voiceRecording => 'Grabación de voz';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle => 'Sincroniza tus notas con kDrive o WebDAV';

  @override
  String get syncAutomaticHint =>
      'Las notas se envían automáticamente después de cada cambio. Los cambios hechos en otros dispositivos no se descargan automáticamente: desliza la lista de notas hacia abajo o usa el botón de sincronización de la pantalla principal para recibirlos.';

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get backupSubtitle =>
      'Guardar todas las notas en un archivo, o restaurar una copia';

  @override
  String get backupIntro =>
      'Una copia local de las notas en un solo archivo. No es una sincronización.';

  @override
  String get backupExport => 'Exportar una copia';

  @override
  String get backupExportSubtitle => 'Elegir qué incluir y dónde guardarla';

  @override
  String get backupImport => 'Importar una copia';

  @override
  String get backupImportSubtitle => 'Restaurar desde un archivo .kmbak';

  @override
  String get backupIncludeImages => 'Incluir las imágenes';

  @override
  String get backupProtect => 'Proteger con una frase de paso';

  @override
  String get backupPassphrase => 'Frase de paso';

  @override
  String get backupPassphraseConfirm => 'Repetir la frase de paso';

  @override
  String get backupPassphraseEmpty => 'La frase de paso no puede estar vacía.';

  @override
  String get backupPassphraseMismatch => 'Las frases de paso no coinciden.';

  @override
  String get backupPassphraseRequired =>
      'Esta copia está cifrada. Introduce su frase de paso.';

  @override
  String get backupWrongPassphrase =>
      'La frase de paso es incorrecta o el archivo está dañado.';

  @override
  String get backupInvalidFile => 'Este archivo no es una copia de kMemo.';

  @override
  String get backupNewerVersion =>
      'Esta copia fue creada por una versión más reciente de kMemo.';

  @override
  String get backupTooLarge => 'El archivo es demasiado grande para abrirlo.';

  @override
  String get backupEmpty => 'La copia no tiene notas.';

  @override
  String get backupExportDone => 'Copia creada.';

  @override
  String get backupExportFailed => 'No se pudo crear la copia.';

  @override
  String get backupImportTitle => '¿Importar la copia?';

  @override
  String get backupImportMerge => 'Añadir a las notas actuales';

  @override
  String get backupImportMergeHint =>
      'Las notas actuales se quedan. Una nota repetida se añade como copia.';

  @override
  String get backupImportReplace => 'Sustituir las notas de este dispositivo';

  @override
  String get backupImportReplaceHint =>
      'Las notas de este dispositivo se eliminan y se sustituyen por la copia.';

  @override
  String get backupImportReplaceConfirm => '¿Sustituir todas las notas?';

  @override
  String get backupImportReplaceConfirmBody =>
      'Las notas de este dispositivo se eliminan. El archivo, la papelera y las etiquetas de la copia pasan a ser los de esta instalación.';

  @override
  String get backupImportSyncWarning =>
      'Las notas importadas se subirán en la próxima sincronización.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '1 nota',
      zero: 'Sin notas',
    );
    return '$_temp0';
  }

  @override
  String backupCountImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes',
      one: '1 imagen',
      zero: 'Sin imágenes',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Importación terminada';

  @override
  String get backupImportFailed => 'No se pudo importar la copia.';

  @override
  String get backupNotesLabel => 'Notas';

  @override
  String get backupCopiesLabel => 'Copias';

  @override
  String get backupImagesLabel => 'Imágenes';

  @override
  String get backupShareTitle => 'Copia de kMemo';

  @override
  String get backupExportProgress => 'Creando la copia…';

  @override
  String get backupImportProgress => 'Importando la copia…';

  @override
  String remoteOverwritePending(int count) {
    return '$count nota(s) en la carpeta de destino nunca fueron leídas por este dispositivo.';
  }

  @override
  String get remoteOverwriteTitle =>
      '¿Sustituir las notas de la carpeta de destino?';

  @override
  String remoteOverwriteBody(int count) {
    return 'Este dispositivo nunca ha leído $count nota(s) de la carpeta de destino. Sustituirlas sube la versión de este dispositivo sobre esas copias; en kDrive las anteriores quedan en el historial del archivo. Si las copias remotas están cifradas, kMemo pide primero la frase de paso y sigue subiendo cifrado.';
  }

  @override
  String get remoteOverwriteConfirm => 'Sustituir';

  @override
  String get syncPhaseReading => 'Leyendo las notas';

  @override
  String get syncPhasePublishingDeletions => 'Publicando eliminaciones';

  @override
  String get syncPhaseUploading => 'Enviando las notas';

  @override
  String get syncPhaseReceivingImages => 'Recibiendo las imágenes';

  @override
  String get syncPhaseSendingImages => 'Enviando las imágenes';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Algunas notas no se pudieron descifrar ($count). Comprueba la contraseña en los ajustes de sincronización.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return '$count nota(s) fueron creadas por una versión más reciente de kMemo. Actualiza la aplicación para sincronizarlas.';
  }

  @override
  String get secretStoreUnavailable =>
      'No se pudo guardar la contraseña en el llavero del sistema. Desbloquea gnome-keyring o KWallet e inténtalo de nuevo.';

  @override
  String get syncBlockedNoPassphrase =>
      'La sincronización está bloqueada: el cifrado está activo pero falta la contraseña. Las notas nuevas se quedan solo en este dispositivo.';

  @override
  String get syncLog => 'Registro de sincronización';

  @override
  String get syncLogSubtitle =>
      'Copia el registro de la sincronización, sin el contenido de las notas.';

  @override
  String get syncLogEmpty => 'El registro está vacío. Sincroniza primero.';

  @override
  String get reportBugSubtitle =>
      'Reporta un error, sugiere una función o deja un comentario';

  @override
  String get sharedNote => 'Nota compartida';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get colorsTab => 'Colores';

  @override
  String get imagesTab => 'Imágenes';

  @override
  String get noteSentToTrash => 'Nota enviada a la papelera';

  @override
  String get trashRetention => 'Eliminación automática';

  @override
  String get trashRetentionSubtitle =>
      'Las notas de la papelera se eliminan definitivamente después del tiempo elegido.';

  @override
  String get trashRetentionNever => 'Nunca';

  @override
  String get trashRetentionWeek => '7 días';

  @override
  String get trashRetentionMonth => '30 días';

  @override
  String get trashRetentionQuarter => '90 días';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Nota movida a la papelera. Se elimina en $days días.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count notas movidas a la papelera. Se eliminan en $days días.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'Las notas de la papelera se eliminan automáticamente después de $days días.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count notas archivadas';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count notas enviadas a la papelera';
  }

  @override
  String get lastSyncJustNow => 'Hace un momento';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return 'Hace $minutes min';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return 'Hace $hours h';
  }

  @override
  String get lastSyncNever => 'Nunca';

  @override
  String syncErrorWithDetail(String error) {
    return 'Error de sincronización: $error';
  }

  @override
  String configSaveError(String error) {
    return 'Error al guardar la configuración: $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Sincronización completada, pero $count archivo(s) no se pudieron descifrar. Comprueba que la passphrase es correcta.';
  }

  @override
  String get activeSyncTitle => 'Sincronización activa';

  @override
  String get inactiveSyncTitle => 'Sincronización desactivada';

  @override
  String get configureRemoteSection => 'CONFIGURAR ALMACENAMIENTO REMOTO';

  @override
  String get selectDrive => 'Selecciona un drive';

  @override
  String get syncingNow => 'Sincronizando...';

  @override
  String get syncNowButton => 'Sincronizar ahora';

  @override
  String selectedFolder(String name) {
    return 'Carpeta seleccionada: $name';
  }

  @override
  String get selectFolderToStoreNotes =>
      'Selecciona una carpeta para guardar las notas';

  @override
  String get folderWord => 'Carpeta';

  @override
  String get itemWord => 'Elemento';

  @override
  String folderIdLabel(String id) {
    return 'Carpeta (ID: $id)';
  }

  @override
  String fileIdLabel(String id) {
    return 'Archivo (ID: $id)';
  }

  @override
  String idLabel(String id) {
    return 'ID: $id';
  }

  @override
  String cannotCreateInFile(String type) {
    return 'No se puede crear una carpeta dentro de un archivo (tipo: $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Error al listar la carpeta: $error';
  }

  @override
  String createInFolder(String name) {
    return 'Crear dentro de: $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Error al crear la carpeta en \"$folder\": $error';
  }

  @override
  String get scopeDrive => 'Productos kDrive';

  @override
  String get scopeUserInfo => 'Información del perfil';

  @override
  String get scopeAccounts => 'Listar cuentas';

  @override
  String get noValidAccount =>
      'No se ha encontrado ninguna cuenta de Infomaniak válida para este token.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Error al detectar cuentas/drives: $error';
  }

  @override
  String get privateFolderEmpty => 'La carpeta Private está vacía.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Error al listar la carpeta Private: $error';
  }

  @override
  String get restore => 'Restaurar';

  @override
  String updatedOn(String date) {
    return 'Actualizado: $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count notas retiradas del archivo';
  }

  @override
  String notesRestoredCount(String count) {
    return '$count notas restauradas';
  }

  @override
  String searchCounter(String current, String total) {
    return '$current de $total';
  }

  @override
  String decryptionFailuresCount(String count) {
    return '$count archivo(s) no se pudieron descifrar. Comprueba la passphrase.';
  }

  @override
  String get widgetUntitled => 'Sin título';

  @override
  String get widgetEmptyNote => 'Nota vacía';

  @override
  String get widgetMore => 'Ver más';

  @override
  String get emptyNoteRejected => 'Nota vacía rechazada';

  @override
  String get languageSetting => 'Idioma';

  @override
  String get system => 'Sistema';

  @override
  String get editor => 'EDITOR';

  @override
  String get autoWrapLines => 'Salto de línea automático';

  @override
  String get autoWrapLinesSubtitle =>
      'Desactivada, cada línea queda en una sola y se desplaza en horizontal.';

  @override
  String get strikethroughChecked => 'Tachar elementos marcados';

  @override
  String get strikethroughCheckedSubtitle =>
      'Se aplica a los elementos marcados como hechos.';

  @override
  String get previewLink => 'Vista previa';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String get linkPreviewRemoved => 'Vista previa eliminada';

  @override
  String get openLink => 'Abrir URL';

  @override
  String get copyLink => 'Copiar URL';

  @override
  String get removePreview => 'Eliminar';

  @override
  String get openLinkShort => 'Abrir';

  @override
  String get editLink => 'Editar';

  @override
  String get exportedToKdrive => 'Exportado a kDrive';

  @override
  String get exportDocxToKdriveFailed => 'Error al exportar a kDrive';

  @override
  String get exportDocxToCloud => 'Exportar .docx a la nube';

  @override
  String get exportDocxToWebdav => 'Exportar .docx a WebDAV';

  @override
  String get exportedToCloud => 'Exportado a la nube';

  @override
  String get exportedToWebdav => 'Exportado a WebDAV';

  @override
  String get exportDocxToCloudFailed => 'Error al exportar a la nube';

  @override
  String get exportDocxToWebdavFailed => 'Error al exportar a WebDAV';

  @override
  String get cloudNotConfigured =>
      'No hay ningún almacenamiento remoto configurado';

  @override
  String get docxNotEncrypted => 'El archivo .docx no está cifrado.';

  @override
  String get checkForUpdates => 'Buscar actualizaciones';

  @override
  String currentVersion(String version) {
    return 'Versión actual: $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'Estás usando la versión más reciente ($version).';
  }

  @override
  String get newVersionAvailable => 'Nueva versión disponible';

  @override
  String newVersionMessage(String version, String current) {
    return 'La versión $version está disponible. Estás usando $current.';
  }

  @override
  String get downloadUpdate => 'Descargar';

  @override
  String get viewReleasePage => 'Ver página de release';

  @override
  String get later => 'Más tarde';

  @override
  String get updateCheckFailed =>
      'No se pudieron verificar las actualizaciones';

  @override
  String get releaseNotes => 'Notas de la versión';

  @override
  String get showLinkPreviews => 'Mostrar vistas previas de enlaces';

  @override
  String get showLinkPreviewsSubtitle =>
      'Las tarjetas solo se obtienen cuando pides la vista previa de un enlace.';

  @override
  String get enableEncryptionTitle => 'Activar cifrado';

  @override
  String get enableEncryptionMessage =>
      'Tus notas locales se cifrarán con la nueva contraseña y se volverán a subir, sustituyendo las copias remotas. Las notas remotas se descargarán y descifrarán.';

  @override
  String get disableEncryptionTitle => 'Desactivar cifrado';

  @override
  String get disableEncryptionMessage =>
      'Tus notas locales se volverán a subir SIN cifrado, sustituyendo las copias remotas cifradas. Las notas remotas se descargarán y se guardarán localmente.';

  @override
  String get searchNotes => 'Buscar notas…';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortAndFilter => 'Ordenar y filtrar';

  @override
  String get sortByUpdated => 'Última modificación';

  @override
  String get sortByCreated => 'Fecha de creación';

  @override
  String get sortByCustom => 'Orden personalizado';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency =>
      'Transparencia del fondo del widget';

  @override
  String get widgetCardTransparency => 'Transparencia de las tarjetas';

  @override
  String transparencyPercent(int value) {
    return '$value%';
  }

  @override
  String get maintenanceSection => 'MANTENIMIENTO';

  @override
  String get clearOldVersions => 'Borrar versiones antiguas';

  @override
  String get clearOldVersionsSubtitle =>
      'Elimina el historial de versiones guardado en kDrive. Se mantiene la versión actual de cada nota.';

  @override
  String get clearOldVersionsTitle => '¿Borrar las versiones antiguas?';

  @override
  String get clearOldVersionsMessage =>
      'Cada cambio guarda el contenido anterior como una versión en kDrive. Las versiones antiguas conservan el contenido con el que se escribieron, incluido el texto sin cifrar guardado antes de activar el cifrado. Esta operación elimina el historial de todas las notas de la carpeta seleccionada y mantiene solo la versión actual. No se puede deshacer en kMemo ni en la aplicación web de kDrive.';

  @override
  String get clearingVersions => 'Borrando versiones antiguas…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Versiones antiguas eliminadas de $count nota(s).';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'No se pudieron borrar las versiones: $error';
  }

  @override
  String get webdavServerUrl => 'URL del servidor';

  @override
  String get webdavUsername => 'Usuario';

  @override
  String get webdavPassword => 'Contraseña';

  @override
  String get webdavPasswordKeepHint =>
      'Déjalo vacío para mantener la contraseña guardada';

  @override
  String get webdavFolderLabel => 'Carpeta de destino';

  @override
  String get webdavFolderHint =>
      'Ruta dentro del servidor, elegida por ti. Ejemplo: kmemo/notes.';

  @override
  String get webdavTestConnection => 'Probar conexión';

  @override
  String get webdavConnectionOk => 'Conexión establecida';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'El servidor no respondió en $seconds segundos. Comprueba la dirección, el puerto y que el servicio sea accesible.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'No se pudo conectar: $error';
  }

  @override
  String get webdavConfigurationSaved => 'Configuración guardada';

  @override
  String get webdavRemoveConfiguration => 'Eliminar configuración';

  @override
  String get webdavMissingFields =>
      'Rellena la URL, el usuario, la contraseña y la carpeta de destino.';

  @override
  String get save => 'Guardar';

  @override
  String get dangerZone => 'ZONA DE PELIGRO';

  @override
  String get deleteAllNotes => 'Eliminar todas las notas';

  @override
  String get deleteAllNotesSubtitle =>
      'Elimina definitivamente todas las notas de este dispositivo. En el servidor no se elimina nada.';

  @override
  String get deleteAllNotesConfirmTitle => '¿Eliminar todas las notas?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Todas las notas de este dispositivo se eliminan, incluidas las archivadas y las de la papelera. No se envía nada al servidor: las notas ya sincronizadas permanecen allí y vuelven en la próxima sincronización. No se puede deshacer.';

  @override
  String get deleteAllNotesConfirmAction => 'Eliminar todas';

  @override
  String get allNotesDeleted => 'Se eliminaron todas las notas.';

  @override
  String get deleteAllData => 'Eliminar todos los datos de la aplicación';

  @override
  String get deleteAllDataSubtitle =>
      'Elimina las notas, los ajustes, la configuración de sincronización y las cachés de este dispositivo.';

  @override
  String get deleteAllDataConfirmTitle => '¿Eliminar todos los datos?';

  @override
  String get deleteAllDataConfirmBody =>
      'Esto elimina todas las notas, los ajustes de la aplicación, la configuración de sincronización (token y frase de contraseña) y las cachés locales de este dispositivo. Las notas ya sincronizadas permanecen en el servidor. No se puede deshacer.';

  @override
  String get deleteAllDataConfirmAction => 'Eliminar todo';

  @override
  String get allDataDeleted => 'Datos de la aplicación eliminados.';

  @override
  String get showLastSyncHint => 'Mostrar la última sincronización al deslizar';

  @override
  String get showLastSyncHintSubtitle =>
      'Aparece mientras tiras de la lista y desaparece al soltar.';

  @override
  String get syncOnOpen => 'Sincronizar al abrir';

  @override
  String get syncOnOpenSubtitle =>
      'Sincroniza al iniciar la aplicación o al volver al primer plano. No pide la frase de contraseña.';

  @override
  String get images => 'IMÁGENES';

  @override
  String get imageMaxSize => 'Tamaño máximo de las imágenes';

  @override
  String get imageMaxSizeSubtitle =>
      'Las imágenes más grandes se reducen antes de adjuntarlas.';

  @override
  String get imageResizeMode => 'Reducir imágenes grandes';

  @override
  String get imageResizeModeSubtitle =>
      'Redimensiona las imágenes grandes antes de añadirlas a las notas, para reducir el tamaño de los archivos guardados.';

  @override
  String get imageResizeAsk => 'Preguntar';

  @override
  String get imageResizeAlways => 'Reducir';

  @override
  String get imageResizeNever => 'Nunca';

  @override
  String get imageOrphanRetention => 'Eliminar las imágenes sin usar';

  @override
  String get imageOrphanRetentionSubtitle =>
      'Las imágenes que ninguna nota usa se eliminan del servidor después de este plazo, al final de una sincronización completa.';

  @override
  String get imageOrphanRetentionNever => 'Nunca';

  @override
  String get imageOrphanRetentionDay => '24 horas';

  @override
  String get imageOrphanRetentionWeek => '7 días';

  @override
  String get imageOrphanRetentionMonth => '30 días';

  @override
  String get imageCleanupNow => 'Eliminar ahora las imágenes sin usar';

  @override
  String get imageCleanupNowSubtitle =>
      'Elimina ya las imágenes que ninguna nota usa, sin esperar al plazo.';

  @override
  String get imageCleanupConfirmTitle => '¿Eliminar las imágenes sin usar?';

  @override
  String get imageCleanupConfirmBody =>
      'Las imágenes que ninguna nota usa se borran del servidor y del dispositivo. Esta acción no se puede deshacer.';

  @override
  String imageCleanupDone(int count) {
    return 'Imágenes eliminadas: $count.';
  }

  @override
  String get imageCleanupNothing => 'No hay nada que eliminar.';

  @override
  String get imageCleanupBlocked =>
      'Hay notas que este dispositivo no pudo leer. Resuelve la sincronización antes de borrar imágenes.';

  @override
  String get resizeImageTitle => 'Imagen grande';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'Estás a punto de adjuntar una imagen grande (${width}x$height píxeles). ¿Quieres reducirla a $max píxeles antes de adjuntarla?';
  }

  @override
  String get resizeImagesTitle => 'Imágenes grandes';

  @override
  String resizeImagesBody(String count, String max) {
    return 'Vas a adjuntar $count imágenes grandes. ¿Quieres reducirlas todas a $max píxeles antes de adjuntarlas?';
  }

  @override
  String imagesAttachFailed(String count) {
    return 'No se pudieron adjuntar $count imágenes.';
  }

  @override
  String get resizeImageConfirm => 'Reducir';

  @override
  String get resizeImageKeep => 'Mantener original';

  @override
  String get imageAttachFailed => 'No se pudo adjuntar la imagen.';

  @override
  String get imageUnsupported => 'Formato de imagen no compatible.';

  @override
  String get imageTooLarge => 'La imagen es demasiado grande.';
}
