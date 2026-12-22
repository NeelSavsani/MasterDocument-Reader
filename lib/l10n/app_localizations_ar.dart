// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'موافق';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get apply => 'تطبيق';

  @override
  String get save => 'حفظ';

  @override
  String get done => 'تم';

  @override
  String get create => 'إنشاء';

  @override
  String get next => 'التالي';

  @override
  String get start => 'ابدأ';

  @override
  String get back => 'رجوع';

  @override
  String get close => 'إغلاق';

  @override
  String get clear => 'مسح';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get open => 'فتح';

  @override
  String get share => 'مشاركة';

  @override
  String get details => 'التفاصيل';

  @override
  String get search => 'بحث';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة';

  @override
  String get delete => 'حذف';

  @override
  String get duplicate => 'تكرار';

  @override
  String get edit => 'تعديل';

  @override
  String get copy => 'نسخ';

  @override
  String get rotate => 'تدوير';

  @override
  String get confirm => 'تأكيد';

  @override
  String get discard => 'تجاهل';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get gotIt => 'فهمت';

  @override
  String get allow => 'سماح';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get moreOptions => 'المزيد من الخيارات';

  @override
  String get exitPrompt => 'هل أنت متأكد أنك تريد الخروج؟';

  @override
  String get permissionRequiredTitle => 'الإذن مطلوب';

  @override
  String get permissionRequiredBodyBefore =>
      'لقراءة المستندات وتحريرها على جهازك، يرجى السماح لتطبيق ';

  @override
  String get permissionRequiredBodyAfter => ' بالوصول إلى جميع ملفاتك';

  @override
  String get couldNotOpenPermissionSettings =>
      'تعذر فتح إعدادات أذونات Android';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get searchLanguages => 'ابحث عن اللغات';

  @override
  String get confirmLanguage => 'تأكيد اللغة';

  @override
  String get applyLanguage => 'تطبيق';

  @override
  String get systemDefault => 'الافتراضي';

  @override
  String get systemDefaultSubtitle => 'استخدام لغة النظام';

  @override
  String get currentlyApplied => 'الحالية';

  @override
  String get noMatchingLanguages => 'لا توجد لغات مطابقة';

  @override
  String get translationComplete => 'ترجمة كاملة';

  @override
  String get translationPartial => 'ترجمة جزئية (الرجوع إلى الإنجليزية)';

  @override
  String get translationAwaiting =>
      'الرجوع إلى الإنجليزية (الترجمة قيد الانتظار)';

  @override
  String translationAwaitingNotice(String language) {
    return 'الترجمة الكاملة غير متوفرة بعد للغة $language. ستبقى واجهة التطبيق بالإنجليزية حتى تتم إضافة ملفات الترجمة.';
  }

  @override
  String get allFiles => 'جميع الملفات';

  @override
  String get directories => 'المجلدات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get converterSection => 'المحوّل';

  @override
  String get toolsSection => 'الأدوات';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ملف',
      many: '$countString ملفًا',
      few: '$countString ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا توجد ملفات',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'الإذن مطلوب';

  @override
  String get waitingForStorageAccess => 'في انتظار إذن التخزين…';

  @override
  String get allowStorageAccessToCount =>
      'اسمح بالوصول إلى التخزين لعد الملفات';

  @override
  String get cameraPermissionRequired => 'إذن الكاميرا مطلوب';

  @override
  String get cameraPermissionMessage =>
      'اسمح بالوصول إلى الكاميرا في الإعدادات لمسح المستندات.';

  @override
  String get cameraAccessNeeded =>
      'الوصول إلى الكاميرا مطلوب لمسح المستندات ضوئيًا.';

  @override
  String get couldNotOpenCamera => 'تعذر فتح الكاميرا. حاول مرة أخرى.';

  @override
  String get categoryAll => 'الكل';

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
  String get categoryBookmark => 'المفضلة';

  @override
  String get categoryRecent => 'الأخيرة';

  @override
  String get toolImageToPdf => 'صورة إلى PDF';

  @override
  String get toolScanToPdf => 'مسح إلى PDF';

  @override
  String get toolCreatePdf => 'إنشاء PDF';

  @override
  String get toolPdfToWord => 'PDF إلى Word';

  @override
  String get toolWordToPdf => 'Word إلى PDF';

  @override
  String get toolPdfToImage => 'PDF إلى صورة';

  @override
  String get toolPptToPdf => 'PPT إلى PDF';

  @override
  String get toolEditText => 'تعديل النص';

  @override
  String get toolAnnotatePdf => 'تعليق على PDF';

  @override
  String get toolAddText => 'إضافة نص';

  @override
  String get toolFillSignPdf => 'ملء وتوقيع PDF';

  @override
  String get toolMergePdf => 'دمج PDF';

  @override
  String get toolSplitPdf => 'تقسيم PDF';

  @override
  String get toolManagePages => 'إدارة الصفحات';

  @override
  String get toolCompressPdf => 'ضغط PDF';

  @override
  String get toolRecycleBin => 'سلة المحذوفات';

  @override
  String get sortFiles => 'فرز الملفات';

  @override
  String get sortBy => 'الفرز حسب';

  @override
  String get sortOrder => 'الترتيب';

  @override
  String get sortName => 'الاسم';

  @override
  String get sortDate => 'التاريخ';

  @override
  String get sortFileSize => 'حجم الملف';

  @override
  String get sortFileType => 'نوع الملف';

  @override
  String get sortAscending => 'تصاعدي';

  @override
  String get sortDescending => 'تنازلي';

  @override
  String get storageAccessNeededToShowFiles =>
      'الوصول إلى التخزين مطلوب لعرض الملفات';

  @override
  String get waitingForAccess => 'في انتظار الإذن…';

  @override
  String get allowStorageAccess => 'السماح بالوصول إلى التخزين';

  @override
  String get noRecentFiles => 'لا توجد ملفات أخيرة';

  @override
  String get noBookmarkedFiles => 'لا توجد ملفات مفضلة';

  @override
  String noCategoryFilesFound(String category) {
    return 'لم يتم العثور على ملفات $category';
  }

  @override
  String get searchForFiles => 'ابحث عن الملفات...';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get storageAccessNeededToSearch =>
      'الوصول إلى التخزين مطلوب للبحث عن الملفات';

  @override
  String get noFilesFound => 'لم يتم العثور على ملفات';

  @override
  String get noMatchingFiles => 'لا توجد ملفات مطابقة';

  @override
  String get searchFolders => 'ابحث عن المجلدات';

  @override
  String get internalStorage => 'التخزين الداخلي';

  @override
  String get storageAccessNeededDirectories =>
      'الوصول إلى التخزين مطلوب لعرض المجلدات';

  @override
  String get noMatchingFoldersOrFiles => 'لا توجد مجلدات أو ملفات مطابقة';

  @override
  String get emptyDirectory => 'لا توجد مجلدات أو مستندات هنا';

  @override
  String get generalSection => 'عام';

  @override
  String get othersSection => 'أخرى';

  @override
  String get appTheme => 'مظهر التطبيق';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get rateUs => 'قيمنا';

  @override
  String get feedbackOrSuggestions => 'ملاحظات أو اقتراحات';

  @override
  String get moreApps => 'المزيد من التطبيقات';

  @override
  String get privacyAndPolicy => 'سياسة الخصوصية';

  @override
  String get shareApp => 'مشاركة التطبيق';

  @override
  String get searchSettings => 'ابحث في الإعدادات...';

  @override
  String get closeSearch => 'إغلاق البحث';

  @override
  String get noMatchingSettings => 'لا توجد إعدادات مطابقة';

  @override
  String get themeSystemDefault => 'افتراضي النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get applyTheme => 'تطبيق المظهر';

  @override
  String get unableOpenFileAccessSettings =>
      'تعذر فتح إعدادات الوصول إلى ملفات Android.';

  @override
  String get noEmailAppAvailable =>
      'لا يوجد تطبيق بريد إلكتروني متاح على هذا الجهاز.';

  @override
  String get unableOpenEmailApp => 'تعذر فتح تطبيق البريد الإلكتروني.';

  @override
  String get selectAFile => 'اختر ملفًا';

  @override
  String get searchPdfs => 'ابحث في ملفات PDF';

  @override
  String get searchWordDocuments => 'ابحث في مستندات Word';

  @override
  String get searchPowerPointFiles => 'ابحث في ملفات PowerPoint';

  @override
  String get couldNotAccessDeviceFiles => 'تعذر الوصول إلى ملفات الجهاز.';

  @override
  String get couldNotScanEditableText =>
      'تعذر فحص ملف PDF هذا للعثور على نص قابل للتعديل.';

  @override
  String get noEditingTextFound =>
      'لم يتم العثور على نص قابل للتعديل. يرجى اختيار ملف آخر';

  @override
  String get couldNotOpenManagePages => 'تعذر فتح ملف PDF هذا لإدارة الصفحات.';

  @override
  String get couldNotOpenAnnotate => 'تعذر فتح ملف PDF هذا للتعليق.';

  @override
  String get couldNotOpenFillSign => 'تعذر فتح ملف PDF هذا للملء والتوقيع.';

  @override
  String get couldNotOpenAddText => 'تعذر فتح ملف PDF هذا للتعديل.';

  @override
  String get pdfPagesUpdatedNotice => 'تم تحديث صفحات PDF وحفظها في التنزيلات.';

  @override
  String get fileName => 'اسم الملف';

  @override
  String get enterFileName => 'أدخل اسم الملف';

  @override
  String get validPdfFilename => 'أدخل اسم ملف PDF صالحًا.';

  @override
  String get clearFilename => 'مسح اسم الملف';

  @override
  String get pageSize => 'حجم الصفحة';

  @override
  String get pageColor => 'لون الصفحة';

  @override
  String get orientation => 'الاتجاه';

  @override
  String get pageCount => 'عدد الصفحات';

  @override
  String get portrait => 'عمودي';

  @override
  String get landscape => 'أفقي';

  @override
  String get addPage => 'إضافة صفحة';

  @override
  String get addText => 'إضافة نص';

  @override
  String get addImage => 'إضافة صورة';

  @override
  String get annotate => 'تعليق';

  @override
  String get fillAndSign => 'ملء وتوقيع';

  @override
  String get closeEditor => 'إغلاق المحرر';

  @override
  String get help => 'مساعدة';

  @override
  String get createPdf => 'إنشاء PDF';

  @override
  String get addSelectedImages => 'إضافة الصور المحددة';

  @override
  String get useSignature => 'استخدام التوقيع';

  @override
  String get tapToAddSymbol => 'انقر في أي مكان لإضافة رمز';

  @override
  String get textCopied => 'تم نسخ النص إلى الحافظة';

  @override
  String get pdfEditedSuccessfully => 'تم تعديل ملف PDF بنجاح';

  @override
  String get pdfFilledSignedSuccessfully => 'تم ملء وتوقيع ملف PDF بنجاح';

  @override
  String get enterText => 'أدخل النص';

  @override
  String get autoFit => 'ملاءمة تلقائية';

  @override
  String get bold => 'عريض';

  @override
  String get italic => 'مائل';

  @override
  String get underline => 'تسطير';

  @override
  String get strikethrough => 'يتوسطه خط';

  @override
  String get chooseColor => 'اختر اللون';

  @override
  String get useColor => 'استخدم اللون';

  @override
  String get customColor => 'لون مخصص';

  @override
  String get eraser => 'ممحاة';

  @override
  String get clearAnnotationsOnPage => 'مسح جميع التعليقات في هذه الصفحة';

  @override
  String get smallSize => 'حجم صغير';

  @override
  String get mediumSize => 'حجم متوسط';

  @override
  String get largeSize => 'حجم كبير';

  @override
  String get lowQuality => 'جودة منخفضة';

  @override
  String get goodQuality => 'جودة جيدة';

  @override
  String get bestQuality => 'أفضل جودة';

  @override
  String get customRange => 'نطاق مخصص';

  @override
  String get customRangeSubtitle => 'تقسيم حسب نطاق مخصص';

  @override
  String get fixedRange => 'نطاق ثابت';

  @override
  String get fixedRangeSubtitle => 'تقسيم حسب فاصل صفحات ثابت';

  @override
  String get addPdfs => 'إضافة ملفات PDF';

  @override
  String removeItem(String name) {
    return 'إزالة $name';
  }

  @override
  String get removeOutput => 'إزالة المخرجات';

  @override
  String get editFilename => 'تعديل اسم الملف';

  @override
  String renameType(String fileType) {
    return 'إعادة تسمية $fileType';
  }

  @override
  String get backToDashboard => 'العودة إلى لوحة التحكم';

  @override
  String get viewLocally => 'عرض محليًا';

  @override
  String get compress => 'ضغط';

  @override
  String get compressingPdf => 'جارٍ ضغط PDF...';

  @override
  String get convertToWord => 'تحويل إلى Word';

  @override
  String get convertToPdf => 'تحويل إلى PDF';

  @override
  String get viewOptions => 'خيارات العرض';

  @override
  String get goToPage => 'انتقال إلى صفحة';

  @override
  String get printAction => 'طباعة';

  @override
  String get presentInFullscreen => 'عرض بملء الشاشة';

  @override
  String get exitPresentation => 'إنهاء العرض';

  @override
  String get searchInDocument => 'ابحث في المستند';

  @override
  String get searchInPdf => 'ابحث في PDF';

  @override
  String get searchInPresentation => 'ابحث في العرض التقديمي';

  @override
  String get storagePath => 'مسار التخزين';

  @override
  String get lastModified => 'آخر تعديل';

  @override
  String get lastViewed => 'آخر عرض';

  @override
  String get unableToOpenFile => 'تعذر فتح هذا الملف.';

  @override
  String get unableToShareFile => 'تعذر مشاركة هذا الملف.';

  @override
  String get unableToUpdateBookmark => 'تعذر تحديث الإشارة المرجعية.';

  @override
  String get sharingNotAvailable => 'المشاركة غير متوفرة على هذا الجهاز.';

  @override
  String get printingNotAvailablePdf => 'طباعة PDF متوفرة على Android.';

  @override
  String get sharingNotAvailablePdf => 'مشاركة PDF متوفرة على Android.';

  @override
  String get printingNotAvailableExcel => 'طباعة ملفات Excel غير متوفرة بعد.';

  @override
  String get printingNotAvailablePpt =>
      'طباعة ملفات PowerPoint غير متوفرة بعد.';

  @override
  String get printingNotAvailableTxt => 'طباعة الملفات النصية غير متوفرة بعد.';

  @override
  String get printingNotAvailableWord => 'طباعة مستندات Word غير متوفرة بعد.';

  @override
  String get couldNotSaveConvertedPdf => 'تعذر حفظ ملف PDF المحول.';

  @override
  String get crop => 'قص';

  @override
  String get doodle => 'رسم';

  @override
  String get textTool => 'نص';

  @override
  String get leftLabel => 'يسار';

  @override
  String get rightLabel => 'يمين';

  @override
  String get removePage => 'إزالة الصفحة';

  @override
  String addPagesCount(int count) {
    return 'إضافة $count صفحة';
  }

  @override
  String get couldNotLoadImage => 'تعذر تحميل هذه الصورة.';

  @override
  String get couldNotCropImages => 'تعذر قص الصور المحددة.';

  @override
  String get couldNotExportDoodle => 'تعذر تصدير الرسم.';

  @override
  String get couldNotFinishProcessingImages => 'تعذر إتمام معالجة الصور.';

  @override
  String get couldNotOpenDoodleEditor => 'تعذر فتح محرر الرسم.';

  @override
  String get couldNotOpenTextEditor => 'تعذر فتح محرر النصوص.';

  @override
  String get brushSize => 'حجم الفرشاة';

  @override
  String get createSignature => 'إنشاء توقيع';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get unsavedEditsMessage => 'لم يتم حفظ تعديلات المستند.';

  @override
  String get splitMethod => 'طريقة التقسيم';

  @override
  String get intervalSettings => 'إعدادات الفاصل';

  @override
  String get convertedSuccessfully => 'تم التحويل بنجاح';

  @override
  String get continueAction => 'متابعة';

  @override
  String get selectPages => 'اختيار الصفحات';

  @override
  String get applyToAll => 'تطبيق على الكل';

  @override
  String get tapToEnter => 'اضغط للإدخال';

  @override
  String get opacity => 'العتامة';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get selectedImagesLabel => 'الصور المحددة:';

  @override
  String get brushTool => 'فرشاة';

  @override
  String get lineTool => 'خط';

  @override
  String get arrowTool => 'سهم';

  @override
  String get rectangleTool => 'مستطيل';

  @override
  String get roundedRectangleTool => 'مستطيل بزوايا مستديرة';

  @override
  String get circleTool => 'دائرة';

  @override
  String get starTool => 'نجمة';

  @override
  String get triangleTool => 'مثلث';

  @override
  String get sizeLabel => 'الحجم';

  @override
  String get pdfNameAlreadyExists =>
      'يوجد ملف PDF بهذا الاسم بالفعل. اختر اسمًا آخر.';

  @override
  String get longPressToSort => 'اضغط مطولاً للترتيب يدويًا';

  @override
  String get keepOnePage => 'احتفظ بصفحة واحدة على الأقل لحفظ ملف PDF.';

  @override
  String get addOneImage => 'أضف صورة واحدة على الأقل لإنشاء ملف PDF.';

  @override
  String get chooseAlbum => 'اختيار ألبوم';

  @override
  String get editorTips => 'نصائح المحرر';

  @override
  String get editorTipsDescription =>
      'استخدم شريط الأدوات لإضافة نص أو صور أو تعليقات حرة أو توقيع. اضغط على عنصر لتحديده، واسحبه لتحريكه، واستخدم مقبض الزاوية لتغيير حجمه. يوجد التراجع والإعادة في الشريط العلوي. أكّد لإنشاء ملف PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get tapToEdit => 'اضغط للتعديل';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنشاء $count صورة',
      few: 'تم إنشاء $count صور',
      two: 'تم إنشاء صورتين',
      one: 'تم إنشاء صورة واحدة',
      zero: 'لم تُنشأ أي صور',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'تم تحويل النص والفقرات على هذا الجهاز. قد تختلف الصور والتخطيطات المعقدة.';

  @override
  String renameFileType(String fileType) {
    return 'إعادة تسمية $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'تم توفير $size';
  }

  @override
  String get noSpaceSaved => 'لم يتم توفير مساحة';

  @override
  String reductionPercent(String percent) {
    return 'نسبة تقليل $percent%';
  }

  @override
  String get outputLargerThanOriginal => 'حجم الناتج أكبر من الأصل';

  @override
  String get outputUnchanged => 'حجم الناتج لم يتغير';

  @override
  String get originalPdfLabel => 'ملف PDF الأصلي';

  @override
  String get originalSizeLabel => 'الحجم الأصلي';

  @override
  String get compressedSizeLabel => 'الحجم بعد الضغط';

  @override
  String get spaceSavedLabel => 'المساحة الموفرة';

  @override
  String get reductionLabel => 'التقليل';

  @override
  String get convertedImagePreview => 'معاينة الصورة المحوّلة';

  @override
  String get sourcePdfPreview => 'معاينة ملف PDF المصدر';

  @override
  String fileTypeRenamed(String fileType) {
    return 'تمت إعادة تسمية $fileType بنجاح';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'يوجد $fileType بهذا الاسم بالفعل';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'لم يتم العثور على $fileType الذي تم إنشاؤه';
  }

  @override
  String get pdfHasNoPages => 'ملف PDF لا يحتوي على صفحات';

  @override
  String get pdfPreviewRenderFailed => 'تعذر عرض معاينة PDF';

  @override
  String get pdfPreviewEncodeFailed => 'تعذر ترميز معاينة PDF';

  @override
  String get invalidFileNameCharacters => 'يحتوي اسم الملف على أحرف غير صالحة';

  @override
  String get renameUnavailable => 'إعادة التسمية غير متاحة على هذا الجهاز';

  @override
  String get pdfUnavailable => 'ملف PDF غير متاح';

  @override
  String get downloadsUnavailable => 'تعذر فتح التنزيلات';

  @override
  String get fileManagerUnavailable => 'مدير الملفات غير متاح على هذا الجهاز';

  @override
  String get openFileInAppFailed => 'تعذر فتح الملف في هذا التطبيق';

  @override
  String get compressionLabel => 'الضغط';

  @override
  String get compressedSuccessfully => 'تم الضغط بنجاح';

  @override
  String get imagesConvertedSuccessfully => 'تم تحويل الصور بنجاح';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'تعذّرت إعادة تسمية $fileType';
  }

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get addPages => 'إضافة صفحات';

  @override
  String pageNumber(int number) {
    return 'الصفحة $number';
  }

  @override
  String get couldNotAccessStorage => 'تعذر الوصول إلى مساحة التخزين.';

  @override
  String get pdfNoLongerAvailable => 'ملف PDF هذا لم يعد متاحًا.';

  @override
  String get unableToOpenThisPdf => 'تعذر فتح ملف PDF هذا.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'يلزم الوصول إلى مساحة التخزين لعرض ملفات PDF';

  @override
  String get noPdfFilesFound => 'لم يتم العثور على ملفات PDF';

  @override
  String get noMatchingPdfsFound => 'لم يتم العثور على ملفات PDF مطابقة';

  @override
  String get addedToBookmark => 'أُضيف إلى المفضلة';

  @override
  String get removedFromBookmark => 'أُزيل من المفضلة';

  @override
  String get removeBookmark => 'إزالة من المفضلة';

  @override
  String get pageByPageHorizontal => 'صفحة تلو صفحة - أفقي';

  @override
  String get pageByPageVertical => 'صفحة تلو صفحة - عمودي';

  @override
  String get continuousHorizontal => 'مستمر - أفقي';

  @override
  String get continuousVerticalDefault => 'مستمر - عمودي (افتراضي)';

  @override
  String get unableToSharePdf => 'تعذر مشاركة ملف PDF هذا.';

  @override
  String get unableToPrintPdf => 'تعذر طباعة ملف PDF هذا.';

  @override
  String get pdfCompressedSavedDownloads =>
      'تم ضغط ملف PDF وحفظه في التنزيلات.';

  @override
  String get couldNotSaveCompressedPdf => 'تعذر حفظ ملف PDF المضغوط.';

  @override
  String get couldNotChooseUnusedFilename => 'تعذر اختيار اسم ملف غير مستخدم.';

  @override
  String get couldNotSafelyCompressPdf =>
      'تعذر ضغط ملف PDF هذا بأمان. لم يتم تغيير الملف الأصلي.';

  @override
  String get wordFileAlreadyExists =>
      'يوجد ملف Word بهذا الاسم بالفعل. اختر اسمًا آخر.';

  @override
  String get couldNotSaveWordFile => 'تعذر حفظ ملف Word. حاول مرة أخرى.';

  @override
  String get savedDocxCouldNotBeVerified => 'تعذر التحقق من ملف DOCX المحفوظ.';

  @override
  String get notEnoughStorageForWord =>
      'لا توجد مساحة تخزين كافية لإنشاء مستند Word.';

  @override
  String get pdfToWordConversionFailed => 'فشل تحويل PDF إلى Word.';

  @override
  String get couldNotReadPdfForWord =>
      'تعذرت قراءة ملف PDF هذا. قد يكون تالفًا أو محميًا بكلمة مرور.';

  @override
  String get convertingToWord => 'جارٍ التحويل إلى Word...';

  @override
  String get enterPageNumberToJump => 'أدخل رقم الصفحة للانتقال إليها';

  @override
  String pageNumberRange(int count) {
    return 'أدخل رقم الصفحة (من 1 إلى $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'تخطيط القراءة والمظهر';

  @override
  String get compressionNoReduction =>
      'لم يتحقق تقليل ملحوظ لحجم الملف. قد يكون PDF محسّنًا بالفعل أو يحتوي على ميزات غير مدعومة. لم يتم تغيير الملف الأصلي.';

  @override
  String get pptSlidesExportNotice =>
      'يتم تصدير الشرائح كصور معروضة. لا يمكن تحديد النص في ملف PDF.';

  @override
  String get couldNotReadPresentation => 'تعذرت قراءة العرض التقديمي المحدد.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'لا يمكن تحويل العروض التقديمية المحمية بكلمة مرور.';

  @override
  String get couldNotConvertPresentation =>
      'تعذر تحويل هذا العرض التقديمي. حاول مرة أخرى.';

  @override
  String get convertingToPdf => 'جارٍ التحويل إلى PDF...';

  @override
  String get enterSlideNumberToJump => 'أدخل رقم الشريحة للانتقال إليها';

  @override
  String slideNumberRange(int count) {
    return 'أدخل رقم الشريحة (من 1 إلى $count):';
  }

  @override
  String get unableToReadTextFile => 'تعذر قراءة هذا الملف النصي.';

  @override
  String get continuousVertical => 'مستمر - عمودي';

  @override
  String get unableToReadRtfFile => 'تعذرت قراءة ملف RTF هذا.';

  @override
  String get wordViewerPdfExportNotice =>
      'يصدر هذا العارض الصفحات كصور معروضة. لا يمكن تحديد النص في ملف PDF.';

  @override
  String get couldNotReadWordDocument => 'تعذرت قراءة مستند Word المحدد.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'لا يمكن تحويل مستندات Word المحمية بكلمة مرور.';

  @override
  String get couldNotConvertWordDocument =>
      'تعذر تحويل مستند Word هذا. حاول مرة أخرى.';

  @override
  String galleryImageCount(int count) {
    return 'الصور: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'المحدد: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'التوقيع $number';
  }

  @override
  String get createNewSignature => 'إنشاء توقيع جديد';

  @override
  String get templateBlank => 'فارغ';

  @override
  String get templateCornell => 'كورنييل';

  @override
  String get templateNotes => 'ملاحظات';

  @override
  String get paperLetter => 'رسالة أمريكي';

  @override
  String get paperLegal => 'قانوني أمريكي';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height مم';
  }

  @override
  String get decreasePageCount => 'تقليل عدد الصفحات';

  @override
  String get increasePageCount => 'زيادة عدد الصفحات';

  @override
  String imageOfTotal(int current, int total) {
    return 'الصورة $current من $total';
  }

  @override
  String get filterOriginal => 'الأصلي';

  @override
  String get filterAuto => 'تلقائي';

  @override
  String get filterDocs => 'مستندات';

  @override
  String get filterColor => 'ألوان';

  @override
  String get filterImage => 'صورة';

  @override
  String get filterSuper => 'فائق';

  @override
  String get filterEnhance => 'تحسين';

  @override
  String get filterEnhance2 => 'تحسين 2';

  @override
  String get filterBlackWhite => 'أبيض وأسود';

  @override
  String get filterBlackWhite2 => 'أبيض وأسود 2';

  @override
  String get filterGray => 'رمادي';

  @override
  String get filterInvert => 'عكس';

  @override
  String get couldNotProcessImage => 'تعذرت معالجة هذه الصورة.';

  @override
  String get couldNotLoadGalleryImages =>
      'تعذر تحميل الصور. تحقق من إذن الوصول إلى الصور وحاول مجددًا.';

  @override
  String get closeAlbums => 'إغلاق الألبومات';

  @override
  String get allImages => 'كل الصور';

  @override
  String get deselectAll => 'إلغاء تحديد الكل';

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get noImagesInAlbum => 'لا توجد صور في هذا الألبوم';

  @override
  String get deselectImage => 'إلغاء تحديد الصورة';

  @override
  String get selectImage => 'تحديد الصورة';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'ترتيب الصفحات المحدد غير صالح.';

  @override
  String get couldNotSafelyReorderPdf =>
      'تعذرت إعادة ترتيب صفحات PDF بأمان. لم يتغير الملف الأصلي.';

  @override
  String get couldNotSavePdf => 'تعذر حفظ PDF. حاول مجددًا.';

  @override
  String brushSizeValue(String size) {
    return 'الفرشاة $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'الممحاة $size';
  }

  @override
  String get eraserActive => 'الممحاة نشطة';

  @override
  String get pdfAnnotatedSuccessfully => 'تمت إضافة التعليقات إلى PDF بنجاح.';

  @override
  String get addAnnotationBeforeSaving => 'أضف تعليقًا توضيحيًا قبل الحفظ.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'تغيرت صفحات PDF أثناء فتح محرر التعليقات التوضيحية.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'تعذر تحميل صفحة PDF رقم $page.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'تعذر إنهاء الصفحة $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'تعذر حفظ PDF المشروح. لم يتغير الملف الأصلي.';

  @override
  String get switchToNavigationMode => 'التبديل إلى وضع التنقل';

  @override
  String get switchToDrawingMode => 'التبديل إلى وضع الرسم';

  @override
  String get signatureLabel => 'التوقيع';

  @override
  String get checkSymbol => 'علامة صح';

  @override
  String get crossSymbol => 'علامة X';

  @override
  String get squareSymbol => 'مربع';

  @override
  String get horizontalLine => 'خط أفقي';

  @override
  String get chooseImage => 'اختر صورة';

  @override
  String get noGalleryImages => 'لم يتم العثور على صور في المعرض.';

  @override
  String get tapToPlaceImage => 'انقر في أي مكان لوضع الصورة';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'تعذر فتح معرض الصور: $error';
  }

  @override
  String get couldNotAddImage => 'تعذرت إضافة هذه الصورة.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'تعذر حفظ PDF. لم يتغير الملف الأصلي.';

  @override
  String get couldNotSaveFilledPdf => 'تعذر حفظ ملف PDF المعبأ.';

  @override
  String get selectedPdfUnavailable => 'ملف PDF المحدد غير متاح.';

  @override
  String get invalidAnnotatedPdf => 'لم ينشئ PDFium ملف PDF صالحًا.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'لم يجتز ملف PDF المشروح التحقق من عدد الصفحات.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'تعذر فتح ملف PDF هذا للتعليق عليه. قد يكون محميًا أو تالفًا.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'تعذر على PDFium حفظ النسخة المشروحة.';

  @override
  String mergedPdfsNotice(int count) {
    return 'تم دمج $count من ملفات PDF بالترتيب المعروض.';
  }

  @override
  String mergeCount(int count) {
    return 'دمج ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'أضف ملفي PDF على الأقل';

  @override
  String get unreadablePdf => 'ملف PDF غير قابل للقراءة';

  @override
  String get readingPdfPages => 'جارٍ قراءة الصفحات…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'لا صفحات',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'يوجد ملف بهذا الاسم بالفعل. حاول مجددًا.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'تعذر حفظ ملف PDF المدمج في التنزيلات.';

  @override
  String get couldNotReadPdfsForMerge =>
      'تعذرت قراءة ملف PDF واحد أو أكثر. قد تكون الملفات تالفة أو محمية بكلمة مرور.';

  @override
  String get selectValidPdfs => 'حدد ملفات PDF صالحة.';

  @override
  String get selectAtLeastTwoPdfsToMerge => 'حدد ملفي PDF على الأقل لدمجهما.';

  @override
  String get pdfSelectedMoreThanOnce => 'تم تحديد ملف PDF أكثر من مرة.';

  @override
  String get invalidMergedPdf => 'المستند المدمج ليس ملف PDF صالحًا.';

  @override
  String pdfNoReadablePages(String name) {
    return 'لا يحتوي «$name» على صفحات قابلة للقراءة.';
  }

  @override
  String get editText => 'تعديل النص';

  @override
  String get scanningPdfForEditableText =>
      'جارٍ فحص PDF بحثًا عن نص قابل للتعديل…';

  @override
  String continueWithCount(int count) {
    return 'متابعة ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'تعذر فتح ملف PDF هذا. قد يكون تالفًا أو محميًا بكلمة مرور.';

  @override
  String get outputFilenameAlreadyUsed =>
      'هناك ملف ناتج آخر يستخدم هذا الاسم بالفعل.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التقسيم إلى $count ملف PDF وحفظها في التنزيلات.',
      few: 'تم التقسيم إلى $count ملفات PDF وحفظها في التنزيلات.',
      two: 'تم التقسيم إلى ملفي PDF وحفظهما في التنزيلات.',
      one: 'تم التقسيم إلى ملف PDF واحد وحفظه في التنزيلات.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'يوجد ملف بهذا الاسم بالفعل.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'تعذر حفظ ملفات PDF المقسمة في التنزيلات.';

  @override
  String get couldNotSplitPdf =>
      'تعذر تقسيم ملف PDF. قد يكون تالفًا أو محميًا.';

  @override
  String get invalidSelectedPageNumber => 'أحد أرقام الصفحات المحددة غير صالح.';

  @override
  String get invalidExtractedPdf => 'المستند المستخرج ليس ملف PDF صالحًا.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: 'تم حفظ $completed ملف PDF بالفعل في التنزيلات.',
      few: 'تم حفظ $completed ملفات PDF بالفعل في التنزيلات.',
      two: 'تم حفظ ملفي PDF بالفعل في التنزيلات.',
      one: 'تم حفظ ملف PDF واحد بالفعل في التنزيلات.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'الصفحات: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'لم يتم تحديد ملفات PDF ناتجة';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'جارٍ الإنشاء $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'تقسيم ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'تعذر تحميل صفحات هذا الملف PDF.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'تعذر حفظ ملف PDF المستخرج في التنزيلات.';

  @override
  String get couldNotExtractPdfPages => 'تعذر استخراج صفحات PDF المحددة.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استخراج $count صفحة محددة من $name.',
      few: 'تم استخراج $count صفحات محددة من $name.',
      two: 'تم استخراج صفحتين محددتين من $name.',
      one: 'تم استخراج صفحة محددة واحدة من $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'تعذر فتح ملف PDF هذا. قد يكون تالفًا أو محميًا.';

  @override
  String get decreaseSplitCount => 'تقليل عدد ملفات PDF';

  @override
  String get increaseSplitCount => 'زيادة عدد ملفات PDF';

  @override
  String get wordDocumentLabel => 'مستند Word';

  @override
  String get imagesLabel => 'الصور';

  @override
  String get editOrDeleteTextBeforeSaving => 'عدّل النص أو احذفه قبل الحفظ.';

  @override
  String get editedPdfPageCountInvalid =>
      'فشل التحقق من عدد صفحات ملف PDF المعدّل.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'تعذر فتح ملف PDF هذا لتحرير النص.';

  @override
  String get couldNotSaveEditedPdf => 'تعذر حفظ ملف PDF المعدّل.';

  @override
  String get convertAction => 'تحويل';

  @override
  String get converting => 'جارٍ التحويل…';

  @override
  String convertSelectedCount(int count) {
    return 'تحويل ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'جارٍ تحويل الصفحة $current من $total';
  }

  @override
  String get couldNotConvertPdf =>
      'تعذر تحويل ملف PDF هذا. يُرجى المحاولة مجددًا.';

  @override
  String get couldNotSaveConvertedImages => 'تعذر حفظ الصور المحوّلة.';

  @override
  String get imageAlreadyExistsDownloads =>
      'توجد صورة بهذا الاسم بالفعل في التنزيلات.';

  @override
  String get selectAtLeastOnePdfPage => 'حدد صفحة PDF واحدة على الأقل.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'تعذر عرض الصفحة $page من ملف PDF.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'تعذر ترميز الصفحة $page من ملف PDF.';
  }

  @override
  String get presentationUnavailable => 'هذا العرض التقديمي غير متاح.';

  @override
  String get unableToOpenPresentation => 'تعذر فتح هذا العرض التقديمي.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'يلزم الوصول إلى وحدة التخزين لعرض العروض التقديمية';

  @override
  String get noPowerPointFilesFound => 'لم يتم العثور على ملفات PowerPoint';

  @override
  String get noMatchingPresentationsFound =>
      'لم يتم العثور على عروض تقديمية مطابقة';

  @override
  String get noCameraAvailable => 'لا توجد كاميرا متاحة.';

  @override
  String get otherCameraUnavailable => 'الكاميرا الأخرى غير متاحة.';

  @override
  String get couldNotSwitchCamera => 'تعذر تبديل الكاميرا. حاول مجددًا.';

  @override
  String get flashUnavailable => 'الفلاش غير متاح.';

  @override
  String get couldNotCaptureImage => 'تعذر التقاط الصورة. حاول مجددًا.';

  @override
  String get captureAtLeastOneImage => 'التقط صورة واحدة على الأقل أولًا.';

  @override
  String get couldNotContinueWithImages => 'تعذر المتابعة بهذه الصور.';

  @override
  String get scannedPages => 'الصفحات الممسوحة ضوئيًا';

  @override
  String get closeCamera => 'إغلاق الكاميرا';

  @override
  String get turnFlashOff => 'إيقاف الفلاش';

  @override
  String get turnFlashOn => 'تشغيل الفلاش';

  @override
  String get hideGrid => 'إخفاء الشبكة';

  @override
  String get showGrid => 'إظهار الشبكة';

  @override
  String get switchCamera => 'تبديل الكاميرا';

  @override
  String get capturePage => 'التقاط الصفحة';

  @override
  String get editSelectedText => 'تعديل النص المحدد';

  @override
  String get deleteSelectedText => 'حذف النص المحدد';

  @override
  String get couldNotExportTextOverlay => 'تعذّر تصدير طبقة النص.';

  @override
  String get wordDocumentUnavailable => 'مستند Word هذا غير متاح.';

  @override
  String get unableToOpenWordDocument => 'تعذّر فتح مستند Word هذا.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'يلزم الوصول إلى مساحة التخزين لعرض مستندات Word';

  @override
  String get noWordDocumentsFound => 'لم يتم العثور على مستندات Word';

  @override
  String get noMatchingWordDocumentsFound =>
      'لم يتم العثور على مستندات Word مطابقة';

  @override
  String permissionRequiredBody(String appName) {
    return 'لقراءة المستندات وتحريرها على جهازك، يرجى السماح لتطبيق $appName بالوصول إلى جميع ملفاتك.';
  }

  @override
  String get feedbackEmailSubject =>
      'ملاحظات أو اقتراحات - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'هل تريد نقل الملفات إلى سلة المحذوفات؟';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'ستبقى الملفات المنقولة إلى سلة المحذوفات لمدة $days يومًا.';
  }

  @override
  String get moveToRecycleBin => 'نقل إلى سلة المحذوفات';

  @override
  String get deletePermanently => 'حذف نهائيًا';

  @override
  String get recycleBinEmptyTitle => 'سلة المحذوفات فارغة';

  @override
  String get recycleBinEmptyDescription =>
      'يمكن استعادة الملفات المحذوفة خلال 30 يومًا من سلة المحذوفات';

  @override
  String get movedToRecycleBin => 'تم النقل إلى سلة المحذوفات';

  @override
  String get fileDeletedPermanently => 'تم حذف الملف نهائيًا';

  @override
  String get couldNotMoveToRecycleBin => 'تعذر نقل الملف إلى سلة المحذوفات.';

  @override
  String get couldNotDeleteFile => 'تعذر حذف الملف.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'سيتم حذف هذا الملف نهائيًا ولا يمكن استعادته.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم متبقٍ',
      many: '$days يومًا متبقيًا',
      few: '$days أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم واحد متبقٍ',
      zero: 'لا أيام متبقية',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return 'تم الحذف في $date';
  }

  @override
  String get deleteConfirmTitle => 'هل أنت متأكد من رغبتك في الحذف؟';

  @override
  String get deleteConfirmMessage =>
      'بمجرد الحذف، لا يمكن استعادة الملف (أو الملفات).';

  @override
  String get restore => 'استعادة';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت استعادة $count ملف',
      many: 'تمت استعادة $count ملفًا',
      few: 'تمت استعادة $count ملفات',
      two: 'تمت استعادة ملفين',
      one: 'تمت استعادة ملف واحد',
      zero: 'لم تتم استعادة أي ملف',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حذف $count ملف نهائيًا',
      many: 'تم حذف $count ملفًا نهائيًا',
      few: 'تم حذف $count ملفات نهائيًا',
      two: 'تم حذف ملفين نهائيًا',
      one: 'تم حذف ملف واحد نهائيًا',
      zero: 'لم يتم حذف أي ملف',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'تعذر استعادة الملف.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'سيتم حذف الملفات الموجودة في سلة المحذوفات نهائيًا بعد $days يومًا.';
  }
}
