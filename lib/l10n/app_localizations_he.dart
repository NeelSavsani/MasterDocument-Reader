// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'אישור';

  @override
  String get yes => 'כן';

  @override
  String get no => 'לא';

  @override
  String get cancel => 'ביטול';

  @override
  String get apply => 'החלה';

  @override
  String get save => 'שמירה';

  @override
  String get done => 'סיום';

  @override
  String get create => 'יצירה';

  @override
  String get next => 'הבא';

  @override
  String get start => 'התחלה';

  @override
  String get back => 'חזרה';

  @override
  String get close => 'סגירה';

  @override
  String get clear => 'ניקוי';

  @override
  String get retry => 'ניסיון חוזר';

  @override
  String get tryAgain => 'נסו שוב';

  @override
  String get open => 'פתיחה';

  @override
  String get share => 'שיתוף';

  @override
  String get details => 'פרטים';

  @override
  String get search => 'חיפוש';

  @override
  String get undo => 'ביטול פעולה';

  @override
  String get redo => 'ביצוע מחדש';

  @override
  String get delete => 'מחיקה';

  @override
  String get duplicate => 'שכפול';

  @override
  String get edit => 'עריכה';

  @override
  String get copy => 'העתקה';

  @override
  String get rotate => 'סיבוב';

  @override
  String get confirm => 'אישור';

  @override
  String get discard => 'השלכה';

  @override
  String get keepEditing => 'המשך עריכה';

  @override
  String get gotIt => 'הבנתי';

  @override
  String get allow => 'אישור גישה';

  @override
  String get openSettings => 'פתיחת הגדרות';

  @override
  String get moreOptions => 'אפשרויות נוספות';

  @override
  String get exitPrompt => 'לצאת מהאפליקציה?';

  @override
  String get permissionRequiredTitle => 'נדרשת הרשאה';

  @override
  String get permissionRequiredBodyBefore =>
      'כדי לקרוא ולערוך מסמכים במכשיר, יש לאפשר ל־';

  @override
  String get permissionRequiredBodyAfter => ' גישה לכל הקבצים שלך';

  @override
  String get couldNotOpenPermissionSettings =>
      'לא ניתן לפתוח את הגדרות ההרשאות של Android';

  @override
  String get languageTitle => 'שפה';

  @override
  String get searchLanguages => 'חיפוש שפות';

  @override
  String get confirmLanguage => 'אישור השפה';

  @override
  String get applyLanguage => 'החלה';

  @override
  String get systemDefault => 'ברירת מחדל';

  @override
  String get systemDefaultSubtitle => 'שימוש בשפת המערכת';

  @override
  String get currentlyApplied => 'נוכחית';

  @override
  String get noMatchingLanguages => 'לא נמצאו שפות תואמות';

  @override
  String get translationComplete => 'תרגום מלא';

  @override
  String get translationPartial => 'תרגום חלקי (טקסט חלופי באנגלית)';

  @override
  String get translationAwaiting => 'טקסט חלופי באנגלית (התרגום ממתין)';

  @override
  String translationAwaitingNotice(String language) {
    return 'תרגום מלא עבור $language עדיין אינו זמין. ממשק האפליקציה יוצג באנגלית עד להוספת משאבי תרגום.';
  }

  @override
  String get allFiles => 'כל הקבצים';

  @override
  String get directories => 'תיקיות';

  @override
  String get settings => 'הגדרות';

  @override
  String get toolsSection => 'כלים';

  @override
  String filesCount(String count) {
    return '$count קבצים';
  }

  @override
  String get accessNeeded => 'נדרשת גישה';

  @override
  String get waitingForStorageAccess => 'ממתינים לגישה לאחסון…';

  @override
  String get allowStorageAccessToCount =>
      'יש לאפשר גישה לאחסון כדי לספור קבצים';

  @override
  String get cameraPermissionRequired => 'נדרשת הרשאה למצלמה';

  @override
  String get cameraPermissionMessage =>
      'יש לאפשר גישה למצלמה בהגדרות כדי לסרוק מסמכים.';

  @override
  String get cameraAccessNeeded => 'נדרשת גישה למצלמה כדי לסרוק מסמכים.';

  @override
  String get couldNotOpenCamera => 'לא ניתן לפתוח את המצלמה. נסו שוב.';

  @override
  String get categoryAll => 'הכול';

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
  String get categoryBookmark => 'סימנייה';

  @override
  String get categoryRecent => 'אחרונים';

  @override
  String get toolImageToPdf => 'המרת תמונה ל־PDF';

  @override
  String get toolScanToPdf => 'סריקה ל־PDF';

  @override
  String get toolCreatePdf => 'יצירת PDF';

  @override
  String get toolPdfToWord => 'המרת PDF ל־Word';

  @override
  String get toolWordToPdf => 'המרת Word ל־PDF';

  @override
  String get toolPdfToImage => 'המרת PDF לתמונה';

  @override
  String get toolPptToPdf => 'המרת PPT ל־PDF';

  @override
  String get toolEditText => 'עריכת טקסט';

  @override
  String get toolAnnotatePdf => 'הוספת הערות ל־PDF';

  @override
  String get toolAddText => 'הוספת טקסט';

  @override
  String get toolFillSignPdf => 'מילוי וחתימה על PDF';

  @override
  String get toolMergePdf => 'מיזוג קובצי PDF';

  @override
  String get toolSplitPdf => 'פיצול PDF';

  @override
  String get toolManagePages => 'ניהול עמודים';

  @override
  String get toolCompressPdf => 'דחיסת PDF';

  @override
  String get sortFiles => 'מיון קבצים';

  @override
  String get sortBy => 'מיון לפי';

  @override
  String get sortOrder => 'סדר';

  @override
  String get sortName => 'שם';

  @override
  String get sortDate => 'תאריך';

  @override
  String get sortFileSize => 'גודל הקובץ';

  @override
  String get sortFileType => 'סוג הקובץ';

  @override
  String get sortAscending => 'סדר עולה';

  @override
  String get sortDescending => 'סדר יורד';

  @override
  String get storageAccessNeededToShowFiles =>
      'נדרשת גישה לאחסון כדי להציג קבצים';

  @override
  String get waitingForAccess => 'ממתינים לגישה…';

  @override
  String get allowStorageAccess => 'מתן גישה לאחסון';

  @override
  String get noRecentFiles => 'אין קבצים אחרונים';

  @override
  String get noBookmarkedFiles => 'אין קבצים עם סימנייה';

  @override
  String noCategoryFilesFound(String category) {
    return 'לא נמצאו קובצי $category';
  }

  @override
  String get searchForFiles => 'חיפוש קבצים...';

  @override
  String get clearSearch => 'ניקוי החיפוש';

  @override
  String get storageAccessNeededToSearch => 'נדרשת גישה לאחסון כדי לחפש קבצים';

  @override
  String get noFilesFound => 'לא נמצאו קבצים';

  @override
  String get noMatchingFiles => 'לא נמצאו קבצים תואמים';

  @override
  String get searchFolders => 'חיפוש תיקיות';

  @override
  String get internalStorage => 'אחסון פנימי';

  @override
  String get storageAccessNeededDirectories =>
      'נדרשת גישה לאחסון כדי להציג תיקיות';

  @override
  String get noMatchingFoldersOrFiles => 'לא נמצאו תיקיות או קבצים תואמים';

  @override
  String get emptyDirectory => 'אין כאן תיקיות או מסמכים';

  @override
  String get generalSection => 'כללי';

  @override
  String get othersSection => 'אחרים';

  @override
  String get appTheme => 'ערכת נושא של האפליקציה';

  @override
  String get appLanguage => 'שפת האפליקציה';

  @override
  String get rateUs => 'דרגו אותנו';

  @override
  String get feedbackOrSuggestions => 'משוב או הצעות';

  @override
  String get moreApps => 'אפליקציות נוספות';

  @override
  String get privacyAndPolicy => 'פרטיות ומדיניות';

  @override
  String get shareApp => 'שיתוף האפליקציה';

  @override
  String get searchSettings => 'חיפוש בהגדרות...';

  @override
  String get closeSearch => 'סגירת החיפוש';

  @override
  String get noMatchingSettings => 'לא נמצאו הגדרות תואמות';

  @override
  String get themeSystemDefault => 'ברירת מחדל של המערכת';

  @override
  String get themeLight => 'בהיר';

  @override
  String get themeDark => 'כהה';

  @override
  String get applyTheme => 'החלת ערכת הנושא';

  @override
  String get unableOpenFileAccessSettings =>
      'לא ניתן לפתוח את הגדרות הגישה לקבצים של Android.';

  @override
  String get noEmailAppAvailable => 'אין אפליקציית דוא״ל זמינה במכשיר הזה.';

  @override
  String get unableOpenEmailApp => 'לא ניתן לפתוח את אפליקציית הדוא״ל.';

  @override
  String get selectAFile => 'בחירת קובץ';

  @override
  String get searchPdfs => 'חיפוש קובצי PDF';

  @override
  String get searchWordDocuments => 'חיפוש מסמכי Word';

  @override
  String get searchPowerPointFiles => 'חיפוש קובצי PowerPoint';

  @override
  String get couldNotAccessDeviceFiles => 'לא ניתן לגשת לקובצי המכשיר.';

  @override
  String get couldNotScanEditableText =>
      'לא ניתן לסרוק את ה־PDF הזה כדי למצוא טקסט שניתן לעריכה.';

  @override
  String get noEditingTextFound => 'לא נמצא טקסט לעריכה. יש לבחור קובץ אחר.';

  @override
  String get couldNotOpenManagePages =>
      'לא ניתן לפתוח את ה־PDF הזה לניהול עמודים.';

  @override
  String get couldNotOpenAnnotate => 'לא ניתן לפתוח את ה־PDF הזה להוספת הערות.';

  @override
  String get couldNotOpenFillSign =>
      'לא ניתן לפתוח את ה־PDF הזה למילוי ולחתימה.';

  @override
  String get couldNotOpenAddText => 'לא ניתן לפתוח את ה־PDF הזה לעריכה.';

  @override
  String get pdfPagesUpdatedNotice =>
      'עמודי ה־PDF עודכנו ונשמרו בתיקיית ההורדות.';

  @override
  String get fileName => 'שם הקובץ';

  @override
  String get enterFileName => 'הזנת שם הקובץ';

  @override
  String get validPdfFilename => 'יש להזין שם קובץ PDF תקין.';

  @override
  String get clearFilename => 'ניקוי שם הקובץ';

  @override
  String get pageSize => 'גודל העמוד';

  @override
  String get pageColor => 'צבע העמוד';

  @override
  String get orientation => 'כיוון';

  @override
  String get pageCount => 'מספר העמודים';

  @override
  String get portrait => 'לאורך';

  @override
  String get landscape => 'לרוחב';

  @override
  String get addPage => 'הוספת עמוד';

  @override
  String get addText => 'הוספת טקסט';

  @override
  String get addImage => 'הוספת תמונה';

  @override
  String get annotate => 'הוספת הערה';

  @override
  String get fillAndSign => 'מילוי וחתימה';

  @override
  String get closeEditor => 'סגירת העורך';

  @override
  String get help => 'עזרה';

  @override
  String get createPdf => 'יצירת PDF';

  @override
  String get addSelectedImages => 'הוספת התמונות שנבחרו';

  @override
  String get useSignature => 'שימוש בחתימה';

  @override
  String get tapToAddSymbol => 'יש להקיש בכל מקום כדי להוסיף סמל';

  @override
  String get textCopied => 'הטקסט הועתק ללוח';

  @override
  String get pdfEditedSuccessfully => 'ה־PDF נערך בהצלחה';

  @override
  String get pdfFilledSignedSuccessfully => 'ה־PDF מולא ונחתם בהצלחה';

  @override
  String get enterText => 'הזנת טקסט';

  @override
  String get autoFit => 'התאמה אוטומטית';

  @override
  String get bold => 'מודגש';

  @override
  String get italic => 'נטוי';

  @override
  String get underline => 'קו תחתון';

  @override
  String get strikethrough => 'קו חוצה';

  @override
  String get chooseColor => 'בחירת צבע';

  @override
  String get useColor => 'שימוש בצבע';

  @override
  String get customColor => 'צבע מותאם אישית';

  @override
  String get eraser => 'מחק';

  @override
  String get clearAnnotationsOnPage => 'ניקוי ההערות בעמוד הזה';

  @override
  String get smallSize => 'גודל קטן';

  @override
  String get mediumSize => 'גודל בינוני';

  @override
  String get largeSize => 'גודל גדול';

  @override
  String get lowQuality => 'איכות נמוכה';

  @override
  String get goodQuality => 'איכות טובה';

  @override
  String get bestQuality => 'האיכות הטובה ביותר';

  @override
  String get customRange => 'טווח מותאם אישית';

  @override
  String get customRangeSubtitle => 'פיצול לפי טווח מותאם אישית';

  @override
  String get fixedRange => 'טווח קבוע';

  @override
  String get fixedRangeSubtitle => 'פיצול לפי מרווח עמודים קבוע';

  @override
  String get addPdfs => 'הוספת קובצי PDF';

  @override
  String removeItem(String name) {
    return 'הסרת $name';
  }

  @override
  String get removeOutput => 'הסרת הפלט';

  @override
  String get editFilename => 'עריכת שם הקובץ';

  @override
  String renameType(String fileType) {
    return 'שינוי שם $fileType';
  }

  @override
  String get backToDashboard => 'חזרה ללוח הבקרה';

  @override
  String get viewLocally => 'צפייה מקומית';

  @override
  String get compress => 'דחיסה';

  @override
  String get compressingPdf => 'ה־PDF נדחס...';

  @override
  String get convertToWord => 'המרה ל־Word';

  @override
  String get convertToPdf => 'המרה ל־PDF';

  @override
  String get viewOptions => 'אפשרויות תצוגה';

  @override
  String get goToPage => 'מעבר לעמוד';

  @override
  String get printAction => 'הדפסה';

  @override
  String get presentInFullscreen => 'הצגה במסך מלא';

  @override
  String get exitPresentation => 'יציאה מהמצגת';

  @override
  String get searchInDocument => 'חיפוש במסמך';

  @override
  String get searchInPdf => 'חיפוש ב־PDF';

  @override
  String get searchInPresentation => 'חיפוש במצגת';

  @override
  String get storagePath => 'נתיב האחסון';

  @override
  String get lastModified => 'שינוי אחרון';

  @override
  String get lastViewed => 'צפייה אחרונה';

  @override
  String get unableToOpenFile => 'לא ניתן לפתוח את הקובץ הזה.';

  @override
  String get unableToShareFile => 'לא ניתן לשתף את הקובץ הזה.';

  @override
  String get unableToUpdateBookmark => 'לא ניתן לעדכן את הסימנייה.';

  @override
  String get sharingNotAvailable => 'השיתוף אינו זמין במכשיר הזה.';

  @override
  String get printingNotAvailablePdf => 'הדפסת PDF זמינה ב־Android.';

  @override
  String get sharingNotAvailablePdf => 'שיתוף PDF זמין ב־Android.';

  @override
  String get printingNotAvailableExcel => 'הדפסת קובצי Excel עדיין אינה זמינה.';

  @override
  String get printingNotAvailablePpt =>
      'הדפסת קובצי PowerPoint עדיין אינה זמינה.';

  @override
  String get printingNotAvailableTxt => 'הדפסת קובצי טקסט עדיין אינה זמינה.';

  @override
  String get printingNotAvailableWord => 'הדפסת מסמכי Word עדיין אינה זמינה.';

  @override
  String get couldNotSaveConvertedPdf => 'לא ניתן לשמור את ה־PDF שהומר.';

  @override
  String get crop => 'חיתוך';

  @override
  String get doodle => 'ציור';

  @override
  String get textTool => 'טקסט';

  @override
  String get leftLabel => 'שמאל';

  @override
  String get rightLabel => 'ימין';

  @override
  String get removePage => 'הסרת עמוד';

  @override
  String addPagesCount(int count) {
    return 'הוספת $count עמודים';
  }

  @override
  String get couldNotLoadImage => 'לא ניתן לטעון את התמונה.';

  @override
  String get couldNotCropImages => 'לא ניתן לחתוך את התמונות שנבחרו.';

  @override
  String get couldNotExportDoodle => 'לא ניתן לייצא את הציור.';

  @override
  String get couldNotFinishProcessingImages =>
      'לא ניתן לסיים את עיבוד התמונות.';

  @override
  String get couldNotOpenDoodleEditor => 'לא ניתן לפתוח את עורך הציורים.';

  @override
  String get couldNotOpenTextEditor => 'לא ניתן לפתוח את עורך הטקסט.';
}
