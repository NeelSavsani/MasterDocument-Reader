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
  String get toolsSection => 'Strumenti';

  @override
  String filesCount(String count) {
    return '$count file';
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
}
