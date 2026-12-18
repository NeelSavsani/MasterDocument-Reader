// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nej';

  @override
  String get cancel => 'Avbryt';

  @override
  String get apply => 'Tillämpa';

  @override
  String get save => 'Spara';

  @override
  String get done => 'Klart';

  @override
  String get create => 'Skapa';

  @override
  String get next => 'Nästa';

  @override
  String get start => 'Starta';

  @override
  String get back => 'Tillbaka';

  @override
  String get close => 'Stäng';

  @override
  String get clear => 'Rensa';

  @override
  String get retry => 'Försök igen';

  @override
  String get tryAgain => 'Försök igen';

  @override
  String get open => 'Öppna';

  @override
  String get share => 'Dela';

  @override
  String get details => 'Detaljer';

  @override
  String get search => 'Sök';

  @override
  String get undo => 'Ångra';

  @override
  String get redo => 'Gör om';

  @override
  String get delete => 'Ta bort';

  @override
  String get duplicate => 'Duplicera';

  @override
  String get edit => 'Redigera';

  @override
  String get copy => 'Kopiera';

  @override
  String get rotate => 'Rotera';

  @override
  String get confirm => 'Bekräfta';

  @override
  String get discard => 'Kassera';

  @override
  String get keepEditing => 'Fortsätt redigera';

  @override
  String get gotIt => 'Jag förstår';

  @override
  String get allow => 'Tillåt';

  @override
  String get openSettings => 'Öppna inställningar';

  @override
  String get moreOptions => 'Fler alternativ';

  @override
  String get exitPrompt => 'Är du säker på att du vill avsluta?';

  @override
  String get permissionRequiredTitle => 'Behörighet krävs';

  @override
  String get permissionRequiredBodyBefore =>
      'Om du vill läsa och redigera dokument på enheten behöver du ge ';

  @override
  String get permissionRequiredBodyAfter => ' åtkomst till alla dina filer';

  @override
  String get couldNotOpenPermissionSettings =>
      'Det gick inte att öppna Android-inställningarna för behörigheter';

  @override
  String get languageTitle => 'Språk';

  @override
  String get searchLanguages => 'Sök språk';

  @override
  String get confirmLanguage => 'Bekräfta språk';

  @override
  String get applyLanguage => 'Tillämpa';

  @override
  String get systemDefault => 'Standard';

  @override
  String get systemDefaultSubtitle => 'Använd systemspråket';

  @override
  String get currentlyApplied => 'Aktuellt';

  @override
  String get noMatchingLanguages => 'Inga matchande språk';

  @override
  String get translationComplete => 'Fullständig översättning';

  @override
  String get translationPartial => 'Delvis översättning (engelsk reservtext)';

  @override
  String get translationAwaiting => 'Engelsk reservtext (översättning väntar)';

  @override
  String translationAwaitingNotice(String language) {
    return 'En fullständig översättning för $language är inte tillgänglig ännu. Appens gränssnitt använder engelska tills översatta resurser har lagts till.';
  }

  @override
  String get allFiles => 'Alla filer';

  @override
  String get directories => 'Kataloger';

  @override
  String get settings => 'Inställningar';

  @override
  String get toolsSection => 'Verktyg';

  @override
  String filesCount(String count) {
    return '$count filer';
  }

  @override
  String get accessNeeded => 'Åtkomst krävs';

  @override
  String get waitingForStorageAccess => 'Väntar på åtkomst till lagringen…';

  @override
  String get allowStorageAccessToCount =>
      'Tillåt åtkomst till lagringen för att räkna filer';

  @override
  String get cameraPermissionRequired => 'Kamerabehörighet krävs';

  @override
  String get cameraPermissionMessage =>
      'Tillåt kameraåtkomst i Inställningar för att skanna dokument.';

  @override
  String get cameraAccessNeeded =>
      'Kameraåtkomst behövs för att skanna dokument.';

  @override
  String get couldNotOpenCamera =>
      'Det gick inte att öppna kameran. Försök igen.';

  @override
  String get categoryAll => 'Alla';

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
  String get categoryBookmark => 'Bokmärke';

  @override
  String get categoryRecent => 'Senaste';

  @override
  String get toolImageToPdf => 'Bild till PDF';

  @override
  String get toolScanToPdf => 'Skanna till PDF';

  @override
  String get toolCreatePdf => 'Skapa PDF';

  @override
  String get toolPdfToWord => 'PDF till Word';

  @override
  String get toolWordToPdf => 'Word till PDF';

  @override
  String get toolPdfToImage => 'PDF till bild';

  @override
  String get toolPptToPdf => 'PPT till PDF';

  @override
  String get toolEditText => 'Redigera text';

  @override
  String get toolAnnotatePdf => 'Kommentera PDF';

  @override
  String get toolAddText => 'Lägg till text';

  @override
  String get toolFillSignPdf => 'Fyll i och signera PDF';

  @override
  String get toolMergePdf => 'Slå ihop PDF-filer';

  @override
  String get toolSplitPdf => 'Dela PDF';

  @override
  String get toolManagePages => 'Hantera sidor';

  @override
  String get toolCompressPdf => 'Komprimera PDF';

  @override
  String get sortFiles => 'Sortera filer';

  @override
  String get sortBy => 'Sortera efter';

  @override
  String get sortOrder => 'Ordning';

  @override
  String get sortName => 'Namn';

  @override
  String get sortDate => 'Datum';

  @override
  String get sortFileSize => 'Filstorlek';

  @override
  String get sortFileType => 'Filtyp';

  @override
  String get sortAscending => 'Stigande';

  @override
  String get sortDescending => 'Fallande';

  @override
  String get storageAccessNeededToShowFiles =>
      'Åtkomst till lagringen krävs för att visa filer';

  @override
  String get waitingForAccess => 'Väntar på åtkomst…';

  @override
  String get allowStorageAccess => 'Tillåt åtkomst till lagringen';

  @override
  String get noRecentFiles => 'Inga senaste filer';

  @override
  String get noBookmarkedFiles => 'Inga bokmärkta filer';

  @override
  String noCategoryFilesFound(String category) {
    return 'Inga $category-filer hittades';
  }

  @override
  String get searchForFiles => 'Sök efter filer...';

  @override
  String get clearSearch => 'Rensa sökning';

  @override
  String get storageAccessNeededToSearch =>
      'Åtkomst till lagringen krävs för att söka efter filer';

  @override
  String get noFilesFound => 'Inga filer hittades';

  @override
  String get noMatchingFiles => 'Inga matchande filer';

  @override
  String get searchFolders => 'Sök mappar';

  @override
  String get internalStorage => 'Intern lagring';

  @override
  String get storageAccessNeededDirectories =>
      'Åtkomst till lagringen krävs för att visa kataloger';

  @override
  String get noMatchingFoldersOrFiles => 'Inga matchande mappar eller filer';

  @override
  String get emptyDirectory => 'Inga mappar eller dokument här';

  @override
  String get generalSection => 'Allmänt';

  @override
  String get othersSection => 'Övrigt';

  @override
  String get appTheme => 'Appens tema';

  @override
  String get appLanguage => 'Appens språk';

  @override
  String get rateUs => 'Betygsätt oss';

  @override
  String get feedbackOrSuggestions => 'Feedback eller förslag';

  @override
  String get moreApps => 'Fler appar';

  @override
  String get privacyAndPolicy => 'Integritet och policy';

  @override
  String get shareApp => 'Dela appen';

  @override
  String get searchSettings => 'Sök i inställningar...';

  @override
  String get closeSearch => 'Stäng sökning';

  @override
  String get noMatchingSettings => 'Inga matchande inställningar';

  @override
  String get themeSystemDefault => 'Systemstandard';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get applyTheme => 'Tillämpa tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Det går inte att öppna Android-inställningarna för filåtkomst.';

  @override
  String get noEmailAppAvailable =>
      'Ingen e-postapp är tillgänglig på den här enheten.';

  @override
  String get unableOpenEmailApp => 'Det går inte att öppna e-postappen.';

  @override
  String get selectAFile => 'Välj en fil';

  @override
  String get searchPdfs => 'Sök efter PDF-filer';

  @override
  String get searchWordDocuments => 'Sök efter Word-dokument';

  @override
  String get searchPowerPointFiles => 'Sök efter PowerPoint-filer';

  @override
  String get couldNotAccessDeviceFiles =>
      'Det gick inte att komma åt enhetens filer.';

  @override
  String get couldNotScanEditableText =>
      'Det gick inte att söka efter redigerbar text i PDF-filen.';

  @override
  String get noEditingTextFound =>
      'Ingen redigerbar text hittades. Välj en annan fil.';

  @override
  String get couldNotOpenManagePages =>
      'Det gick inte att öppna PDF-filen för sidhantering.';

  @override
  String get couldNotOpenAnnotate =>
      'Det gick inte att öppna PDF-filen för kommentarer.';

  @override
  String get couldNotOpenFillSign =>
      'Det gick inte att öppna PDF-filen för ifyllnad och signering.';

  @override
  String get couldNotOpenAddText =>
      'Det gick inte att öppna PDF-filen för redigering.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF-sidorna har uppdaterats och sparats i Hämtade filer.';

  @override
  String get fileName => 'Filnamn';

  @override
  String get enterFileName => 'Ange filnamn';

  @override
  String get validPdfFilename => 'Ange ett giltigt PDF-filnamn.';

  @override
  String get clearFilename => 'Rensa filnamn';

  @override
  String get pageSize => 'Sidstorlek';

  @override
  String get pageColor => 'Sidfärg';

  @override
  String get orientation => 'Orientering';

  @override
  String get pageCount => 'Antal sidor';

  @override
  String get portrait => 'Stående';

  @override
  String get landscape => 'Liggande';

  @override
  String get addPage => 'Lägg till sida';

  @override
  String get addText => 'Lägg till text';

  @override
  String get addImage => 'Lägg till bild';

  @override
  String get annotate => 'Kommentera';

  @override
  String get fillAndSign => 'Fyll i och signera';

  @override
  String get closeEditor => 'Stäng redigeraren';

  @override
  String get help => 'Hjälp';

  @override
  String get createPdf => 'Skapa PDF';

  @override
  String get addSelectedImages => 'Lägg till valda bilder';

  @override
  String get useSignature => 'Använd signatur';

  @override
  String get tapToAddSymbol =>
      'Tryck var som helst för att lägga till en symbol';

  @override
  String get textCopied => 'Text kopierad till urklipp';

  @override
  String get pdfEditedSuccessfully => 'PDF-filen har redigerats';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF-filen har fyllts i och signerats';

  @override
  String get enterText => 'Ange text';

  @override
  String get autoFit => 'Anpassa automatiskt';

  @override
  String get bold => 'Fetstil';

  @override
  String get italic => 'Kursiv';

  @override
  String get underline => 'Understruken';

  @override
  String get strikethrough => 'Genomstruken';

  @override
  String get chooseColor => 'Välj färg';

  @override
  String get useColor => 'Använd färg';

  @override
  String get customColor => 'Anpassad färg';

  @override
  String get eraser => 'Suddgummi';

  @override
  String get clearAnnotationsOnPage => 'Rensa kommentarer på den här sidan';

  @override
  String get smallSize => 'Liten storlek';

  @override
  String get mediumSize => 'Medelstorlek';

  @override
  String get largeSize => 'Stor storlek';

  @override
  String get lowQuality => 'Låg kvalitet';

  @override
  String get goodQuality => 'Bra kvalitet';

  @override
  String get bestQuality => 'Bästa kvalitet';

  @override
  String get customRange => 'Anpassat intervall';

  @override
  String get customRangeSubtitle => 'Dela upp efter anpassat intervall';

  @override
  String get fixedRange => 'Fast intervall';

  @override
  String get fixedRangeSubtitle => 'Dela upp med fast sidintervall';

  @override
  String get addPdfs => 'Lägg till PDF-filer';

  @override
  String removeItem(String name) {
    return 'Ta bort $name';
  }

  @override
  String get removeOutput => 'Ta bort resultat';

  @override
  String get editFilename => 'Redigera filnamn';

  @override
  String renameType(String fileType) {
    return 'Byt namn på $fileType';
  }

  @override
  String get backToDashboard => 'Tillbaka till översikten';

  @override
  String get viewLocally => 'Visa lokalt';

  @override
  String get compress => 'Komprimera';

  @override
  String get compressingPdf => 'Komprimerar PDF...';

  @override
  String get convertToWord => 'Konvertera till Word';

  @override
  String get convertToPdf => 'Konvertera till PDF';

  @override
  String get viewOptions => 'Visningsalternativ';

  @override
  String get goToPage => 'Gå till sida';

  @override
  String get printAction => 'Skriv ut';

  @override
  String get presentInFullscreen => 'Visa i helskärm';

  @override
  String get exitPresentation => 'Avsluta presentation';

  @override
  String get searchInDocument => 'Sök i dokument';

  @override
  String get searchInPdf => 'Sök i PDF';

  @override
  String get searchInPresentation => 'Sök i presentation';

  @override
  String get storagePath => 'Sökväg till lagring';

  @override
  String get lastModified => 'Senast ändrad';

  @override
  String get lastViewed => 'Senast visad';

  @override
  String get unableToOpenFile => 'Det går inte att öppna filen.';

  @override
  String get unableToShareFile => 'Det går inte att dela filen.';

  @override
  String get unableToUpdateBookmark => 'Det gick inte att uppdatera bokmärket.';

  @override
  String get sharingNotAvailable =>
      'Delning är inte tillgänglig på den här enheten.';

  @override
  String get printingNotAvailablePdf =>
      'PDF-utskrift är tillgänglig på Android.';

  @override
  String get sharingNotAvailablePdf => 'PDF-delning är tillgänglig på Android.';

  @override
  String get printingNotAvailableExcel =>
      'Utskrift av Excel-filer är inte tillgänglig ännu.';

  @override
  String get printingNotAvailablePpt =>
      'Utskrift av PowerPoint-filer är inte tillgänglig ännu.';

  @override
  String get printingNotAvailableTxt =>
      'Utskrift av textfiler är inte tillgänglig ännu.';

  @override
  String get printingNotAvailableWord =>
      'Utskrift av Word-dokument är inte tillgänglig ännu.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Det gick inte att spara den konverterade PDF-filen.';

  @override
  String get crop => 'Beskär';

  @override
  String get doodle => 'Rita';

  @override
  String get textTool => 'Text';

  @override
  String get leftLabel => 'Vänster';

  @override
  String get rightLabel => 'Höger';

  @override
  String get removePage => 'Ta bort sida';

  @override
  String addPagesCount(int count) {
    return 'Lägg till $count sida/sidor';
  }

  @override
  String get couldNotLoadImage => 'Det gick inte att läsa in bilden.';

  @override
  String get couldNotCropImages =>
      'Det gick inte att beskära de valda bilderna.';

  @override
  String get couldNotExportDoodle => 'Det gick inte att exportera ritningen.';

  @override
  String get couldNotFinishProcessingImages =>
      'Det gick inte att slutföra bildbehandlingen.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Det gick inte att öppna ritredigeraren.';

  @override
  String get couldNotOpenTextEditor =>
      'Det gick inte att öppna textredigeraren.';
}
