// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get discoveringDrives => 'A descobrir drives...';

  @override
  String get discoveringFolders => 'A descobrir pastas...';

  @override
  String get add => 'Adicionar';

  @override
  String get addLink => 'Adicionar Link';

  @override
  String get addImageFromGallery => 'Adicionar imagens da galeria';

  @override
  String get addLinkLower => 'Adicionar link';

  @override
  String get toggleCheckboxes => 'Alternar para Caixas de verificação';

  @override
  String get remoteStorage => 'Armazenamento remoto';

  @override
  String get archive => 'Arquivar';

  @override
  String get archiveScreen => 'Arquivo';

  @override
  String get passphrasesDoNotMatch => 'As passphrases não coincidem';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get exportDocxToKdrive => 'Exportar .docx para o kDrive';

  @override
  String get create => 'Criar';

  @override
  String get createNewFolder => 'Criar nova pasta';

  @override
  String get settings => 'Definições';

  @override
  String get generalTitle => 'Geral';

  @override
  String get generalTitleSubtitle => 'Idioma, datas e lixeira';

  @override
  String get syncTitleSubtitle => 'Armazenamento remoto e registo';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get appearanceTitleSubtitle => 'Tema e transparência do widget';

  @override
  String get editorTitle => 'Editor e notas';

  @override
  String get editorTitleSubtitle => 'Editor, imagens e limpeza';

  @override
  String get dateFormat => 'Formato de data';

  @override
  String get dateFormatSubtitle =>
      'Aplica-se aos cartões das notas, ao editor e ao estado da sincronização.';

  @override
  String get timeFormat => 'Formato de hora';

  @override
  String get timeFormatSubtitle =>
      'Aplica-se aos cartões das notas, ao editor e ao estado da sincronização.';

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
  String get disableSync => 'Desativar sincronização';

  @override
  String get kdriveDrive => 'Drive kDrive';

  @override
  String get delete => 'Eliminar';

  @override
  String get deletePermanently => 'Eliminar definitivamente';

  @override
  String get deleteNote => 'Eliminar nota';

  @override
  String get cannotBeUndone => 'Esta ação não pode ser anulada.';

  @override
  String get encryptNotes => 'Encriptar notas';

  @override
  String get send => 'Enviar';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String get chooseKdriveDrive => 'Escolher drive kDrive';

  @override
  String get noteWillBeMovedToTrash =>
      'Esta nota será movida para a lixeira. Deseja continuar?';

  @override
  String get makeCopy => 'Fazer copia';

  @override
  String get makeCopy2 => 'Fazer cópia';

  @override
  String get recordAudioNote => 'Gravar nota de áudio';

  @override
  String get ignore => 'Ignorar';

  @override
  String get enterFolderName => 'Insira um nome para a pasta';

  @override
  String get enterPassphrase => 'Insira uma passphrase';

  @override
  String get clearCheckboxes => 'Limpar caixas de verificação';

  @override
  String get trash => 'Lixeira';

  @override
  String get findInNote => 'Localizar na nota';

  @override
  String get noteArchived => 'Nota arquivada';

  @override
  String get noteEncryptedInCloud => 'Nota encriptada na nuvem';

  @override
  String get noteRestored => 'Nota restaurada';

  @override
  String get notes => 'Notas';

  @override
  String get couldNotDecrypt => 'Não foi possível desencriptar';

  @override
  String get ok => 'OK';

  @override
  String get openSource => 'Open source';

  @override
  String get tags => 'Etiquetas';

  @override
  String get addTag => 'Adicionar etiqueta';

  @override
  String get createTag => 'Criar';

  @override
  String get searchTags => 'Pesquisar etiquetas…';

  @override
  String get newTag => 'Nova etiqueta';

  @override
  String get editTag => 'Editar etiqueta';

  @override
  String get tagName => 'Nome';

  @override
  String get tagNameHint => 'Nome da etiqueta';

  @override
  String get tagColor => 'Cor';

  @override
  String get noColor => 'Sem cor';

  @override
  String get noTags => 'Ainda não há etiquetas.';

  @override
  String get allNotes => 'Todas as notas';

  @override
  String get filterByTag => 'Filtrar por etiqueta';

  @override
  String noNotesWithTag(String name) {
    return 'Nenhuma nota com a etiqueta $name.';
  }

  @override
  String get showTags => 'Mostrar etiquetas';

  @override
  String get hideTags => 'Ocultar etiquetas';

  @override
  String get deleteTag => 'Apagar etiqueta';

  @override
  String get tagExists => 'Já existe essa etiqueta.';

  @override
  String tagsNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '1 nota',
      zero: 'Sem notas',
    );
    return '$_temp0';
  }

  @override
  String deleteTagMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta etiqueta será removida de $count notas.',
      one: 'Esta etiqueta será removida de 1 nota.',
      zero: 'Esta etiqueta não está em nenhuma nota.',
    );
    return '$_temp0';
  }

  @override
  String get licenses => 'Licenças';

  @override
  String get licensesPageTitle => 'Licenças de código aberto';

  @override
  String get searchLicenses => 'Pesquisar licenças…';

  @override
  String get noLicensesFound => 'Nenhuma licença encontrada.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bibliotecas',
      one: '1 biblioteca',
      zero: 'Sem bibliotecas',
    );
    return '$_temp0';
  }

  @override
  String licenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count licenças',
      one: '1 licença',
      zero: 'Sem licenças',
    );
    return '$_temp0';
  }

  @override
  String get encryptionPassphrase => 'Passphrase de encriptação';

  @override
  String get folderCreatedSuccessfully => 'Pasta criada com sucesso';

  @override
  String get removeFromArchive => 'Remover do arquivo';

  @override
  String get sync => 'Sincronizar';

  @override
  String get syncTitle => 'Sincronização';

  @override
  String syncCompletedWithCount(int count) {
    return 'Sincronização concluída: $count nota(s) sincronizada(s).';
  }

  @override
  String get syncUpToDate => 'Tudo em dia.';

  @override
  String syncCompletedDeleted(String count) {
    return 'Sincronização concluída: $count nota(s) apagada(s).';
  }

  @override
  String syncCompletedMixed(String synced, String deleted) {
    return 'Sincronização concluída: $synced sincronizada(s), $deleted apagada(s).';
  }

  @override
  String get theme => 'Tema';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get infomaniakToken => 'Token da Infomaniak';

  @override
  String get version => 'Versão';

  @override
  String get lastEdited => 'Última edição';

  @override
  String get undo => 'Anular';

  @override
  String get pasteTokenHere => 'Cole o token aqui';

  @override
  String get confirmPassphrase => 'Confirmar passphrase';

  @override
  String get listItem => 'Item de lista';

  @override
  String get findText => 'Localizar texto';

  @override
  String get newFolderName => 'Nome da nova pasta';

  @override
  String get folderName => 'Nome da pasta';

  @override
  String get note => 'Nota';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get title => 'Título';

  @override
  String get thisNoteIsEncryptedInCloud =>
      'Esta nota está encriptada na nuvem. Insira a passphrase usada para a encriptar.';

  @override
  String get thisTagConfigIsEncryptedInCloud =>
      'A configuração partilhada das etiquetas está encriptada na nuvem. Insira a passphrase usada para a encriptar.';

  @override
  String get tagConfigEncryptedInCloud => 'Configuração encriptada na nuvem';

  @override
  String get afterTwoAttempts =>
      'Após duas tentativas, a nota não pôde ser desencriptada. Pretende eliminar a nota remota?';

  @override
  String get drive => 'Drive';

  @override
  String get destinationFolder => 'Pasta de destino';

  @override
  String get encryption => 'Encriptação';

  @override
  String get active => 'Ativa';

  @override
  String get inactive => 'Inativa';

  @override
  String get lastSync => 'Última sincronização';

  @override
  String get configureRemoteStorage =>
      'Configure um armazenamento remoto para sincronizar as suas notas.';

  @override
  String get generateTokenAtManager =>
      'Gere um token em manager.infomaniak.com';

  @override
  String get noKdriveInAccount =>
      'Nenhum drive kDrive nesta conta. Ative o kDrive em manager.infomaniak.com.';

  @override
  String get encryptNotesOnClient =>
      'Encripta as notas no cliente antes de enviar para a nuvem';

  @override
  String get stepsToConfigure => 'Passos para configurar:';

  @override
  String get step1EnterToken => '1. Insira o token da Infomaniak';

  @override
  String get step2SelectDrive => '2. Selecione o drive kDrive';

  @override
  String get step3SelectFolder => '3. Selecione a pasta de destino';

  @override
  String get step4ClickSync =>
      '4. Carregue em \"Sincronizar agora\" para guardar a configuração e sincronizar as notas';

  @override
  String get generateTokenWithScopes =>
      'Gere um token em manager.infomaniak.com com os seguintes scopes:';

  @override
  String get definePassphrase =>
      'Defina uma passphrase para encriptar as suas notas. Sem ela, não será possível recuperar os dados.';

  @override
  String get emptyFolder => 'Pasta vazia';

  @override
  String get trashIsEmpty => 'A lixeira está vazia.';

  @override
  String get language => 'IDIOMA';

  @override
  String get reportProblem => 'REPORTAR';

  @override
  String get about => 'SOBRE';

  @override
  String get noArchivedNotes => 'Nenhuma nota arquivada.';

  @override
  String get noteRemovedFromArchive => 'Nota retirada do arquivo';

  @override
  String get noActiveNotes => 'Nenhuma nota ativa';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo ao kMemo';

  @override
  String get onboardingWelcomeBody =>
      'As notas ficam guardadas neste dispositivo. A sincronização com kDrive ou WebDAV é opcional, mas sem cópia de segurança nem sincronização, desinstalar a app apaga-as.';

  @override
  String get onboardingWelcomeBodyDesktop =>
      'As notas ficam guardadas neste dispositivo. A sincronização com kDrive ou WebDAV é opcional e, no Linux, desinstalar a aplicação não apaga as notas.';

  @override
  String get onboardingCreateTitle => 'Criar e partilhar notas';

  @override
  String get onboardingCreateBody =>
      'Escreve textos, adiciona imagens ou cria listas de tarefas. Tudo fica guardado automaticamente.';

  @override
  String get onboardingShareBody =>
      'Partilha notas e imagens com outras aplicações e partilha textos e imagens para o kMemo.';

  @override
  String get onboardingShareBodyDesktop =>
      'No Linux, Enviar copia o texto da nota para a área de transferência. Receber conteúdo partilhado e usar o widget só estão disponíveis no Android.';

  @override
  String get onboardingOrganizeTitle => 'Organiza e personaliza';

  @override
  String get onboardingOrganizeBody =>
      'Filtra as notas por etiqueta e escolhe uma cor ou imagem de fundo para cada uma.';

  @override
  String get onboardingWidgetTitle => 'Notas no ecrã principal';

  @override
  String get onboardingWidgetBody =>
      'No Android, adiciona o widget do kMemo ao ecrã principal. Assim abres uma nota ou crias uma nova num toque.';

  @override
  String get onboardingProtectTitle => 'Protege as notas';

  @override
  String get onboardingProtectBody =>
      'Com a sincronização ativa, as alterações são enviadas automaticamente. Para sincronizar tudo de imediato, toca no ícone da nuvem ou puxa a lista para baixo. Também podes ativar “Sincronizar ao abrir”.';

  @override
  String get onboardingBackupBody =>
      'Podes ativar a encriptação ponta a ponta com uma passphrase: as notas são protegidas antes de saírem do dispositivo. Para uma salvaguarda completa, exporta um ficheiro .kmbak com as notas, etiquetas e imagens, protegido com uma passphrase se quiseres.';

  @override
  String get onboardingFeedbackTitle => 'Diz-nos o que achas';

  @override
  String get onboardingFeedbackBody =>
      'Tens uma ideia, encontraste um problema ou queres deixar um comentário? Em Definições → Enviar feedback podes contar-nos. As tuas sugestões ajudam a melhorar o kMemo.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Seguinte';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingStart => 'Começar a escrever';

  @override
  String get onboardingClose => 'Fechar';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get howItWorks => 'Como funciona o kMemo';

  @override
  String get howItWorksSubtitle => 'Rever as funcionalidades principais';

  @override
  String get emptyHomeTitle => 'Ainda não tens notas';

  @override
  String get emptyHomeBody => 'Toca em Nova nota para escrever a primeira.';

  @override
  String get newNote => 'Nova nota';

  @override
  String get voiceRecording => 'Gravação de voz';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Escuro';

  @override
  String get auto => 'Auto';

  @override
  String get syncSubtitle => 'Sincronize as suas notas com kDrive ou WebDAV';

  @override
  String get syncAutomaticHint =>
      'As notas são enviadas automaticamente após cada alteração. As alterações feitas noutros dispositivos não são recebidas automaticamente: puxe a lista de notas para baixo ou use o botão de sincronizar no ecrã principal para as receber.';

  @override
  String get backupTitle => 'Cópia de segurança';

  @override
  String get backupSubtitle =>
      'Guardar todas as notas num ficheiro, ou restaurar uma cópia';

  @override
  String get backupIntro =>
      'Uma cópia local das notas num só ficheiro. Não é sincronização.';

  @override
  String get backupExport => 'Exportar cópia';

  @override
  String get backupExportSubtitle => 'Escolher o que incluir e onde guardar';

  @override
  String get backupImport => 'Importar cópia';

  @override
  String get backupImportSubtitle => 'Restaurar de um ficheiro .kmbak';

  @override
  String get backupIncludeImages => 'Incluir imagens';

  @override
  String get backupProtect => 'Proteger com passphrase';

  @override
  String get backupPassphrase => 'Passphrase';

  @override
  String get backupPassphraseConfirm => 'Repetir a passphrase';

  @override
  String get backupPassphraseEmpty => 'A passphrase não pode estar vazia.';

  @override
  String get backupPassphraseMismatch => 'As passphrases não coincidem.';

  @override
  String get backupPassphraseRequired =>
      'Esta cópia está encriptada. Introduza a passphrase.';

  @override
  String get backupWrongPassphrase =>
      'A passphrase está errada ou o ficheiro está danificado.';

  @override
  String get backupInvalidFile => 'Este ficheiro não é uma cópia do kMemo.';

  @override
  String get backupNewerVersion =>
      'Esta cópia foi criada por uma versão mais recente do kMemo.';

  @override
  String get backupTooLarge => 'O ficheiro é demasiado grande para ser aberto.';

  @override
  String get backupEmpty => 'A cópia não tem notas.';

  @override
  String get backupExportDone => 'Cópia criada.';

  @override
  String get backupExportFailed => 'Não foi possível criar a cópia.';

  @override
  String get backupImportTitle => 'Importar a cópia?';

  @override
  String get backupImportMerge => 'Juntar às notas atuais';

  @override
  String get backupImportMergeHint =>
      'As notas atuais ficam. Uma nota repetida entra como cópia.';

  @override
  String get backupImportReplace => 'Substituir as notas deste dispositivo';

  @override
  String get backupImportReplaceHint =>
      'As notas deste dispositivo são apagadas e substituídas pela cópia.';

  @override
  String get backupImportReplaceConfirm => 'Substituir todas as notas?';

  @override
  String get backupImportReplaceConfirmBody =>
      'As notas deste dispositivo são apagadas. O arquivo, o lixo e as etiquetas da cópia passam a ser os desta instalação.';

  @override
  String get backupImportSyncWarning =>
      'As notas importadas serão enviadas na próxima sincronização.';

  @override
  String backupCountNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '1 nota',
      zero: 'Sem notas',
    );
    return '$_temp0';
  }

  @override
  String backupCountImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens',
      one: '1 imagem',
      zero: 'Sem imagens',
    );
    return '$_temp0';
  }

  @override
  String get backupImportDone => 'Importação concluída';

  @override
  String get backupImportFailed => 'Não foi possível importar a cópia.';

  @override
  String get backupNotesLabel => 'Notas';

  @override
  String get backupCopiesLabel => 'Cópias';

  @override
  String get backupImagesLabel => 'Imagens';

  @override
  String get backupShareTitle => 'Cópia do kMemo';

  @override
  String get backupExportProgress => 'A criar a cópia…';

  @override
  String get backupImportProgress => 'A importar a cópia…';

  @override
  String remoteOverwritePending(int count) {
    return 'Há $count nota(s) na pasta de destino que este dispositivo nunca leu.';
  }

  @override
  String get remoteOverwriteTitle => 'Substituir as notas da pasta de destino?';

  @override
  String remoteOverwriteBody(int count) {
    return 'Este dispositivo nunca leu $count nota(s) na pasta de destino. Substituí-las envia a versão deste dispositivo por cima dessas cópias; no kDrive as versões anteriores ficam no histórico do ficheiro. Se as cópias remotas estiverem encriptadas, o kMemo pede primeiro a passphrase e continua a enviar encriptado.';
  }

  @override
  String get remoteOverwriteConfirm => 'Substituir';

  @override
  String get syncPhaseReading => 'A ler as notas';

  @override
  String get syncPhasePublishingDeletions => 'A publicar eliminações';

  @override
  String get syncPhaseUploading => 'A enviar as notas';

  @override
  String get syncPhaseReceivingImages => 'A receber as imagens';

  @override
  String get syncPhaseSendingImages => 'A enviar as imagens';

  @override
  String syncUndecryptableNotes(int count) {
    return 'Há notas que não foi possível decifrar ($count). Verifica a passphrase nas definições de sincronização.';
  }

  @override
  String syncNewerVersionNotes(int count) {
    return 'Há $count nota(s) criadas por uma versão mais recente do kMemo. Atualiza a aplicação para as sincronizar.';
  }

  @override
  String get secretStoreUnavailable =>
      'Não foi possível guardar a palavra-passe no gestor de segredos do sistema. Desbloqueia o gnome-keyring ou o KWallet e tenta outra vez.';

  @override
  String get syncBlockedNoPassphrase =>
      'A sincronização está bloqueada: a cifra está ativa mas falta a passphrase. As notas novas ficam só neste dispositivo.';

  @override
  String get syncLog => 'Registo de sincronização';

  @override
  String get syncLogSubtitle =>
      'Copia o registo da sincronização, sem o conteúdo das notas.';

  @override
  String get syncLogEmpty =>
      'O registo ainda está vazio. Faz uma sincronização primeiro.';

  @override
  String get reportBugSubtitle =>
      'Reporte um bug, sugira uma funcionalidade ou deixe um comentário';

  @override
  String get sharedNote => 'Nota partilhada';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get colorsTab => 'Cores';

  @override
  String get imagesTab => 'Imagens';

  @override
  String get noteSentToTrash => 'Nota enviada para a lixeira';

  @override
  String get trashRetention => 'Eliminação automática';

  @override
  String get trashRetentionSubtitle =>
      'As notas na lixeira são eliminadas definitivamente depois do tempo escolhido.';

  @override
  String get trashRetentionNever => 'Nunca';

  @override
  String get trashRetentionWeek => '7 dias';

  @override
  String get trashRetentionMonth => '30 dias';

  @override
  String get trashRetentionQuarter => '90 dias';

  @override
  String noteSentToTrashAutoDelete(String days) {
    return 'Nota enviada para a lixeira. É eliminada em $days dias.';
  }

  @override
  String notesSentToTrashAutoDelete(String count, String days) {
    return '$count notas enviadas para a lixeira. São eliminadas em $days dias.';
  }

  @override
  String trashAutoDeleteHint(String days) {
    return 'As notas na lixeira são eliminadas automaticamente após $days dias.';
  }

  @override
  String notesArchivedCount(String count) {
    return '$count notas arquivadas';
  }

  @override
  String notesSentToTrashCount(String count) {
    return '$count notas enviadas para a lixeira';
  }

  @override
  String get lastSyncJustNow => 'Agora há pouco';

  @override
  String lastSyncMinutesAgo(String minutes) {
    return 'Há $minutes min';
  }

  @override
  String lastSyncHoursAgo(String hours) {
    return 'Há $hours h';
  }

  @override
  String get lastSyncNever => 'Nunca';

  @override
  String syncErrorWithDetail(String error) {
    return 'Erro de sincronização: $error';
  }

  @override
  String configSaveError(String error) {
    return 'Erro ao guardar configuração: $error';
  }

  @override
  String syncPartialFailure(String count) {
    return 'Sincronização concluída, mas $count ficheiro(s) não puderam ser desencriptados. Verifique se a passphrase está correta.';
  }

  @override
  String get activeSyncTitle => 'Sincronização ativa';

  @override
  String get inactiveSyncTitle => 'Sincronização desativada';

  @override
  String get configureRemoteSection => 'CONFIGURAR ARMAZENAMENTO REMOTO';

  @override
  String get selectDrive => 'Selecione um drive';

  @override
  String get syncingNow => 'A sincronizar...';

  @override
  String get syncNowButton => 'Sincronizar agora';

  @override
  String selectedFolder(String name) {
    return 'Pasta selecionada: $name';
  }

  @override
  String get selectFolderToStoreNotes =>
      'Selecione uma pasta para guardar as notas';

  @override
  String get folderWord => 'Pasta';

  @override
  String get itemWord => 'Item';

  @override
  String folderIdLabel(String id) {
    return 'Pasta (ID: $id)';
  }

  @override
  String fileIdLabel(String id) {
    return 'Ficheiro (ID: $id)';
  }

  @override
  String idLabel(String id) {
    return 'ID: $id';
  }

  @override
  String cannotCreateInFile(String type) {
    return 'Não é possível criar pasta dentro de um ficheiro (tipo: $type).';
  }

  @override
  String errorListingFolder(String error) {
    return 'Erro ao listar pasta: $error';
  }

  @override
  String createInFolder(String name) {
    return 'Criar dentro de: $name';
  }

  @override
  String errorCreatingFolderIn(String folder, String error) {
    return 'Erro ao criar pasta em \"$folder\": $error';
  }

  @override
  String get scopeDrive => 'Produtos kDrive';

  @override
  String get scopeUserInfo => 'Informações do perfil';

  @override
  String get scopeAccounts => 'Listar contas';

  @override
  String get noValidAccount =>
      'Nenhuma conta Infomaniak válida encontrada para este token.';

  @override
  String errorDiscoveringAccounts(String error) {
    return 'Erro ao descobrir contas/drives: $error';
  }

  @override
  String get privateFolderEmpty => 'A pasta Private está vazia.';

  @override
  String errorListingPrivateFolder(String error) {
    return 'Erro ao listar pasta Private: $error';
  }

  @override
  String get restore => 'Restaurar';

  @override
  String updatedOn(String date) {
    return 'Atualizado: $date';
  }

  @override
  String notesUnarchivedCount(String count) {
    return '$count notas retiradas do arquivo';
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
    return '$count ficheiro(s) não puderam ser desencriptados. Verifique a passphrase.';
  }

  @override
  String get widgetUntitled => 'Sem título';

  @override
  String get widgetEmptyNote => 'Nota vazia';

  @override
  String get widgetMore => 'Ver mais';

  @override
  String get emptyNoteRejected => 'Nota vazia rejeitada';

  @override
  String get languageSetting => 'Idioma';

  @override
  String get system => 'Sistema';

  @override
  String get editor => 'EDITOR';

  @override
  String get autoWrapLines => 'Quebra de linha automática';

  @override
  String get autoWrapLinesSubtitle =>
      'Desligada, cada linha fica numa só e desliza na horizontal.';

  @override
  String get strikethroughChecked => 'Rasurar texto de itens marcados';

  @override
  String get strikethroughCheckedSubtitle =>
      'Aplica-se aos itens marcados como concluídos.';

  @override
  String get previewLink => 'Pré-visualizar';

  @override
  String get linkCopied => 'Link copiado';

  @override
  String get linkPreviewRemoved => 'Pré-visualização removida';

  @override
  String get openLink => 'Abrir URL';

  @override
  String get copyLink => 'Copiar URL';

  @override
  String get removePreview => 'Remover';

  @override
  String get openLinkShort => 'Abrir';

  @override
  String get editLink => 'Editar';

  @override
  String get exportedToKdrive => 'Exportado para o kDrive';

  @override
  String get exportDocxToKdriveFailed => 'Falha ao exportar para o kDrive';

  @override
  String get exportDocxToCloud => 'Exportar .docx para a nuvem';

  @override
  String get exportDocxToWebdav => 'Exportar .docx para o WebDAV';

  @override
  String get exportedToCloud => 'Exportado para a nuvem';

  @override
  String get exportedToWebdav => 'Exportado para o WebDAV';

  @override
  String get exportDocxToCloudFailed => 'Falha ao exportar para a nuvem';

  @override
  String get exportDocxToWebdavFailed => 'Falha ao exportar para o WebDAV';

  @override
  String get cloudNotConfigured =>
      'Nenhum armazenamento remoto está configurado';

  @override
  String get docxNotEncrypted => 'O ficheiro .docx não é cifrado.';

  @override
  String get checkForUpdates => 'Verificar atualizações';

  @override
  String currentVersion(String version) {
    return 'Versão atual: $version';
  }

  @override
  String upToDateMessage(String version) {
    return 'Está a usar a versão mais recente ($version).';
  }

  @override
  String get newVersionAvailable => 'Nova versão disponível';

  @override
  String newVersionMessage(String version, String current) {
    return 'A versão $version está disponível. Está a usar a $current.';
  }

  @override
  String get downloadUpdate => 'Transferir';

  @override
  String get viewReleasePage => 'Ver página da release';

  @override
  String get later => 'Mais tarde';

  @override
  String get updateCheckFailed => 'Não foi possível verificar atualizações';

  @override
  String get releaseNotes => 'Notas da release';

  @override
  String get showLinkPreviews => 'Mostrar pré-visualizações de links';

  @override
  String get showLinkPreviewsSubtitle =>
      'Os cartões só são obtidos quando pedes a pré-visualização de um link.';

  @override
  String get enableEncryptionTitle => 'Ativar encriptação';

  @override
  String get enableEncryptionMessage =>
      'As notas locais serão encriptadas com a nova passphrase e reenviadas, substituindo as cópias remotas. As notas remotas serão descarregadas e desencriptadas.';

  @override
  String get disableEncryptionTitle => 'Desativar encriptação';

  @override
  String get disableEncryptionMessage =>
      'As notas locais serão reenviadas SEM encriptação, substituindo as cópias remotas encriptadas. As notas remotas serão descarregadas e guardadas localmente.';

  @override
  String get searchNotes => 'Pesquisar notas…';

  @override
  String get noResults => 'Sem resultados';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortAndFilter => 'Ordenar e filtrar';

  @override
  String get sortByUpdated => 'Última alteração';

  @override
  String get sortByCreated => 'Data de criação';

  @override
  String get sortByCustom => 'Ordem personalizada';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String get pin => 'Fixar';

  @override
  String get unpin => 'Desafixar';

  @override
  String get widget => 'WIDGETS';

  @override
  String get widgetBackgroundTransparency => 'Transparência do fundo do widget';

  @override
  String get widgetCardTransparency => 'Transparência dos cards';

  @override
  String transparencyPercent(int value) {
    return '$value%';
  }

  @override
  String get maintenanceSection => 'MANUTENÇÃO';

  @override
  String get clearOldVersions => 'Limpar versões antigas';

  @override
  String get clearOldVersionsSubtitle =>
      'Apaga o histórico de versões guardado no kDrive. A versão atual de cada nota é mantida.';

  @override
  String get clearOldVersionsTitle => 'Limpar versões antigas?';

  @override
  String get clearOldVersionsMessage =>
      'Cada alteração guarda o conteúdo anterior como uma versão no kDrive. As versões antigas mantêm o conteúdo com que foram escritas, incluindo texto simples guardado antes de ativar a encriptação. Esta operação remove o histórico de todas as notas da pasta selecionada e mantém apenas a versão atual. Não pode ser desfeita no kMemo nem na aplicação web do kDrive.';

  @override
  String get clearingVersions => 'A limpar versões antigas…';

  @override
  String clearOldVersionsDone(int count) {
    return 'Versões antigas removidas de $count nota(s).';
  }

  @override
  String clearOldVersionsError(String error) {
    return 'Não foi possível limpar as versões: $error';
  }

  @override
  String get webdavServerUrl => 'URL do servidor';

  @override
  String get webdavUsername => 'Utilizador';

  @override
  String get webdavPassword => 'Palavra-passe';

  @override
  String get webdavPasswordKeepHint =>
      'Deixe vazio para manter a palavra-passe guardada';

  @override
  String get webdavFolderLabel => 'Pasta de destino';

  @override
  String get webdavFolderHint =>
      'Caminho dentro do servidor, escolhido por ti. Exemplo: kmemo/notes.';

  @override
  String get webdavTestConnection => 'Testar ligação';

  @override
  String get webdavConnectionOk => 'Ligação estabelecida';

  @override
  String webdavConnectionTimeout(int seconds) {
    return 'O servidor não respondeu em $seconds segundos. Confirma o endereço, a porta e se o serviço está acessível.';
  }

  @override
  String webdavConnectionFailed(String error) {
    return 'Não foi possível ligar: $error';
  }

  @override
  String get webdavConfigurationSaved => 'Configuração guardada';

  @override
  String get webdavRemoveConfiguration => 'Remover configuração';

  @override
  String get webdavMissingFields =>
      'Preenche a URL, o utilizador, a palavra-passe e a pasta de destino.';

  @override
  String get save => 'Guardar';

  @override
  String get dangerZone => 'ZONA DE PERIGO';

  @override
  String get deleteAllNotes => 'Eliminar todas as notas';

  @override
  String get deleteAllNotesSubtitle =>
      'Remove definitivamente todas as notas deste dispositivo. Nada é eliminado no servidor.';

  @override
  String get deleteAllNotesConfirmTitle => 'Eliminar todas as notas?';

  @override
  String get deleteAllNotesConfirmBody =>
      'Todas as notas deste dispositivo são removidas, incluindo as arquivadas e as da lixeira. Nada é enviado para o servidor: as notas já sincronizadas ficam lá e voltam na próxima sincronização. Isto não pode ser anulado.';

  @override
  String get deleteAllNotesConfirmAction => 'Eliminar todas';

  @override
  String get allNotesDeleted => 'Todas as notas foram eliminadas.';

  @override
  String get deleteAllData => 'Eliminar todos os dados da aplicação';

  @override
  String get deleteAllDataSubtitle =>
      'Remove as notas, as definições, a configuração de sincronização e as caches deste dispositivo.';

  @override
  String get deleteAllDataConfirmTitle => 'Eliminar todos os dados?';

  @override
  String get deleteAllDataConfirmBody =>
      'Remove todas as notas, as definições da aplicação, a configuração de sincronização (token e frase-passe) e as caches deste dispositivo. As notas já sincronizadas ficam no servidor. Isto não pode ser anulado.';

  @override
  String get deleteAllDataConfirmAction => 'Eliminar tudo';

  @override
  String get allDataDeleted => 'Dados da aplicação eliminados.';

  @override
  String get showLastSyncHint => 'Mostrar a última sincronização ao puxar';

  @override
  String get showLastSyncHintSubtitle =>
      'Aparece enquanto puxas a lista e desaparece ao largar.';

  @override
  String get syncOnOpen => 'Sincronizar ao abrir';

  @override
  String get syncOnOpenSubtitle =>
      'Sincroniza quando a app arranca ou volta ao primeiro plano. Não pede a passphrase.';

  @override
  String get images => 'IMAGENS';

  @override
  String get imageMaxSize => 'Tamanho máximo das imagens';

  @override
  String get imageMaxSizeSubtitle =>
      'As imagens maiores são reduzidas antes de serem anexadas.';

  @override
  String get imageResizeMode => 'Reduzir imagens grandes';

  @override
  String get imageResizeModeSubtitle =>
      'Redimensionar imagens grandes antes de as adicionar às notas, reduzindo o tamanho dos ficheiros armazenados.';

  @override
  String get imageResizeAsk => 'Perguntar';

  @override
  String get imageResizeAlways => 'Reduzir';

  @override
  String get imageResizeNever => 'Nunca';

  @override
  String get imageOrphanRetention => 'Apagar imagens não usadas';

  @override
  String get imageOrphanRetentionSubtitle =>
      'As imagens que nenhuma nota usa são apagadas do servidor depois deste prazo, no fim de uma sincronização completa.';

  @override
  String get imageOrphanRetentionNever => 'Nunca';

  @override
  String get imageOrphanRetentionDay => '24 horas';

  @override
  String get imageOrphanRetentionWeek => '7 dias';

  @override
  String get imageOrphanRetentionMonth => '30 dias';

  @override
  String get imageCleanupNow => 'Limpar imagens não usadas agora';

  @override
  String get imageCleanupNowSubtitle =>
      'Apaga já as imagens que nenhuma nota usa, sem esperar pelo prazo.';

  @override
  String get imageCleanupConfirmTitle => 'Limpar imagens não usadas?';

  @override
  String get imageCleanupConfirmBody =>
      'As imagens que nenhuma nota usa são apagadas do servidor e do dispositivo. Esta ação não pode ser anulada.';

  @override
  String imageCleanupDone(int count) {
    return 'Imagens apagadas: $count.';
  }

  @override
  String get imageCleanupNothing => 'Não há imagens para apagar.';

  @override
  String get imageCleanupBlocked =>
      'Há notas que este dispositivo não conseguiu ler. Resolve a sincronização antes de apagar imagens.';

  @override
  String get resizeImageTitle => 'Imagem grande';

  @override
  String resizeImageBody(String width, String height, String max) {
    return 'Está prestes a anexar uma imagem grande (${width}x$height pixels). Quer reduzi-la para $max pixels antes de anexar?';
  }

  @override
  String get resizeImagesTitle => 'Imagens grandes';

  @override
  String resizeImagesBody(String count, String max) {
    return 'Está prestes a anexar $count imagens grandes. Quer reduzi-las todas para $max pixels antes de anexar?';
  }

  @override
  String imagesAttachFailed(String count) {
    return 'Não foi possível anexar $count imagens.';
  }

  @override
  String get resizeImageConfirm => 'Reduzir';

  @override
  String get resizeImageKeep => 'Manter original';

  @override
  String get imageAttachFailed => 'Não foi possível anexar a imagem.';

  @override
  String get imageUnsupported => 'Formato de imagem não suportado.';

  @override
  String get imageTooLarge => 'Imagem demasiado grande.';
}
