// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String get cancel => 'Anuluj';

  @override
  String get apply => 'Zastosuj';

  @override
  String get save => 'Zapisz';

  @override
  String get done => 'Gotowe';

  @override
  String get create => 'Utwórz';

  @override
  String get next => 'Dalej';

  @override
  String get start => 'Start';

  @override
  String get back => 'Wstecz';

  @override
  String get close => 'Zamknij';

  @override
  String get clear => 'Wyczyść';

  @override
  String get retry => 'Ponów';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get open => 'Otwórz';

  @override
  String get share => 'Udostępnij';

  @override
  String get details => 'Szczegóły';

  @override
  String get search => 'Szukaj';

  @override
  String get undo => 'Cofnij';

  @override
  String get redo => 'Ponów';

  @override
  String get delete => 'Usuń';

  @override
  String get duplicate => 'Duplikuj';

  @override
  String get edit => 'Edytuj';

  @override
  String get copy => 'Kopiuj';

  @override
  String get rotate => 'Obróć';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get discard => 'Odrzuć';

  @override
  String get keepEditing => 'Kontynuuj edycję';

  @override
  String get gotIt => 'Rozumiem';

  @override
  String get allow => 'Zezwól';

  @override
  String get openSettings => 'Otwórz ustawienia';

  @override
  String get moreOptions => 'Więcej opcji';

  @override
  String get exitPrompt => 'Czy na pewno chcesz wyjść?';

  @override
  String get permissionRequiredTitle => 'Wymagane uprawnienie';

  @override
  String get permissionRequiredBodyBefore =>
      'Aby czytać i edytować dokumenty na urządzeniu, zezwól aplikacji ';

  @override
  String get permissionRequiredBodyAfter => ' na dostęp do wszystkich plików';

  @override
  String get couldNotOpenPermissionSettings =>
      'Nie udało się otworzyć ustawień uprawnień Android';

  @override
  String get languageTitle => 'Język';

  @override
  String get searchLanguages => 'Szukaj języków';

  @override
  String get confirmLanguage => 'Potwierdź język';

  @override
  String get applyLanguage => 'Zastosuj';

  @override
  String get systemDefault => 'Domyślny';

  @override
  String get systemDefaultSubtitle => 'Użyj języka systemu';

  @override
  String get currentlyApplied => 'Bieżący';

  @override
  String get noMatchingLanguages => 'Brak pasujących języków';

  @override
  String get translationComplete => 'Pełne tłumaczenie';

  @override
  String get translationPartial => 'Częściowe tłumaczenie (zapasowy angielski)';

  @override
  String get translationAwaiting =>
      'Zapasowy angielski (oczekuje na tłumaczenie)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Pełne tłumaczenie dla $language nie jest jeszcze dostępne. Interfejs pozostanie po angielsku do czasu dodania zasobów.';
  }

  @override
  String get allFiles => 'Wszystkie pliki';

  @override
  String get directories => 'Katalogi';

  @override
  String get settings => 'Ustawienia';

  @override
  String get toolsSection => 'Narzędzia';

  @override
  String filesCount(String count) {
    return '$count plików';
  }

  @override
  String get accessNeeded => 'Wymagany dostęp';

  @override
  String get waitingForStorageAccess => 'Oczekiwanie na dostęp do pamięci…';

  @override
  String get allowStorageAccessToCount =>
      'Zezwól na dostęp do pamięci, aby policzyć pliki';

  @override
  String get cameraPermissionRequired => 'Wymagane uprawnienie do aparatu';

  @override
  String get cameraPermissionMessage =>
      'Zezwól na dostęp do aparatu w Ustawieniach, aby skanować dokumenty.';

  @override
  String get cameraAccessNeeded =>
      'Aby skanować dokumenty, wymagany jest dostęp do aparatu.';

  @override
  String get couldNotOpenCamera =>
      'Nie udało się otworzyć aparatu. Spróbuj ponownie.';

  @override
  String get categoryAll => 'Wszystkie';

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
  String get categoryBookmark => 'Zakładki';

  @override
  String get categoryRecent => 'Ostatnie';

  @override
  String get toolImageToPdf => 'Obraz na PDF';

  @override
  String get toolScanToPdf => 'Skanuj do PDF';

  @override
  String get toolCreatePdf => 'Utwórz PDF';

  @override
  String get toolPdfToWord => 'PDF na Word';

  @override
  String get toolWordToPdf => 'Word na PDF';

  @override
  String get toolPdfToImage => 'PDF na obraz';

  @override
  String get toolPptToPdf => 'PPT na PDF';

  @override
  String get toolEditText => 'Edytuj tekst';

  @override
  String get toolAnnotatePdf => 'Adnotacje PDF';

  @override
  String get toolAddText => 'Dodaj tekst';

  @override
  String get toolFillSignPdf => 'Wypełnij i podpisz';

  @override
  String get toolMergePdf => 'Scal PDF';

  @override
  String get toolSplitPdf => 'Podziel PDF';

  @override
  String get toolManagePages => 'Zarządzaj stronami';

  @override
  String get toolCompressPdf => 'Kompresuj PDF';

  @override
  String get sortFiles => 'Sortuj pliki';

  @override
  String get sortBy => 'Sortuj według';

  @override
  String get sortOrder => 'Kolejność';

  @override
  String get sortName => 'Nazwa';

  @override
  String get sortDate => 'Data';

  @override
  String get sortFileSize => 'Rozmiar pliku';

  @override
  String get sortFileType => 'Typ pliku';

  @override
  String get sortAscending => 'Rosnąco';

  @override
  String get sortDescending => 'Malejąco';

  @override
  String get storageAccessNeededToShowFiles =>
      'Aby wyświetlać pliki, wymagany jest dostęp do pamięci';

  @override
  String get waitingForAccess => 'Oczekiwanie na dostęp…';

  @override
  String get allowStorageAccess => 'Zezwól na dostęp do pamięci';

  @override
  String get noRecentFiles => 'Brak ostatnich plików';

  @override
  String get noBookmarkedFiles => 'Brak plików w zakładkach';

  @override
  String noCategoryFilesFound(String category) {
    return 'Nie znaleziono plików $category';
  }

  @override
  String get searchForFiles => 'Szukaj plików...';

  @override
  String get clearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get storageAccessNeededToSearch =>
      'Aby szukać plików, wymagany jest dostęp do pamięci';

  @override
  String get noFilesFound => 'Nie znaleziono plików';

  @override
  String get noMatchingFiles => 'Brak pasujących plików';

  @override
  String get searchFolders => 'Szukaj folderów';

  @override
  String get internalStorage => 'Pamięć wewnętrzna';

  @override
  String get storageAccessNeededDirectories =>
      'Aby wyświetlać foldery, wymagany jest dostęp do pamięci';

  @override
  String get noMatchingFoldersOrFiles => 'Brak pasujących folderów lub plików';

  @override
  String get emptyDirectory => 'Brak folderów ani dokumentów';

  @override
  String get generalSection => 'Ogólne';

  @override
  String get othersSection => 'Inne';

  @override
  String get appTheme => 'Motyw aplikacji';

  @override
  String get appLanguage => 'Język aplikacji';

  @override
  String get rateUs => 'Oceń nas';

  @override
  String get feedbackOrSuggestions => 'Opinie i sugestie';

  @override
  String get moreApps => 'Więcej aplikacji';

  @override
  String get privacyAndPolicy => 'Prywatność i zasady';

  @override
  String get shareApp => 'Udostępnij aplikację';

  @override
  String get searchSettings => 'Szukaj w ustawieniach...';

  @override
  String get closeSearch => 'Zamknij wyszukiwanie';

  @override
  String get noMatchingSettings => 'Brak pasujących ustawień';

  @override
  String get themeSystemDefault => 'Domyślny systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get applyTheme => 'Zastosuj motyw';

  @override
  String get unableOpenFileAccessSettings =>
      'Nie można otworzyć ustawień dostępu do plików Android.';

  @override
  String get noEmailAppAvailable => 'Brak aplikacji e-mail na tym urządzeniu.';

  @override
  String get unableOpenEmailApp => 'Nie udało się otworzyć aplikacji e-mail.';

  @override
  String get selectAFile => 'Wybierz plik';

  @override
  String get searchPdfs => 'Szukaj PDF';

  @override
  String get searchWordDocuments => 'Szukaj dokumentów Word';

  @override
  String get searchPowerPointFiles => 'Szukaj plików PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Nie udało się uzyskać dostępu do plików urządzenia.';

  @override
  String get couldNotScanEditableText =>
      'Nie udało się przeskanować tego pliku PDF w poszukiwaniu edytowalnego tekstu.';

  @override
  String get noEditingTextFound =>
      'Nie znaleziono tekstu do edycji. Wybierz inny plik';

  @override
  String get couldNotOpenManagePages =>
      'Nie można otworzyć pliku PDF do zarządzania stronami.';

  @override
  String get couldNotOpenAnnotate =>
      'Nie można otworzyć pliku PDF do adnotacji.';

  @override
  String get couldNotOpenFillSign =>
      'Nie można otworzyć pliku PDF do wypełnienia i podpisania.';

  @override
  String get couldNotOpenAddText => 'Nie można otworzyć pliku PDF do edycji.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Strony PDF zostały zaktualizowane i zapisane w Pobranych.';

  @override
  String get fileName => 'Nazwa pliku';

  @override
  String get enterFileName => 'Wpisz nazwę pliku';

  @override
  String get validPdfFilename => 'Wpisz prawidłową nazwę pliku PDF.';

  @override
  String get clearFilename => 'Wyczyść nazwę';

  @override
  String get pageSize => 'Rozmiar strony';

  @override
  String get pageColor => 'Kolor strony';

  @override
  String get orientation => 'Orientacja';

  @override
  String get pageCount => 'Liczba stron';

  @override
  String get portrait => 'Pionowa';

  @override
  String get landscape => 'Pozioma';

  @override
  String get addPage => 'Dodaj stronę';

  @override
  String get addText => 'Dodaj tekst';

  @override
  String get addImage => 'Dodaj obraz';

  @override
  String get annotate => 'Adnotacja';

  @override
  String get fillAndSign => 'Wypełnij i podpisz';

  @override
  String get closeEditor => 'Zamknij edytor';

  @override
  String get help => 'Pomoc';

  @override
  String get createPdf => 'Utwórz PDF';

  @override
  String get addSelectedImages => 'Dodaj wybrane obrazy';

  @override
  String get useSignature => 'Użyj podpisu';

  @override
  String get tapToAddSymbol => 'Stuknij dowolne miejsce, aby dodać symbol';

  @override
  String get textCopied => 'Tekst skopiowany do schowka';

  @override
  String get pdfEditedSuccessfully => 'PDF pomyślnie edytowany';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF pomyślnie wypełniony i podpisany';

  @override
  String get enterText => 'Wpisz tekst';

  @override
  String get autoFit => 'Autodopasowanie';

  @override
  String get bold => 'Pogrubienie';

  @override
  String get italic => 'Kursywa';

  @override
  String get underline => 'Podkreślenie';

  @override
  String get strikethrough => 'Przekreślenie';

  @override
  String get chooseColor => 'Wybierz kolor';

  @override
  String get useColor => 'Użyj koloru';

  @override
  String get customColor => 'Własny kolor';

  @override
  String get eraser => 'Gumka';

  @override
  String get clearAnnotationsOnPage => 'Wyczyść adnotacje na tej stronie';

  @override
  String get smallSize => 'Mały rozmiar';

  @override
  String get mediumSize => 'Średni rozmiar';

  @override
  String get largeSize => 'Duży rozmiar';

  @override
  String get lowQuality => 'Niska jakość';

  @override
  String get goodQuality => 'Dobra jakość';

  @override
  String get bestQuality => 'Najlepsza jakość';

  @override
  String get customRange => 'Własny zakres';

  @override
  String get customRangeSubtitle => 'Podziel według własnego zakresu';

  @override
  String get fixedRange => 'Stały zakres';

  @override
  String get fixedRangeSubtitle => 'Podziel według stałego interwału stron';

  @override
  String get addPdfs => 'Dodaj PDF-y';

  @override
  String removeItem(String name) {
    return 'Usuń $name';
  }

  @override
  String get removeOutput => 'Usuń wynik';

  @override
  String get editFilename => 'Edytuj nazwę pliku';

  @override
  String renameType(String fileType) {
    return 'Zmień nazwę $fileType';
  }

  @override
  String get backToDashboard => 'Powrót do panelu';

  @override
  String get viewLocally => 'Zobacz lokalnie';

  @override
  String get compress => 'Kompresuj';

  @override
  String get compressingPdf => 'Kompresowanie PDF...';

  @override
  String get convertToWord => 'Konwertuj do Word';

  @override
  String get convertToPdf => 'Konwertuj do PDF';

  @override
  String get viewOptions => 'Opcje widoku';

  @override
  String get goToPage => 'Przejdź do strony';

  @override
  String get printAction => 'Drukuj';

  @override
  String get presentInFullscreen => 'Prezentuj na pełnym ekranie';

  @override
  String get exitPresentation => 'Zakończ prezentację';

  @override
  String get searchInDocument => 'Szukaj w dokumencie';

  @override
  String get searchInPdf => 'Szukaj w PDF';

  @override
  String get searchInPresentation => 'Szukaj w prezentacji';

  @override
  String get storagePath => 'Ścieżka zapisu';

  @override
  String get lastModified => 'Ostatnia modyfikacja';

  @override
  String get lastViewed => 'Ostatnio otwierano';

  @override
  String get unableToOpenFile => 'Nie można otworzyć tego pliku.';

  @override
  String get unableToShareFile => 'Nie można udostępnić tego pliku.';

  @override
  String get unableToUpdateBookmark => 'Nie można zaktualizować zakładki.';

  @override
  String get sharingNotAvailable =>
      'Udostępnianie jest niedostępne na tym urządzeniu.';

  @override
  String get printingNotAvailablePdf =>
      'Drukowanie PDF jest dostępne na Androidzie.';

  @override
  String get sharingNotAvailablePdf =>
      'Udostępnianie PDF jest dostępne na Androidzie.';

  @override
  String get printingNotAvailableExcel =>
      'Drukowanie plików Excel nie jest jeszcze dostępne.';

  @override
  String get printingNotAvailablePpt =>
      'Drukowanie plików PowerPoint nie jest jeszcze dostępne.';

  @override
  String get printingNotAvailableTxt =>
      'Drukowanie plików tekstowych nie jest jeszcze dostępne.';

  @override
  String get printingNotAvailableWord =>
      'Drukowanie dokumentów Word nie jest jeszcze dostępne.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Nie udało się zapisać przekonwertowanego PDF.';

  @override
  String get crop => 'Przytnij';

  @override
  String get doodle => 'Rysunek';

  @override
  String get textTool => 'Tekst';

  @override
  String get leftLabel => 'Lewo';

  @override
  String get rightLabel => 'Prawo';

  @override
  String get removePage => 'Usuń stronę';

  @override
  String addPagesCount(int count) {
    return 'Dodaj $count str.';
  }

  @override
  String get couldNotLoadImage => 'Nie udało się wczytać tego obrazu.';

  @override
  String get couldNotCropImages => 'Nie udało się przyciąć wybranych obrazów.';

  @override
  String get couldNotExportDoodle => 'Nie udało się wyeksportować rysunku.';

  @override
  String get couldNotFinishProcessingImages =>
      'Nie udało się zakończyć przetwarzania obrazów.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Nie udało się otworzyć edytora rysunku.';

  @override
  String get couldNotOpenTextEditor => 'Nie udało się otworzyć edytora tekstu.';
}
