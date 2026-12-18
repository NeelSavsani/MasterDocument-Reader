// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nej';

  @override
  String get cancel => 'Annuller';

  @override
  String get apply => 'Anvend';

  @override
  String get save => 'Gem';

  @override
  String get done => 'Færdig';

  @override
  String get create => 'Opret';

  @override
  String get next => 'Næste';

  @override
  String get start => 'Start';

  @override
  String get back => 'Tilbage';

  @override
  String get close => 'Luk';

  @override
  String get clear => 'Ryd';

  @override
  String get retry => 'Prøv igen';

  @override
  String get tryAgain => 'Prøv igen';

  @override
  String get open => 'Åbn';

  @override
  String get share => 'Del';

  @override
  String get details => 'Detaljer';

  @override
  String get search => 'Søg';

  @override
  String get undo => 'Fortryd';

  @override
  String get redo => 'Gentag';

  @override
  String get delete => 'Slet';

  @override
  String get duplicate => 'Duplikér';

  @override
  String get edit => 'Rediger';

  @override
  String get copy => 'Kopiér';

  @override
  String get rotate => 'Rotér';

  @override
  String get confirm => 'Bekræft';

  @override
  String get discard => 'Kassér';

  @override
  String get keepEditing => 'Fortsæt redigering';

  @override
  String get gotIt => 'Forstået';

  @override
  String get allow => 'Tillad';

  @override
  String get openSettings => 'Åbn indstillinger';

  @override
  String get moreOptions => 'Flere muligheder';

  @override
  String get exitPrompt => 'Er du sikker på, at du vil afslutte?';

  @override
  String get permissionRequiredTitle => 'Tilladelse kræves';

  @override
  String get permissionRequiredBodyBefore =>
      'Hvis du vil læse og redigere dokumenter på din enhed, skal du give ';

  @override
  String get permissionRequiredBodyAfter => ' adgang til alle dine filer';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android-indstillingerne for tilladelser kunne ikke åbnes';

  @override
  String get languageTitle => 'Sprog';

  @override
  String get searchLanguages => 'Søg efter sprog';

  @override
  String get confirmLanguage => 'Bekræft sprog';

  @override
  String get applyLanguage => 'Anvend';

  @override
  String get systemDefault => 'Standard';

  @override
  String get systemDefaultSubtitle => 'Brug systemsprog';

  @override
  String get currentlyApplied => 'Aktuelt';

  @override
  String get noMatchingLanguages => 'Ingen matchende sprog';

  @override
  String get translationComplete => 'Komplet oversættelse';

  @override
  String get translationPartial => 'Delvis oversættelse (engelsk reserve)';

  @override
  String get translationAwaiting => 'Engelsk reserve (oversættelse afventer)';

  @override
  String translationAwaitingNotice(String language) {
    return 'En fuld oversættelse til $language er endnu ikke tilgængelig. Appens grænseflade bruger engelsk, indtil oversatte ressourcer tilføjes.';
  }

  @override
  String get allFiles => 'Alle filer';

  @override
  String get directories => 'Mapper';

  @override
  String get settings => 'Indstillinger';

  @override
  String get toolsSection => 'Værktøjer';

  @override
  String filesCount(String count) {
    return '$count filer';
  }

  @override
  String get accessNeeded => 'Adgang kræves';

  @override
  String get waitingForStorageAccess => 'Venter på adgang til lager…';

  @override
  String get allowStorageAccessToCount =>
      'Tillad adgang til lager for at tælle filer';

  @override
  String get cameraPermissionRequired => 'Kameratilladelse kræves';

  @override
  String get cameraPermissionMessage =>
      'Tillad kameraadgang i Indstillinger for at scanne dokumenter.';

  @override
  String get cameraAccessNeeded =>
      'Kameraadgang er nødvendig for at scanne dokumenter.';

  @override
  String get couldNotOpenCamera => 'Kameraet kunne ikke åbnes. Prøv igen.';

  @override
  String get categoryAll => 'Alle';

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
  String get categoryBookmark => 'Bogmærke';

  @override
  String get categoryRecent => 'Seneste';

  @override
  String get toolImageToPdf => 'Billede til PDF';

  @override
  String get toolScanToPdf => 'Scan til PDF';

  @override
  String get toolCreatePdf => 'Opret PDF';

  @override
  String get toolPdfToWord => 'PDF til Word';

  @override
  String get toolWordToPdf => 'Word til PDF';

  @override
  String get toolPdfToImage => 'PDF til billede';

  @override
  String get toolPptToPdf => 'PPT til PDF';

  @override
  String get toolEditText => 'Rediger tekst';

  @override
  String get toolAnnotatePdf => 'Kommenter PDF';

  @override
  String get toolAddText => 'Tilføj tekst';

  @override
  String get toolFillSignPdf => 'Udfyld og underskriv PDF';

  @override
  String get toolMergePdf => 'Flet PDF-filer';

  @override
  String get toolSplitPdf => 'Opdel PDF';

  @override
  String get toolManagePages => 'Administrer sider';

  @override
  String get toolCompressPdf => 'Komprimer PDF';

  @override
  String get sortFiles => 'Sorter filer';

  @override
  String get sortBy => 'Sorter efter';

  @override
  String get sortOrder => 'Rækkefølge';

  @override
  String get sortName => 'Navn';

  @override
  String get sortDate => 'Dato';

  @override
  String get sortFileSize => 'Filstørrelse';

  @override
  String get sortFileType => 'Filtype';

  @override
  String get sortAscending => 'Stigende';

  @override
  String get sortDescending => 'Faldende';

  @override
  String get storageAccessNeededToShowFiles =>
      'Adgang til lager er nødvendig for at vise filer';

  @override
  String get waitingForAccess => 'Venter på adgang…';

  @override
  String get allowStorageAccess => 'Tillad adgang til lager';

  @override
  String get noRecentFiles => 'Ingen seneste filer';

  @override
  String get noBookmarkedFiles => 'Ingen bogmærkede filer';

  @override
  String noCategoryFilesFound(String category) {
    return 'Ingen $category-filer fundet';
  }

  @override
  String get searchForFiles => 'Søg efter filer...';

  @override
  String get clearSearch => 'Ryd søgning';

  @override
  String get storageAccessNeededToSearch =>
      'Adgang til lager er nødvendig for at søge efter filer';

  @override
  String get noFilesFound => 'Ingen filer fundet';

  @override
  String get noMatchingFiles => 'Ingen matchende filer';

  @override
  String get searchFolders => 'Søg i mapper';

  @override
  String get internalStorage => 'Internt lager';

  @override
  String get storageAccessNeededDirectories =>
      'Adgang til lager er nødvendig for at vise mapper';

  @override
  String get noMatchingFoldersOrFiles => 'Ingen matchende mapper eller filer';

  @override
  String get emptyDirectory => 'Ingen mapper eller dokumenter her';

  @override
  String get generalSection => 'Generelt';

  @override
  String get othersSection => 'Andet';

  @override
  String get appTheme => 'Appens tema';

  @override
  String get appLanguage => 'Appens sprog';

  @override
  String get rateUs => 'Bedøm os';

  @override
  String get feedbackOrSuggestions => 'Feedback eller forslag';

  @override
  String get moreApps => 'Flere apps';

  @override
  String get privacyAndPolicy => 'Privatliv og politik';

  @override
  String get shareApp => 'Del appen';

  @override
  String get searchSettings => 'Søg i indstillinger...';

  @override
  String get closeSearch => 'Luk søgning';

  @override
  String get noMatchingSettings => 'Ingen matchende indstillinger';

  @override
  String get themeSystemDefault => 'Systemstandard';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get applyTheme => 'Anvend tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Android-indstillingerne for filadgang kunne ikke åbnes.';

  @override
  String get noEmailAppAvailable =>
      'Der er ingen e-mailapp tilgængelig på denne enhed.';

  @override
  String get unableOpenEmailApp => 'E-mailappen kunne ikke åbnes.';

  @override
  String get selectAFile => 'Vælg en fil';

  @override
  String get searchPdfs => 'Søg efter PDF-filer';

  @override
  String get searchWordDocuments => 'Søg efter Word-dokumenter';

  @override
  String get searchPowerPointFiles => 'Søg efter PowerPoint-filer';

  @override
  String get couldNotAccessDeviceFiles =>
      'Der kunne ikke opnås adgang til enhedens filer.';

  @override
  String get couldNotScanEditableText =>
      'Denne PDF kunne ikke scannes for redigerbar tekst.';

  @override
  String get noEditingTextFound =>
      'Ingen redigerbar tekst fundet. Vælg en anden fil.';

  @override
  String get couldNotOpenManagePages =>
      'Denne PDF kunne ikke åbnes til sideadministration.';

  @override
  String get couldNotOpenAnnotate =>
      'Denne PDF kunne ikke åbnes til kommentering.';

  @override
  String get couldNotOpenFillSign =>
      'Denne PDF kunne ikke åbnes til udfyldning og underskrift.';

  @override
  String get couldNotOpenAddText =>
      'Denne PDF kunne ikke åbnes til redigering.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF-siderne blev opdateret og gemt i Downloads.';

  @override
  String get fileName => 'Filnavn';

  @override
  String get enterFileName => 'Indtast filnavn';

  @override
  String get validPdfFilename => 'Indtast et gyldigt PDF-filnavn.';

  @override
  String get clearFilename => 'Ryd filnavn';

  @override
  String get pageSize => 'Sidestørrelse';

  @override
  String get pageColor => 'Sidefarve';

  @override
  String get orientation => 'Retning';

  @override
  String get pageCount => 'Sideantal';

  @override
  String get portrait => 'Portræt';

  @override
  String get landscape => 'Liggende';

  @override
  String get addPage => 'Tilføj side';

  @override
  String get addText => 'Tilføj tekst';

  @override
  String get addImage => 'Tilføj billede';

  @override
  String get annotate => 'Kommenter';

  @override
  String get fillAndSign => 'Udfyld og underskriv';

  @override
  String get closeEditor => 'Luk editor';

  @override
  String get help => 'Hjælp';

  @override
  String get createPdf => 'Opret PDF';

  @override
  String get addSelectedImages => 'Tilføj valgte billeder';

  @override
  String get useSignature => 'Brug signatur';

  @override
  String get tapToAddSymbol => 'Tryk hvor som helst for at tilføje et symbol';

  @override
  String get textCopied => 'Teksten blev kopieret til udklipsholderen';

  @override
  String get pdfEditedSuccessfully => 'PDF-filen blev redigeret';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF-filen blev udfyldt og underskrevet';

  @override
  String get enterText => 'Indtast tekst';

  @override
  String get autoFit => 'Tilpas automatisk';

  @override
  String get bold => 'Fed';

  @override
  String get italic => 'Kursiv';

  @override
  String get underline => 'Understreget';

  @override
  String get strikethrough => 'Gennemstreget';

  @override
  String get chooseColor => 'Vælg farve';

  @override
  String get useColor => 'Brug farve';

  @override
  String get customColor => 'Brugerdefineret farve';

  @override
  String get eraser => 'Viskelæder';

  @override
  String get clearAnnotationsOnPage => 'Ryd kommentarer på denne side';

  @override
  String get smallSize => 'Lille størrelse';

  @override
  String get mediumSize => 'Mellemstørrelse';

  @override
  String get largeSize => 'Stor størrelse';

  @override
  String get lowQuality => 'Lav kvalitet';

  @override
  String get goodQuality => 'God kvalitet';

  @override
  String get bestQuality => 'Bedste kvalitet';

  @override
  String get customRange => 'Brugerdefineret interval';

  @override
  String get customRangeSubtitle => 'Opdel efter brugerdefineret interval';

  @override
  String get fixedRange => 'Fast interval';

  @override
  String get fixedRangeSubtitle => 'Opdel efter fast sideinterval';

  @override
  String get addPdfs => 'Tilføj PDF-filer';

  @override
  String removeItem(String name) {
    return 'Fjern $name';
  }

  @override
  String get removeOutput => 'Fjern resultat';

  @override
  String get editFilename => 'Rediger filnavn';

  @override
  String renameType(String fileType) {
    return 'Omdøb $fileType';
  }

  @override
  String get backToDashboard => 'Tilbage til oversigten';

  @override
  String get viewLocally => 'Vis lokalt';

  @override
  String get compress => 'Komprimer';

  @override
  String get compressingPdf => 'Komprimerer PDF...';

  @override
  String get convertToWord => 'Konvertér til Word';

  @override
  String get convertToPdf => 'Konvertér til PDF';

  @override
  String get viewOptions => 'Visningsmuligheder';

  @override
  String get goToPage => 'Gå til side';

  @override
  String get printAction => 'Udskriv';

  @override
  String get presentInFullscreen => 'Vis i fuld skærm';

  @override
  String get exitPresentation => 'Afslut præsentation';

  @override
  String get searchInDocument => 'Søg i dokument';

  @override
  String get searchInPdf => 'Søg i PDF';

  @override
  String get searchInPresentation => 'Søg i præsentation';

  @override
  String get storagePath => 'Lagersti';

  @override
  String get lastModified => 'Senest ændret';

  @override
  String get lastViewed => 'Senest vist';

  @override
  String get unableToOpenFile => 'Denne fil kunne ikke åbnes.';

  @override
  String get unableToShareFile => 'Denne fil kunne ikke deles.';

  @override
  String get unableToUpdateBookmark => 'Bogmærket kunne ikke opdateres.';

  @override
  String get sharingNotAvailable =>
      'Deling er ikke tilgængelig på denne enhed.';

  @override
  String get printingNotAvailablePdf =>
      'Udskrivning af PDF er tilgængelig på Android.';

  @override
  String get sharingNotAvailablePdf =>
      'Deling af PDF er tilgængelig på Android.';

  @override
  String get printingNotAvailableExcel =>
      'Udskrivning af Excel-filer er endnu ikke tilgængelig.';

  @override
  String get printingNotAvailablePpt =>
      'Udskrivning af PowerPoint-filer er endnu ikke tilgængelig.';

  @override
  String get printingNotAvailableTxt =>
      'Udskrivning af tekstfiler er endnu ikke tilgængelig.';

  @override
  String get printingNotAvailableWord =>
      'Udskrivning af Word-dokumenter er endnu ikke tilgængelig.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Den konverterede PDF kunne ikke gemmes.';

  @override
  String get crop => 'Beskær';

  @override
  String get doodle => 'Tegn';

  @override
  String get textTool => 'Tekst';

  @override
  String get leftLabel => 'Venstre';

  @override
  String get rightLabel => 'Højre';

  @override
  String get removePage => 'Fjern side';

  @override
  String addPagesCount(int count) {
    return 'Tilføj $count side(r)';
  }

  @override
  String get couldNotLoadImage => 'Billedet kunne ikke indlæses.';

  @override
  String get couldNotCropImages => 'De valgte billeder kunne ikke beskæres.';

  @override
  String get couldNotExportDoodle => 'Tegningen kunne ikke eksporteres.';

  @override
  String get couldNotFinishProcessingImages =>
      'Billedbehandlingen kunne ikke afsluttes.';

  @override
  String get couldNotOpenDoodleEditor => 'Tegningseditoren kunne ikke åbnes.';

  @override
  String get couldNotOpenTextEditor => 'Teksteditoren kunne ikke åbnes.';
}
