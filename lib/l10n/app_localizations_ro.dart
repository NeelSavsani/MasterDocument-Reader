// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Da';

  @override
  String get no => 'Nu';

  @override
  String get cancel => 'Anulează';

  @override
  String get apply => 'Aplică';

  @override
  String get save => 'Salvează';

  @override
  String get done => 'Gata';

  @override
  String get create => 'Creează';

  @override
  String get next => 'Înainte';

  @override
  String get start => 'Începe';

  @override
  String get back => 'Înapoi';

  @override
  String get close => 'Închide';

  @override
  String get clear => 'Șterge';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get tryAgain => 'Încearcă din nou';

  @override
  String get open => 'Deschide';

  @override
  String get share => 'Partajează';

  @override
  String get details => 'Detalii';

  @override
  String get search => 'Caută';

  @override
  String get undo => 'Anulează';

  @override
  String get redo => 'Refă';

  @override
  String get delete => 'Șterge';

  @override
  String get duplicate => 'Duplică';

  @override
  String get edit => 'Editează';

  @override
  String get copy => 'Copiază';

  @override
  String get rotate => 'Rotește';

  @override
  String get confirm => 'Confirmă';

  @override
  String get discard => 'Renunță';

  @override
  String get keepEditing => 'Continuă editarea';

  @override
  String get gotIt => 'Am înțeles';

  @override
  String get allow => 'Permite';

  @override
  String get openSettings => 'Deschide Setările';

  @override
  String get moreOptions => 'Mai multe opțiuni';

  @override
  String get exitPrompt => 'Sigur vrei să închizi aplicația?';

  @override
  String get permissionRequiredTitle => 'Este necesară permisiunea';

  @override
  String get permissionRequiredBodyBefore =>
      'Pentru a citi și edita documentele de pe dispozitiv, permiteți ';

  @override
  String get permissionRequiredBodyAfter => ' să acceseze toate fișierele';

  @override
  String get couldNotOpenPermissionSettings =>
      'Nu s-au putut deschide setările de permisiuni Android';

  @override
  String get languageTitle => 'Limbă';

  @override
  String get searchLanguages => 'Caută limbi';

  @override
  String get confirmLanguage => 'Confirmă limba';

  @override
  String get applyLanguage => 'Aplică';

  @override
  String get systemDefault => 'Implicit';

  @override
  String get systemDefaultSubtitle => 'Folosește limba sistemului';

  @override
  String get currentlyApplied => 'Curentă';

  @override
  String get noMatchingLanguages => 'Nu există limbi corespunzătoare';

  @override
  String get translationComplete => 'Traducere completă';

  @override
  String get translationPartial =>
      'Traducere parțială (text de rezervă în engleză)';

  @override
  String get translationAwaiting =>
      'Text de rezervă în engleză (traducere în așteptare)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Traducerea completă pentru $language nu este încă disponibilă. Interfața aplicației va folosi engleza până când vor fi adăugate resursele traduse.';
  }

  @override
  String get allFiles => 'Toate fișierele';

  @override
  String get directories => 'Directoare';

  @override
  String get settings => 'Setări';

  @override
  String get toolsSection => 'Instrumente';

  @override
  String filesCount(String count) {
    return '$count fișiere';
  }

  @override
  String get accessNeeded => 'Este necesar accesul';

  @override
  String get waitingForStorageAccess => 'Se așteaptă accesul la stocare…';

  @override
  String get allowStorageAccessToCount =>
      'Permite accesul la stocare pentru a număra fișierele';

  @override
  String get cameraPermissionRequired =>
      'Este necesară permisiunea pentru cameră';

  @override
  String get cameraPermissionMessage =>
      'Permite accesul la cameră în Setări pentru a scana documente.';

  @override
  String get cameraAccessNeeded =>
      'Este necesar accesul la cameră pentru a scana documente.';

  @override
  String get couldNotOpenCamera =>
      'Camera nu a putut fi deschisă. Încearcă din nou.';

  @override
  String get categoryAll => 'Toate';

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
  String get categoryBookmark => 'Marcaj';

  @override
  String get categoryRecent => 'Recente';

  @override
  String get toolImageToPdf => 'Imagine în PDF';

  @override
  String get toolScanToPdf => 'Scanare în PDF';

  @override
  String get toolCreatePdf => 'Creare PDF';

  @override
  String get toolPdfToWord => 'PDF în Word';

  @override
  String get toolWordToPdf => 'Word în PDF';

  @override
  String get toolPdfToImage => 'PDF în imagini';

  @override
  String get toolPptToPdf => 'PPT în PDF';

  @override
  String get toolEditText => 'Editare text';

  @override
  String get toolAnnotatePdf => 'Adnotare PDF';

  @override
  String get toolAddText => 'Adăugare text';

  @override
  String get toolFillSignPdf => 'Completare și semnare PDF';

  @override
  String get toolMergePdf => 'Îmbinare PDF-uri';

  @override
  String get toolSplitPdf => 'Separare PDF';

  @override
  String get toolManagePages => 'Gestionare pagini';

  @override
  String get toolCompressPdf => 'Comprimare PDF';

  @override
  String get sortFiles => 'Sortare fișiere';

  @override
  String get sortBy => 'Sortează după';

  @override
  String get sortOrder => 'Ordine';

  @override
  String get sortName => 'Nume';

  @override
  String get sortDate => 'Dată';

  @override
  String get sortFileSize => 'Dimensiune fișier';

  @override
  String get sortFileType => 'Tip fișier';

  @override
  String get sortAscending => 'Crescătoare';

  @override
  String get sortDescending => 'Descrescătoare';

  @override
  String get storageAccessNeededToShowFiles =>
      'Este necesar accesul la stocare pentru a afișa fișierele';

  @override
  String get waitingForAccess => 'Se așteaptă accesul…';

  @override
  String get allowStorageAccess => 'Permite accesul la stocare';

  @override
  String get noRecentFiles => 'Nu există fișiere recente';

  @override
  String get noBookmarkedFiles => 'Nu există fișiere marcate';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nu s-au găsit fișiere de tipul $category';
  }

  @override
  String get searchForFiles => 'Caută fișiere...';

  @override
  String get clearSearch => 'Șterge căutarea';

  @override
  String get storageAccessNeededToSearch =>
      'Este necesar accesul la stocare pentru a căuta fișiere';

  @override
  String get noFilesFound => 'Nu s-au găsit fișiere';

  @override
  String get noMatchingFiles => 'Nu există fișiere corespunzătoare';

  @override
  String get searchFolders => 'Caută dosare';

  @override
  String get internalStorage => 'Stocare internă';

  @override
  String get storageAccessNeededDirectories =>
      'Este necesar accesul la stocare pentru a afișa directoarele';

  @override
  String get noMatchingFoldersOrFiles =>
      'Nu există dosare sau fișiere corespunzătoare';

  @override
  String get emptyDirectory => 'Nu există dosare sau documente aici';

  @override
  String get generalSection => 'General';

  @override
  String get othersSection => 'Altele';

  @override
  String get appTheme => 'Tema aplicației';

  @override
  String get appLanguage => 'Limba aplicației';

  @override
  String get rateUs => 'Evaluează-ne';

  @override
  String get feedbackOrSuggestions => 'Feedback sau sugestii';

  @override
  String get moreApps => 'Mai multe aplicații';

  @override
  String get privacyAndPolicy => 'Confidențialitate și politică';

  @override
  String get shareApp => 'Partajează aplicația';

  @override
  String get searchSettings => 'Caută în setări...';

  @override
  String get closeSearch => 'Închide căutarea';

  @override
  String get noMatchingSettings => 'Nu există setări corespunzătoare';

  @override
  String get themeSystemDefault => 'Implicită sistemului';

  @override
  String get themeLight => 'Luminoasă';

  @override
  String get themeDark => 'Întunecată';

  @override
  String get applyTheme => 'Aplică tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Nu se pot deschide setările Android pentru accesul la fișiere.';

  @override
  String get noEmailAppAvailable =>
      'Nu este disponibilă nicio aplicație de e-mail pe acest dispozitiv.';

  @override
  String get unableOpenEmailApp => 'Nu se poate deschide aplicația de e-mail.';

  @override
  String get selectAFile => 'Selectează un fișier';

  @override
  String get searchPdfs => 'Caută PDF-uri';

  @override
  String get searchWordDocuments => 'Caută documente Word';

  @override
  String get searchPowerPointFiles => 'Caută fișiere PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Fișierele dispozitivului nu au putut fi accesate.';

  @override
  String get couldNotScanEditableText =>
      'Nu s-a putut scana textul editabil din acest PDF.';

  @override
  String get noEditingTextFound =>
      'Nu s-a găsit text editabil. Selectează alt fișier.';

  @override
  String get couldNotOpenManagePages =>
      'Acest PDF nu a putut fi deschis pentru gestionarea paginilor.';

  @override
  String get couldNotOpenAnnotate =>
      'Acest PDF nu a putut fi deschis pentru adnotare.';

  @override
  String get couldNotOpenFillSign =>
      'Acest PDF nu a putut fi deschis pentru completare și semnare.';

  @override
  String get couldNotOpenAddText =>
      'Acest PDF nu a putut fi deschis pentru editare.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Paginile PDF au fost actualizate și salvate în Descărcări.';

  @override
  String get fileName => 'Nume fișier';

  @override
  String get enterFileName => 'Introdu numele fișierului';

  @override
  String get validPdfFilename => 'Introdu un nume valid pentru fișierul PDF.';

  @override
  String get clearFilename => 'Șterge numele fișierului';

  @override
  String get pageSize => 'Dimensiunea paginii';

  @override
  String get pageColor => 'Culoarea paginii';

  @override
  String get orientation => 'Orientare';

  @override
  String get pageCount => 'Număr de pagini';

  @override
  String get portrait => 'Portret';

  @override
  String get landscape => 'Peisaj';

  @override
  String get addPage => 'Adaugă pagină';

  @override
  String get addText => 'Adaugă text';

  @override
  String get addImage => 'Adaugă imagine';

  @override
  String get annotate => 'Adnotează';

  @override
  String get fillAndSign => 'Completează și semnează';

  @override
  String get closeEditor => 'Închide editorul';

  @override
  String get help => 'Ajutor';

  @override
  String get createPdf => 'Creează PDF';

  @override
  String get addSelectedImages => 'Adaugă imaginile selectate';

  @override
  String get useSignature => 'Folosește semnătura';

  @override
  String get tapToAddSymbol => 'Atinge oriunde pentru a adăuga un simbol';

  @override
  String get textCopied => 'Textul a fost copiat în clipboard';

  @override
  String get pdfEditedSuccessfully => 'PDF-ul a fost editat cu succes';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF completat și semnat cu succes';

  @override
  String get enterText => 'Introdu textul';

  @override
  String get autoFit => 'Potrivire automată';

  @override
  String get bold => 'Aldin';

  @override
  String get italic => 'Cursiv';

  @override
  String get underline => 'Subliniat';

  @override
  String get strikethrough => 'Tăiat';

  @override
  String get chooseColor => 'Alege o culoare';

  @override
  String get useColor => 'Folosește culoarea';

  @override
  String get customColor => 'Culoare personalizată';

  @override
  String get eraser => 'Radieră';

  @override
  String get clearAnnotationsOnPage => 'Șterge adnotările de pe această pagină';

  @override
  String get smallSize => 'Dimensiune mică';

  @override
  String get mediumSize => 'Dimensiune medie';

  @override
  String get largeSize => 'Dimensiune mare';

  @override
  String get lowQuality => 'Calitate scăzută';

  @override
  String get goodQuality => 'Calitate bună';

  @override
  String get bestQuality => 'Cea mai bună calitate';

  @override
  String get customRange => 'Interval personalizat';

  @override
  String get customRangeSubtitle => 'Împarte după un interval personalizat';

  @override
  String get fixedRange => 'Interval fix';

  @override
  String get fixedRangeSubtitle => 'Împarte la intervale fixe de pagini';

  @override
  String get addPdfs => 'Adaugă PDF-uri';

  @override
  String removeItem(String name) {
    return 'Elimină $name';
  }

  @override
  String get removeOutput => 'Elimină rezultatul';

  @override
  String get editFilename => 'Editează numele fișierului';

  @override
  String renameType(String fileType) {
    return 'Redenumește $fileType';
  }

  @override
  String get backToDashboard => 'Înapoi la tabloul de bord';

  @override
  String get viewLocally => 'Vizualizează local';

  @override
  String get compress => 'Comprimă';

  @override
  String get compressingPdf => 'Se comprimă PDF-ul...';

  @override
  String get convertToWord => 'Convertește în Word';

  @override
  String get convertToPdf => 'Convertește în PDF';

  @override
  String get viewOptions => 'Opțiuni de vizualizare';

  @override
  String get goToPage => 'Mergi la pagina';

  @override
  String get printAction => 'Tipărește';

  @override
  String get presentInFullscreen => 'Prezintă pe tot ecranul';

  @override
  String get exitPresentation => 'Ieși din prezentare';

  @override
  String get searchInDocument => 'Caută în document';

  @override
  String get searchInPdf => 'Caută în PDF';

  @override
  String get searchInPresentation => 'Caută în prezentare';

  @override
  String get storagePath => 'Cale de stocare';

  @override
  String get lastModified => 'Ultima modificare';

  @override
  String get lastViewed => 'Ultima vizualizare';

  @override
  String get unableToOpenFile => 'Acest fișier nu poate fi deschis.';

  @override
  String get unableToShareFile => 'Acest fișier nu poate fi partajat.';

  @override
  String get unableToUpdateBookmark => 'Marcajul nu poate fi actualizat.';

  @override
  String get sharingNotAvailable =>
      'Partajarea nu este disponibilă pe acest dispozitiv.';

  @override
  String get printingNotAvailablePdf =>
      'Tipărirea PDF-urilor este disponibilă pe Android.';

  @override
  String get sharingNotAvailablePdf =>
      'Partajarea PDF-urilor este disponibilă pe Android.';

  @override
  String get printingNotAvailableExcel =>
      'Tipărirea fișierelor Excel nu este încă disponibilă.';

  @override
  String get printingNotAvailablePpt =>
      'Tipărirea fișierelor PowerPoint nu este încă disponibilă.';

  @override
  String get printingNotAvailableTxt =>
      'Tipărirea fișierelor text nu este încă disponibilă.';

  @override
  String get printingNotAvailableWord =>
      'Tipărirea documentelor Word nu este încă disponibilă.';

  @override
  String get couldNotSaveConvertedPdf =>
      'PDF-ul convertit nu a putut fi salvat.';

  @override
  String get crop => 'Decupează';

  @override
  String get doodle => 'Desen';

  @override
  String get textTool => 'Text';

  @override
  String get leftLabel => 'Stânga';

  @override
  String get rightLabel => 'Dreapta';

  @override
  String get removePage => 'Elimină pagina';

  @override
  String addPagesCount(int count) {
    return 'Adaugă $count pagină/pagini';
  }

  @override
  String get couldNotLoadImage => 'Imaginea nu a putut fi încărcată.';

  @override
  String get couldNotCropImages =>
      'Imaginile selectate nu au putut fi decupate.';

  @override
  String get couldNotExportDoodle => 'Desenul nu a putut fi exportat.';

  @override
  String get couldNotFinishProcessingImages =>
      'Procesarea imaginilor nu a putut fi finalizată.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Editorul de desen nu a putut fi deschis.';

  @override
  String get couldNotOpenTextEditor =>
      'Editorul de text nu a putut fi deschis.';
}
