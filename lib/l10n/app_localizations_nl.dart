// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get cancel => 'Annuleren';

  @override
  String get apply => 'Toepassen';

  @override
  String get save => 'Opslaan';

  @override
  String get done => 'Klaar';

  @override
  String get create => 'Maken';

  @override
  String get next => 'Volgende';

  @override
  String get start => 'Starten';

  @override
  String get back => 'Terug';

  @override
  String get close => 'Sluiten';

  @override
  String get clear => 'Wissen';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get tryAgain => 'Probeer opnieuw';

  @override
  String get open => 'Openen';

  @override
  String get share => 'Delen';

  @override
  String get details => 'Details';

  @override
  String get search => 'Zoeken';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get redo => 'Opnieuw';

  @override
  String get delete => 'Verwijderen';

  @override
  String get duplicate => 'Dupliceren';

  @override
  String get edit => 'Bewerken';

  @override
  String get copy => 'Kopiëren';

  @override
  String get rotate => 'Roteren';

  @override
  String get confirm => 'Bevestigen';

  @override
  String get discard => 'Verwerpen';

  @override
  String get keepEditing => 'Doorgaan met bewerken';

  @override
  String get gotIt => 'Begrepen';

  @override
  String get allow => 'Toestaan';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get moreOptions => 'Meer opties';

  @override
  String get exitPrompt => 'Weet je zeker dat je wilt afsluiten?';

  @override
  String get permissionRequiredTitle => 'Toestemming vereist';

  @override
  String get permissionRequiredBodyBefore => 'Geef ';

  @override
  String get permissionRequiredBodyAfter =>
      ' toegang tot al je bestanden om documenten te lezen en te bewerken';

  @override
  String get couldNotOpenPermissionSettings =>
      'Kan Android-machtigingsinstellingen niet openen';

  @override
  String get languageTitle => 'Taal';

  @override
  String get searchLanguages => 'Talen zoeken';

  @override
  String get confirmLanguage => 'Taal bevestigen';

  @override
  String get applyLanguage => 'Toepassen';

  @override
  String get systemDefault => 'Standaard';

  @override
  String get systemDefaultSubtitle => 'Systeemtaal gebruiken';

  @override
  String get currentlyApplied => 'Huidig';

  @override
  String get noMatchingLanguages => 'Geen overeenkomende talen';

  @override
  String get translationComplete => 'Volledige vertaling';

  @override
  String get translationPartial => 'Gedeeltelijke vertaling (Engelse fallback)';

  @override
  String get translationAwaiting =>
      'Engelse fallback (vertaling in behandeling)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Volledige vertaling is nog niet beschikbaar voor $language. De app gebruikt Engels tot vertalingen zijn toegevoegd.';
  }

  @override
  String get allFiles => 'Alle bestanden';

  @override
  String get directories => 'Mappen';

  @override
  String get settings => 'Instellingen';

  @override
  String get toolsSection => 'Hulpmiddelen';

  @override
  String filesCount(String count) {
    return '$count bestanden';
  }

  @override
  String get accessNeeded => 'Toegang vereist';

  @override
  String get waitingForStorageAccess => 'Wachten op opslagtoegang…';

  @override
  String get allowStorageAccessToCount =>
      'Sta opslagtoegang toe om bestanden te tellen';

  @override
  String get cameraPermissionRequired => 'Cameratoestemming vereist';

  @override
  String get cameraPermissionMessage =>
      'Sta cameratoegang toe in Instellingen om documenten te scannen.';

  @override
  String get cameraAccessNeeded =>
      'Cameratoegang is nodig om documenten te scannen.';

  @override
  String get couldNotOpenCamera =>
      'Kan de camera niet openen. Probeer opnieuw.';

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
  String get categoryBookmark => 'Bladwijzers';

  @override
  String get categoryRecent => 'Recent';

  @override
  String get toolImageToPdf => 'Afbeelding naar PDF';

  @override
  String get toolScanToPdf => 'Scannen naar PDF';

  @override
  String get toolCreatePdf => 'PDF maken';

  @override
  String get toolPdfToWord => 'PDF naar Word';

  @override
  String get toolWordToPdf => 'Word naar PDF';

  @override
  String get toolPdfToImage => 'PDF naar afbeelding';

  @override
  String get toolPptToPdf => 'PPT naar PDF';

  @override
  String get toolEditText => 'Tekst bewerken';

  @override
  String get toolAnnotatePdf => 'PDF annoteren';

  @override
  String get toolAddText => 'Tekst toevoegen';

  @override
  String get toolFillSignPdf => 'PDF invullen & tekenen';

  @override
  String get toolMergePdf => 'PDF samenvoegen';

  @override
  String get toolSplitPdf => 'PDF splitsen';

  @override
  String get toolManagePages => 'Pagina\'s beheren';

  @override
  String get toolCompressPdf => 'PDF comprimeren';

  @override
  String get sortFiles => 'Bestanden sorteren';

  @override
  String get sortBy => 'Sorteren op';

  @override
  String get sortOrder => 'Volgorde';

  @override
  String get sortName => 'Naam';

  @override
  String get sortDate => 'Datum';

  @override
  String get sortFileSize => 'Bestandsgrootte';

  @override
  String get sortFileType => 'Bestandstype';

  @override
  String get sortAscending => 'Oplopend';

  @override
  String get sortDescending => 'Aflopend';

  @override
  String get storageAccessNeededToShowFiles =>
      'Opslagtoegang is nodig om bestanden te tonen';

  @override
  String get waitingForAccess => 'Wachten op toegang…';

  @override
  String get allowStorageAccess => 'Opslagtoegang toestaan';

  @override
  String get noRecentFiles => 'Geen recente bestanden';

  @override
  String get noBookmarkedFiles => 'Geen bladwijzerbestanden';

  @override
  String noCategoryFilesFound(String category) {
    return 'Geen $category-bestanden gevonden';
  }

  @override
  String get searchForFiles => 'Bestanden zoeken...';

  @override
  String get clearSearch => 'Zoekopdracht wissen';

  @override
  String get storageAccessNeededToSearch =>
      'Opslagtoegang is nodig om bestanden te zoeken';

  @override
  String get noFilesFound => 'Geen bestanden gevonden';

  @override
  String get noMatchingFiles => 'Geen overeenkomende bestanden';

  @override
  String get searchFolders => 'Mappen zoeken';

  @override
  String get internalStorage => 'Interne opslag';

  @override
  String get storageAccessNeededDirectories =>
      'Opslagtoegang is nodig om mappen te tonen';

  @override
  String get noMatchingFoldersOrFiles =>
      'Geen overeenkomende mappen of bestanden';

  @override
  String get emptyDirectory => 'Geen mappen of documenten hier';

  @override
  String get generalSection => 'Algemeen';

  @override
  String get othersSection => 'Overig';

  @override
  String get appTheme => 'App-thema';

  @override
  String get appLanguage => 'App-taal';

  @override
  String get rateUs => 'Beoordeel ons';

  @override
  String get feedbackOrSuggestions => 'Feedback of suggesties';

  @override
  String get moreApps => 'Meer apps';

  @override
  String get privacyAndPolicy => 'Privacybeleid';

  @override
  String get shareApp => 'App delen';

  @override
  String get searchSettings => 'Instellingen zoeken...';

  @override
  String get closeSearch => 'Zoeken sluiten';

  @override
  String get noMatchingSettings => 'Geen overeenkomende instellingen';

  @override
  String get themeSystemDefault => 'Systeemstandaard';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get applyTheme => 'Thema toepassen';

  @override
  String get unableOpenFileAccessSettings =>
      'Kan Android-instellingen voor bestandstoegang niet openen.';

  @override
  String get noEmailAppAvailable =>
      'Er is geen e-mailapp beschikbaar op dit apparaat.';

  @override
  String get unableOpenEmailApp => 'Kan de e-mailapp niet openen.';

  @override
  String get selectAFile => 'Selecteer een bestand';

  @override
  String get searchPdfs => 'PDF\'s zoeken';

  @override
  String get searchWordDocuments => 'Word-documenten zoeken';

  @override
  String get searchPowerPointFiles => 'PowerPoint-bestanden zoeken';

  @override
  String get couldNotAccessDeviceFiles => 'Geen toegang tot apparaatbestanden.';

  @override
  String get couldNotScanEditableText =>
      'Kan deze PDF niet scannen op bewerkbare tekst.';

  @override
  String get noEditingTextFound =>
      'Geen bewerkbare tekst gevonden. Selecteer een ander bestand';

  @override
  String get couldNotOpenManagePages =>
      'Kan deze PDF niet openen voor paginabeheer.';

  @override
  String get couldNotOpenAnnotate =>
      'Kan deze PDF niet openen voor annotaties.';

  @override
  String get couldNotOpenFillSign =>
      'Kan deze PDF niet openen om in te vullen en te ondertekenen.';

  @override
  String get couldNotOpenAddText => 'Kan deze PDF niet openen om te bewerken.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF-pagina\'s bijgewerkt en opgeslagen in Downloads.';

  @override
  String get fileName => 'Bestandsnaam';

  @override
  String get enterFileName => 'Voer bestandsnaam in';

  @override
  String get validPdfFilename => 'Voer een geldige PDF-bestandsnaam in.';

  @override
  String get clearFilename => 'Bestandsnaam wissen';

  @override
  String get pageSize => 'Paginaformaat';

  @override
  String get pageColor => 'Paginakleur';

  @override
  String get orientation => 'Afdrukstand';

  @override
  String get pageCount => 'Aantal pagina\'s';

  @override
  String get portrait => 'Staand';

  @override
  String get landscape => 'Liggend';

  @override
  String get addPage => 'Pagina toevoegen';

  @override
  String get addText => 'Tekst toevoegen';

  @override
  String get addImage => 'Afbeelding toevoegen';

  @override
  String get annotate => 'Annoteren';

  @override
  String get fillAndSign => 'Invullen & tekenen';

  @override
  String get closeEditor => 'Editor sluiten';

  @override
  String get help => 'Help';

  @override
  String get createPdf => 'PDF maken';

  @override
  String get addSelectedImages => 'Geselecteerde afbeeldingen toevoegen';

  @override
  String get useSignature => 'Handtekening gebruiken';

  @override
  String get tapToAddSymbol => 'Tik ergens om een symbool toe te voegen';

  @override
  String get textCopied => 'Tekst gekopieerd naar klembord';

  @override
  String get pdfEditedSuccessfully => 'PDF succesvol bewerkt';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF succesvol ingevuld en ondertekend';

  @override
  String get enterText => 'Tekst invoeren';

  @override
  String get autoFit => 'Automatisch aanpassen';

  @override
  String get bold => 'Vet';

  @override
  String get italic => 'Cursief';

  @override
  String get underline => 'Onderstrepen';

  @override
  String get strikethrough => 'Doorhalen';

  @override
  String get chooseColor => 'Kleur kiezen';

  @override
  String get useColor => 'Kleur gebruiken';

  @override
  String get customColor => 'Aangepaste kleur';

  @override
  String get eraser => 'Gum';

  @override
  String get clearAnnotationsOnPage => 'Alle annotaties op deze pagina wissen';

  @override
  String get smallSize => 'Klein formaat';

  @override
  String get mediumSize => 'Gemiddeld formaat';

  @override
  String get largeSize => 'Groot formaat';

  @override
  String get lowQuality => 'Lage kwaliteit';

  @override
  String get goodQuality => 'Goede kwaliteit';

  @override
  String get bestQuality => 'Beste kwaliteit';

  @override
  String get customRange => 'Aangepast bereik';

  @override
  String get customRangeSubtitle => 'Splitsen op aangepast bereik';

  @override
  String get fixedRange => 'Vast bereik';

  @override
  String get fixedRangeSubtitle => 'Splitsen op vast pagina-interval';

  @override
  String get addPdfs => 'PDF\'s toevoegen';

  @override
  String removeItem(String name) {
    return '$name verwijderen';
  }

  @override
  String get removeOutput => 'Uitvoer verwijderen';

  @override
  String get editFilename => 'Bestandsnaam bewerken';

  @override
  String renameType(String fileType) {
    return '$fileType hernoemen';
  }

  @override
  String get backToDashboard => 'Terug naar dashboard';

  @override
  String get viewLocally => 'Lokaal bekijken';

  @override
  String get compress => 'Comprimeren';

  @override
  String get compressingPdf => 'PDF comprimeren...';

  @override
  String get convertToWord => 'Converteren naar Word';

  @override
  String get convertToPdf => 'Converteren naar PDF';

  @override
  String get viewOptions => 'Weergaveopties';

  @override
  String get goToPage => 'Ga naar pagina';

  @override
  String get printAction => 'Afdrukken';

  @override
  String get presentInFullscreen => 'Volledig scherm presenteren';

  @override
  String get exitPresentation => 'Presentatie afsluiten';

  @override
  String get searchInDocument => 'Zoeken in document';

  @override
  String get searchInPdf => 'Zoeken in PDF';

  @override
  String get searchInPresentation => 'Zoeken in presentatie';

  @override
  String get storagePath => 'Opslagpad';

  @override
  String get lastModified => 'Laatst gewijzigd';

  @override
  String get lastViewed => 'Laatst bekeken';

  @override
  String get unableToOpenFile => 'Kan dit bestand niet openen.';

  @override
  String get unableToShareFile => 'Kan dit bestand niet delen.';

  @override
  String get unableToUpdateBookmark => 'Kan bladwijzer niet bijwerken.';

  @override
  String get sharingNotAvailable =>
      'Delen is niet beschikbaar op dit apparaat.';

  @override
  String get printingNotAvailablePdf =>
      'PDF afdrukken is beschikbaar op Android.';

  @override
  String get sharingNotAvailablePdf => 'PDF delen is beschikbaar op Android.';

  @override
  String get printingNotAvailableExcel =>
      'Excel-bestanden afdrukken is nog niet beschikbaar.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint-bestanden afdrukken is nog niet beschikbaar.';

  @override
  String get printingNotAvailableTxt =>
      'Tekstbestanden afdrukken is nog niet beschikbaar.';

  @override
  String get printingNotAvailableWord =>
      'Word-documenten afdrukken is nog niet beschikbaar.';

  @override
  String get couldNotSaveConvertedPdf => 'Kan geconverteerde PDF niet opslaan.';

  @override
  String get crop => 'Bijsnijden';

  @override
  String get doodle => 'Tekenen';

  @override
  String get textTool => 'Tekst';

  @override
  String get leftLabel => 'Links';

  @override
  String get rightLabel => 'Rechts';

  @override
  String get removePage => 'Pagina verwijderen';

  @override
  String addPagesCount(int count) {
    return '$count pagina(\'s) toevoegen';
  }

  @override
  String get couldNotLoadImage => 'Kan deze afbeelding niet laden.';

  @override
  String get couldNotCropImages =>
      'Kan geselecteerde afbeeldingen niet bijsnijden.';

  @override
  String get couldNotExportDoodle => 'Kan tekening niet exporteren.';

  @override
  String get couldNotFinishProcessingImages =>
      'Kan beeldverwerking niet voltooien.';

  @override
  String get couldNotOpenDoodleEditor => 'Kan tekeneditor niet openen.';

  @override
  String get couldNotOpenTextEditor => 'Kan teksteditor niet openen.';
}
