// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get yes => 'ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get apply => 'لاگو کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get done => 'مکمل';

  @override
  String get create => 'بنائیں';

  @override
  String get next => 'آگے';

  @override
  String get start => 'شروع کریں';

  @override
  String get back => 'واپس';

  @override
  String get close => 'بند کریں';

  @override
  String get clear => 'صاف کریں';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get tryAgain => 'پھر کوشش کریں';

  @override
  String get open => 'کھولیں';

  @override
  String get share => 'شیئر کریں';

  @override
  String get details => 'تفصیلات';

  @override
  String get search => 'تلاش کریں';

  @override
  String get undo => 'واپس کریں';

  @override
  String get redo => 'دوبارہ کریں';

  @override
  String get delete => 'حذف کریں';

  @override
  String get duplicate => 'نقل بنائیں';

  @override
  String get edit => 'ترمیم کریں';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get rotate => 'گھمائیں';

  @override
  String get confirm => 'تصدیق کریں';

  @override
  String get discard => 'ترک کریں';

  @override
  String get keepEditing => 'ترمیم جاری رکھیں';

  @override
  String get gotIt => 'سمجھ گیا';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get openSettings => 'ترتیبات کھولیں';

  @override
  String get moreOptions => 'مزید اختیارات';

  @override
  String get exitPrompt => 'کیا آپ واقعی باہر نکلنا چاہتے ہیں؟';

  @override
  String get permissionRequiredTitle => 'اجازت درکار ہے';

  @override
  String get permissionRequiredBodyBefore =>
      'اپنے آلے پر دستاویزات پڑھنے اور ترمیم کرنے کے لیے، براہ کرم ';

  @override
  String get permissionRequiredBodyAfter =>
      ' کو اپنی تمام فائلوں تک رسائی کی اجازت دیں';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android اجازت کی ترتیبات نہیں کھل سکیں';

  @override
  String get languageTitle => 'زبان';

  @override
  String get searchLanguages => 'زبانیں تلاش کریں';

  @override
  String get confirmLanguage => 'زبان کی تصدیق کریں';

  @override
  String get applyLanguage => 'لاگو کریں';

  @override
  String get systemDefault => 'ڈیفالٹ';

  @override
  String get systemDefaultSubtitle => 'سسٹم کی زبان استعمال کریں';

  @override
  String get currentlyApplied => 'موجودہ';

  @override
  String get noMatchingLanguages => 'کوئی مماثل زبان نہیں ملی';

  @override
  String get translationComplete => 'مکمل ترجمہ';

  @override
  String get translationPartial => 'جزوی ترجمہ (انگریزی متبادل)';

  @override
  String get translationAwaiting => 'انگریزی متبادل (ترجمہ زیر التواء)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language کے لیے مکمل ترجمہ ابھی دستیاب نہیں ہے۔ ترجمہ شامل ہونے تک ایپ انگریزی میں رہے گی۔';
  }

  @override
  String get allFiles => 'تمام فائلیں';

  @override
  String get directories => 'فولڈرز';

  @override
  String get settings => 'ترتیبات';

  @override
  String get converterSection => 'کنورٹر';

  @override
  String get toolsSection => 'ٹولز';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString فائلیں',
      one: '$countString فائل',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'رسائی درکار';

  @override
  String get waitingForStorageAccess => 'اسٹوریج رسائی کا انتظار…';

  @override
  String get allowStorageAccessToCount =>
      'فائلیں گننے کے لیے اسٹوریج تک رسائی دیں';

  @override
  String get cameraPermissionRequired => 'کیمرہ کی اجازت درکار ہے';

  @override
  String get cameraPermissionMessage =>
      'دستاویزات اسکین کرنے کے لیے ترتیبات میں کیمرہ کی اجازت دیں۔';

  @override
  String get cameraAccessNeeded =>
      'دستاویزات اسکین کرنے کے لیے کیمرہ تک رسائی درکار ہے۔';

  @override
  String get couldNotOpenCamera => 'کیمرہ نہیں کھل سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get categoryAll => 'تمام';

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
  String get categoryBookmark => 'بک مارک';

  @override
  String get categoryRecent => 'حالیہ';

  @override
  String get toolImageToPdf => 'تصویر سے PDF';

  @override
  String get toolScanToPdf => 'اسکین سے PDF';

  @override
  String get toolCreatePdf => 'PDF بنائیں';

  @override
  String get toolPdfToWord => 'PDF سے Word';

  @override
  String get toolWordToPdf => 'Word سے PDF';

  @override
  String get toolPdfToImage => 'PDF سے تصویر';

  @override
  String get toolPptToPdf => 'PPT سے PDF';

  @override
  String get toolEditText => 'متن ترمیم کریں';

  @override
  String get toolAnnotatePdf => 'PDF تشریح';

  @override
  String get toolAddText => 'متن شامل کریں';

  @override
  String get toolFillSignPdf => 'PDF پُر کریں اور دستخط';

  @override
  String get toolMergePdf => 'PDF ضم کریں';

  @override
  String get toolSplitPdf => 'PDF تقسیم کریں';

  @override
  String get toolManagePages => 'صفحات منظم کریں';

  @override
  String get toolCompressPdf => 'PDF کمپریس کریں';

  @override
  String get toolRecycleBin => 'ری سائیکل بن';

  @override
  String get sortFiles => 'فائلیں ترتیب دیں';

  @override
  String get sortBy => 'ترتیب بلحاظ';

  @override
  String get sortOrder => 'ترتیب';

  @override
  String get sortName => 'نام';

  @override
  String get sortDate => 'تاریخ';

  @override
  String get sortFileSize => 'فائل کا سائز';

  @override
  String get sortFileType => 'فائل کی قسم';

  @override
  String get sortAscending => 'چڑھتی ترتیب';

  @override
  String get sortDescending => 'اترتی ترتیب';

  @override
  String get storageAccessNeededToShowFiles =>
      'فائلیں دکھانے کے لیے اسٹوریج تک رسائی درکار ہے';

  @override
  String get waitingForAccess => 'رسائی کا انتظار…';

  @override
  String get allowStorageAccess => 'اسٹوریج رسائی کی اجازت دیں';

  @override
  String get noRecentFiles => 'کوئی حالیہ فائلیں نہیں ہیں';

  @override
  String get noBookmarkedFiles => 'کوئی بک مارک فائلیں نہیں ہیں';

  @override
  String noCategoryFilesFound(String category) {
    return 'کوئی $category فائل نہیں ملی';
  }

  @override
  String get searchForFiles => 'فائلیں تلاش کریں...';

  @override
  String get clearSearch => 'تلاش صاف کریں';

  @override
  String get storageAccessNeededToSearch =>
      'فائلیں تلاش کرنے کے لیے اسٹوریج تک رسائی درکار ہے';

  @override
  String get noFilesFound => 'کوئی فائل نہیں ملی';

  @override
  String get noMatchingFiles => 'کوئی مماثل فائل نہیں ملی';

  @override
  String get searchFolders => 'فولڈرز تلاش کریں';

  @override
  String get internalStorage => 'اندرونی اسٹوریج';

  @override
  String get storageAccessNeededDirectories =>
      'فولڈرز دکھانے کے لیے اسٹوریج تک رسائی درکار ہے';

  @override
  String get noMatchingFoldersOrFiles => 'کوئی مماثل فولڈر یا فائل نہیں ملی';

  @override
  String get emptyDirectory => 'یہاں کوئی فولڈر یا دستاویز نہیں ہے';

  @override
  String get generalSection => 'عمومی';

  @override
  String get othersSection => 'دیگر';

  @override
  String get appTheme => 'ایپ تھیم';

  @override
  String get appLanguage => 'ایپ کی زبان';

  @override
  String get rateUs => 'ہمیں ریٹ کریں';

  @override
  String get feedbackOrSuggestions => 'رائے یا تجاویز';

  @override
  String get moreApps => 'مزید ایپس';

  @override
  String get privacyAndPolicy => 'پرائیویسی پالیسی';

  @override
  String get shareApp => 'ایپ شیئر کریں';

  @override
  String get searchSettings => 'ترتیبات تلاش کریں...';

  @override
  String get closeSearch => 'تلاش بند کریں';

  @override
  String get noMatchingSettings => 'کوئی مماثل ترتیب نہیں ملی';

  @override
  String get themeSystemDefault => 'سسٹم ڈیفالٹ';

  @override
  String get themeLight => 'لائٹ';

  @override
  String get themeDark => 'ڈارک';

  @override
  String get applyTheme => 'تھیم لاگو کریں';

  @override
  String get unableOpenFileAccessSettings =>
      'Android فائل رسائی کی ترتیبات نہیں کھل سکیں۔';

  @override
  String get noEmailAppAvailable => 'اس آلے پر کوئی ای میل ایپ دستیاب نہیں ہے۔';

  @override
  String get unableOpenEmailApp => 'ای میل ایپ نہیں کھل سکی۔';

  @override
  String get selectAFile => 'ایک فائل منتخب کریں';

  @override
  String get searchPdfs => 'PDF تلاش کریں';

  @override
  String get searchWordDocuments => 'Word دستاویزات تلاش کریں';

  @override
  String get searchPowerPointFiles => 'PowerPoint فائلیں تلاش کریں';

  @override
  String get couldNotAccessDeviceFiles =>
      'آلے کی فائلوں تک رسائی ممکن نہیں ہو سکی۔';

  @override
  String get couldNotScanEditableText =>
      'قابلِ ترمیم متن کے لیے اس PDF کو اسکین نہیں کیا جا سکا۔';

  @override
  String get noEditingTextFound =>
      'قابلِ ترمیم کوئی متن نہیں ملا۔ براہ کرم دوسری فائل منتخب کریں';

  @override
  String get couldNotOpenManagePages =>
      'صفحات کے انتظام کے لیے یہ PDF نہیں کھل سکی۔';

  @override
  String get couldNotOpenAnnotate => 'تشریح کے لیے یہ PDF نہیں کھل سکی۔';

  @override
  String get couldNotOpenFillSign =>
      'پُر کرنے اور دستخط کے لیے یہ PDF نہیں کھل سکی۔';

  @override
  String get couldNotOpenAddText => 'ترمیم کے لیے یہ PDF نہیں کھل سکی۔';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF صفحات اپ ڈیٹ ہو گئے اور Downloads میں محفوظ ہو گئے۔';

  @override
  String get fileName => 'فائل کا نام';

  @override
  String get enterFileName => 'فائل کا نام درج کریں';

  @override
  String get validPdfFilename => 'درست PDF فائل کا نام درج کریں۔';

  @override
  String get clearFilename => 'فائل کا نام صاف کریں';

  @override
  String get pageSize => 'صفحے کا سائز';

  @override
  String get pageColor => 'صفحے کا رنگ';

  @override
  String get orientation => 'سمت';

  @override
  String get pageCount => 'صفحات کی تعداد';

  @override
  String get portrait => 'عمودی';

  @override
  String get landscape => 'افقی';

  @override
  String get addPage => 'صفحہ شامل کریں';

  @override
  String get addText => 'متن شامل کریں';

  @override
  String get addImage => 'تصویر شامل کریں';

  @override
  String get annotate => 'تشریح';

  @override
  String get fillAndSign => 'پُر کریں اور دستخط';

  @override
  String get closeEditor => 'ایڈیٹر بند کریں';

  @override
  String get help => 'مدد';

  @override
  String get createPdf => 'PDF بنائیں';

  @override
  String get addSelectedImages => 'منتخب تصاویر شامل کریں';

  @override
  String get useSignature => 'دستخط استعمال کریں';

  @override
  String get tapToAddSymbol => 'علامت شامل کرنے کے لیے کہیں بھی ٹیپ کریں';

  @override
  String get textCopied => 'متن کلپ بورڈ میں کاپی ہو گیا';

  @override
  String get pdfEditedSuccessfully => 'PDF کامیابی سے ترمیم ہو گئی';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF کامیابی سے پُر اور دستخط ہو گئی';

  @override
  String get enterText => 'متن درج کریں';

  @override
  String get autoFit => 'آٹو فٹ';

  @override
  String get bold => 'بولڈ';

  @override
  String get italic => 'اٹالک';

  @override
  String get underline => 'انڈرلائن';

  @override
  String get strikethrough => 'اسٹرائیک تھرو';

  @override
  String get chooseColor => 'رنگ منتخب کریں';

  @override
  String get useColor => 'رنگ استعمال کریں';

  @override
  String get customColor => 'کسٹم رنگ';

  @override
  String get eraser => 'ایریزر';

  @override
  String get clearAnnotationsOnPage => 'اس صفحے کی تمام تشریحات صاف کریں';

  @override
  String get smallSize => 'چھوٹا سائز';

  @override
  String get mediumSize => 'درمیانہ سائز';

  @override
  String get largeSize => 'بڑا سائز';

  @override
  String get lowQuality => 'کم معیار';

  @override
  String get goodQuality => 'اچھا معیار';

  @override
  String get bestQuality => 'بہترین معیار';

  @override
  String get customRange => 'کسٹم رینج';

  @override
  String get customRangeSubtitle => 'کسٹم رینج کے مطابق تقسیم کریں';

  @override
  String get fixedRange => 'مقررہ رینج';

  @override
  String get fixedRangeSubtitle => 'مقررہ صفحات کے وقفے سے تقسیم کریں';

  @override
  String get addPdfs => 'PDF شامل کریں';

  @override
  String removeItem(String name) {
    return '$name ہٹائیں';
  }

  @override
  String get removeOutput => 'آؤٹ پٹ ہٹائیں';

  @override
  String get editFilename => 'فائل کا نام ترمیم کریں';

  @override
  String renameType(String fileType) {
    return '$fileType کا نام تبدیل کریں';
  }

  @override
  String get backToDashboard => 'ڈیش بورڈ پر واپس جائیں';

  @override
  String get viewLocally => 'مقامی طور پر دیکھیں';

  @override
  String get compress => 'کمپریس کریں';

  @override
  String get compressingPdf => 'PDF کمپریس ہو رہی ہے...';

  @override
  String get convertToWord => 'Word میں تبدیل کریں';

  @override
  String get convertToPdf => 'PDF میں تبدیل کریں';

  @override
  String get viewOptions => 'دیکھنے کے اختیارات';

  @override
  String get goToPage => 'صفحے پر جائیں';

  @override
  String get printAction => 'پرنٹ کریں';

  @override
  String get presentInFullscreen => 'فل اسکرین پر پیش کریں';

  @override
  String get exitPresentation => 'پریزنٹیشن بند کریں';

  @override
  String get searchInDocument => 'دستاویز میں تلاش کریں';

  @override
  String get searchInPdf => 'PDF میں تلاش کریں';

  @override
  String get searchInPresentation => 'پریزنٹیشن میں تلاش کریں';

  @override
  String get storagePath => 'اسٹوریج کا راستہ';

  @override
  String get lastModified => 'آخری ترمیم';

  @override
  String get lastViewed => 'آخری بار دیکھا گیا';

  @override
  String get unableToOpenFile => 'یہ فائل نہیں کھل سکی۔';

  @override
  String get unableToShareFile => 'یہ فائل شیئر نہیں ہو سکی۔';

  @override
  String get unableToUpdateBookmark => 'بک مارک اپ ڈیٹ نہیں ہو سکا۔';

  @override
  String get sharingNotAvailable => 'اس آلے پر شیئرنگ دستیاب نہیں ہے۔';

  @override
  String get printingNotAvailablePdf => 'PDF پرنٹنگ Android پر دستیاب ہے۔';

  @override
  String get sharingNotAvailablePdf => 'PDF شیئرنگ Android پر دستیاب ہے۔';

  @override
  String get printingNotAvailableExcel =>
      'Excel فائلوں کی پرنٹنگ ابھی دستیاب نہیں ہے۔';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint فائلوں کی پرنٹنگ ابھی دستیاب نہیں ہے۔';

  @override
  String get printingNotAvailableTxt =>
      'ٹیکسٹ فائلوں کی پرنٹنگ ابھی دستیاب نہیں ہے۔';

  @override
  String get printingNotAvailableWord =>
      'Word دستاویزات کی پرنٹنگ ابھی دستیاب نہیں ہے۔';

  @override
  String get couldNotSaveConvertedPdf => 'تبدیل شدہ PDF محفوظ نہیں ہو سکی۔';

  @override
  String get crop => 'کراپ کریں';

  @override
  String get doodle => 'ڈوڈل';

  @override
  String get textTool => 'متن';

  @override
  String get leftLabel => 'بائیں';

  @override
  String get rightLabel => 'دائیں';

  @override
  String get removePage => 'صفحہ ہٹائیں';

  @override
  String addPagesCount(int count) {
    return '$count صفحہ شامل کریں';
  }

  @override
  String get couldNotLoadImage => 'یہ تصویر لوڈ نہیں ہو سکی۔';

  @override
  String get couldNotCropImages => 'منتخب تصاویر کراپ نہیں ہو سکیں۔';

  @override
  String get couldNotExportDoodle => 'ڈوڈل برآمد نہیں ہو سکا۔';

  @override
  String get couldNotFinishProcessingImages =>
      'تصاویر کی پروسیسنگ مکمل نہیں ہو سکی۔';

  @override
  String get couldNotOpenDoodleEditor => 'ڈوڈل ایڈیٹر نہیں کھل سکا۔';

  @override
  String get couldNotOpenTextEditor => 'ٹیکسٹ ایڈیٹر نہیں کھل سکا۔';

  @override
  String get brushSize => 'برش کا سائز';

  @override
  String get createSignature => 'دستخط بنائیں';

  @override
  String get discardChangesTitle => 'تبدیلیاں مسترد کریں؟';

  @override
  String get unsavedEditsMessage =>
      'آپ کی دستاویز کی تبدیلیاں محفوظ نہیں ہوئیں۔';

  @override
  String get splitMethod => 'تقسیم کا طریقہ';

  @override
  String get intervalSettings => 'وقفے کی ترتیبات';

  @override
  String get convertedSuccessfully => 'کامیابی سے تبدیل ہوگیا';

  @override
  String get continueAction => 'جاری رکھیں';

  @override
  String get selectPages => 'صفحات منتخب کریں';

  @override
  String get applyToAll => 'سب پر لاگو کریں';

  @override
  String get tapToEnter => 'درج کرنے کے لیے ٹیپ کریں';

  @override
  String get opacity => 'دھندلاپن';

  @override
  String get fontSize => 'فونٹ کا سائز';

  @override
  String get selectedImagesLabel => 'منتخب کردہ تصاویر:';

  @override
  String get brushTool => 'برش';

  @override
  String get lineTool => 'لکیر';

  @override
  String get arrowTool => 'تیر';

  @override
  String get rectangleTool => 'مستطیل';

  @override
  String get roundedRectangleTool => 'گول کونوں والا مستطیل';

  @override
  String get circleTool => 'دائرہ';

  @override
  String get starTool => 'ستارہ';

  @override
  String get triangleTool => 'مثلث';

  @override
  String get sizeLabel => 'سائز';

  @override
  String get pdfNameAlreadyExists =>
      'اس نام کی PDF پہلے سے موجود ہے۔ دوسرا نام منتخب کریں۔';

  @override
  String get longPressToSort => 'دستی ترتیب کے لیے دیر تک دبائیں';

  @override
  String get keepOnePage => 'PDF محفوظ کرنے کے لیے کم از کم ایک صفحہ رکھیں۔';

  @override
  String get addOneImage => 'PDF بنانے کے لیے کم از کم ایک تصویر شامل کریں۔';

  @override
  String get chooseAlbum => 'البم منتخب کریں';

  @override
  String get editorTips => 'ایڈیٹر کی تجاویز';

  @override
  String get editorTipsDescription =>
      'متن، تصاویر، آزادانہ تشریحات یا دستخط شامل کرنے کے لیے ٹول بار استعمال کریں۔ کسی شے کو منتخب کرنے کے لیے اسے ٹیپ کریں، منتقل کرنے کے لیے کھینچیں، اور سائز بدلنے کے لیے کونے کا ہینڈل استعمال کریں۔ واپس اور دوبارہ کے اختیارات اوپر ہیں۔ PDF بنانے کے لیے تصدیق کریں۔';

  @override
  String pageOfTotal(int current, int total) {
    return 'صفحہ $current از $total';
  }

  @override
  String get tapToEdit => 'ترمیم کرنے کے لیے ٹیپ کریں';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصاویر بنائی گئیں',
      one: '1 تصویر بنائی گئی',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'متن اور پیراگراف اس آلے پر تبدیل کیے گئے۔ تصاویر اور پیچیدہ لے آؤٹ مختلف ہو سکتے ہیں۔';

  @override
  String renameFileType(String fileType) {
    return '$fileType کا نام تبدیل کریں';
  }

  @override
  String savedBytes(String size) {
    return '$size محفوظ ہوئے';
  }

  @override
  String get noSpaceSaved => 'کوئی جگہ محفوظ نہیں ہوئی';

  @override
  String reductionPercent(String percent) {
    return '$percent% کمی';
  }

  @override
  String get outputLargerThanOriginal => 'نتیجہ اصل سے بڑا ہے';

  @override
  String get outputUnchanged => 'نتیجے کا سائز تبدیل نہیں ہوا';

  @override
  String get originalPdfLabel => 'اصل PDF';

  @override
  String get originalSizeLabel => 'اصل سائز';

  @override
  String get compressedSizeLabel => 'کمپریسڈ سائز';

  @override
  String get spaceSavedLabel => 'محفوظ جگہ';

  @override
  String get reductionLabel => 'کمی';

  @override
  String get convertedImagePreview => 'تبدیل شدہ تصویر کا پیش منظر';

  @override
  String get sourcePdfPreview => 'ماخذ PDF کا پیش منظر';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType کا نام کامیابی سے تبدیل ہوگیا';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'اس نام کی $fileType پہلے سے موجود ہے';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'بنائی گئی $fileType نہیں ملی';
  }

  @override
  String get pdfHasNoPages => 'PDF میں صفحات نہیں ہیں';

  @override
  String get pdfPreviewRenderFailed => 'PDF کا پیش منظر نہیں دکھایا جا سکا';

  @override
  String get pdfPreviewEncodeFailed =>
      'PDF کے پیش منظر کو انکوڈ نہیں کیا جا سکا';

  @override
  String get invalidFileNameCharacters => 'فائل کے نام میں نامعتبر حروف ہیں';

  @override
  String get renameUnavailable => 'اس آلے پر نام تبدیل کرنا دستیاب نہیں';

  @override
  String get pdfUnavailable => 'PDF فائل دستیاب نہیں';

  @override
  String get downloadsUnavailable => 'ڈاؤن لوڈز نہیں کھل سکے';

  @override
  String get fileManagerUnavailable => 'اس آلے پر فائل مینیجر دستیاب نہیں';

  @override
  String get openFileInAppFailed => 'اس ایپ میں فائل نہیں کھل سکی';

  @override
  String get compressionLabel => 'کمپریشن';

  @override
  String get compressedSuccessfully => 'کامیابی سے کمپریس ہوگیا';

  @override
  String get imagesConvertedSuccessfully => 'تصاویر کامیابی سے تبدیل ہوگئیں';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileType کا نام تبدیل نہیں کیا جا سکا';
  }

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get addPages => 'صفحات شامل کریں';

  @override
  String pageNumber(int number) {
    return 'صفحہ $number';
  }

  @override
  String get couldNotAccessStorage => 'اسٹوریج تک رسائی حاصل نہیں ہو سکی۔';

  @override
  String get pdfNoLongerAvailable => 'یہ PDF اب دستیاب نہیں ہے۔';

  @override
  String get unableToOpenThisPdf => 'یہ PDF نہیں کھل سکی۔';

  @override
  String get storageAccessNeededToShowPdfs =>
      'PDF دکھانے کے لیے اسٹوریج تک رسائی ضروری ہے';

  @override
  String get noPdfFilesFound => 'کوئی PDF فائل نہیں ملی';

  @override
  String get noMatchingPdfsFound => 'کوئی مماثل PDF فائل نہیں ملی';

  @override
  String get addedToBookmark => 'بک مارک میں شامل کیا گیا';

  @override
  String get removedFromBookmark => 'بک مارک سے ہٹا دیا گیا';

  @override
  String get removeBookmark => 'بک مارک ہٹائیں';

  @override
  String get pageByPageHorizontal => 'صفحہ بہ صفحہ - افقی';

  @override
  String get pageByPageVertical => 'صفحہ بہ صفحہ - عمودی';

  @override
  String get continuousHorizontal => 'مسلسل - افقی';

  @override
  String get continuousVerticalDefault => 'مسلسل - عمودی (طے شدہ)';

  @override
  String get unableToSharePdf => 'یہ PDF شیئر نہیں ہو سکی۔';

  @override
  String get unableToPrintPdf => 'یہ PDF پرنٹ نہیں ہو سکی۔';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF کامیابی سے کمپریس کرکے Downloads میں محفوظ ہوگئی۔';

  @override
  String get couldNotSaveCompressedPdf => 'کمپریس شدہ PDF محفوظ نہیں ہو سکی۔';

  @override
  String get couldNotChooseUnusedFilename =>
      'غیر استعمال شدہ فائل نام منتخب نہیں کیا جا سکا۔';

  @override
  String get couldNotSafelyCompressPdf =>
      'اس PDF کو محفوظ طریقے سے کمپریس نہیں کیا جا سکا۔ اصل فائل تبدیل نہیں ہوئی۔';

  @override
  String get wordFileAlreadyExists =>
      'اس نام کی Word فائل پہلے سے موجود ہے۔ دوسرا نام منتخب کریں۔';

  @override
  String get couldNotSaveWordFile =>
      'Word فائل محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get savedDocxCouldNotBeVerified =>
      'محفوظ شدہ DOCX کی تصدیق نہیں ہو سکی۔';

  @override
  String get notEnoughStorageForWord =>
      'Word دستاویز بنانے کے لیے کافی اسٹوریج نہیں ہے۔';

  @override
  String get pdfToWordConversionFailed => 'PDF سے Word میں تبدیلی ناکام ہوگئی۔';

  @override
  String get couldNotReadPdfForWord =>
      'یہ PDF پڑھی نہیں جا سکی۔ یہ خراب یا پاس ورڈ سے محفوظ ہو سکتی ہے۔';

  @override
  String get convertingToWord => 'Word میں تبدیل کیا جا رہا ہے...';

  @override
  String get enterPageNumberToJump => 'منتخب صفحے پر جانے کے لیے نمبر درج کریں';

  @override
  String pageNumberRange(int count) {
    return 'صفحے کا نمبر درج کریں (1 سے $count تک):';
  }

  @override
  String get readingLayoutAndAppearance => 'مطالعے کی ترتیب اور ظاہری شکل';

  @override
  String get compressionNoReduction =>
      'فائل کے سائز میں قابلِ ذکر کمی نہیں ہوئی۔ PDF پہلے ہی بہتر بنائی گئی ہو سکتی ہے یا اس میں غیر معاون خصوصیات ہو سکتی ہیں۔ اصل فائل تبدیل نہیں ہوئی۔';

  @override
  String get pptSlidesExportNotice =>
      'سلائیڈز کو رینڈر شدہ تصاویر کے طور پر برآمد کیا جاتا ہے۔ PDF میں متن منتخب نہیں کیا جا سکتا۔';

  @override
  String get couldNotReadPresentation =>
      'منتخب کردہ پریزنٹیشن پڑھی نہیں جا سکتی۔';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'پاس ورڈ سے محفوظ پریزنٹیشنز تبدیل نہیں کی جا سکتیں۔';

  @override
  String get couldNotConvertPresentation =>
      'یہ پریزنٹیشن تبدیل نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get convertingToPdf => 'PDF میں تبدیل کیا جا رہا ہے...';

  @override
  String get enterSlideNumberToJump =>
      'منتخب سلائیڈ پر جانے کے لیے نمبر درج کریں';

  @override
  String slideNumberRange(int count) {
    return 'سلائیڈ نمبر درج کریں (1 سے $count تک):';
  }

  @override
  String get unableToReadTextFile => 'یہ متن کی فائل پڑھی نہیں جا سکی۔';

  @override
  String get continuousVertical => 'مسلسل - عمودی';

  @override
  String get unableToReadRtfFile => 'یہ RTF فائل پڑھی نہیں جا سکی۔';

  @override
  String get wordViewerPdfExportNotice =>
      'یہ ویوئر رینڈر شدہ صفحات برآمد کرتا ہے۔ PDF میں متن منتخب نہیں کیا جا سکتا۔';

  @override
  String get couldNotReadWordDocument =>
      'منتخب کردہ Word دستاویز پڑھی نہیں جا سکتی۔';

  @override
  String get passwordProtectedWordCannotConvert =>
      'پاس ورڈ سے محفوظ Word دستاویزات تبدیل نہیں کی جا سکتیں۔';

  @override
  String get couldNotConvertWordDocument =>
      'یہ Word دستاویز تبدیل نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String galleryImageCount(int count) {
    return 'تصاویر: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'منتخب: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'دستخط $number';
  }

  @override
  String get createNewSignature => 'نئے دستخط بنائیں';

  @override
  String get templateBlank => 'خالی';

  @override
  String get templateCornell => 'کورنل';

  @override
  String get templateNotes => 'نوٹس';

  @override
  String get paperLetter => 'لیٹر';

  @override
  String get paperLegal => 'لیگل';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height ملی میٹر';
  }

  @override
  String get decreasePageCount => 'صفحات کی تعداد کم کریں';

  @override
  String get increasePageCount => 'صفحات کی تعداد بڑھائیں';

  @override
  String imageOfTotal(int current, int total) {
    return 'تصویر $current از $total';
  }

  @override
  String get filterOriginal => 'اصل';

  @override
  String get filterAuto => 'خودکار';

  @override
  String get filterDocs => 'دستاویزات';

  @override
  String get filterColor => 'رنگ';

  @override
  String get filterImage => 'تصویر';

  @override
  String get filterSuper => 'سپر';

  @override
  String get filterEnhance => 'بہتر کریں';

  @override
  String get filterEnhance2 => 'بہتر کریں 2';

  @override
  String get filterBlackWhite => 'سیاہ و سفید';

  @override
  String get filterBlackWhite2 => 'سیاہ و سفید 2';

  @override
  String get filterGray => 'سرمئی';

  @override
  String get filterInvert => 'الٹیں';

  @override
  String get couldNotProcessImage => 'اس تصویر پر کارروائی نہیں ہو سکی۔';

  @override
  String get couldNotLoadGalleryImages =>
      'تصاویر لوڈ نہیں ہو سکیں۔ تصاویر تک رسائی چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get closeAlbums => 'البمز بند کریں';

  @override
  String get allImages => 'تمام تصاویر';

  @override
  String get deselectAll => 'سب کا انتخاب ختم کریں';

  @override
  String get selectAll => 'سب منتخب کریں';

  @override
  String get noImagesInAlbum => 'اس البم میں کوئی تصویر نہیں ہے';

  @override
  String get deselectImage => 'تصویر کا انتخاب ختم کریں';

  @override
  String get selectImage => 'تصویر منتخب کریں';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'منتخب صفحات کی ترتیب درست نہیں ہے۔';

  @override
  String get couldNotSafelyReorderPdf =>
      'اس PDF کے صفحات کو محفوظ طریقے سے دوبارہ ترتیب نہیں دیا جا سکا۔ اصل فائل تبدیل نہیں ہوئی۔';

  @override
  String get couldNotSavePdf => 'PDF محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String brushSizeValue(String size) {
    return 'برش $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'ربڑ $size';
  }

  @override
  String get eraserActive => 'ربڑ فعال ہے';

  @override
  String get pdfAnnotatedSuccessfully =>
      'PDF پر تشریحات کامیابی سے محفوظ ہو گئیں۔';

  @override
  String get addAnnotationBeforeSaving =>
      'محفوظ کرنے سے پہلے ایک تشریح شامل کریں۔';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'تشریح کا ایڈیٹر کھلا ہونے کے دوران PDF کے صفحات بدل گئے۔';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDF کا صفحہ $page لوڈ نہیں ہو سکا۔';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'صفحہ $page کو حتمی شکل نہیں دی جا سکی۔';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'تشریحات والی PDF محفوظ نہیں ہو سکی۔ اصل فائل تبدیل نہیں ہوئی۔';

  @override
  String get switchToNavigationMode => 'نیویگیشن موڈ پر جائیں';

  @override
  String get switchToDrawingMode => 'ڈرائنگ موڈ پر جائیں';

  @override
  String get signatureLabel => 'دستخط';

  @override
  String get checkSymbol => 'درست کا نشان';

  @override
  String get crossSymbol => 'کراس';

  @override
  String get squareSymbol => 'مربع';

  @override
  String get horizontalLine => 'افقی لکیر';

  @override
  String get chooseImage => 'ایک تصویر منتخب کریں';

  @override
  String get noGalleryImages => 'گیلری میں کوئی تصویر نہیں ملی۔';

  @override
  String get tapToPlaceImage => 'تصویر رکھنے کے لیے کہیں بھی ٹیپ کریں';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'تصاویر کی گیلری نہیں کھل سکی: $error';
  }

  @override
  String get couldNotAddImage => 'یہ تصویر شامل نہیں ہو سکی۔';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'یہ PDF محفوظ نہیں ہو سکی۔ اصل فائل تبدیل نہیں ہوئی۔';

  @override
  String get couldNotSaveFilledPdf => 'بھرے گئے PDF کو محفوظ نہیں کیا جا سکا۔';

  @override
  String get selectedPdfUnavailable => 'منتخب PDF دستیاب نہیں ہے۔';

  @override
  String get invalidAnnotatedPdf => 'PDFium ایک درست PDF نہیں بنا سکا۔';

  @override
  String get annotatedPdfPageCountInvalid =>
      'تشریحات والے PDF کے صفحات کی تعداد کی تصدیق ناکام ہوگئی۔';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'تشریح کے لیے یہ PDF نہیں کھل سکا۔ ممکن ہے یہ محفوظ یا خراب ہو۔';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium تشریحات والی نقل محفوظ نہیں کر سکا۔';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF فائلیں دکھائی گئی ترتیب میں ضم ہوگئیں۔';
  }

  @override
  String mergeCount(int count) {
    return 'ضم کریں ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'کم از کم دو PDF فائلیں شامل کریں';

  @override
  String get unreadablePdf => 'ناقابلِ مطالعہ PDF';

  @override
  String get readingPdfPages => 'صفحات پڑھے جا رہے ہیں…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحات',
      one: '1 صفحہ',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'اس نام کی فائل پہلے سے موجود ہے۔ دوبارہ کوشش کریں۔';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'ضم شدہ PDF کو ڈاؤن لوڈز میں محفوظ نہیں کیا جا سکا۔';

  @override
  String get couldNotReadPdfsForMerge =>
      'ایک یا زیادہ PDF فائلیں پڑھی نہیں جا سکیں۔ ممکن ہے وہ خراب ہوں یا پاس ورڈ سے محفوظ ہوں۔';

  @override
  String get selectValidPdfs => 'درست PDF فائلیں منتخب کریں۔';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'ضم کرنے کے لیے کم از کم دو PDF فائلیں منتخب کریں۔';

  @override
  String get pdfSelectedMoreThanOnce =>
      'ایک PDF ایک سے زیادہ بار منتخب کی گئی ہے۔';

  @override
  String get invalidMergedPdf => 'ضم شدہ دستاویز درست PDF نہیں ہے۔';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” میں پڑھنے کے قابل صفحات نہیں ہیں۔';
  }

  @override
  String get editText => 'متن میں ترمیم';

  @override
  String get scanningPdfForEditableText =>
      'قابلِ ترمیم متن کے لیے PDF کی جانچ ہو رہی ہے…';

  @override
  String continueWithCount(int count) {
    return 'جاری رکھیں ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'یہ PDF نہیں کھل سکا۔ ممکن ہے یہ خراب ہو یا پاس ورڈ سے محفوظ ہو۔';

  @override
  String get outputFilenameAlreadyUsed =>
      'ایک اور آؤٹ پٹ پہلے سے یہ فائل نام استعمال کر رہا ہے۔';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF فائلیں بنائی گئیں اور ڈاؤن لوڈز میں محفوظ کی گئیں۔',
      one: '1 PDF بنائی گئی اور ڈاؤن لوڈز میں محفوظ کی گئی۔',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'اس نام کی فائل پہلے سے موجود ہے۔';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'تقسیم شدہ PDF فائلیں ڈاؤن لوڈز میں محفوظ نہیں کی جا سکیں۔';

  @override
  String get couldNotSplitPdf =>
      'PDF تقسیم نہیں ہو سکی۔ ممکن ہے یہ خراب یا محفوظ ہو۔';

  @override
  String get invalidSelectedPageNumber =>
      'منتخب صفحہ نمبروں میں سے ایک غلط ہے۔';

  @override
  String get invalidExtractedPdf => 'نکالی گئی دستاویز درست PDF نہیں ہے۔';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed آؤٹ پٹ PDF فائلیں پہلے ہی ڈاؤن لوڈز میں محفوظ ہیں۔',
      one: '1 آؤٹ پٹ PDF پہلے ہی ڈاؤن لوڈز میں محفوظ ہے۔',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'صفحات: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'کوئی آؤٹ پٹ PDF منتخب نہیں';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'بنایا جا رہا ہے $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'تقسیم کریں ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'اس PDF کے صفحات لوڈ نہیں ہو سکے۔';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'نکالا گیا PDF ڈاؤن لوڈز میں محفوظ نہیں ہو سکا۔';

  @override
  String get couldNotExtractPdfPages => 'PDF کے وہ صفحات نہیں نکالے جا سکے۔';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name سے $count منتخب صفحات نکالے گئے۔',
      one: '$name سے 1 منتخب صفحہ نکالا گیا۔',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'یہ PDF نہیں کھل سکا۔ ممکن ہے یہ خراب ہو یا محفوظ ہو۔';

  @override
  String get decreaseSplitCount => 'PDF کی تعداد کم کریں';

  @override
  String get increaseSplitCount => 'PDF کی تعداد بڑھائیں';

  @override
  String get wordDocumentLabel => 'ورڈ دستاویز';

  @override
  String get imagesLabel => 'تصاویر';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'محفوظ کرنے سے پہلے متن میں ترمیم کریں یا اسے حذف کریں۔';

  @override
  String get editedPdfPageCountInvalid =>
      'ترمیم شدہ PDF کے صفحات کی تعداد کی تصدیق ناکام ہوگئی۔';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'متن میں ترمیم کے لیے یہ PDF نہیں کھولی جا سکی۔';

  @override
  String get couldNotSaveEditedPdf => 'ترمیم شدہ PDF محفوظ نہیں کی جا سکی۔';

  @override
  String get convertAction => 'تبدیل کریں';

  @override
  String get converting => 'تبدیل ہو رہا ہے…';

  @override
  String convertSelectedCount(int count) {
    return 'تبدیل کریں ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'صفحہ $current از $total تبدیل ہو رہا ہے';
  }

  @override
  String get couldNotConvertPdf =>
      'یہ PDF تبدیل نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get couldNotSaveConvertedImages =>
      'تبدیل شدہ تصاویر محفوظ نہیں کی جا سکیں۔';

  @override
  String get imageAlreadyExistsDownloads =>
      'اس نام کی ایک تصویر ڈاؤن لوڈز میں پہلے سے موجود ہے۔';

  @override
  String get selectAtLeastOnePdfPage => 'کم از کم ایک PDF صفحہ منتخب کریں۔';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDF کا صفحہ $page رینڈر نہیں کیا جا سکا۔';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDF کا صفحہ $page انکوڈ نہیں کیا جا سکا۔';
  }

  @override
  String get presentationUnavailable => 'یہ پریزنٹیشن دستیاب نہیں ہے۔';

  @override
  String get unableToOpenPresentation => 'یہ پریزنٹیشن نہیں کھولی جا سکی۔';

  @override
  String get storageAccessNeededToShowPresentations =>
      'پریزنٹیشنز دکھانے کے لیے اسٹوریج تک رسائی درکار ہے';

  @override
  String get noPowerPointFilesFound => 'کوئی PowerPoint فائل نہیں ملی';

  @override
  String get noMatchingPresentationsFound => 'کوئی مماثل پریزنٹیشن نہیں ملی';

  @override
  String get noCameraAvailable => 'کوئی کیمرا دستیاب نہیں ہے۔';

  @override
  String get otherCameraUnavailable => 'دوسرا کیمرا دستیاب نہیں ہے۔';

  @override
  String get couldNotSwitchCamera =>
      'کیمرا تبدیل نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get flashUnavailable => 'فلیش دستیاب نہیں ہے۔';

  @override
  String get couldNotCaptureImage => 'تصویر نہیں لی جا سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get captureAtLeastOneImage => 'پہلے کم از کم ایک تصویر لیں۔';

  @override
  String get couldNotContinueWithImages =>
      'ان تصاویر کے ساتھ آگے نہیں بڑھا جا سکا۔';

  @override
  String get scannedPages => 'اسکین شدہ صفحات';

  @override
  String get closeCamera => 'کیمرا بند کریں';

  @override
  String get turnFlashOff => 'فلیش بند کریں';

  @override
  String get turnFlashOn => 'فلیش آن کریں';

  @override
  String get hideGrid => 'گرڈ چھپائیں';

  @override
  String get showGrid => 'گرڈ دکھائیں';

  @override
  String get switchCamera => 'کیمرا تبدیل کریں';

  @override
  String get capturePage => 'صفحے کی تصویر لیں';

  @override
  String get editSelectedText => 'منتخب متن میں ترمیم کریں';

  @override
  String get deleteSelectedText => 'منتخب متن حذف کریں';

  @override
  String get couldNotExportTextOverlay => 'متن کی تہہ برآمد نہیں کی جا سکی۔';

  @override
  String get wordDocumentUnavailable => 'یہ Word دستاویز دستیاب نہیں ہے۔';

  @override
  String get unableToOpenWordDocument => 'یہ Word دستاویز نہیں کھولی جا سکی۔';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Word دستاویزات دکھانے کے لیے اسٹوریج تک رسائی درکار ہے';

  @override
  String get noWordDocumentsFound => 'کوئی Word دستاویز نہیں ملی';

  @override
  String get noMatchingWordDocumentsFound => 'کوئی مماثل Word دستاویز نہیں ملی';

  @override
  String permissionRequiredBody(String appName) {
    return 'اپنے آلے پر دستاویزات پڑھنے اور ترمیم کرنے کے لیے، براہ کرم $appName کو اپنی تمام فائلوں تک رسائی کی اجازت دیں۔';
  }

  @override
  String get feedbackEmailSubject => 'رائے یا تجاویز - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'ری سائیکل بن میں منتقل کریں؟';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'ری سائیکل بن میں منتقل کی گئی فائلیں $days دن تک رکھی جائیں گی۔';
  }

  @override
  String get moveToRecycleBin => 'ری سائیکل بن میں منتقل کریں';

  @override
  String get deletePermanently => 'مستقل طور پر حذف کریں';

  @override
  String get recycleBinEmptyTitle => 'ری سائیکل بن خالی ہے';

  @override
  String get recycleBinEmptyDescription =>
      '30 دنوں کے اندر حذف کی گئی فائلیں ری سائیکل بن سے بحال کی جا سکتی ہیں';

  @override
  String get movedToRecycleBin => 'ری سائیکل بن میں منتقل کر دیا گیا';

  @override
  String get fileDeletedPermanently => 'فائل مستقل طور پر حذف ہو گئی';

  @override
  String get couldNotMoveToRecycleBin =>
      'فائل کو ری سائیکل بن میں منتقل نہیں کیا جا سکا۔';

  @override
  String get couldNotDeleteFile => 'فائل حذف نہیں کی جا سکی۔';

  @override
  String get deletePermanentlyConfirmMessage =>
      'یہ فائل مستقل طور پر حذف کر دی جائے گی اور اسے بحال نہیں کیا جا سکے گا۔';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن باقی',
      one: '1 دن باقی',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return '$date کو حذف کیا گیا';
  }

  @override
  String get deleteConfirmTitle => 'کیا آپ واقعی حذف کرنا چاہتے ہیں؟';

  @override
  String get deleteConfirmMessage =>
      'ایک بار حذف ہونے کے بعد، فائل(فائلیں) بحال نہیں کی جا سکتیں۔';

  @override
  String get restore => 'بحال کریں';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فائلیں بحال ہو گئیں',
      one: '1 فائل بحال ہو گئی',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فائلیں مستقل طور پر حذف ہو گئیں',
      one: '1 فائل مستقل طور پر حذف ہو گئی',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'فائل بحال نہیں کی جا سکی۔';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'ری سائیکل بن میں موجود فائلیں $days دن بعد مستقل طور پر حذف ہو جائیں گی۔';
  }
}
