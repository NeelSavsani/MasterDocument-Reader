// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Annulla';

  @override
  String get apply => 'Applica';

  @override
  String get save => 'Salva';

  @override
  String get done => 'Fatto';

  @override
  String get create => 'Crea';

  @override
  String get next => 'Avanti';

  @override
  String get start => 'Inizia';

  @override
  String get back => 'Indietro';

  @override
  String get close => 'Chiudi';

  @override
  String get clear => 'Cancella';

  @override
  String get retry => 'Riprova';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get open => 'Apri';

  @override
  String get share => 'Condividi';

  @override
  String get details => 'Dettagli';

  @override
  String get search => 'Cerca';

  @override
  String get undo => 'Annulla';

  @override
  String get redo => 'Ripeti';

  @override
  String get delete => 'Elimina';

  @override
  String get duplicate => 'Duplica';

  @override
  String get edit => 'Modifica';

  @override
  String get copy => 'Copia';

  @override
  String get rotate => 'Ruota';

  @override
  String get confirm => 'Conferma';

  @override
  String get discard => 'Scarta';

  @override
  String get keepEditing => 'Continua a modificare';

  @override
  String get gotIt => 'Ho capito';

  @override
  String get allow => 'Consenti';

  @override
  String get openSettings => 'Apri impostazioni';

  @override
  String get moreOptions => 'Altre opzioni';

  @override
  String get exitPrompt => 'Sei sicuro di voler uscire?';

  @override
  String get permissionRequiredTitle => 'Autorizzazione richiesta';

  @override
  String get permissionRequiredBodyBefore =>
      'Per leggere e modificare documenti sul dispositivo, consenti a ';

  @override
  String get permissionRequiredBodyAfter => ' di accedere a tutti i file';

  @override
  String get couldNotOpenPermissionSettings =>
      'Impossibile aprire le impostazioni delle autorizzazioni Android';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get searchLanguages => 'Cerca lingue';

  @override
  String get confirmLanguage => 'Conferma lingua';

  @override
  String get applyLanguage => 'Applica';

  @override
  String get systemDefault => 'Predefinita';

  @override
  String get systemDefaultSubtitle => 'Usa lingua di sistema';

  @override
  String get currentlyApplied => 'Attuale';

  @override
  String get noMatchingLanguages => 'Nessuna lingua trovata';

  @override
  String get translationComplete => 'Traduzione completa';

  @override
  String get translationPartial => 'Traduzione parziale (fallback inglese)';

  @override
  String get translationAwaiting => 'Fallback inglese (traduzione in sospeso)';

  @override
  String translationAwaitingNotice(String language) {
    return 'La traduzione completa non è ancora disponibile per $language. L\'app utilizzerà l\'inglese fino all\'aggiunta della traduzione.';
  }

  @override
  String get allFiles => 'Tutti i file';

  @override
  String get directories => 'Cartelle';

  @override
  String get settings => 'Impostazioni';

  @override
  String get converterSection => 'Convertitore';

  @override
  String get toolsSection => 'Strumenti';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString file',
      one: '$countString file',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'Accesso richiesto';

  @override
  String get waitingForStorageAccess => 'In attesa dell\'accesso alla memoria…';

  @override
  String get allowStorageAccessToCount =>
      'Consenti accesso alla memoria per contare i file';

  @override
  String get cameraPermissionRequired => 'Autorizzazione fotocamera richiesta';

  @override
  String get cameraPermissionMessage =>
      'Consenti l\'accesso alla fotocamera nelle Impostazioni per scansionare documenti.';

  @override
  String get cameraAccessNeeded =>
      'L\'accesso alla fotocamera è necessario per scansionare i documenti.';

  @override
  String get couldNotOpenCamera => 'Impossibile aprire la fotocamera. Riprova.';

  @override
  String get categoryAll => 'Tutti';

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
  String get categoryBookmark => 'Preferiti';

  @override
  String get categoryRecent => 'Recenti';

  @override
  String get toolImageToPdf => 'Immagine in PDF';

  @override
  String get toolScanToPdf => 'Scansiona in PDF';

  @override
  String get toolCreatePdf => 'Crea PDF';

  @override
  String get toolPdfToWord => 'PDF in Word';

  @override
  String get toolWordToPdf => 'Word in PDF';

  @override
  String get toolPdfToImage => 'PDF in Immagine';

  @override
  String get toolPptToPdf => 'PPT in PDF';

  @override
  String get toolEditText => 'Modifica testo';

  @override
  String get toolAnnotatePdf => 'Annota PDF';

  @override
  String get toolAddText => 'Aggiungi testo';

  @override
  String get toolFillSignPdf => 'Compila e firma PDF';

  @override
  String get toolMergePdf => 'Unisci PDF';

  @override
  String get toolSplitPdf => 'Dividi PDF';

  @override
  String get toolManagePages => 'Gestisci pagine';

  @override
  String get toolCompressPdf => 'Comprimi PDF';

  @override
  String get toolRecycleBin => 'Cestino';

  @override
  String get sortFiles => 'Ordina file';

  @override
  String get sortBy => 'Ordina per';

  @override
  String get sortOrder => 'Ordine';

  @override
  String get sortName => 'Nome';

  @override
  String get sortDate => 'Data';

  @override
  String get sortFileSize => 'Dimensione';

  @override
  String get sortFileType => 'Tipo di file';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';

  @override
  String get storageAccessNeededToShowFiles =>
      'Accesso alla memoria necessario per mostrare i file';

  @override
  String get waitingForAccess => 'In attesa di accesso…';

  @override
  String get allowStorageAccess => 'Consenti accesso alla memoria';

  @override
  String get noRecentFiles => 'Nessun file recente';

  @override
  String get noBookmarkedFiles => 'Nessun file preferito';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nessun file $category trovato';
  }

  @override
  String get searchForFiles => 'Cerca file...';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get storageAccessNeededToSearch =>
      'Accesso alla memoria necessario per cercare file';

  @override
  String get noFilesFound => 'Nessun file trovato';

  @override
  String get noMatchingFiles => 'Nessun file corrispondente';

  @override
  String get searchFolders => 'Cerca cartelle';

  @override
  String get internalStorage => 'Memoria interna';

  @override
  String get storageAccessNeededDirectories =>
      'Accesso alla memoria necessario per mostrare le cartelle';

  @override
  String get noMatchingFoldersOrFiles =>
      'Nessuna cartella o file corrispondente';

  @override
  String get emptyDirectory => 'Nessuna cartella o documento qui';

  @override
  String get generalSection => 'Generale';

  @override
  String get othersSection => 'Altro';

  @override
  String get appTheme => 'Tema app';

  @override
  String get appLanguage => 'Lingua app';

  @override
  String get rateUs => 'Valutaci';

  @override
  String get feedbackOrSuggestions => 'Feedback o suggerimenti';

  @override
  String get moreApps => 'Altre app';

  @override
  String get privacyAndPolicy => 'Privacy e norme';

  @override
  String get shareApp => 'Condividi app';

  @override
  String get searchSettings => 'Cerca impostazioni...';

  @override
  String get closeSearch => 'Chiudi ricerca';

  @override
  String get noMatchingSettings => 'Nessuna impostazione corrispondente';

  @override
  String get themeSystemDefault => 'Predefinito di sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get applyTheme => 'Applica tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Impossibile aprire le impostazioni di accesso ai file Android.';

  @override
  String get noEmailAppAvailable =>
      'Nessuna app e-mail disponibile su questo dispositivo.';

  @override
  String get unableOpenEmailApp => 'Impossibile aprire l\'app e-mail.';

  @override
  String get selectAFile => 'Seleziona un file';

  @override
  String get searchPdfs => 'Cerca PDF';

  @override
  String get searchWordDocuments => 'Cerca documenti Word';

  @override
  String get searchPowerPointFiles => 'Cerca file PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Impossibile accedere ai file del dispositivo.';

  @override
  String get couldNotScanEditableText =>
      'Impossibile scansionare questo PDF per testo modificabile.';

  @override
  String get noEditingTextFound =>
      'Nessun testo modificabile trovato. Seleziona un altro file';

  @override
  String get couldNotOpenManagePages =>
      'Impossibile aprire questo PDF per gestire le pagine.';

  @override
  String get couldNotOpenAnnotate =>
      'Impossibile aprire questo PDF per le annotazioni.';

  @override
  String get couldNotOpenFillSign =>
      'Impossibile aprire questo PDF per compilare e firmare.';

  @override
  String get couldNotOpenAddText =>
      'Impossibile aprire questo PDF per la modifica.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Pagine PDF aggiornate e salvate in Download.';

  @override
  String get fileName => 'Nome file';

  @override
  String get enterFileName => 'Inserisci nome file';

  @override
  String get validPdfFilename => 'Inserisci un nome file PDF valido.';

  @override
  String get clearFilename => 'Cancella nome file';

  @override
  String get pageSize => 'Formato pagina';

  @override
  String get pageColor => 'Colore pagina';

  @override
  String get orientation => 'Orientamento';

  @override
  String get pageCount => 'Numero pagine';

  @override
  String get portrait => 'Verticale';

  @override
  String get landscape => 'Orizzontale';

  @override
  String get addPage => 'Aggiungi pagina';

  @override
  String get addText => 'Aggiungi testo';

  @override
  String get addImage => 'Aggiungi immagine';

  @override
  String get annotate => 'Annota';

  @override
  String get fillAndSign => 'Compila e firma';

  @override
  String get closeEditor => 'Chiudi editor';

  @override
  String get help => 'Aiuto';

  @override
  String get createPdf => 'Crea PDF';

  @override
  String get addSelectedImages => 'Aggiungi immagini selezionate';

  @override
  String get useSignature => 'Usa firma';

  @override
  String get tapToAddSymbol => 'Tocca ovunque per aggiungere un simbolo';

  @override
  String get textCopied => 'Testo copiato negli appunti';

  @override
  String get pdfEditedSuccessfully => 'PDF modificato con successo';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF compilato e firmato con successo';

  @override
  String get enterText => 'Inserisci testo';

  @override
  String get autoFit => 'Adatta automaticamente';

  @override
  String get bold => 'Grassetto';

  @override
  String get italic => 'Corsivo';

  @override
  String get underline => 'Sottolineato';

  @override
  String get strikethrough => 'Barrato';

  @override
  String get chooseColor => 'Scegli colore';

  @override
  String get useColor => 'Usa colore';

  @override
  String get customColor => 'Colore personalizzato';

  @override
  String get eraser => 'Gomma';

  @override
  String get clearAnnotationsOnPage => 'Cancella annotazioni su questa pagina';

  @override
  String get smallSize => 'Dimensione piccola';

  @override
  String get mediumSize => 'Dimensione media';

  @override
  String get largeSize => 'Dimensione grande';

  @override
  String get lowQuality => 'Qualità bassa';

  @override
  String get goodQuality => 'Buona qualità';

  @override
  String get bestQuality => 'Qualità migliore';

  @override
  String get customRange => 'Intervallo personalizzato';

  @override
  String get customRangeSubtitle => 'Dividi per intervallo personalizzato';

  @override
  String get fixedRange => 'Intervallo fisso';

  @override
  String get fixedRangeSubtitle => 'Dividi per intervallo fisso di pagine';

  @override
  String get addPdfs => 'Aggiungi PDF';

  @override
  String removeItem(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get removeOutput => 'Rimuovi output';

  @override
  String get editFilename => 'Modifica nome file';

  @override
  String renameType(String fileType) {
    return 'Rinomina $fileType';
  }

  @override
  String get backToDashboard => 'Torna alla dashboard';

  @override
  String get viewLocally => 'Visualizza localmente';

  @override
  String get compress => 'Comprimi';

  @override
  String get compressingPdf => 'Compressione PDF...';

  @override
  String get convertToWord => 'Converti in Word';

  @override
  String get convertToPdf => 'Converti in PDF';

  @override
  String get viewOptions => 'Opzioni vista';

  @override
  String get goToPage => 'Vai alla pagina';

  @override
  String get printAction => 'Stampa';

  @override
  String get presentInFullscreen => 'Presenta a schermo intero';

  @override
  String get exitPresentation => 'Esci da presentazione';

  @override
  String get searchInDocument => 'Cerca nel documento';

  @override
  String get searchInPdf => 'Cerca nel PDF';

  @override
  String get searchInPresentation => 'Cerca nella presentazione';

  @override
  String get storagePath => 'Percorso di archiviazione';

  @override
  String get lastModified => 'Ultima modifica';

  @override
  String get lastViewed => 'Ultima visualizzazione';

  @override
  String get unableToOpenFile => 'Impossibile aprire questo file.';

  @override
  String get unableToShareFile => 'Impossibile condividere questo file.';

  @override
  String get unableToUpdateBookmark => 'Impossibile aggiornare il preferito.';

  @override
  String get sharingNotAvailable =>
      'Condivisione non disponibile su questo dispositivo.';

  @override
  String get printingNotAvailablePdf =>
      'La stampa PDF è disponibile su Android.';

  @override
  String get sharingNotAvailablePdf =>
      'La condivisione PDF è disponibile su Android.';

  @override
  String get printingNotAvailableExcel =>
      'La stampa di file Excel non è ancora disponibile.';

  @override
  String get printingNotAvailablePpt =>
      'La stampa di file PowerPoint non è ancora disponibile.';

  @override
  String get printingNotAvailableTxt =>
      'La stampa di file di testo non è ancora disponibile.';

  @override
  String get printingNotAvailableWord =>
      'La stampa di documenti Word non è ancora disponibile.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Impossibile salvare il PDF convertito.';

  @override
  String get crop => 'Ritaglia';

  @override
  String get doodle => 'Disegna';

  @override
  String get textTool => 'Testo';

  @override
  String get leftLabel => 'Sinistra';

  @override
  String get rightLabel => 'Destra';

  @override
  String get removePage => 'Rimuovi pagina';

  @override
  String addPagesCount(int count) {
    return 'Aggiungi $count pagina/e';
  }

  @override
  String get couldNotLoadImage => 'Impossibile caricare questa immagine.';

  @override
  String get couldNotCropImages =>
      'Impossibile ritagliare le immagini selezionate.';

  @override
  String get couldNotExportDoodle => 'Impossibile esportare il disegno.';

  @override
  String get couldNotFinishProcessingImages =>
      'Impossibile completare l\'elaborazione delle immagini.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Impossibile aprire l\'editor di disegno.';

  @override
  String get couldNotOpenTextEditor => 'Impossibile aprire l\'editor di testo.';

  @override
  String get brushSize => 'Dimensione pennello';

  @override
  String get createSignature => 'Crea firma';

  @override
  String get discardChangesTitle => 'Annullare le modifiche?';

  @override
  String get unsavedEditsMessage =>
      'Le modifiche al documento non sono state salvate.';

  @override
  String get splitMethod => 'Metodo di divisione';

  @override
  String get intervalSettings => 'Impostazioni intervallo';

  @override
  String get convertedSuccessfully => 'Conversione completata';

  @override
  String get continueAction => 'Continua';

  @override
  String get selectPages => 'Seleziona pagine';

  @override
  String get applyToAll => 'Applica a tutto';

  @override
  String get tapToEnter => 'Tocca per inserire';

  @override
  String get opacity => 'Opacità';

  @override
  String get fontSize => 'Dimensione carattere';

  @override
  String get selectedImagesLabel => 'Immagini selezionate:';

  @override
  String get brushTool => 'Pennello';

  @override
  String get lineTool => 'Linea';

  @override
  String get arrowTool => 'Freccia';

  @override
  String get rectangleTool => 'Rettangolo';

  @override
  String get roundedRectangleTool => 'Rettangolo arrotondato';

  @override
  String get circleTool => 'Cerchio';

  @override
  String get starTool => 'Stella';

  @override
  String get triangleTool => 'Triangolo';

  @override
  String get sizeLabel => 'Dimensione';

  @override
  String get pdfNameAlreadyExists =>
      'Esiste già un PDF con questo nome. Scegli un altro nome.';

  @override
  String get longPressToSort => 'Tieni premuto per ordinare manualmente';

  @override
  String get keepOnePage => 'Mantieni almeno una pagina per salvare il PDF.';

  @override
  String get addOneImage => 'Aggiungi almeno un’immagine per creare un PDF.';

  @override
  String get chooseAlbum => 'Scegli un album';

  @override
  String get editorTips => 'Suggerimenti dell’editor';

  @override
  String get editorTipsDescription =>
      'Usa la barra degli strumenti per aggiungere testo, immagini, annotazioni a mano libera o una firma. Tocca un oggetto per selezionarlo, trascinalo per spostarlo e usa la maniglia nell’angolo per ridimensionarlo. Annulla e Ripeti sono nella barra superiore. Conferma per creare il PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Pagina $current di $total';
  }

  @override
  String get tapToEdit => 'Tocca per modificare';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count immagini generate',
      one: '1 immagine generata',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'Testo e paragraf sono stati convertiti su questo dispositivo. Immagini e layout complessi potrebbero differire.';

  @override
  String renameFileType(String fileType) {
    return 'Rinomina $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'Risparmiati $size';
  }

  @override
  String get noSpaceSaved => 'Nessuno spazio risparmiato';

  @override
  String reductionPercent(String percent) {
    return 'Riduzione del $percent%';
  }

  @override
  String get outputLargerThanOriginal =>
      'Il risultato è più grande dell’originale';

  @override
  String get outputUnchanged => 'La dimensione del risultato è invariata';

  @override
  String get originalPdfLabel => 'PDF originale';

  @override
  String get originalSizeLabel => 'Dimensione originale';

  @override
  String get compressedSizeLabel => 'Dimensione compressa';

  @override
  String get spaceSavedLabel => 'Spazio risparmiato';

  @override
  String get reductionLabel => 'Riduzione';

  @override
  String get convertedImagePreview => 'Anteprima dell’immagine convertita';

  @override
  String get sourcePdfPreview => 'Anteprima del PDF sorgente';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType rinominato correttamente';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Esiste già un $fileType con questo nome';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '$fileType generato non trovato';
  }

  @override
  String get pdfHasNoPages => 'Il PDF non contiene pagine';

  @override
  String get pdfPreviewRenderFailed =>
      'Impossibile renderizzare l’anteprima PDF';

  @override
  String get pdfPreviewEncodeFailed => 'Impossibile codificare l’anteprima PDF';

  @override
  String get invalidFileNameCharacters =>
      'Il nome contiene caratteri non validi';

  @override
  String get renameUnavailable =>
      'La rinomina non è disponibile su questo dispositivo';

  @override
  String get pdfUnavailable => 'File PDF non disponibile';

  @override
  String get downloadsUnavailable => 'Impossibile aprire Download';

  @override
  String get fileManagerUnavailable =>
      'Gestione file non disponibile su questo dispositivo';

  @override
  String get openFileInAppFailed => 'Impossibile aprire il file in questa app';

  @override
  String get compressionLabel => 'Compressione';

  @override
  String get compressedSuccessfully => 'Compressione completata';

  @override
  String get imagesConvertedSuccessfully => 'Immagini convertite correttamente';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Impossibile rinominare $fileType';
  }

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get addPages => 'Aggiungi pagine';

  @override
  String pageNumber(int number) {
    return 'Pagina $number';
  }

  @override
  String get couldNotAccessStorage =>
      'Impossibile accedere allo spazio di archiviazione.';

  @override
  String get pdfNoLongerAvailable => 'Questo PDF non è più disponibile.';

  @override
  String get unableToOpenThisPdf => 'Impossibile aprire questo PDF.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'È necessario accedere allo spazio di archiviazione per mostrare i PDF';

  @override
  String get noPdfFilesFound => 'Nessun file PDF trovato';

  @override
  String get noMatchingPdfsFound => 'Nessun file PDF corrispondente trovato';

  @override
  String get addedToBookmark => 'Aggiunto ai preferiti';

  @override
  String get removedFromBookmark => 'Rimosso dai preferiti';

  @override
  String get removeBookmark => 'Rimuovi dai preferiti';

  @override
  String get pageByPageHorizontal => 'Pagina per pagina - orizzontale';

  @override
  String get pageByPageVertical => 'Pagina per pagina - verticale';

  @override
  String get continuousHorizontal => 'Continuo - orizzontale';

  @override
  String get continuousVerticalDefault => 'Continuo - verticale (predefinito)';

  @override
  String get unableToSharePdf => 'Impossibile condividere questo PDF.';

  @override
  String get unableToPrintPdf => 'Impossibile stampare questo PDF.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF compresso e salvato in Download.';

  @override
  String get couldNotSaveCompressedPdf =>
      'Impossibile salvare il PDF compresso.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Impossibile scegliere un nome file non utilizzato.';

  @override
  String get couldNotSafelyCompressPdf =>
      'Impossibile comprimere questo PDF in sicurezza. Il file originale non è stato modificato.';

  @override
  String get wordFileAlreadyExists =>
      'Esiste già un file Word con questo nome. Scegli un altro nome.';

  @override
  String get couldNotSaveWordFile =>
      'Impossibile salvare il file Word. Riprova.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'Impossibile verificare il DOCX salvato.';

  @override
  String get notEnoughStorageForWord =>
      'Spazio di archiviazione insufficiente per creare il documento Word.';

  @override
  String get pdfToWordConversionFailed =>
      'Conversione da PDF a Word non riuscita.';

  @override
  String get couldNotReadPdfForWord =>
      'Impossibile leggere questo PDF. Potrebbe essere danneggiato o protetto da password.';

  @override
  String get convertingToWord => 'Conversione in Word in corso...';

  @override
  String get enterPageNumberToJump =>
      'Inserisci il numero della pagina da raggiungere';

  @override
  String pageNumberRange(int count) {
    return 'Inserisci il numero della pagina (da 1 a $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Layout di lettura e aspetto';

  @override
  String get compressionNoReduction =>
      'Non è stata ottenuta una riduzione significativa delle dimensioni. Il PDF potrebbe essere già ottimizzato o contenere funzioni non supportate. Il file originale non è stato modificato.';

  @override
  String get pptSlidesExportNotice =>
      'Le diapositive vengono esportate come immagini renderizzate. Il testo nel PDF non è selezionabile.';

  @override
  String get couldNotReadPresentation =>
      'Impossibile leggere la presentazione selezionata.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Le presentazioni protette da password non possono essere convertite.';

  @override
  String get couldNotConvertPresentation =>
      'Impossibile convertire questa presentazione. Riprova.';

  @override
  String get convertingToPdf => 'Conversione in PDF...';

  @override
  String get enterSlideNumberToJump =>
      'Inserisci il numero della diapositiva da raggiungere';

  @override
  String slideNumberRange(int count) {
    return 'Inserisci il numero della diapositiva (da 1 a $count):';
  }

  @override
  String get unableToReadTextFile =>
      'Impossibile leggere questo file di testo.';

  @override
  String get continuousVertical => 'Continuo - verticale';

  @override
  String get unableToReadRtfFile => 'Impossibile leggere questo file RTF.';

  @override
  String get wordViewerPdfExportNotice =>
      'Questo visualizzatore esporta le pagine come immagini renderizzate. Il testo nel PDF non è selezionabile.';

  @override
  String get couldNotReadWordDocument =>
      'Impossibile leggere il documento Word selezionato.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'I documenti Word protetti da password non possono essere convertiti.';

  @override
  String get couldNotConvertWordDocument =>
      'Impossibile convertire questo documento Word. Riprova.';

  @override
  String galleryImageCount(int count) {
    return 'Immagini: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Selezionati: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Firma $number';
  }

  @override
  String get createNewSignature => 'Crea nuova firma';

  @override
  String get templateBlank => 'Vuoto';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Appunti';

  @override
  String get paperLetter => 'Letter';

  @override
  String get paperLegal => 'Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Riduci il numero di pagine';

  @override
  String get increasePageCount => 'Aumenta il numero di pagine';

  @override
  String imageOfTotal(int current, int total) {
    return 'Immagine $current di $total';
  }

  @override
  String get filterOriginal => 'Originale';

  @override
  String get filterAuto => 'Automatico';

  @override
  String get filterDocs => 'Documenti';

  @override
  String get filterColor => 'Colore';

  @override
  String get filterImage => 'Immagine';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Migliora';

  @override
  String get filterEnhance2 => 'Migliora 2';

  @override
  String get filterBlackWhite => 'Bianco e nero';

  @override
  String get filterBlackWhite2 => 'Bianco e nero 2';

  @override
  String get filterGray => 'Grigio';

  @override
  String get filterInvert => 'Inverti';

  @override
  String get couldNotProcessImage => 'Impossibile elaborare questa immagine.';

  @override
  String get couldNotLoadGalleryImages =>
      'Impossibile caricare le immagini. Verifica l’accesso alle foto e riprova.';

  @override
  String get closeAlbums => 'Chiudi album';

  @override
  String get allImages => 'Tutte le immagini';

  @override
  String get deselectAll => 'Deseleziona tutto';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get noImagesInAlbum => 'Nessuna immagine in questo album';

  @override
  String get deselectImage => 'Deseleziona immagine';

  @override
  String get selectImage => 'Seleziona immagine';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder =>
      'L’ordine delle pagine selezionato non è valido.';

  @override
  String get couldNotSafelyReorderPdf =>
      'Impossibile riordinare questo PDF in modo sicuro. L’originale non è stato modificato.';

  @override
  String get couldNotSavePdf => 'Impossibile salvare il PDF. Riprova.';

  @override
  String brushSizeValue(String size) {
    return 'Pennello $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Gomma $size';
  }

  @override
  String get eraserActive => 'Gomma attiva';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF annotato correttamente.';

  @override
  String get addAnnotationBeforeSaving =>
      'Aggiungi un’annotazione prima di salvare.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'Le pagine del PDF sono cambiate mentre l’editor delle annotazioni era aperto.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Impossibile caricare la pagina $page del PDF.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Impossibile completare la pagina $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'Impossibile salvare il PDF annotato. L’originale non è stato modificato.';

  @override
  String get switchToNavigationMode => 'Passa alla modalità di navigazione';

  @override
  String get switchToDrawingMode => 'Passa alla modalità di disegno';

  @override
  String get signatureLabel => 'Firma';

  @override
  String get checkSymbol => 'Spunta';

  @override
  String get crossSymbol => 'Croce';

  @override
  String get squareSymbol => 'Quadrato';

  @override
  String get horizontalLine => 'Linea orizzontale';

  @override
  String get chooseImage => 'Scegli un’immagine';

  @override
  String get noGalleryImages => 'Nessuna immagine trovata nella galleria.';

  @override
  String get tapToPlaceImage =>
      'Tocca un punto qualsiasi per posizionare l’immagine';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Impossibile aprire la galleria immagini: $error';
  }

  @override
  String get couldNotAddImage => 'Impossibile aggiungere questa immagine.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'Impossibile salvare questo PDF. L’originale non è stato modificato.';

  @override
  String get couldNotSaveFilledPdf => 'Impossibile salvare il PDF compilato.';

  @override
  String get selectedPdfUnavailable => 'Il PDF selezionato non è disponibile.';

  @override
  String get invalidAnnotatedPdf => 'PDFium non ha creato un PDF valido.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'La verifica del numero di pagine del PDF annotato non è riuscita.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'Impossibile aprire questo PDF per annotarlo. Potrebbe essere protetto o danneggiato.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium non ha potuto salvare la copia annotata.';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF sono stati uniti nell’ordine mostrato.';
  }

  @override
  String mergeCount(int count) {
    return 'Unisci ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Aggiungi almeno due PDF';

  @override
  String get unreadablePdf => 'PDF illeggibile';

  @override
  String get readingPdfPages => 'Lettura delle pagine…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'Esiste già un file con questo nome. Riprova.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'Impossibile salvare il PDF unito in Download.';

  @override
  String get couldNotReadPdfsForMerge =>
      'Impossibile leggere uno o più PDF. Potrebbero essere danneggiati o protetti da password.';

  @override
  String get selectValidPdfs => 'Seleziona PDF validi.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Seleziona almeno due file PDF da unire.';

  @override
  String get pdfSelectedMoreThanOnce => 'Un PDF è stato selezionato più volte.';

  @override
  String get invalidMergedPdf => 'Il documento unito non è un PDF valido.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” non contiene pagine leggibili.';
  }

  @override
  String get editText => 'Modifica testo';

  @override
  String get scanningPdfForEditableText =>
      'Ricerca di testo modificabile nel PDF…';

  @override
  String continueWithCount(int count) {
    return 'Continua ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'Impossibile aprire questo PDF. Potrebbe essere danneggiato o protetto da password.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Un altro file di output usa già questo nome.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF creati e salvati in Download.',
      one: '1 PDF creato e salvato in Download.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'Esiste già un file con questo nome.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'Impossibile salvare i PDF separati in Download.';

  @override
  String get couldNotSplitPdf =>
      'Impossibile dividere il PDF. Potrebbe essere danneggiato o protetto.';

  @override
  String get invalidSelectedPageNumber =>
      'Uno dei numeri di pagina selezionati non è valido.';

  @override
  String get invalidExtractedPdf =>
      'Il documento estratto non è un PDF valido.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed PDF di output sono già stati salvati in Download.',
      one: '1 PDF di output è già stato salvato in Download.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Pagine: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'Nessun PDF di output selezionato';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Creazione $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Dividi ($count)';
  }

  @override
  String get couldNotLoadPdfPages =>
      'Impossibile caricare le pagine di questo PDF.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'Impossibile salvare il PDF estratto in Download.';

  @override
  String get couldNotExtractPdfPages =>
      'Impossibile estrarre quelle pagine del PDF.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine selezionate estratte da $name.',
      one: '1 pagina selezionata estratta da $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'Impossibile aprire questo PDF. Potrebbe essere danneggiato o protetto.';

  @override
  String get decreaseSplitCount => 'Riduci il numero di PDF';

  @override
  String get increaseSplitCount => 'Aumenta il numero di PDF';

  @override
  String get wordDocumentLabel => 'documento Word';

  @override
  String get imagesLabel => 'immagini';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Modifica o elimina il testo prima di salvare.';

  @override
  String get editedPdfPageCountInvalid =>
      'La verifica del numero di pagine del PDF modificato non è riuscita.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'Impossibile aprire questo PDF per modificare il testo.';

  @override
  String get couldNotSaveEditedPdf => 'Impossibile salvare il PDF modificato.';

  @override
  String get convertAction => 'Converti';

  @override
  String get converting => 'Conversione…';

  @override
  String convertSelectedCount(int count) {
    return 'Converti ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Conversione della pagina $current di $total';
  }

  @override
  String get couldNotConvertPdf =>
      'Impossibile convertire questo PDF. Riprova.';

  @override
  String get couldNotSaveConvertedImages =>
      'Impossibile salvare le immagini convertite.';

  @override
  String get imageAlreadyExistsDownloads =>
      'Un’immagine con questo nome esiste già in Download.';

  @override
  String get selectAtLeastOnePdfPage => 'Seleziona almeno una pagina del PDF.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'Impossibile renderizzare la pagina $page del PDF.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'Impossibile codificare la pagina $page del PDF.';
  }

  @override
  String get presentationUnavailable =>
      'Questa presentazione non è disponibile.';

  @override
  String get unableToOpenPresentation =>
      'Impossibile aprire questa presentazione.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'Per mostrare le presentazioni è necessario l’accesso alla memoria';

  @override
  String get noPowerPointFilesFound => 'Nessun file PowerPoint trovato';

  @override
  String get noMatchingPresentationsFound =>
      'Nessuna presentazione corrispondente trovata';

  @override
  String get noCameraAvailable => 'Nessuna fotocamera disponibile.';

  @override
  String get otherCameraUnavailable => 'L’altra fotocamera non è disponibile.';

  @override
  String get couldNotSwitchCamera =>
      'Impossibile cambiare fotocamera. Riprova.';

  @override
  String get flashUnavailable => 'Flash non disponibile.';

  @override
  String get couldNotCaptureImage =>
      'Impossibile acquisire l’immagine. Riprova.';

  @override
  String get captureAtLeastOneImage => 'Acquisisci prima almeno un’immagine.';

  @override
  String get couldNotContinueWithImages =>
      'Impossibile continuare con queste immagini.';

  @override
  String get scannedPages => 'Pagine acquisite';

  @override
  String get closeCamera => 'Chiudi fotocamera';

  @override
  String get turnFlashOff => 'Disattiva flash';

  @override
  String get turnFlashOn => 'Attiva flash';

  @override
  String get hideGrid => 'Nascondi griglia';

  @override
  String get showGrid => 'Mostra griglia';

  @override
  String get switchCamera => 'Cambia fotocamera';

  @override
  String get capturePage => 'Acquisisci pagina';

  @override
  String get editSelectedText => 'Modifica il testo selezionato';

  @override
  String get deleteSelectedText => 'Elimina il testo selezionato';

  @override
  String get couldNotExportTextOverlay =>
      'Impossibile esportare il livello di testo.';

  @override
  String get wordDocumentUnavailable =>
      'Questo documento Word non è disponibile.';

  @override
  String get unableToOpenWordDocument =>
      'Impossibile aprire questo documento Word.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Per mostrare i documenti Word è necessario l’accesso alla memoria';

  @override
  String get noWordDocumentsFound => 'Nessun documento Word trovato';

  @override
  String get noMatchingWordDocumentsFound =>
      'Nessun documento Word corrispondente trovato';

  @override
  String permissionRequiredBody(String appName) {
    return 'Per leggere e modificare documenti sul dispositivo, consenti a $appName di accedere a tutti i file.';
  }

  @override
  String get feedbackEmailSubject =>
      'Feedback o suggerimenti - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'Spostare nel cestino?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'I file spostati nel cestino saranno conservati per $days giorni.';
  }

  @override
  String get moveToRecycleBin => 'Sposta nel cestino';

  @override
  String get deletePermanently => 'Elimina definitivamente';

  @override
  String get recycleBinEmptyTitle => 'Il cestino è vuoto';

  @override
  String get recycleBinEmptyDescription =>
      'I file eliminati negli ultimi 30 giorni possono essere ripristinati dal cestino';

  @override
  String get movedToRecycleBin => 'Spostato nel cestino';

  @override
  String get fileDeletedPermanently => 'File eliminato definitivamente';

  @override
  String get couldNotMoveToRecycleBin =>
      'Impossibile spostare il file nel cestino.';

  @override
  String get couldNotDeleteFile => 'Impossibile eliminare il file.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'Questo file verrà eliminato definitivamente e non potrà essere recuperato.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimanenti',
      one: '1 giorno rimanente',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return 'Eliminato il $date';
  }

  @override
  String get deleteConfirmTitle => 'Vuoi davvero eliminare?';

  @override
  String get deleteConfirmMessage =>
      'Una volta eliminati, i file non possono essere ripristinati.';

  @override
  String get restore => 'Ripristina';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file ripristinati',
      one: '1 file ripristinato',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file eliminati definitivamente',
      one: '1 file eliminato definitivamente',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'Impossibile ripristinare il file.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'I file nel cestino verranno eliminati definitivamente dopo $days giorni.';
  }
}
