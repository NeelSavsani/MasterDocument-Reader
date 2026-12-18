// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Igen';

  @override
  String get no => 'Nem';

  @override
  String get cancel => 'Mégse';

  @override
  String get apply => 'Alkalmaz';

  @override
  String get save => 'Mentés';

  @override
  String get done => 'Kész';

  @override
  String get create => 'Létrehozás';

  @override
  String get next => 'Tovább';

  @override
  String get start => 'Indítás';

  @override
  String get back => 'Vissza';

  @override
  String get close => 'Bezárás';

  @override
  String get clear => 'Törlés';

  @override
  String get retry => 'Újrapróbálás';

  @override
  String get tryAgain => 'Próbáld újra';

  @override
  String get open => 'Megnyitás';

  @override
  String get share => 'Megosztás';

  @override
  String get details => 'Részletek';

  @override
  String get search => 'Keresés';

  @override
  String get undo => 'Visszavonás';

  @override
  String get redo => 'Mégis';

  @override
  String get delete => 'Törlés';

  @override
  String get duplicate => 'Másolat készítése';

  @override
  String get edit => 'Szerkesztés';

  @override
  String get copy => 'Másolás';

  @override
  String get rotate => 'Elforgatás';

  @override
  String get confirm => 'Megerősítés';

  @override
  String get discard => 'Elvetés';

  @override
  String get keepEditing => 'Szerkesztés folytatása';

  @override
  String get gotIt => 'Értem';

  @override
  String get allow => 'Engedélyezés';

  @override
  String get openSettings => 'Beállítások megnyitása';

  @override
  String get moreOptions => 'További lehetőségek';

  @override
  String get exitPrompt => 'Biztosan ki szeretnél lépni?';

  @override
  String get permissionRequiredTitle => 'Engedély szükséges';

  @override
  String get permissionRequiredBodyBefore =>
      'Az eszközön lévő dokumentumok olvasásához és szerkesztéséhez engedélyezd a ';

  @override
  String get permissionRequiredBodyAfter => ' hozzáférését az összes fájlodhoz';

  @override
  String get couldNotOpenPermissionSettings =>
      'Nem sikerült megnyitni az Android engedélybeállításait';

  @override
  String get languageTitle => 'Nyelv';

  @override
  String get searchLanguages => 'Nyelvek keresése';

  @override
  String get confirmLanguage => 'Nyelv megerősítése';

  @override
  String get applyLanguage => 'Alkalmazás';

  @override
  String get systemDefault => 'Alapértelmezett';

  @override
  String get systemDefaultSubtitle => 'A rendszer nyelvének használata';

  @override
  String get currentlyApplied => 'Jelenlegi';

  @override
  String get noMatchingLanguages => 'Nincs egyező nyelv';

  @override
  String get translationComplete => 'Teljes fordítás';

  @override
  String get translationPartial => 'Részleges fordítás (angol tartalék szöveg)';

  @override
  String get translationAwaiting => 'Angol tartalék szöveg (fordításra vár)';

  @override
  String translationAwaitingNotice(String language) {
    return 'A(z) $language teljes fordítása még nem érhető el. Az alkalmazás felülete angolul jelenik meg, amíg el nem készülnek a lefordított erőforrások.';
  }

  @override
  String get allFiles => 'Összes fájl';

  @override
  String get directories => 'Könyvtárak';

  @override
  String get settings => 'Beállítások';

  @override
  String get toolsSection => 'Eszközök';

  @override
  String filesCount(String count) {
    return '$count fájl';
  }

  @override
  String get accessNeeded => 'Hozzáférés szükséges';

  @override
  String get waitingForStorageAccess => 'Várakozás a tárhely-hozzáférésre…';

  @override
  String get allowStorageAccessToCount =>
      'Engedélyezd a tárhely-hozzáférést a fájlok számlálásához';

  @override
  String get cameraPermissionRequired => 'Kameraengedély szükséges';

  @override
  String get cameraPermissionMessage =>
      'Dokumentumok beolvasásához engedélyezd a kamera használatát a Beállításokban.';

  @override
  String get cameraAccessNeeded =>
      'Dokumentumok beolvasásához kamera-hozzáférés szükséges.';

  @override
  String get couldNotOpenCamera =>
      'Nem sikerült megnyitni a kamerát. Próbáld újra.';

  @override
  String get categoryAll => 'Összes';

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
  String get categoryBookmark => 'Könyvjelző';

  @override
  String get categoryRecent => 'Legutóbbi';

  @override
  String get toolImageToPdf => 'Kép PDF-be';

  @override
  String get toolScanToPdf => 'Beolvasás PDF-be';

  @override
  String get toolCreatePdf => 'PDF létrehozása';

  @override
  String get toolPdfToWord => 'PDF Wordbe';

  @override
  String get toolWordToPdf => 'Word PDF-be';

  @override
  String get toolPdfToImage => 'PDF képpé';

  @override
  String get toolPptToPdf => 'PPT PDF-be';

  @override
  String get toolEditText => 'Szöveg szerkesztése';

  @override
  String get toolAnnotatePdf => 'PDF megjegyzésekkel';

  @override
  String get toolAddText => 'Szöveg hozzáadása';

  @override
  String get toolFillSignPdf => 'PDF kitöltése és aláírása';

  @override
  String get toolMergePdf => 'PDF-fájlok egyesítése';

  @override
  String get toolSplitPdf => 'PDF felosztása';

  @override
  String get toolManagePages => 'Oldalak kezelése';

  @override
  String get toolCompressPdf => 'PDF tömörítése';

  @override
  String get sortFiles => 'Fájlok rendezése';

  @override
  String get sortBy => 'Rendezés alapja';

  @override
  String get sortOrder => 'Sorrend';

  @override
  String get sortName => 'Név';

  @override
  String get sortDate => 'Dátum';

  @override
  String get sortFileSize => 'Fájlméret';

  @override
  String get sortFileType => 'Fájltípus';

  @override
  String get sortAscending => 'Növekvő';

  @override
  String get sortDescending => 'Csökkenő';

  @override
  String get storageAccessNeededToShowFiles =>
      'A fájlok megjelenítéséhez tárhely-hozzáférés szükséges';

  @override
  String get waitingForAccess => 'Várakozás a hozzáférésre…';

  @override
  String get allowStorageAccess => 'Tárhely-hozzáférés engedélyezése';

  @override
  String get noRecentFiles => 'Nincsenek legutóbbi fájlok';

  @override
  String get noBookmarkedFiles => 'Nincsenek könyvjelzővel ellátott fájlok';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nem található $category fájl';
  }

  @override
  String get searchForFiles => 'Fájlok keresése...';

  @override
  String get clearSearch => 'Keresés törlése';

  @override
  String get storageAccessNeededToSearch =>
      'A fájlok kereséséhez tárhely-hozzáférés szükséges';

  @override
  String get noFilesFound => 'Nem találhatók fájlok';

  @override
  String get noMatchingFiles => 'Nincs egyező fájl';

  @override
  String get searchFolders => 'Mappák keresése';

  @override
  String get internalStorage => 'Belső tárhely';

  @override
  String get storageAccessNeededDirectories =>
      'A könyvtárak megjelenítéséhez tárhely-hozzáférés szükséges';

  @override
  String get noMatchingFoldersOrFiles => 'Nincs egyező mappa vagy fájl';

  @override
  String get emptyDirectory => 'Itt nincsenek mappák vagy dokumentumok';

  @override
  String get generalSection => 'Általános';

  @override
  String get othersSection => 'Egyéb';

  @override
  String get appTheme => 'Alkalmazástéma';

  @override
  String get appLanguage => 'Alkalmazás nyelve';

  @override
  String get rateUs => 'Értékelj minket';

  @override
  String get feedbackOrSuggestions => 'Visszajelzés vagy javaslat';

  @override
  String get moreApps => 'További alkalmazások';

  @override
  String get privacyAndPolicy => 'Adatvédelem és irányelvek';

  @override
  String get shareApp => 'Alkalmazás megosztása';

  @override
  String get searchSettings => 'Beállítások keresése...';

  @override
  String get closeSearch => 'Keresés bezárása';

  @override
  String get noMatchingSettings => 'Nincs egyező beállítás';

  @override
  String get themeSystemDefault => 'Rendszer alapértelmezése';

  @override
  String get themeLight => 'Világos';

  @override
  String get themeDark => 'Sötét';

  @override
  String get applyTheme => 'Téma alkalmazása';

  @override
  String get unableOpenFileAccessSettings =>
      'Nem sikerült megnyitni az Android fájlhozzáférési beállításait.';

  @override
  String get noEmailAppAvailable =>
      'Ezen az eszközön nem érhető el e-mail-alkalmazás.';

  @override
  String get unableOpenEmailApp =>
      'Nem sikerült megnyitni az e-mail-alkalmazást.';

  @override
  String get selectAFile => 'Fájl kiválasztása';

  @override
  String get searchPdfs => 'PDF-fájlok keresése';

  @override
  String get searchWordDocuments => 'Word-dokumentumok keresése';

  @override
  String get searchPowerPointFiles => 'PowerPoint-fájlok keresése';

  @override
  String get couldNotAccessDeviceFiles =>
      'Nem sikerült hozzáférni az eszköz fájljaihoz.';

  @override
  String get couldNotScanEditableText =>
      'Nem sikerült szerkeszthető szöveget keresni ebben a PDF-ben.';

  @override
  String get noEditingTextFound =>
      'Nem található szerkeszthető szöveg. Válassz másik fájlt.';

  @override
  String get couldNotOpenManagePages =>
      'Nem sikerült megnyitni ezt a PDF-et az oldalak kezeléséhez.';

  @override
  String get couldNotOpenAnnotate =>
      'Nem sikerült megnyitni ezt a PDF-et megjegyzések hozzáadásához.';

  @override
  String get couldNotOpenFillSign =>
      'Nem sikerült megnyitni ezt a PDF-et kitöltéshez és aláíráshoz.';

  @override
  String get couldNotOpenAddText =>
      'Nem sikerült megnyitni ezt a PDF-et szerkesztéshez.';

  @override
  String get pdfPagesUpdatedNotice =>
      'A PDF oldalai frissültek, és a Letöltések mappába kerültek.';

  @override
  String get fileName => 'Fájlnév';

  @override
  String get enterFileName => 'Fájlnév megadása';

  @override
  String get validPdfFilename => 'Adj meg érvényes PDF-fájlnevet.';

  @override
  String get clearFilename => 'Fájlnév törlése';

  @override
  String get pageSize => 'Oldalméret';

  @override
  String get pageColor => 'Oldalszín';

  @override
  String get orientation => 'Tájolás';

  @override
  String get pageCount => 'Oldalak száma';

  @override
  String get portrait => 'Álló';

  @override
  String get landscape => 'Fekvő';

  @override
  String get addPage => 'Oldal hozzáadása';

  @override
  String get addText => 'Szöveg hozzáadása';

  @override
  String get addImage => 'Kép hozzáadása';

  @override
  String get annotate => 'Megjegyzés hozzáadása';

  @override
  String get fillAndSign => 'Kitöltés és aláírás';

  @override
  String get closeEditor => 'Szerkesztő bezárása';

  @override
  String get help => 'Súgó';

  @override
  String get createPdf => 'PDF létrehozása';

  @override
  String get addSelectedImages => 'Kijelölt képek hozzáadása';

  @override
  String get useSignature => 'Aláírás használata';

  @override
  String get tapToAddSymbol => 'Szimbólum hozzáadásához koppints bárhová';

  @override
  String get textCopied => 'A szöveg a vágólapra másolva';

  @override
  String get pdfEditedSuccessfully => 'A PDF szerkesztése sikerült';

  @override
  String get pdfFilledSignedSuccessfully =>
      'A PDF kitöltése és aláírása sikerült';

  @override
  String get enterText => 'Szöveg megadása';

  @override
  String get autoFit => 'Automatikus méretezés';

  @override
  String get bold => 'Félkövér';

  @override
  String get italic => 'Dőlt';

  @override
  String get underline => 'Aláhúzott';

  @override
  String get strikethrough => 'Áthúzott';

  @override
  String get chooseColor => 'Szín kiválasztása';

  @override
  String get useColor => 'Szín használata';

  @override
  String get customColor => 'Egyéni szín';

  @override
  String get eraser => 'Radír';

  @override
  String get clearAnnotationsOnPage => 'Az oldal megjegyzéseinek törlése';

  @override
  String get smallSize => 'Kis méret';

  @override
  String get mediumSize => 'Közepes méret';

  @override
  String get largeSize => 'Nagy méret';

  @override
  String get lowQuality => 'Alacsony minőség';

  @override
  String get goodQuality => 'Jó minőség';

  @override
  String get bestQuality => 'Legjobb minőség';

  @override
  String get customRange => 'Egyéni tartomány';

  @override
  String get customRangeSubtitle => 'Felosztás egyéni tartomány szerint';

  @override
  String get fixedRange => 'Rögzített tartomány';

  @override
  String get fixedRangeSubtitle => 'Felosztás rögzített oldalközönként';

  @override
  String get addPdfs => 'PDF-fájlok hozzáadása';

  @override
  String removeItem(String name) {
    return '$name eltávolítása';
  }

  @override
  String get removeOutput => 'Kimenet eltávolítása';

  @override
  String get editFilename => 'Fájlnév szerkesztése';

  @override
  String renameType(String fileType) {
    return '$fileType átnevezése';
  }

  @override
  String get backToDashboard => 'Vissza az irányítópultra';

  @override
  String get viewLocally => 'Helyi megtekintés';

  @override
  String get compress => 'Tömörítés';

  @override
  String get compressingPdf => 'PDF tömörítése...';

  @override
  String get convertToWord => 'Konvertálás Word-formátumba';

  @override
  String get convertToPdf => 'Konvertálás PDF-formátumba';

  @override
  String get viewOptions => 'Nézetbeállítások';

  @override
  String get goToPage => 'Ugrás oldalra';

  @override
  String get printAction => 'Nyomtatás';

  @override
  String get presentInFullscreen => 'Bemutatás teljes képernyőn';

  @override
  String get exitPresentation => 'Kilépés a bemutatóból';

  @override
  String get searchInDocument => 'Keresés a dokumentumban';

  @override
  String get searchInPdf => 'Keresés a PDF-ben';

  @override
  String get searchInPresentation => 'Keresés a bemutatóban';

  @override
  String get storagePath => 'Tárolási útvonal';

  @override
  String get lastModified => 'Utoljára módosítva';

  @override
  String get lastViewed => 'Utoljára megtekintve';

  @override
  String get unableToOpenFile => 'Nem sikerült megnyitni ezt a fájlt.';

  @override
  String get unableToShareFile => 'Nem sikerült megosztani ezt a fájlt.';

  @override
  String get unableToUpdateBookmark => 'Nem sikerült frissíteni a könyvjelzőt.';

  @override
  String get sharingNotAvailable =>
      'A megosztás nem érhető el ezen az eszközön.';

  @override
  String get printingNotAvailablePdf =>
      'A PDF-ek nyomtatása Androidon érhető el.';

  @override
  String get sharingNotAvailablePdf =>
      'A PDF-ek megosztása Androidon érhető el.';

  @override
  String get printingNotAvailableExcel =>
      'Az Excel-fájlok nyomtatása még nem érhető el.';

  @override
  String get printingNotAvailablePpt =>
      'A PowerPoint-fájlok nyomtatása még nem érhető el.';

  @override
  String get printingNotAvailableTxt =>
      'A szövegfájlok nyomtatása még nem érhető el.';

  @override
  String get printingNotAvailableWord =>
      'A Word-dokumentumok nyomtatása még nem érhető el.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Nem sikerült menteni a konvertált PDF-et.';

  @override
  String get crop => 'Vágás';

  @override
  String get doodle => 'Rajzolás';

  @override
  String get textTool => 'Szöveg';

  @override
  String get leftLabel => 'Bal';

  @override
  String get rightLabel => 'Jobb';

  @override
  String get removePage => 'Oldal eltávolítása';

  @override
  String addPagesCount(int count) {
    return '$count oldal hozzáadása';
  }

  @override
  String get couldNotLoadImage => 'Nem sikerült betölteni a képet.';

  @override
  String get couldNotCropImages =>
      'Nem sikerült körbevágni a kiválasztott képeket.';

  @override
  String get couldNotExportDoodle => 'Nem sikerült exportálni a rajzot.';

  @override
  String get couldNotFinishProcessingImages =>
      'Nem sikerült befejezni a képek feldolgozását.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Nem sikerült megnyitni a rajzszerkesztőt.';

  @override
  String get couldNotOpenTextEditor =>
      'Nem sikerült megnyitni a szövegszerkesztőt.';
}
