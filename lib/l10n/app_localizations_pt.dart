// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get cancel => 'Cancelar';

  @override
  String get apply => 'Aplicar';

  @override
  String get save => 'Salvar';

  @override
  String get done => 'Concluído';

  @override
  String get create => 'Criar';

  @override
  String get next => 'Avançar';

  @override
  String get start => 'Iniciar';

  @override
  String get back => 'Voltar';

  @override
  String get close => 'Fechar';

  @override
  String get clear => 'Limpar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get open => 'Abrir';

  @override
  String get share => 'Compartilhar';

  @override
  String get details => 'Detalhes';

  @override
  String get search => 'Pesquisar';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get delete => 'Excluir';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get rotate => 'Girar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get gotIt => 'Entendi';

  @override
  String get allow => 'Permitir';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get exitPrompt => 'Tem certeza de que deseja sair?';

  @override
  String get permissionRequiredTitle => 'Permissão necessária';

  @override
  String get permissionRequiredBodyBefore =>
      'Para ler e editar documentos no dispositivo, permita que o ';

  @override
  String get permissionRequiredBodyAfter => ' acesse todos os seus arquivos';

  @override
  String get couldNotOpenPermissionSettings =>
      'Não foi possível abrir as configurações de permissão do Android';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get searchLanguages => 'Pesquisar idiomas';

  @override
  String get confirmLanguage => 'Confirmar idioma';

  @override
  String get applyLanguage => 'Aplicar';

  @override
  String get systemDefault => 'Padrão';

  @override
  String get systemDefaultSubtitle => 'Usar idioma do sistema';

  @override
  String get currentlyApplied => 'Atual';

  @override
  String get noMatchingLanguages => 'Nenhum idioma encontrado';

  @override
  String get translationComplete => 'Tradução completa';

  @override
  String get translationPartial => 'Tradução parcial (fallback em inglês)';

  @override
  String get translationAwaiting => 'Fallback em inglês (tradução pendente)';

  @override
  String translationAwaitingNotice(String language) {
    return 'A tradução completa ainda não está disponível para $language. A interface do aplicativo usará inglês até que os recursos sejam adicionados.';
  }

  @override
  String get allFiles => 'Todos os arquivos';

  @override
  String get directories => 'Pastas';

  @override
  String get settings => 'Configurações';

  @override
  String get toolsSection => 'Ferramentas';

  @override
  String filesCount(String count) {
    return '$count arquivos';
  }

  @override
  String get accessNeeded => 'Acesso necessário';

  @override
  String get waitingForStorageAccess => 'Aguardando acesso ao armazenamento…';

  @override
  String get allowStorageAccessToCount =>
      'Permitir acesso ao armazenamento para contar arquivos';

  @override
  String get cameraPermissionRequired => 'Permissão de câmera necessária';

  @override
  String get cameraPermissionMessage =>
      'Permita o acesso à câmera nas Configurações para digitalizar documentos.';

  @override
  String get cameraAccessNeeded =>
      'O acesso à câmera é necessário para digitalizar documentos.';

  @override
  String get couldNotOpenCamera =>
      'Não foi possível abrir a câmera. Tente novamente.';

  @override
  String get categoryAll => 'Tudo';

  @override
  String get categoryPdf => 'PDF';

  @override
  String get categoryWord => 'Word';

  @override
  String get categoryExcel => 'Excel';

  @override
  String get categoryPpt => 'PPT';

  @override
  String get categoryTxt => 'TXT';

  @override
  String get categoryBookmark => 'Favoritos';

  @override
  String get categoryRecent => 'Recentes';

  @override
  String get toolImageToPdf => 'Imagem para PDF';

  @override
  String get toolScanToPdf => 'Digitalizar PDF';

  @override
  String get toolCreatePdf => 'Criar PDF';

  @override
  String get toolPdfToWord => 'PDF para Word';

  @override
  String get toolWordToPdf => 'Word para PDF';

  @override
  String get toolPdfToImage => 'PDF para Imagem';

  @override
  String get toolPptToPdf => 'PPT para PDF';

  @override
  String get toolEditText => 'Editar texto';

  @override
  String get toolAnnotatePdf => 'Anotar PDF';

  @override
  String get toolAddText => 'Adicionar texto';

  @override
  String get toolFillSignPdf => 'Preencher e assinar';

  @override
  String get toolMergePdf => 'Juntar PDF';

  @override
  String get toolSplitPdf => 'Dividir PDF';

  @override
  String get toolManagePages => 'Gerenciar páginas';

  @override
  String get toolCompressPdf => 'Comprimir PDF';

  @override
  String get sortFiles => 'Ordenar arquivos';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortOrder => 'Ordem';

  @override
  String get sortName => 'Nome';

  @override
  String get sortDate => 'Data';

  @override
  String get sortFileSize => 'Tamanho';

  @override
  String get sortFileType => 'Tipo de arquivo';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';

  @override
  String get storageAccessNeededToShowFiles =>
      'O acesso ao armazenamento é necessário para mostrar arquivos';

  @override
  String get waitingForAccess => 'Aguardando acesso…';

  @override
  String get allowStorageAccess => 'Permitir acesso ao armazenamento';

  @override
  String get noRecentFiles => 'Nenhum arquivo recente';

  @override
  String get noBookmarkedFiles => 'Nenhum arquivo favorito';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nenhum arquivo $category encontrado';
  }

  @override
  String get searchForFiles => 'Pesquisar arquivos...';

  @override
  String get clearSearch => 'Limpar pesquisa';

  @override
  String get storageAccessNeededToSearch =>
      'O acesso ao armazenamento é necessário para pesquisar arquivos';

  @override
  String get noFilesFound => 'Nenhum arquivo encontrado';

  @override
  String get noMatchingFiles => 'Nenhum arquivo correspondente';

  @override
  String get searchFolders => 'Pesquisar pastas';

  @override
  String get internalStorage => 'Armazenamento interno';

  @override
  String get storageAccessNeededDirectories =>
      'O acesso ao armazenamento é necessário para mostrar pastas';

  @override
  String get noMatchingFoldersOrFiles =>
      'Nenhuma pasta ou arquivo correspondente';

  @override
  String get emptyDirectory => 'Nenhuma pasta ou documento aqui';

  @override
  String get generalSection => 'Geral';

  @override
  String get othersSection => 'Outros';

  @override
  String get appTheme => 'Tema do aplicativo';

  @override
  String get appLanguage => 'Idioma do aplicativo';

  @override
  String get rateUs => 'Avalie-nos';

  @override
  String get feedbackOrSuggestions => 'Feedback ou sugestões';

  @override
  String get moreApps => 'Mais aplicativos';

  @override
  String get privacyAndPolicy => 'Privacidade e política';

  @override
  String get shareApp => 'Compartilhar aplicativo';

  @override
  String get searchSettings => 'Pesquisar configurações...';

  @override
  String get closeSearch => 'Fechar pesquisa';

  @override
  String get noMatchingSettings => 'Nenhuma configuração correspondente';

  @override
  String get themeSystemDefault => 'Padrão do sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get applyTheme => 'Aplicar tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Não foi possível abrir as configurações de acesso a arquivos do Android.';

  @override
  String get noEmailAppAvailable =>
      'Nenhum aplicativo de e-mail disponível neste dispositivo.';

  @override
  String get unableOpenEmailApp =>
      'Não foi possível abrir o aplicativo de e-mail.';

  @override
  String get selectAFile => 'Selecionar um arquivo';

  @override
  String get searchPdfs => 'Pesquisar PDFs';

  @override
  String get searchWordDocuments => 'Pesquisar documentos Word';

  @override
  String get searchPowerPointFiles => 'Pesquisar arquivos PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Não foi possível acessar os arquivos do dispositivo.';

  @override
  String get couldNotScanEditableText =>
      'Não foi possível verificar este PDF em busca de texto editável.';

  @override
  String get noEditingTextFound =>
      'Nenhum texto editável encontrado. Selecione outro arquivo';

  @override
  String get couldNotOpenManagePages =>
      'Não foi possível abrir este PDF para gerenciar páginas.';

  @override
  String get couldNotOpenAnnotate =>
      'Não foi possível abrir este PDF para anotar.';

  @override
  String get couldNotOpenFillSign =>
      'Não foi possível abrir este PDF para preencher e assinar.';

  @override
  String get couldNotOpenAddText =>
      'Não foi possível abrir este PDF para editar.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Páginas do PDF atualizadas e salvas em Downloads.';

  @override
  String get fileName => 'Nome do arquivo';

  @override
  String get enterFileName => 'Digite o nome do arquivo';

  @override
  String get validPdfFilename => 'Digite um nome de arquivo PDF válido.';

  @override
  String get clearFilename => 'Limpar nome';

  @override
  String get pageSize => 'Tamanho da página';

  @override
  String get pageColor => 'Cor da página';

  @override
  String get orientation => 'Orientação';

  @override
  String get pageCount => 'Quantidade de páginas';

  @override
  String get portrait => 'Retrato';

  @override
  String get landscape => 'Paisagem';

  @override
  String get addPage => 'Adicionar página';

  @override
  String get addText => 'Adicionar texto';

  @override
  String get addImage => 'Adicionar imagem';

  @override
  String get annotate => 'Anotar';

  @override
  String get fillAndSign => 'Preencher e assinar';

  @override
  String get closeEditor => 'Fechar editor';

  @override
  String get help => 'Ajuda';

  @override
  String get createPdf => 'Criar PDF';

  @override
  String get addSelectedImages => 'Adicionar imagens selecionadas';

  @override
  String get useSignature => 'Usar assinatura';

  @override
  String get tapToAddSymbol =>
      'Toque em qualquer lugar para adicionar um símbolo';

  @override
  String get textCopied => 'Texto copiado para a área de transferência';

  @override
  String get pdfEditedSuccessfully => 'PDF editado com sucesso';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF preenchido e assinado com sucesso';

  @override
  String get enterText => 'Digite o texto';

  @override
  String get autoFit => 'Ajuste automático';

  @override
  String get bold => 'Negrito';

  @override
  String get italic => 'Itálico';

  @override
  String get underline => 'Sublinhado';

  @override
  String get strikethrough => 'Tachado';

  @override
  String get chooseColor => 'Escolher cor';

  @override
  String get useColor => 'Usar cor';

  @override
  String get customColor => 'Cor personalizada';

  @override
  String get eraser => 'Borracha';

  @override
  String get clearAnnotationsOnPage => 'Limpar anotações desta página';

  @override
  String get smallSize => 'Tamanho pequeno';

  @override
  String get mediumSize => 'Tamanho médio';

  @override
  String get largeSize => 'Tamanho grande';

  @override
  String get lowQuality => 'Baixa qualidade';

  @override
  String get goodQuality => 'Boa qualidade';

  @override
  String get bestQuality => 'Melhor qualidade';

  @override
  String get customRange => 'Intervalo personalizado';

  @override
  String get customRangeSubtitle => 'Dividir por intervalo personalizado';

  @override
  String get fixedRange => 'Intervalo fixo';

  @override
  String get fixedRangeSubtitle => 'Dividir por intervalo fixo de páginas';

  @override
  String get addPdfs => 'Adicionar PDFs';

  @override
  String removeItem(String name) {
    return 'Remover $name';
  }

  @override
  String get removeOutput => 'Remover saída';

  @override
  String get editFilename => 'Editar nome';

  @override
  String renameType(String fileType) {
    return 'Renomear $fileType';
  }

  @override
  String get backToDashboard => 'Voltar ao painel';

  @override
  String get viewLocally => 'Ver localmente';

  @override
  String get compress => 'Comprimir';

  @override
  String get compressingPdf => 'Comprimindo PDF...';

  @override
  String get convertToWord => 'Converter para Word';

  @override
  String get convertToPdf => 'Converter para PDF';

  @override
  String get viewOptions => 'Opções de visualização';

  @override
  String get goToPage => 'Ir para a página';

  @override
  String get printAction => 'Imprimir';

  @override
  String get presentInFullscreen => 'Apresentar em tela cheia';

  @override
  String get exitPresentation => 'Sair da apresentação';

  @override
  String get searchInDocument => 'Pesquisar no documento';

  @override
  String get searchInPdf => 'Pesquisar no PDF';

  @override
  String get searchInPresentation => 'Pesquisar na apresentação';

  @override
  String get storagePath => 'Caminho de armazenamento';

  @override
  String get lastModified => 'Última modificação';

  @override
  String get lastViewed => 'Última visualização';

  @override
  String get unableToOpenFile => 'Não foi possível abrir este arquivo.';

  @override
  String get unableToShareFile => 'Não foi possível compartilhar este arquivo.';

  @override
  String get unableToUpdateBookmark => 'Não foi possível atualizar o favorito.';

  @override
  String get sharingNotAvailable =>
      'Compartilhamento indisponível neste dispositivo.';

  @override
  String get printingNotAvailablePdf =>
      'A impressão de PDF está disponível no Android.';

  @override
  String get sharingNotAvailablePdf =>
      'O compartilhamento de PDF está disponível no Android.';

  @override
  String get printingNotAvailableExcel =>
      'A impressão de arquivos Excel ainda não está disponível.';

  @override
  String get printingNotAvailablePpt =>
      'A impressão de arquivos PowerPoint ainda não está disponível.';

  @override
  String get printingNotAvailableTxt =>
      'A impressão de arquivos de texto ainda não está disponível.';

  @override
  String get printingNotAvailableWord =>
      'A impressão de documentos Word ainda não está disponível.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Não foi possível salvar o PDF convertido.';

  @override
  String get crop => 'Cortar';

  @override
  String get doodle => 'Desenhar';

  @override
  String get textTool => 'Texto';

  @override
  String get leftLabel => 'Esquerda';

  @override
  String get rightLabel => 'Direita';

  @override
  String get removePage => 'Remover página';

  @override
  String addPagesCount(int count) {
    return 'Adicionar $count página(s)';
  }

  @override
  String get couldNotLoadImage => 'Não foi possível carregar esta imagem.';

  @override
  String get couldNotCropImages =>
      'Não foi possível cortar as imagens selecionadas.';

  @override
  String get couldNotExportDoodle => 'Não foi possível exportar o desenho.';

  @override
  String get couldNotFinishProcessingImages =>
      'Não foi possível concluir o processamento das imagens.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Não foi possível abrir o editor de desenho.';

  @override
  String get couldNotOpenTextEditor =>
      'Não foi possível abrir o editor de texto.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get cancel => 'Cancelar';

  @override
  String get apply => 'Aplicar';

  @override
  String get save => 'Salvar';

  @override
  String get done => 'Concluído';

  @override
  String get create => 'Criar';

  @override
  String get next => 'Avançar';

  @override
  String get start => 'Iniciar';

  @override
  String get back => 'Voltar';

  @override
  String get close => 'Fechar';

  @override
  String get clear => 'Limpar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get open => 'Abrir';

  @override
  String get share => 'Compartilhar';

  @override
  String get details => 'Detalhes';

  @override
  String get search => 'Pesquisar';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get delete => 'Excluir';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get rotate => 'Girar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get gotIt => 'Entendi';

  @override
  String get allow => 'Permitir';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get exitPrompt => 'Tem certeza de que deseja sair?';

  @override
  String get permissionRequiredTitle => 'Permissão necessária';

  @override
  String get permissionRequiredBodyBefore =>
      'Para ler e editar documentos no dispositivo, permita que o ';

  @override
  String get permissionRequiredBodyAfter => ' acesse todos os seus arquivos';

  @override
  String get couldNotOpenPermissionSettings =>
      'Não foi possível abrir as configurações de permissão do Android';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get searchLanguages => 'Pesquisar idiomas';

  @override
  String get confirmLanguage => 'Confirmar idioma';

  @override
  String get applyLanguage => 'Aplicar';

  @override
  String get systemDefault => 'Padrão';

  @override
  String get systemDefaultSubtitle => 'Usar idioma do sistema';

  @override
  String get currentlyApplied => 'Atual';

  @override
  String get noMatchingLanguages => 'Nenhum idioma encontrado';

  @override
  String get translationComplete => 'Tradução completa';

  @override
  String get translationPartial => 'Tradução parcial (fallback em inglês)';

  @override
  String get translationAwaiting => 'Fallback em inglês (tradução pendente)';

  @override
  String translationAwaitingNotice(String language) {
    return 'A tradução completa ainda não está disponível para $language. A interface do aplicativo usará inglês até que os recursos sejam adicionados.';
  }

  @override
  String get allFiles => 'Todos os arquivos';

  @override
  String get directories => 'Pastas';

  @override
  String get settings => 'Configurações';

  @override
  String get toolsSection => 'Ferramentas';

  @override
  String filesCount(String count) {
    return '$count arquivos';
  }

  @override
  String get accessNeeded => 'Acesso necessário';

  @override
  String get waitingForStorageAccess => 'Aguardando acesso ao armazenamento…';

  @override
  String get allowStorageAccessToCount =>
      'Permitir acesso ao armazenamento para contar arquivos';

  @override
  String get cameraPermissionRequired => 'Permissão de câmera necessária';

  @override
  String get cameraPermissionMessage =>
      'Permita o acesso à câmera nas Configurações para digitalizar documentos.';

  @override
  String get cameraAccessNeeded =>
      'O acesso à câmera é necessário para digitalizar documentos.';

  @override
  String get couldNotOpenCamera =>
      'Não foi possível abrir a câmera. Tente novamente.';

  @override
  String get categoryAll => 'Tudo';

  @override
  String get categoryPdf => 'PDF';

  @override
  String get categoryWord => 'Word';

  @override
  String get categoryExcel => 'Excel';

  @override
  String get categoryPpt => 'PPT';

  @override
  String get categoryTxt => 'TXT';

  @override
  String get categoryBookmark => 'Favoritos';

  @override
  String get categoryRecent => 'Recentes';

  @override
  String get toolImageToPdf => 'Imagem para PDF';

  @override
  String get toolScanToPdf => 'Digitalizar PDF';

  @override
  String get toolCreatePdf => 'Criar PDF';

  @override
  String get toolPdfToWord => 'PDF para Word';

  @override
  String get toolWordToPdf => 'Word para PDF';

  @override
  String get toolPdfToImage => 'PDF para Imagem';

  @override
  String get toolPptToPdf => 'PPT para PDF';

  @override
  String get toolEditText => 'Editar texto';

  @override
  String get toolAnnotatePdf => 'Anotar PDF';

  @override
  String get toolAddText => 'Adicionar texto';

  @override
  String get toolFillSignPdf => 'Preencher e assinar';

  @override
  String get toolMergePdf => 'Juntar PDF';

  @override
  String get toolSplitPdf => 'Dividir PDF';

  @override
  String get toolManagePages => 'Gerenciar páginas';

  @override
  String get toolCompressPdf => 'Comprimir PDF';

  @override
  String get sortFiles => 'Ordenar arquivos';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortOrder => 'Ordem';

  @override
  String get sortName => 'Nome';

  @override
  String get sortDate => 'Data';

  @override
  String get sortFileSize => 'Tamanho';

  @override
  String get sortFileType => 'Tipo de arquivo';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';

  @override
  String get storageAccessNeededToShowFiles =>
      'O acesso ao armazenamento é necessário para mostrar arquivos';

  @override
  String get waitingForAccess => 'Aguardando acesso…';

  @override
  String get allowStorageAccess => 'Permitir acesso ao armazenamento';

  @override
  String get noRecentFiles => 'Nenhum arquivo recente';

  @override
  String get noBookmarkedFiles => 'Nenhum arquivo favorito';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nenhum arquivo $category encontrado';
  }

  @override
  String get searchForFiles => 'Pesquisar arquivos...';

  @override
  String get clearSearch => 'Limpar pesquisa';

  @override
  String get storageAccessNeededToSearch =>
      'O acesso ao armazenamento é necessário para pesquisar arquivos';

  @override
  String get noFilesFound => 'Nenhum arquivo encontrado';

  @override
  String get noMatchingFiles => 'Nenhum arquivo correspondente';

  @override
  String get searchFolders => 'Pesquisar pastas';

  @override
  String get internalStorage => 'Armazenamento interno';

  @override
  String get storageAccessNeededDirectories =>
      'O acesso ao armazenamento é necessário para mostrar pastas';

  @override
  String get noMatchingFoldersOrFiles =>
      'Nenhuma pasta ou arquivo correspondente';

  @override
  String get emptyDirectory => 'Nenhuma pasta ou documento aqui';

  @override
  String get generalSection => 'Geral';

  @override
  String get othersSection => 'Outros';

  @override
  String get appTheme => 'Tema do aplicativo';

  @override
  String get appLanguage => 'Idioma do aplicativo';

  @override
  String get rateUs => 'Avalie-nos';

  @override
  String get feedbackOrSuggestions => 'Feedback ou sugestões';

  @override
  String get moreApps => 'Mais aplicativos';

  @override
  String get privacyAndPolicy => 'Privacidade e política';

  @override
  String get shareApp => 'Compartilhar aplicativo';

  @override
  String get searchSettings => 'Pesquisar configurações...';

  @override
  String get closeSearch => 'Fechar pesquisa';

  @override
  String get noMatchingSettings => 'Nenhuma configuração correspondente';

  @override
  String get themeSystemDefault => 'Padrão do sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get applyTheme => 'Aplicar tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Não foi possível abrir as configurações de acesso a arquivos do Android.';

  @override
  String get noEmailAppAvailable =>
      'Nenhum aplicativo de e-mail disponível neste dispositivo.';

  @override
  String get unableOpenEmailApp =>
      'Não foi possível abrir o aplicativo de e-mail.';

  @override
  String get selectAFile => 'Selecionar um arquivo';

  @override
  String get searchPdfs => 'Pesquisar PDFs';

  @override
  String get searchWordDocuments => 'Pesquisar documentos Word';

  @override
  String get searchPowerPointFiles => 'Pesquisar arquivos PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Não foi possível acessar os arquivos do dispositivo.';

  @override
  String get couldNotScanEditableText =>
      'Não foi possível verificar este PDF em busca de texto editável.';

  @override
  String get noEditingTextFound =>
      'Nenhum texto editável encontrado. Selecione outro arquivo';

  @override
  String get couldNotOpenManagePages =>
      'Não foi possível abrir este PDF para gerenciar páginas.';

  @override
  String get couldNotOpenAnnotate =>
      'Não foi possível abrir este PDF para anotar.';

  @override
  String get couldNotOpenFillSign =>
      'Não foi possível abrir este PDF para preencher e assinar.';

  @override
  String get couldNotOpenAddText =>
      'Não foi possível abrir este PDF para editar.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Páginas do PDF atualizadas e salvas em Downloads.';

  @override
  String get fileName => 'Nome do arquivo';

  @override
  String get enterFileName => 'Digite o nome do arquivo';

  @override
  String get validPdfFilename => 'Digite um nome de arquivo PDF válido.';

  @override
  String get clearFilename => 'Limpar nome';

  @override
  String get pageSize => 'Tamanho da página';

  @override
  String get pageColor => 'Cor da página';

  @override
  String get orientation => 'Orientação';

  @override
  String get pageCount => 'Quantidade de páginas';

  @override
  String get portrait => 'Retrato';

  @override
  String get landscape => 'Paisagem';

  @override
  String get addPage => 'Adicionar página';

  @override
  String get addText => 'Adicionar texto';

  @override
  String get addImage => 'Adicionar imagem';

  @override
  String get annotate => 'Anotar';

  @override
  String get fillAndSign => 'Preencher e assinar';

  @override
  String get closeEditor => 'Fechar editor';

  @override
  String get help => 'Ajuda';

  @override
  String get createPdf => 'Criar PDF';

  @override
  String get addSelectedImages => 'Adicionar imagens selecionadas';

  @override
  String get useSignature => 'Usar assinatura';

  @override
  String get tapToAddSymbol =>
      'Toque em qualquer lugar para adicionar um símbolo';

  @override
  String get textCopied => 'Texto copiado para a área de transferência';

  @override
  String get pdfEditedSuccessfully => 'PDF editado com sucesso';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF preenchido e assinado com sucesso';

  @override
  String get enterText => 'Digite o texto';

  @override
  String get autoFit => 'Ajuste automático';

  @override
  String get bold => 'Negrito';

  @override
  String get italic => 'Itálico';

  @override
  String get underline => 'Sublinhado';

  @override
  String get strikethrough => 'Tachado';

  @override
  String get chooseColor => 'Escolher cor';

  @override
  String get useColor => 'Usar cor';

  @override
  String get customColor => 'Cor personalizada';

  @override
  String get eraser => 'Borracha';

  @override
  String get clearAnnotationsOnPage => 'Limpar anotações desta página';

  @override
  String get smallSize => 'Tamanho pequeno';

  @override
  String get mediumSize => 'Tamanho médio';

  @override
  String get largeSize => 'Tamanho grande';

  @override
  String get lowQuality => 'Baixa qualidade';

  @override
  String get goodQuality => 'Boa qualidade';

  @override
  String get bestQuality => 'Melhor qualidade';

  @override
  String get customRange => 'Intervalo personalizado';

  @override
  String get customRangeSubtitle => 'Dividir por intervalo personalizado';

  @override
  String get fixedRange => 'Intervalo fixo';

  @override
  String get fixedRangeSubtitle => 'Dividir por intervalo fixo de páginas';

  @override
  String get addPdfs => 'Adicionar PDFs';

  @override
  String removeItem(String name) {
    return 'Remover $name';
  }

  @override
  String get removeOutput => 'Remover saída';

  @override
  String get editFilename => 'Editar nome';

  @override
  String renameType(String fileType) {
    return 'Renomear $fileType';
  }

  @override
  String get backToDashboard => 'Voltar ao painel';

  @override
  String get viewLocally => 'Ver localmente';

  @override
  String get compress => 'Comprimir';

  @override
  String get compressingPdf => 'Comprimindo PDF...';

  @override
  String get convertToWord => 'Converter para Word';

  @override
  String get convertToPdf => 'Converter para PDF';

  @override
  String get viewOptions => 'Opções de visualização';

  @override
  String get goToPage => 'Ir para a página';

  @override
  String get printAction => 'Imprimir';

  @override
  String get presentInFullscreen => 'Apresentar em tela cheia';

  @override
  String get exitPresentation => 'Sair da apresentação';

  @override
  String get searchInDocument => 'Pesquisar no documento';

  @override
  String get searchInPdf => 'Pesquisar no PDF';

  @override
  String get searchInPresentation => 'Pesquisar na apresentação';

  @override
  String get storagePath => 'Caminho de armazenamento';

  @override
  String get lastModified => 'Última modificação';

  @override
  String get lastViewed => 'Última visualização';

  @override
  String get unableToOpenFile => 'Não foi possível abrir este arquivo.';

  @override
  String get unableToShareFile => 'Não foi possível compartilhar este arquivo.';

  @override
  String get unableToUpdateBookmark => 'Não foi possível atualizar o favorito.';

  @override
  String get sharingNotAvailable =>
      'Compartilhamento indisponível neste dispositivo.';

  @override
  String get printingNotAvailablePdf =>
      'A impressão de PDF está disponível no Android.';

  @override
  String get sharingNotAvailablePdf =>
      'O compartilhamento de PDF está disponível no Android.';

  @override
  String get printingNotAvailableExcel =>
      'A impressão de arquivos Excel ainda não está disponível.';

  @override
  String get printingNotAvailablePpt =>
      'A impressão de arquivos PowerPoint ainda não está disponível.';

  @override
  String get printingNotAvailableTxt =>
      'A impressão de arquivos de texto ainda não está disponível.';

  @override
  String get printingNotAvailableWord =>
      'A impressão de documentos Word ainda não está disponível.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Não foi possível salvar o PDF convertido.';

  @override
  String get crop => 'Cortar';

  @override
  String get doodle => 'Desenhar';

  @override
  String get textTool => 'Texto';

  @override
  String get leftLabel => 'Esquerda';

  @override
  String get rightLabel => 'Direita';

  @override
  String get removePage => 'Remover página';

  @override
  String addPagesCount(int count) {
    return 'Adicionar $count página(s)';
  }

  @override
  String get couldNotLoadImage => 'Não foi possível carregar esta imagem.';

  @override
  String get couldNotCropImages =>
      'Não foi possível cortar as imagens selecionadas.';

  @override
  String get couldNotExportDoodle => 'Não foi possível exportar o desenho.';

  @override
  String get couldNotFinishProcessingImages =>
      'Não foi possível concluir o processamento das imagens.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Não foi possível abrir o editor de desenho.';

  @override
  String get couldNotOpenTextEditor =>
      'Não foi possível abrir o editor de texto.';
}
