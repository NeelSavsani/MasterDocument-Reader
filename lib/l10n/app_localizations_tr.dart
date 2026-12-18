// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'Tamam';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get cancel => 'İptal';

  @override
  String get apply => 'Uygula';

  @override
  String get save => 'Kaydet';

  @override
  String get done => 'Bitti';

  @override
  String get create => 'Oluştur';

  @override
  String get next => 'İleri';

  @override
  String get start => 'Başla';

  @override
  String get back => 'Geri';

  @override
  String get close => 'Kapat';

  @override
  String get clear => 'Temizle';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get open => 'Aç';

  @override
  String get share => 'Paylaş';

  @override
  String get details => 'Ayrıntılar';

  @override
  String get search => 'Ara';

  @override
  String get undo => 'Geri al';

  @override
  String get redo => 'Yinele';

  @override
  String get delete => 'Sil';

  @override
  String get duplicate => 'Çoğalt';

  @override
  String get edit => 'Düzenle';

  @override
  String get copy => 'Kopyala';

  @override
  String get rotate => 'Döndür';

  @override
  String get confirm => 'Onayla';

  @override
  String get discard => 'Vazgeç';

  @override
  String get keepEditing => 'Düzenlemeye devam et';

  @override
  String get gotIt => 'Anladım';

  @override
  String get allow => 'İzin ver';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get moreOptions => 'Diğer seçenekler';

  @override
  String get exitPrompt => 'Çıkmak istediğinize emin misiniz?';

  @override
  String get permissionRequiredTitle => 'İzin Gerekli';

  @override
  String get permissionRequiredBodyBefore =>
      'Cihazınızdaki belgeleri okumak ve düzenlemek için lütfen ';

  @override
  String get permissionRequiredBodyAfter =>
      ' uygulamasının tüm dosyalarınıza erişmesine izin verin';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android izin ayarları açılamadı';

  @override
  String get languageTitle => 'Dil';

  @override
  String get searchLanguages => 'Dil ara';

  @override
  String get confirmLanguage => 'Dili onayla';

  @override
  String get applyLanguage => 'Uygula';

  @override
  String get systemDefault => 'Varsayılan';

  @override
  String get systemDefaultSubtitle => 'Sistem dilini kullan';

  @override
  String get currentlyApplied => 'Mevcut';

  @override
  String get noMatchingLanguages => 'Eşleşen dil bulunamadı';

  @override
  String get translationComplete => 'Tam çeviri';

  @override
  String get translationPartial => 'Kısmi çeviri (İngilizce yedek)';

  @override
  String get translationAwaiting => 'İngilizce yedek (çeviri bekleniyor)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language için tam çeviri henüz mevcut değil. Çeviriler eklenene kadar arayüz İngilizce görünecektir.';
  }

  @override
  String get allFiles => 'Tüm Dosyalar';

  @override
  String get directories => 'Klasörler';

  @override
  String get settings => 'Ayarlar';

  @override
  String get toolsSection => 'Araçlar';

  @override
  String filesCount(String count) {
    return '$count dosya';
  }

  @override
  String get accessNeeded => 'Erişim gerekli';

  @override
  String get waitingForStorageAccess => 'Depolama erişimi bekleniyor…';

  @override
  String get allowStorageAccessToCount =>
      'Dosyaları saymak için depolama erişimine izin verin';

  @override
  String get cameraPermissionRequired => 'Kamera izni gerekli';

  @override
  String get cameraPermissionMessage =>
      'Belgeleri taramak için Ayarlar\'dan kamera erişimine izin verin.';

  @override
  String get cameraAccessNeeded =>
      'Belgeleri taramak için kamera erişimi gereklidir.';

  @override
  String get couldNotOpenCamera => 'Kamera açılamadı. Tekrar deneyin.';

  @override
  String get categoryAll => 'Tümü';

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
  String get categoryBookmark => 'Yer İmleri';

  @override
  String get categoryRecent => 'Son';

  @override
  String get toolImageToPdf => 'Resimden PDF\'e';

  @override
  String get toolScanToPdf => 'PDF\'e Tara';

  @override
  String get toolCreatePdf => 'PDF Oluştur';

  @override
  String get toolPdfToWord => 'PDF\'ten Word\'e';

  @override
  String get toolWordToPdf => 'Word\'den PDF\'e';

  @override
  String get toolPdfToImage => 'PDF\'ten Resme';

  @override
  String get toolPptToPdf => 'PPT\'den PDF\'e';

  @override
  String get toolEditText => 'Metni Düzenle';

  @override
  String get toolAnnotatePdf => 'PDF\'e Not Ekle';

  @override
  String get toolAddText => 'Metin Ekle';

  @override
  String get toolFillSignPdf => 'PDF Doldur & İmzala';

  @override
  String get toolMergePdf => 'PDF Birleştir';

  @override
  String get toolSplitPdf => 'PDF Böl';

  @override
  String get toolManagePages => 'Sayfaları Yönet';

  @override
  String get toolCompressPdf => 'PDF Sıkıştır';

  @override
  String get sortFiles => 'Dosyaları sırala';

  @override
  String get sortBy => 'Sırala';

  @override
  String get sortOrder => 'Sıra';

  @override
  String get sortName => 'Ad';

  @override
  String get sortDate => 'Tarih';

  @override
  String get sortFileSize => 'Dosya Boyutu';

  @override
  String get sortFileType => 'Dosya Türü';

  @override
  String get sortAscending => 'Artan';

  @override
  String get sortDescending => 'Azalan';

  @override
  String get storageAccessNeededToShowFiles =>
      'Dosyaları göstermek için depolama erişimi gerekli';

  @override
  String get waitingForAccess => 'Erişim bekleniyor…';

  @override
  String get allowStorageAccess => 'Depolama erişimine izin ver';

  @override
  String get noRecentFiles => 'Son dosya yok';

  @override
  String get noBookmarkedFiles => 'Yer imli dosya yok';

  @override
  String noCategoryFilesFound(String category) {
    return '$category dosyası bulunamadı';
  }

  @override
  String get searchForFiles => 'Dosya ara...';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get storageAccessNeededToSearch =>
      'Dosya aramak için depolama erişimi gerekli';

  @override
  String get noFilesFound => 'Dosya bulunamadı';

  @override
  String get noMatchingFiles => 'Eşleşen dosya yok';

  @override
  String get searchFolders => 'Klasör ara';

  @override
  String get internalStorage => 'Dahili Depolama';

  @override
  String get storageAccessNeededDirectories =>
      'Klasörleri göstermek için depolama erişimi gerekli';

  @override
  String get noMatchingFoldersOrFiles => 'Eşleşen klasör veya dosya yok';

  @override
  String get emptyDirectory => 'Burada klasör veya belge yok';

  @override
  String get generalSection => 'Genel';

  @override
  String get othersSection => 'Diğerleri';

  @override
  String get appTheme => 'Uygulama Teması';

  @override
  String get appLanguage => 'Uygulama Dili';

  @override
  String get rateUs => 'Bizi Oyla';

  @override
  String get feedbackOrSuggestions => 'Geri Bildirim veya Öneriler';

  @override
  String get moreApps => 'Diğer Uygulamalar';

  @override
  String get privacyAndPolicy => 'Gizlilik ve Politika';

  @override
  String get shareApp => 'Uygulamayı Paylaş';

  @override
  String get searchSettings => 'Ayarlarda ara...';

  @override
  String get closeSearch => 'Aramayı kapat';

  @override
  String get noMatchingSettings => 'Eşleşen ayar bulunamadı';

  @override
  String get themeSystemDefault => 'Sistem Varsayılanı';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get applyTheme => 'Temayı uygula';

  @override
  String get unableOpenFileAccessSettings =>
      'Android dosya erişim ayarları açılamıyor.';

  @override
  String get noEmailAppAvailable =>
      'Bu cihazda kullanılabilir e-posta uygulaması yok.';

  @override
  String get unableOpenEmailApp => 'E-posta uygulaması açılamadı.';

  @override
  String get selectAFile => 'Bir dosya seç';

  @override
  String get searchPdfs => 'PDF Ara';

  @override
  String get searchWordDocuments => 'Word belgelerinde ara';

  @override
  String get searchPowerPointFiles => 'PowerPoint dosyalarında ara';

  @override
  String get couldNotAccessDeviceFiles => 'Cihaz dosyalarına erişilemedi.';

  @override
  String get couldNotScanEditableText =>
      'Bu PDF düzenlenebilir metin için taranamadı.';

  @override
  String get noEditingTextFound =>
      'Düzenlenebilir metin bulunamadı. Lütfen başka bir dosya seçin';

  @override
  String get couldNotOpenManagePages => 'Sayfa yönetimi için bu PDF açılamadı.';

  @override
  String get couldNotOpenAnnotate => 'Not eklemek için bu PDF açılamadı.';

  @override
  String get couldNotOpenFillSign =>
      'Doldurma ve imzalama için bu PDF açılamadı.';

  @override
  String get couldNotOpenAddText => 'Düzenleme için bu PDF açılamadı.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF sayfaları güncellendi ve İndirilenler\'e kaydedildi.';

  @override
  String get fileName => 'Dosya Adı';

  @override
  String get enterFileName => 'Dosya adı girin';

  @override
  String get validPdfFilename => 'Geçerli bir PDF dosya adı girin.';

  @override
  String get clearFilename => 'Dosya adını temizle';

  @override
  String get pageSize => 'Sayfa boyutu';

  @override
  String get pageColor => 'Sayfa Rengi';

  @override
  String get orientation => 'Yön';

  @override
  String get pageCount => 'Sayfa Sayısı';

  @override
  String get portrait => 'Dikey';

  @override
  String get landscape => 'Yatay';

  @override
  String get addPage => 'Sayfa Ekle';

  @override
  String get addText => 'Metin Ekle';

  @override
  String get addImage => 'Resim Ekle';

  @override
  String get annotate => 'Not Ekle';

  @override
  String get fillAndSign => 'Doldur & İmzala';

  @override
  String get closeEditor => 'Düzenleyiciyi kapat';

  @override
  String get help => 'Yardım';

  @override
  String get createPdf => 'PDF Oluştur';

  @override
  String get addSelectedImages => 'Seçili resimleri ekle';

  @override
  String get useSignature => 'İmzayı kullan';

  @override
  String get tapToAddSymbol => 'Sembol eklemek için herhangi bir yere dokunun';

  @override
  String get textCopied => 'Metin panoya kopyalandı';

  @override
  String get pdfEditedSuccessfully => 'PDF başarıyla düzenlendi';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF başarıyla dolduruldu ve imzalandı';

  @override
  String get enterText => 'Metin girin';

  @override
  String get autoFit => 'Otomatik sığdır';

  @override
  String get bold => 'Kalın';

  @override
  String get italic => 'İtalik';

  @override
  String get underline => 'Altı çizili';

  @override
  String get strikethrough => 'Üstü çizili';

  @override
  String get chooseColor => 'Renk seç';

  @override
  String get useColor => 'Rengi kullan';

  @override
  String get customColor => 'Özel renk';

  @override
  String get eraser => 'Silgi';

  @override
  String get clearAnnotationsOnPage => 'Bu sayfadaki tüm notları temizle';

  @override
  String get smallSize => 'Küçük boyut';

  @override
  String get mediumSize => 'Orta boyut';

  @override
  String get largeSize => 'Büyük boyut';

  @override
  String get lowQuality => 'Düşük kalite';

  @override
  String get goodQuality => 'İyi kalite';

  @override
  String get bestQuality => 'En iyi kalite';

  @override
  String get customRange => 'Özel aralık';

  @override
  String get customRangeSubtitle => 'Özel sayfa aralığına göre böl';

  @override
  String get fixedRange => 'Sabit aralık';

  @override
  String get fixedRangeSubtitle => 'Sabit sayfa aralığına göre böl';

  @override
  String get addPdfs => 'PDF Ekle';

  @override
  String removeItem(String name) {
    return '$name kaldır';
  }

  @override
  String get removeOutput => 'Çıktıyı kaldır';

  @override
  String get editFilename => 'Dosya adını düzenle';

  @override
  String renameType(String fileType) {
    return '$fileType yeniden adlandır';
  }

  @override
  String get backToDashboard => 'Ana sayfaya dön';

  @override
  String get viewLocally => 'Yerel olarak görüntüle';

  @override
  String get compress => 'Sıkıştır';

  @override
  String get compressingPdf => 'PDF sıkıştırılıyor...';

  @override
  String get convertToWord => 'Word\'e dönüştür';

  @override
  String get convertToPdf => 'PDF\'e dönüştür';

  @override
  String get viewOptions => 'Görünüm Seçenekleri';

  @override
  String get goToPage => 'Sayfaya Git';

  @override
  String get printAction => 'Yazdır';

  @override
  String get presentInFullscreen => 'Tam ekranda sun';

  @override
  String get exitPresentation => 'Sunumdan çık';

  @override
  String get searchInDocument => 'Belgede ara';

  @override
  String get searchInPdf => 'PDF\'te ara';

  @override
  String get searchInPresentation => 'Sunumda ara';

  @override
  String get storagePath => 'Depolama yolu';

  @override
  String get lastModified => 'Son Değişiklik';

  @override
  String get lastViewed => 'Son Görüntüleme';

  @override
  String get unableToOpenFile => 'Bu dosya açılamıyor.';

  @override
  String get unableToShareFile => 'Bu dosya paylaşılamıyor.';

  @override
  String get unableToUpdateBookmark => 'Yer imi güncellenemedi.';

  @override
  String get sharingNotAvailable => 'Bu cihazda paylaşım kullanılamıyor.';

  @override
  String get printingNotAvailablePdf =>
      'PDF yazdırma Android\'de kullanılabilir.';

  @override
  String get sharingNotAvailablePdf =>
      'PDF paylaşımı Android\'de kullanılabilir.';

  @override
  String get printingNotAvailableExcel =>
      'Excel dosyalarını yazdırma henüz kullanılamıyor.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint dosyalarını yazdırma henüz kullanılamıyor.';

  @override
  String get printingNotAvailableTxt =>
      'Metin dosyalarını yazdırma henüz kullanılamıyor.';

  @override
  String get printingNotAvailableWord =>
      'Word belgelerini yazdırma henüz kullanılamıyor.';

  @override
  String get couldNotSaveConvertedPdf => 'Dönüştürülen PDF kaydedilemedi.';

  @override
  String get crop => 'Kırp';

  @override
  String get doodle => 'Çizim';

  @override
  String get textTool => 'Metin';

  @override
  String get leftLabel => 'Sol';

  @override
  String get rightLabel => 'Sağ';

  @override
  String get removePage => 'Sayfayı kaldır';

  @override
  String addPagesCount(int count) {
    return '$count sayfa ekle';
  }

  @override
  String get couldNotLoadImage => 'Bu resim yüklenemedi.';

  @override
  String get couldNotCropImages => 'Seçilen resimler kırpılamadı.';

  @override
  String get couldNotExportDoodle => 'Çizim dışa aktarılamadı.';

  @override
  String get couldNotFinishProcessingImages => 'Resim işleme tamamlanamadı.';

  @override
  String get couldNotOpenDoodleEditor => 'Çizim düzenleyici açılamadı.';

  @override
  String get couldNotOpenTextEditor => 'Metin düzenleyici açılamadı.';
}
