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
  String get permissionRequiredBodyBefore => 'Para ler e editar documentos no dispositivo, permita que o ';

  @override
  String get permissionRequiredBodyAfter => ' acesse todos os seus arquivos';

  @override
  String get couldNotOpenPermissionSettings => 'Não foi possível abrir as configurações de permissão do Android';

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
  String get allowStorageAccessToCount => 'Permitir acesso ao armazenamento para contar arquivos';

  @override
  String get cameraPermissionRequired => 'Permissão de câmera necessária';

  @override
  String get cameraPermissionMessage => 'Permita o acesso à câmera nas Configurações para digitalizar documentos.';

  @override
  String get cameraAccessNeeded => 'O acesso à câmera é necessário para digitalizar documentos.';

  @override
  String get couldNotOpenCamera => 'Não foi possível abrir a câmera. Tente novamente.';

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
  String get storageAccessNeededToShowFiles => 'O acesso ao armazenamento é necessário para mostrar arquivos';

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
  String get storageAccessNeededToSearch => 'O acesso ao armazenamento é necessário para pesquisar arquivos';

  @override
  String get noFilesFound => 'Nenhum arquivo encontrado';

  @override
  String get noMatchingFiles => 'Nenhum arquivo correspondente';

  @override
  String get searchFolders => 'Pesquisar pastas';

  @override
  String get internalStorage => 'Armazenamento interno';

  @override
  String get storageAccessNeededDirectories => 'O acesso ao armazenamento é necessário para mostrar pastas';

  @override
  String get noMatchingFoldersOrFiles => 'Nenhuma pasta ou arquivo correspondente';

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
  String get unableOpenFileAccessSettings => 'Não foi possível abrir as configurações de acesso a arquivos do Android.';

  @override
  String get noEmailAppAvailable => 'Nenhum aplicativo de e-mail disponível neste dispositivo.';

  @override
  String get unableOpenEmailApp => 'Não foi possível abrir o aplicativo de e-mail.';

  @override
  String get selectAFile => 'Selecionar um arquivo';

  @override
  String get searchPdfs => 'Pesquisar PDFs';

  @override
  String get searchWordDocuments => 'Pesquisar documentos Word';

  @override
  String get searchPowerPointFiles => 'Pesquisar arquivos PowerPoint';

  @override
  String get couldNotAccessDeviceFiles => 'Não foi possível acessar os arquivos do dispositivo.';

  @override
  String get couldNotScanEditableText => 'Não foi possível verificar este PDF em busca de texto editável.';

  @override
  String get noEditingTextFound => 'Nenhum texto editável encontrado. Selecione outro arquivo';

  @override
  String get couldNotOpenManagePages => 'Não foi possível abrir este PDF para gerenciar páginas.';

  @override
  String get couldNotOpenAnnotate => 'Não foi possível abrir este PDF para anotar.';

  @override
  String get couldNotOpenFillSign => 'Não foi possível abrir este PDF para preencher e assinar.';

  @override
  String get couldNotOpenAddText => 'Não foi possível abrir este PDF para editar.';

  @override
  String get pdfPagesUpdatedNotice => 'Páginas do PDF atualizadas e salvas em Downloads.';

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
  String get tapToAddSymbol => 'Toque em qualquer lugar para adicionar um símbolo';

  @override
  String get textCopied => 'Texto copiado para a área de transferência';

  @override
  String get pdfEditedSuccessfully => 'PDF editado com sucesso';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF preenchido e assinado com sucesso';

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
  String get sharingNotAvailable => 'Compartilhamento indisponível neste dispositivo.';

  @override
  String get printingNotAvailablePdf => 'A impressão de PDF está disponível no Android.';

  @override
  String get sharingNotAvailablePdf => 'O compartilhamento de PDF está disponível no Android.';

  @override
  String get printingNotAvailableExcel => 'A impressão de arquivos Excel ainda não está disponível.';

  @override
  String get printingNotAvailablePpt => 'A impressão de arquivos PowerPoint ainda não está disponível.';

  @override
  String get printingNotAvailableTxt => 'A impressão de arquivos de texto ainda não está disponível.';

  @override
  String get printingNotAvailableWord => 'A impressão de documentos Word ainda não está disponível.';

  @override
  String get couldNotSaveConvertedPdf => 'Não foi possível salvar o PDF convertido.';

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
  String get couldNotCropImages => 'Não foi possível cortar as imagens selecionadas.';

  @override
  String get couldNotExportDoodle => 'Não foi possível exportar o desenho.';

  @override
  String get couldNotFinishProcessingImages => 'Não foi possível concluir o processamento das imagens.';

  @override
  String get couldNotOpenDoodleEditor => 'Não foi possível abrir o editor de desenho.';

  @override
  String get couldNotOpenTextEditor => 'Não foi possível abrir o editor de texto.';

  @override
  String get brushSize => 'Tamanho do pincel';

  @override
  String get createSignature => 'Criar assinatura';

  @override
  String get discardChangesTitle => 'Descartar alterações?';

  @override
  String get unsavedEditsMessage => 'As alterações do documento não foram salvas.';

  @override
  String get splitMethod => 'Método de divisão';

  @override
  String get intervalSettings => 'Configurações do intervalo';

  @override
  String get convertedSuccessfully => 'Conversão concluída';

  @override
  String get continueAction => 'Continuar';

  @override
  String get selectPages => 'Selecionar páginas';

  @override
  String get applyToAll => 'Aplicar a todos';

  @override
  String get tapToEnter => 'Toque para digitar';

  @override
  String get opacity => 'Opacidade';

  @override
  String get fontSize => 'Tamanho da fonte';

  @override
  String get selectedImagesLabel => 'Imagens selecionadas:';

  @override
  String get brushTool => 'Pincel';

  @override
  String get lineTool => 'Linha';

  @override
  String get arrowTool => 'Seta';

  @override
  String get rectangleTool => 'Retângulo';

  @override
  String get roundedRectangleTool => 'Retângulo arredondado';

  @override
  String get circleTool => 'Círculo';

  @override
  String get starTool => 'Estrela';

  @override
  String get triangleTool => 'Triângulo';

  @override
  String get sizeLabel => 'Tamanho';

  @override
  String get pdfNameAlreadyExists => 'Já existe um PDF com este nome. Escolha outro nome.';

  @override
  String get longPressToSort => 'Toque e segure para ordenar manualmente';

  @override
  String get keepOnePage => 'Mantenha pelo menos uma página para salvar o PDF.';

  @override
  String get addOneImage => 'Adicione pelo menos uma imagem para criar um PDF.';

  @override
  String get chooseAlbum => 'Escolher um álbum';

  @override
  String get editorTips => 'Dicas do editor';

  @override
  String get editorTipsDescription => 'Use a barra de ferramentas para adicionar texto, imagens, anotações à mão livre ou uma assinatura. Toque em um objeto para selecioná-lo, arraste para movê-lo e use a alça do canto para redimensioná-lo. Desfazer e refazer ficam na barra superior. Confirme para criar o PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get tapToEdit => 'Toque para editar';

  @override
  String imagesGenerated(int count) {
    return '$count imagens geradas';
  }

  @override
  String get wordConversionDisclaimer => 'Texto e parágrafos foram convertidos neste dispositivo. Imagens e layouts complexos podem ser diferentes.';

  @override
  String renameFileType(String fileType) {
    return 'Renomear $fileType';
  }

  @override
  String savedBytes(String size) {
    return '$size economizados';
  }

  @override
  String get noSpaceSaved => 'Nenhum espaço economizado';

  @override
  String reductionPercent(String percent) {
    return 'Redução de $percent%';
  }

  @override
  String get outputLargerThanOriginal => 'O resultado é maior que o original';

  @override
  String get outputUnchanged => 'O tamanho do resultado não mudou';

  @override
  String get originalPdfLabel => 'PDF original';

  @override
  String get originalSizeLabel => 'Tamanho original';

  @override
  String get compressedSizeLabel => 'Tamanho comprimido';

  @override
  String get spaceSavedLabel => 'Espaço economizado';

  @override
  String get reductionLabel => 'Redução';

  @override
  String get convertedImagePreview => 'Pré-visualização da imagem convertida';

  @override
  String get sourcePdfPreview => 'Pré-visualização do PDF de origem';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType renomeado com sucesso';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Já existe um $fileType com esse nome';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '$fileType gerado não encontrado';
  }

  @override
  String get pdfHasNoPages => 'O PDF não tem páginas';

  @override
  String get pdfPreviewRenderFailed => 'Não foi possível renderizar a pré-visualização do PDF';

  @override
  String get pdfPreviewEncodeFailed => 'Não foi possível codificar a pré-visualização do PDF';

  @override
  String get invalidFileNameCharacters => 'O nome do arquivo contém caracteres inválidos';

  @override
  String get renameUnavailable => 'A renomeação não está disponível neste dispositivo';

  @override
  String get pdfUnavailable => 'O arquivo PDF não está disponível';

  @override
  String get downloadsUnavailable => 'Não foi possível abrir Downloads';

  @override
  String get fileManagerUnavailable => 'O gerenciador de arquivos não está disponível neste dispositivo';

  @override
  String get openFileInAppFailed => 'Não foi possível abrir o arquivo neste aplicativo';

  @override
  String get compressionLabel => 'Compressão';

  @override
  String get compressedSuccessfully => 'Compactado com sucesso';

  @override
  String get imagesConvertedSuccessfully => 'Imagens convertidas com sucesso';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Não foi possível renomear $fileType';
  }

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get addPages => 'Adicionar páginas';

  @override
  String pageNumber(int number) {
    return 'Página $number';
  }

  @override
  String get couldNotAccessStorage => 'Não foi possível acessar o armazenamento.';

  @override
  String get pdfNoLongerAvailable => 'Este PDF não está mais disponível.';

  @override
  String get unableToOpenThisPdf => 'Não foi possível abrir este PDF.';

  @override
  String get storageAccessNeededToShowPdfs => 'É necessário acessar o armazenamento para exibir PDFs';

  @override
  String get noPdfFilesFound => 'Nenhum arquivo PDF encontrado';

  @override
  String get noMatchingPdfsFound => 'Nenhum arquivo PDF correspondente encontrado';

  @override
  String get addedToBookmark => 'Adicionado aos favoritos';

  @override
  String get removedFromBookmark => 'Removido dos favoritos';

  @override
  String get removeBookmark => 'Remover dos favoritos';

  @override
  String get pageByPageHorizontal => 'Página a página - horizontal';

  @override
  String get pageByPageVertical => 'Página a página - vertical';

  @override
  String get continuousHorizontal => 'Contínuo - horizontal';

  @override
  String get continuousVerticalDefault => 'Contínuo - vertical (padrão)';

  @override
  String get unableToSharePdf => 'Não foi possível compartilhar este PDF.';

  @override
  String get unableToPrintPdf => 'Não foi possível imprimir este PDF.';

  @override
  String get pdfCompressedSavedDownloads => 'PDF compactado e salvo em Downloads com sucesso.';

  @override
  String get couldNotSaveCompressedPdf => 'Não foi possível salvar o PDF compactado.';

  @override
  String get couldNotChooseUnusedFilename => 'Não foi possível escolher um nome de arquivo disponível.';

  @override
  String get couldNotSafelyCompressPdf => 'Não foi possível compactar este PDF com segurança. O arquivo original não foi alterado.';

  @override
  String get wordFileAlreadyExists => 'Já existe um arquivo Word com este nome. Escolha outro nome.';

  @override
  String get couldNotSaveWordFile => 'Não foi possível salvar o arquivo Word. Tente novamente.';

  @override
  String get savedDocxCouldNotBeVerified => 'Não foi possível verificar o DOCX salvo.';

  @override
  String get notEnoughStorageForWord => 'Não há espaço de armazenamento suficiente para criar o documento Word.';

  @override
  String get pdfToWordConversionFailed => 'Falha ao converter PDF para Word.';

  @override
  String get couldNotReadPdfForWord => 'Não foi possível ler este PDF. Ele pode estar danificado ou protegido por senha.';

  @override
  String get convertingToWord => 'Convertendo para Word...';

  @override
  String get enterPageNumberToJump => 'Digite o número da página para ir até ela';

  @override
  String pageNumberRange(int count) {
    return 'Digite o número da página (de 1 a $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Layout de leitura e aparência';

  @override
  String get compressionNoReduction => 'Não houve redução significativa no tamanho do arquivo. O PDF pode já estar otimizado ou conter recursos incompatíveis. O arquivo original não foi alterado.';

  @override
  String get pptSlidesExportNotice => 'Os slides são exportados como imagens renderizadas. O texto no PDF não pode ser selecionado.';

  @override
  String get couldNotReadPresentation => 'Não foi possível ler a apresentação selecionada.';

  @override
  String get passwordProtectedPresentationCannotConvert => 'Apresentações protegidas por senha não podem ser convertidas.';

  @override
  String get couldNotConvertPresentation => 'Não foi possível converter esta apresentação. Tente novamente.';

  @override
  String get convertingToPdf => 'Convertendo para PDF...';

  @override
  String get enterSlideNumberToJump => 'Digite o número do slide para ir até ele';

  @override
  String slideNumberRange(int count) {
    return 'Digite o número do slide (de 1 a $count):';
  }

  @override
  String get unableToReadTextFile => 'Não foi possível ler este arquivo de texto.';

  @override
  String get continuousVertical => 'Contínuo - vertical';

  @override
  String get unableToReadRtfFile => 'Não foi possível ler este arquivo RTF.';

  @override
  String get wordViewerPdfExportNotice => 'Este visualizador exporta páginas renderizadas. O texto no PDF não pode ser selecionado.';

  @override
  String get couldNotReadWordDocument => 'Não foi possível ler o documento Word selecionado.';

  @override
  String get passwordProtectedWordCannotConvert => 'Documentos Word protegidos por senha não podem ser convertidos.';

  @override
  String get couldNotConvertWordDocument => 'Não foi possível converter este documento Word. Tente novamente.';

  @override
  String galleryImageCount(int count) {
    return 'Imagens: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Selecionados: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Assinatura $number';
  }

  @override
  String get createNewSignature => 'Criar nova assinatura';

  @override
  String get templateBlank => 'Em branco';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Notas';

  @override
  String get paperLetter => 'Carta';

  @override
  String get paperLegal => 'Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Diminuir número de páginas';

  @override
  String get increasePageCount => 'Aumentar número de páginas';

  @override
  String imageOfTotal(int current, int total) {
    return 'Imagem $current de $total';
  }

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterAuto => 'Automático';

  @override
  String get filterDocs => 'Documentos';

  @override
  String get filterColor => 'Cor';

  @override
  String get filterImage => 'Imagem';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Melhorar';

  @override
  String get filterEnhance2 => 'Melhorar 2';

  @override
  String get filterBlackWhite => 'Preto e branco';

  @override
  String get filterBlackWhite2 => 'Preto e branco 2';

  @override
  String get filterGray => 'Cinza';

  @override
  String get filterInvert => 'Inverter';

  @override
  String get couldNotProcessImage => 'Não foi possível processar esta imagem.';

  @override
  String get couldNotLoadGalleryImages => 'Não foi possível carregar as imagens. Verifique o acesso às fotos e tente novamente.';

  @override
  String get closeAlbums => 'Fechar álbuns';

  @override
  String get allImages => 'Todas as imagens';

  @override
  String get deselectAll => 'Desmarcar tudo';

  @override
  String get selectAll => 'Selecionar tudo';

  @override
  String get noImagesInAlbum => 'Nenhuma imagem neste álbum';

  @override
  String get deselectImage => 'Desmarcar imagem';

  @override
  String get selectImage => 'Selecionar imagem';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'A ordem das páginas selecionada é inválida.';

  @override
  String get couldNotSafelyReorderPdf => 'Não foi possível reordenar este PDF com segurança. O original não foi alterado.';

  @override
  String get couldNotSavePdf => 'Não foi possível salvar o PDF. Tente novamente.';

  @override
  String brushSizeValue(String size) {
    return 'Pincel $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Borracha $size';
  }

  @override
  String get eraserActive => 'Borracha ativa';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF anotado com sucesso.';

  @override
  String get addAnnotationBeforeSaving => 'Adicione uma anotação antes de salvar.';

  @override
  String get pdfPagesChangedDuringAnnotation => 'As páginas do PDF mudaram enquanto o editor de anotações estava aberto.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Não foi possível carregar a página $page do PDF.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Não foi possível finalizar a página $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf => 'Não foi possível salvar o PDF anotado. O original não foi alterado.';

  @override
  String get switchToNavigationMode => 'Mudar para o modo de navegação';

  @override
  String get switchToDrawingMode => 'Mudar para o modo de desenho';
}
