// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Kyllä';

  @override
  String get no => 'Ei';

  @override
  String get cancel => 'Peruuta';

  @override
  String get apply => 'Käytä';

  @override
  String get save => 'Tallenna';

  @override
  String get done => 'Valmis';

  @override
  String get create => 'Luo';

  @override
  String get next => 'Seuraava';

  @override
  String get start => 'Aloita';

  @override
  String get back => 'Takaisin';

  @override
  String get close => 'Sulje';

  @override
  String get clear => 'Tyhjennä';

  @override
  String get retry => 'Yritä uudelleen';

  @override
  String get tryAgain => 'Yritä uudelleen';

  @override
  String get open => 'Avaa';

  @override
  String get share => 'Jaa';

  @override
  String get details => 'Tiedot';

  @override
  String get search => 'Hae';

  @override
  String get undo => 'Kumoa';

  @override
  String get redo => 'Tee uudelleen';

  @override
  String get delete => 'Poista';

  @override
  String get duplicate => 'Monista';

  @override
  String get edit => 'Muokkaa';

  @override
  String get copy => 'Kopioi';

  @override
  String get rotate => 'Kierrä';

  @override
  String get confirm => 'Vahvista';

  @override
  String get discard => 'Hylkää';

  @override
  String get keepEditing => 'Jatka muokkaamista';

  @override
  String get gotIt => 'Selvä';

  @override
  String get allow => 'Salli';

  @override
  String get openSettings => 'Avaa asetukset';

  @override
  String get moreOptions => 'Lisää vaihtoehtoja';

  @override
  String get exitPrompt => 'Haluatko varmasti sulkea sovelluksen?';

  @override
  String get permissionRequiredTitle => 'Käyttöoikeus tarvitaan';

  @override
  String get permissionRequiredBodyBefore =>
      'Jotta voit lukea ja muokata laitteesi asiakirjoja, salli ';

  @override
  String get permissionRequiredBodyAfter => ' pääsy kaikkiin tiedostoihisi';

  @override
  String get couldNotOpenPermissionSettings =>
      'Androidin käyttöoikeusasetuksia ei voitu avata';

  @override
  String get languageTitle => 'Kieli';

  @override
  String get searchLanguages => 'Hae kieliä';

  @override
  String get confirmLanguage => 'Vahvista kieli';

  @override
  String get applyLanguage => 'Käytä';

  @override
  String get systemDefault => 'Oletus';

  @override
  String get systemDefaultSubtitle => 'Käytä järjestelmän kieltä';

  @override
  String get currentlyApplied => 'Nykyinen';

  @override
  String get noMatchingLanguages => 'Vastaavia kieliä ei löytynyt';

  @override
  String get translationComplete => 'Täysi käännös';

  @override
  String get translationPartial =>
      'Osittainen käännös (englanninkielinen varateksti)';

  @override
  String get translationAwaiting =>
      'Englanninkielinen varateksti (käännös odottaa)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Kieltä $language ei ole vielä käännetty kokonaan. Sovelluksen käyttöliittymä käyttää englantia, kunnes käännetyt resurssit lisätään.';
  }

  @override
  String get allFiles => 'Kaikki tiedostot';

  @override
  String get directories => 'Kansiot';

  @override
  String get settings => 'Asetukset';

  @override
  String get toolsSection => 'Työkalut';

  @override
  String filesCount(String count) {
    return '$count tiedostoa';
  }

  @override
  String get accessNeeded => 'Käyttöoikeus tarvitaan';

  @override
  String get waitingForStorageAccess =>
      'Odotetaan tallennustilan käyttöoikeutta…';

  @override
  String get allowStorageAccessToCount =>
      'Salli tallennustilan käyttöoikeus tiedostojen laskemista varten';

  @override
  String get cameraPermissionRequired => 'Kameran käyttöoikeus tarvitaan';

  @override
  String get cameraPermissionMessage =>
      'Salli kameran käyttö asetuksissa asiakirjojen skannaamista varten.';

  @override
  String get cameraAccessNeeded =>
      'Asiakirjojen skannaaminen edellyttää kameran käyttöoikeutta.';

  @override
  String get couldNotOpenCamera => 'Kameraa ei voitu avata. Yritä uudelleen.';

  @override
  String get categoryAll => 'Kaikki';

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
  String get categoryBookmark => 'Kirjanmerkki';

  @override
  String get categoryRecent => 'Viimeisimmät';

  @override
  String get toolImageToPdf => 'Kuva PDF-tiedostoksi';

  @override
  String get toolScanToPdf => 'Skannaa PDF-tiedostoksi';

  @override
  String get toolCreatePdf => 'Luo PDF';

  @override
  String get toolPdfToWord => 'PDF Wordiksi';

  @override
  String get toolWordToPdf => 'Word PDF:ksi';

  @override
  String get toolPdfToImage => 'PDF kuviksi';

  @override
  String get toolPptToPdf => 'PPT PDF:ksi';

  @override
  String get toolEditText => 'Muokkaa tekstiä';

  @override
  String get toolAnnotatePdf => 'Merkitse PDF';

  @override
  String get toolAddText => 'Lisää tekstiä';

  @override
  String get toolFillSignPdf => 'Täytä ja allekirjoita PDF';

  @override
  String get toolMergePdf => 'Yhdistä PDF-tiedostot';

  @override
  String get toolSplitPdf => 'Jaa PDF';

  @override
  String get toolManagePages => 'Hallitse sivuja';

  @override
  String get toolCompressPdf => 'Pakkaa PDF';

  @override
  String get sortFiles => 'Lajittele tiedostot';

  @override
  String get sortBy => 'Lajitteluperuste';

  @override
  String get sortOrder => 'Järjestys';

  @override
  String get sortName => 'Nimi';

  @override
  String get sortDate => 'Päivämäärä';

  @override
  String get sortFileSize => 'Tiedoston koko';

  @override
  String get sortFileType => 'Tiedostotyyppi';

  @override
  String get sortAscending => 'Nouseva';

  @override
  String get sortDescending => 'Laskeva';

  @override
  String get storageAccessNeededToShowFiles =>
      'Tiedostojen näyttäminen edellyttää tallennustilan käyttöoikeutta';

  @override
  String get waitingForAccess => 'Odotetaan käyttöoikeutta…';

  @override
  String get allowStorageAccess => 'Salli tallennustilan käyttöoikeus';

  @override
  String get noRecentFiles => 'Ei viimeaikaisia tiedostoja';

  @override
  String get noBookmarkedFiles => 'Ei kirjanmerkittyjä tiedostoja';

  @override
  String noCategoryFilesFound(String category) {
    return 'Luokan $category tiedostoja ei löytynyt';
  }

  @override
  String get searchForFiles => 'Hae tiedostoja...';

  @override
  String get clearSearch => 'Tyhjennä haku';

  @override
  String get storageAccessNeededToSearch =>
      'Tiedostojen hakeminen edellyttää tallennustilan käyttöoikeutta';

  @override
  String get noFilesFound => 'Tiedostoja ei löytynyt';

  @override
  String get noMatchingFiles => 'Vastaavia tiedostoja ei löytynyt';

  @override
  String get searchFolders => 'Hae kansioita';

  @override
  String get internalStorage => 'Sisäinen tallennustila';

  @override
  String get storageAccessNeededDirectories =>
      'Kansioiden näyttäminen edellyttää tallennustilan käyttöoikeutta';

  @override
  String get noMatchingFoldersOrFiles =>
      'Vastaavia kansioita tai tiedostoja ei löytynyt';

  @override
  String get emptyDirectory => 'Ei kansioita tai asiakirjoja';

  @override
  String get generalSection => 'Yleiset';

  @override
  String get othersSection => 'Muut';

  @override
  String get appTheme => 'Sovelluksen teema';

  @override
  String get appLanguage => 'Sovelluksen kieli';

  @override
  String get rateUs => 'Arvostele sovellus';

  @override
  String get feedbackOrSuggestions => 'Palaute tai ehdotukset';

  @override
  String get moreApps => 'Lisää sovelluksia';

  @override
  String get privacyAndPolicy => 'Tietosuoja ja käytäntö';

  @override
  String get shareApp => 'Jaa sovellus';

  @override
  String get searchSettings => 'Hae asetuksista...';

  @override
  String get closeSearch => 'Sulje haku';

  @override
  String get noMatchingSettings => 'Vastaavia asetuksia ei löytynyt';

  @override
  String get themeSystemDefault => 'Järjestelmän oletus';

  @override
  String get themeLight => 'Vaalea';

  @override
  String get themeDark => 'Tumma';

  @override
  String get applyTheme => 'Käytä teemaa';

  @override
  String get unableOpenFileAccessSettings =>
      'Androidin tiedostojen käyttöoikeusasetuksia ei voitu avata.';

  @override
  String get noEmailAppAvailable => 'Laitteessa ei ole sähköpostisovellusta.';

  @override
  String get unableOpenEmailApp => 'Sähköpostisovellusta ei voitu avata.';

  @override
  String get selectAFile => 'Valitse tiedosto';

  @override
  String get searchPdfs => 'Hae PDF-tiedostoja';

  @override
  String get searchWordDocuments => 'Hae Word-asiakirjoja';

  @override
  String get searchPowerPointFiles => 'Hae PowerPoint-tiedostoja';

  @override
  String get couldNotAccessDeviceFiles =>
      'Laitteen tiedostoihin ei saatu yhteyttä.';

  @override
  String get couldNotScanEditableText =>
      'PDF-tiedoston muokattavaa tekstiä ei voitu etsiä.';

  @override
  String get noEditingTextFound =>
      'Muokattavaa tekstiä ei löytynyt. Valitse toinen tiedosto.';

  @override
  String get couldNotOpenManagePages =>
      'PDF-tiedostoa ei voitu avata sivujen hallintaa varten.';

  @override
  String get couldNotOpenAnnotate =>
      'PDF-tiedostoa ei voitu avata merkintöjä varten.';

  @override
  String get couldNotOpenFillSign =>
      'PDF-tiedostoa ei voitu avata täyttämistä ja allekirjoittamista varten.';

  @override
  String get couldNotOpenAddText =>
      'PDF-tiedostoa ei voitu avata muokkaamista varten.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF-sivut päivitettiin ja tallennettiin Lataukset-kansioon.';

  @override
  String get fileName => 'Tiedoston nimi';

  @override
  String get enterFileName => 'Anna tiedoston nimi';

  @override
  String get validPdfFilename => 'Anna kelvollinen PDF-tiedoston nimi.';

  @override
  String get clearFilename => 'Tyhjennä tiedoston nimi';

  @override
  String get pageSize => 'Sivun koko';

  @override
  String get pageColor => 'Sivun väri';

  @override
  String get orientation => 'Suunta';

  @override
  String get pageCount => 'Sivumäärä';

  @override
  String get portrait => 'Pysty';

  @override
  String get landscape => 'Vaaka';

  @override
  String get addPage => 'Lisää sivu';

  @override
  String get addText => 'Lisää tekstiä';

  @override
  String get addImage => 'Lisää kuva';

  @override
  String get annotate => 'Merkitse';

  @override
  String get fillAndSign => 'Täytä ja allekirjoita';

  @override
  String get closeEditor => 'Sulje editori';

  @override
  String get help => 'Ohje';

  @override
  String get createPdf => 'Luo PDF';

  @override
  String get addSelectedImages => 'Lisää valitut kuvat';

  @override
  String get useSignature => 'Käytä allekirjoitusta';

  @override
  String get tapToAddSymbol =>
      'Lisää symboli napauttamalla mitä tahansa kohtaa';

  @override
  String get textCopied => 'Teksti kopioitiin leikepöydälle';

  @override
  String get pdfEditedSuccessfully => 'PDF-tiedoston muokkaus onnistui';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF-tiedosto täytettiin ja allekirjoitettiin';

  @override
  String get enterText => 'Kirjoita teksti';

  @override
  String get autoFit => 'Sovita automaattisesti';

  @override
  String get bold => 'Lihavoitu';

  @override
  String get italic => 'Kursivoitu';

  @override
  String get underline => 'Alleviivattu';

  @override
  String get strikethrough => 'Yliviivattu';

  @override
  String get chooseColor => 'Valitse väri';

  @override
  String get useColor => 'Käytä väriä';

  @override
  String get customColor => 'Mukautettu väri';

  @override
  String get eraser => 'Pyyhekumi';

  @override
  String get clearAnnotationsOnPage => 'Tyhjennä tämän sivun merkinnät';

  @override
  String get smallSize => 'Pieni koko';

  @override
  String get mediumSize => 'Keskikoko';

  @override
  String get largeSize => 'Suuri koko';

  @override
  String get lowQuality => 'Heikko laatu';

  @override
  String get goodQuality => 'Hyvä laatu';

  @override
  String get bestQuality => 'Paras laatu';

  @override
  String get customRange => 'Mukautettu alue';

  @override
  String get customRangeSubtitle => 'Jaa mukautetun alueen mukaan';

  @override
  String get fixedRange => 'Kiinteä alue';

  @override
  String get fixedRangeSubtitle => 'Jaa kiinteän sivuvälin mukaan';

  @override
  String get addPdfs => 'Lisää PDF-tiedostoja';

  @override
  String removeItem(String name) {
    return 'Poista $name';
  }

  @override
  String get removeOutput => 'Poista tuloste';

  @override
  String get editFilename => 'Muokkaa tiedoston nimeä';

  @override
  String renameType(String fileType) {
    return 'Nimeä $fileType uudelleen';
  }

  @override
  String get backToDashboard => 'Takaisin hallintapaneeliin';

  @override
  String get viewLocally => 'Näytä paikallisesti';

  @override
  String get compress => 'Pakkaa';

  @override
  String get compressingPdf => 'Pakataan PDF-tiedostoa...';

  @override
  String get convertToWord => 'Muunna Word-muotoon';

  @override
  String get convertToPdf => 'Muunna PDF-muotoon';

  @override
  String get viewOptions => 'Näyttöasetukset';

  @override
  String get goToPage => 'Siirry sivulle';

  @override
  String get printAction => 'Tulosta';

  @override
  String get presentInFullscreen => 'Esitä koko näytössä';

  @override
  String get exitPresentation => 'Lopeta esitys';

  @override
  String get searchInDocument => 'Hae asiakirjasta';

  @override
  String get searchInPdf => 'Hae PDF-tiedostosta';

  @override
  String get searchInPresentation => 'Hae esityksestä';

  @override
  String get storagePath => 'Tallennuspolku';

  @override
  String get lastModified => 'Muokattu viimeksi';

  @override
  String get lastViewed => 'Katsottu viimeksi';

  @override
  String get unableToOpenFile => 'Tiedostoa ei voitu avata.';

  @override
  String get unableToShareFile => 'Tiedostoa ei voitu jakaa.';

  @override
  String get unableToUpdateBookmark => 'Kirjanmerkkiä ei voitu päivittää.';

  @override
  String get sharingNotAvailable =>
      'Jakaminen ei ole käytettävissä tällä laitteella.';

  @override
  String get printingNotAvailablePdf =>
      'PDF-tiedostojen tulostus on käytettävissä Androidissa.';

  @override
  String get sharingNotAvailablePdf =>
      'PDF-tiedostojen jakaminen on käytettävissä Androidissa.';

  @override
  String get printingNotAvailableExcel =>
      'Excel-tiedostojen tulostus ei ole vielä käytettävissä.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint-tiedostojen tulostus ei ole vielä käytettävissä.';

  @override
  String get printingNotAvailableTxt =>
      'Tekstitiedostojen tulostus ei ole vielä käytettävissä.';

  @override
  String get printingNotAvailableWord =>
      'Word-asiakirjojen tulostus ei ole vielä käytettävissä.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Muunnettua PDF-tiedostoa ei voitu tallentaa.';

  @override
  String get crop => 'Rajaa';

  @override
  String get doodle => 'Piirrä';

  @override
  String get textTool => 'Teksti';

  @override
  String get leftLabel => 'Vasen';

  @override
  String get rightLabel => 'Oikea';

  @override
  String get removePage => 'Poista sivu';

  @override
  String addPagesCount(int count) {
    return 'Lisää $count sivua';
  }

  @override
  String get couldNotLoadImage => 'Kuvaa ei voitu ladata.';

  @override
  String get couldNotCropImages => 'Valittuja kuvia ei voitu rajata.';

  @override
  String get couldNotExportDoodle => 'Piirrosta ei voitu viedä.';

  @override
  String get couldNotFinishProcessingImages =>
      'Kuvien käsittelyä ei voitu viimeistellä.';

  @override
  String get couldNotOpenDoodleEditor => 'Piirtoeditoria ei voitu avata.';

  @override
  String get couldNotOpenTextEditor => 'Tekstieditoria ei voitu avata.';
}
