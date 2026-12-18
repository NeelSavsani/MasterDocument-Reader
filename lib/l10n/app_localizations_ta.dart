// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'சரி';

  @override
  String get yes => 'ஆம்';

  @override
  String get no => 'இல்லை';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String get apply => 'பயன்படுத்து';

  @override
  String get save => 'சேமி';

  @override
  String get done => 'முடிந்தது';

  @override
  String get create => 'உருவாக்கு';

  @override
  String get next => 'அடுத்து';

  @override
  String get start => 'தொடங்கு';

  @override
  String get back => 'பின்செல்';

  @override
  String get close => 'மூடு';

  @override
  String get clear => 'அழி';

  @override
  String get retry => 'மீண்டும் முயற்சி செய்';

  @override
  String get tryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get open => 'திற';

  @override
  String get share => 'பகிர்';

  @override
  String get details => 'விவரங்கள்';

  @override
  String get search => 'தேடு';

  @override
  String get undo => 'செயல்தவிர்';

  @override
  String get redo => 'மீண்டும் செய்';

  @override
  String get delete => 'நீக்கு';

  @override
  String get duplicate => 'நகலெடு';

  @override
  String get edit => 'திருத்து';

  @override
  String get copy => 'நகல் எடு';

  @override
  String get rotate => 'சுழற்று';

  @override
  String get confirm => 'உறுதி செய்';

  @override
  String get discard => 'நிராகரி';

  @override
  String get keepEditing => 'திருத்தத்தைத் தொடர்';

  @override
  String get gotIt => 'புரிந்தது';

  @override
  String get allow => 'அனுமதி';

  @override
  String get openSettings => 'அமைப்புகளைத் திற';

  @override
  String get moreOptions => 'மேலும் விருப்பங்கள்';

  @override
  String get exitPrompt => 'நிச்சயமாக வெளியேற விரும்புகிறீர்களா?';

  @override
  String get permissionRequiredTitle => 'அனுமதி தேவை';

  @override
  String get permissionRequiredBodyBefore =>
      'உங்கள் சாதனத்தில் ஆவணங்களைப் படிக்கவும் திருத்தவும், தயவுசெய்து ';

  @override
  String get permissionRequiredBodyAfter =>
      ' உங்கள் எல்லா கோப்புகளையும் அணுக அனுமதிக்கவும்';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android அனுமதி அமைப்புகளைத் திறக்க முடியவில்லை';

  @override
  String get languageTitle => 'மொழி';

  @override
  String get searchLanguages => 'மொழிகளைத் தேடு';

  @override
  String get confirmLanguage => 'மொழியை உறுதிப்படுத்து';

  @override
  String get applyLanguage => 'பயன்படுத்து';

  @override
  String get systemDefault => 'இயல்புநிலை';

  @override
  String get systemDefaultSubtitle => 'கணினி மொழியைப் பயன்படுத்து';

  @override
  String get currentlyApplied => 'தற்போதையது';

  @override
  String get noMatchingLanguages => 'பொருந்தும் மொழிகள் இல்லை';

  @override
  String get translationComplete => 'முழு மொழிபெயர்ப்பு';

  @override
  String get translationPartial => 'பகுதி மொழிபெயர்ப்பு (ஆங்கில மாற்று)';

  @override
  String get translationAwaiting => 'ஆங்கில மாற்று (மொழிபெயர்ப்பு நிலுவையில்)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language மொழிக்கான முழு மொழிபெயர்ப்பு இன்னும் கிடைக்கவில்லை. மொழிபெயர்ப்பு சேர்க்கப்படும் வரை ஆங்கிலத்தில் காண்பிக்கப்படும்.';
  }

  @override
  String get allFiles => 'அனைத்து கோப்புகள்';

  @override
  String get directories => 'கோப்புறைகள்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get toolsSection => 'கருவிகள்';

  @override
  String filesCount(String count) {
    return '$count கோப்புகள்';
  }

  @override
  String get accessNeeded => 'அனுமதி தேவை';

  @override
  String get waitingForStorageAccess => 'சேமிப்பக அணுகலுக்காக காத்திருக்கிறது…';

  @override
  String get allowStorageAccessToCount =>
      'கோப்புகளை எண்ண சேமிப்பக அணுகலை அனுமதிக்கவும்';

  @override
  String get cameraPermissionRequired => 'கேமரா அனுமதி தேவை';

  @override
  String get cameraPermissionMessage =>
      'ஆவணங்களை ஸ்கேன் செய்ய அமைப்புகளில் கேமரா அனுமதியை அளிக்கவும்.';

  @override
  String get cameraAccessNeeded => 'ஆவணங்களை ஸ்கேன் செய்ய கேமரா அணுகல் தேவை.';

  @override
  String get couldNotOpenCamera =>
      'கேமராவைத் திறக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get categoryAll => 'அனைத்தும்';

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
  String get categoryBookmark => 'புக்மார்க்';

  @override
  String get categoryRecent => 'சமீபத்தியவை';

  @override
  String get toolImageToPdf => 'படம் -> PDF';

  @override
  String get toolScanToPdf => 'ஸ்கேன் -> PDF';

  @override
  String get toolCreatePdf => 'PDF உருவாக்கு';

  @override
  String get toolPdfToWord => 'PDF -> Word';

  @override
  String get toolWordToPdf => 'Word -> PDF';

  @override
  String get toolPdfToImage => 'PDF -> படம்';

  @override
  String get toolPptToPdf => 'PPT -> PDF';

  @override
  String get toolEditText => 'உரையைத் திருத்து';

  @override
  String get toolAnnotatePdf => 'PDF குறிப்பு';

  @override
  String get toolAddText => 'உரை சேர்';

  @override
  String get toolFillSignPdf => 'PDF நிரப்பு & கையொப்பமிடு';

  @override
  String get toolMergePdf => 'PDF இணை';

  @override
  String get toolSplitPdf => 'PDF பிரி';

  @override
  String get toolManagePages => 'பக்கங்களை நிர்வகி';

  @override
  String get toolCompressPdf => 'PDF சுருக்கு';

  @override
  String get sortFiles => 'கோப்புகளை வரிசைப்படுத்து';

  @override
  String get sortBy => 'வரிசைப்படுத்து';

  @override
  String get sortOrder => 'வரிசை';

  @override
  String get sortName => 'பெயர்';

  @override
  String get sortDate => 'தேதி';

  @override
  String get sortFileSize => 'கோப்பு அளவு';

  @override
  String get sortFileType => 'கோப்பு வகை';

  @override
  String get sortAscending => 'ஏறுவரிசை';

  @override
  String get sortDescending => 'இறங்குவரிசை';

  @override
  String get storageAccessNeededToShowFiles =>
      'கோப்புகளைக் காட்ட சேமிப்பக அனுமதி தேவை';

  @override
  String get waitingForAccess => 'அனுமதிக்காக காத்திருக்கிறது…';

  @override
  String get allowStorageAccess => 'சேமிப்பக அணுகலை அனுமதி';

  @override
  String get noRecentFiles => 'சமீபத்திய கோப்புகள் இல்லை';

  @override
  String get noBookmarkedFiles => 'புக்மார்க் கோப்புகள் இல்லை';

  @override
  String noCategoryFilesFound(String category) {
    return '$category கோப்புகள் எதுவும் இல்லை';
  }

  @override
  String get searchForFiles => 'கோப்புகளைத் தேடு...';

  @override
  String get clearSearch => 'தேடலை அழி';

  @override
  String get storageAccessNeededToSearch =>
      'கோப்புகளைத் தேட சேமிப்பக அனுமதி தேவை';

  @override
  String get noFilesFound => 'கோப்புகள் இல்லை';

  @override
  String get noMatchingFiles => 'பொருந்தும் கோப்புகள் இல்லை';

  @override
  String get searchFolders => 'கோப்புறைகளைத் தேடு';

  @override
  String get internalStorage => 'உள்ளக சேமிப்பகம்';

  @override
  String get storageAccessNeededDirectories =>
      'கோப்புறைகளைக் காட்ட சேமிப்பக அனுமதி தேவை';

  @override
  String get noMatchingFoldersOrFiles =>
      'பொருந்தும் கோப்புறைகள் அல்லது கோப்புகள் இல்லை';

  @override
  String get emptyDirectory => 'இங்கே கோப்புறைகள் அல்லது ஆவணங்கள் இல்லை';

  @override
  String get generalSection => 'பொது';

  @override
  String get othersSection => 'மற்றவை';

  @override
  String get appTheme => 'ஆப் தீம்';

  @override
  String get appLanguage => 'ஆப் மொழி';

  @override
  String get rateUs => 'மதிப்பிடுங்கள்';

  @override
  String get feedbackOrSuggestions => 'கருத்துகள் அல்லது பரிந்துரைகள்';

  @override
  String get moreApps => 'மேலும் செயலிகள்';

  @override
  String get privacyAndPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get shareApp => 'செயலியைப் பகிர்';

  @override
  String get searchSettings => 'அமைப்புகளைத் தேடு...';

  @override
  String get closeSearch => 'தேடலை மூடு';

  @override
  String get noMatchingSettings => 'பொருந்தும் அமைப்புகள் இல்லை';

  @override
  String get themeSystemDefault => 'கணினி இயல்புநிலை';

  @override
  String get themeLight => 'ஒளி';

  @override
  String get themeDark => 'இருள்';

  @override
  String get applyTheme => 'தீமைப் பயன்படுத்து';

  @override
  String get unableOpenFileAccessSettings =>
      'Android கோப்பு அணுகல் அமைப்புகளைத் திறக்க முடியவில்லை.';

  @override
  String get noEmailAppAvailable => 'இந்த சாதனத்தில் மின்னஞ்சல் செயலி இல்லை.';

  @override
  String get unableOpenEmailApp => 'மின்னஞ்சல் செயலியைத் திறக்க முடியவில்லை.';

  @override
  String get selectAFile => 'ஒரு கோப்பைத் தேர்ந்தெடு';

  @override
  String get searchPdfs => 'PDF-களைத் தேடு';

  @override
  String get searchWordDocuments => 'Word ஆவணங்களைத் தேடு';

  @override
  String get searchPowerPointFiles => 'PowerPoint கோப்புகளைத் தேடு';

  @override
  String get couldNotAccessDeviceFiles => 'சாதன கோப்புகளை அணுக முடியவில்லை.';

  @override
  String get couldNotScanEditableText =>
      'திருத்தக்கூடிய உரைக்காக இந்த PDF-ஐ ஸ்கேன் செய்ய முடியவில்லை.';

  @override
  String get noEditingTextFound =>
      'திருத்தக்கூடிய உரை எதுவும் இல்லை. வேறு கோப்பைத் தேர்ந்தெடுக்கவும்';

  @override
  String get couldNotOpenManagePages =>
      'பக்கங்களை நிர்வகிக்க இந்த PDF-ஐத் திறக்க முடியவில்லை.';

  @override
  String get couldNotOpenAnnotate =>
      'குறிப்பு சேர்க்க இந்த PDF-ஐத் திறக்க முடியவில்லை.';

  @override
  String get couldNotOpenFillSign =>
      'நிரப்ப மற்றும் கையொப்பமிட இந்த PDF-ஐத் திறக்க முடியவில்லை.';

  @override
  String get couldNotOpenAddText => 'திருத்த இந்த PDF-ஐத் திறக்க முடியவில்லை.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF பக்கங்கள் புதுப்பிக்கப்பட்டு Downloads-இல் சேமிக்கப்பட்டன.';

  @override
  String get fileName => 'கோப்பு பெயர்';

  @override
  String get enterFileName => 'கோப்பு பெயரை உள்ளிடவும்';

  @override
  String get validPdfFilename => 'சரியான PDF கோப்பு பெயரை உள்ளிடவும்.';

  @override
  String get clearFilename => 'கோப்பு பெயரை அழி';

  @override
  String get pageSize => 'பக்க அளவு';

  @override
  String get pageColor => 'பக்க நிறம்';

  @override
  String get orientation => 'திசை';

  @override
  String get pageCount => 'பக்க எண்ணிக்கை';

  @override
  String get portrait => 'செங்குத்து';

  @override
  String get landscape => 'கிடைமட்டம்';

  @override
  String get addPage => 'பக்கம் சேர்';

  @override
  String get addText => 'உரை சேர்';

  @override
  String get addImage => 'படம் சேர்';

  @override
  String get annotate => 'குறிப்பு';

  @override
  String get fillAndSign => 'நிரப்பு & கையொப்பம்';

  @override
  String get closeEditor => 'திருத்தியை மூடு';

  @override
  String get help => 'உதவி';

  @override
  String get createPdf => 'PDF உருவாக்கு';

  @override
  String get addSelectedImages => 'தேர்ந்தெடுத்த படங்களைச் சேர்';

  @override
  String get useSignature => 'கையொப்பத்தைப் பயன்படுத்து';

  @override
  String get tapToAddSymbol => 'குறியீடு சேர்க்க எங்கேனும் தட்டவும்';

  @override
  String get textCopied => 'உரை கிளிப்போர்டில் நகலெடுக்கப்பட்டது';

  @override
  String get pdfEditedSuccessfully => 'PDF வெற்றிகரமாகத் திருத்தப்பட்டது';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF வெற்றிகரமாக நிரப்பப்பட்டு கையொப்பமிடப்பட்டது';

  @override
  String get enterText => 'உரையை உள்ளிடவும்';

  @override
  String get autoFit => 'தானியங்கி பொருத்தம்';

  @override
  String get bold => 'தடிமன்';

  @override
  String get italic => 'சாய்வு';

  @override
  String get underline => 'அடிக்கோடு';

  @override
  String get strikethrough => 'குறுக்குக்கோடு';

  @override
  String get chooseColor => 'நிறம் தேர்ந்தெடு';

  @override
  String get useColor => 'நிறத்தைப் பயன்படுத்து';

  @override
  String get customColor => 'தனிப்பயன் நிறம்';

  @override
  String get eraser => 'அழிப்பான்';

  @override
  String get clearAnnotationsOnPage =>
      'இந்த பக்கத்தின் அனைத்து குறிப்புகளையும் அழி';

  @override
  String get smallSize => 'சிறிய அளவு';

  @override
  String get mediumSize => 'நடுத்தர அளவு';

  @override
  String get largeSize => 'பெரிய அளவு';

  @override
  String get lowQuality => 'குறைந்த தரம்';

  @override
  String get goodQuality => 'நல்ல தரம்';

  @override
  String get bestQuality => 'சிறந்த தரம்';

  @override
  String get customRange => 'தனிப்பயன் வரம்பு';

  @override
  String get customRangeSubtitle => 'தனிப்பயன் வரம்பு மூலம் பிரி';

  @override
  String get fixedRange => 'நிலையான வரம்பு';

  @override
  String get fixedRangeSubtitle => 'நிலையான பக்க இடைவெளியால் பிரி';

  @override
  String get addPdfs => 'PDF-களைச் சேர்';

  @override
  String removeItem(String name) {
    return '$name-ஐ நீக்கு';
  }

  @override
  String get removeOutput => 'வெளியீட்டை நீக்கு';

  @override
  String get editFilename => 'கோப்பு பெயரைத் திருத்து';

  @override
  String renameType(String fileType) {
    return '$fileType பெயர் மாற்று';
  }

  @override
  String get backToDashboard => 'முகப்புக்குத் திரும்பு';

  @override
  String get viewLocally => 'உள்ளூரில் காண்க';

  @override
  String get compress => 'சுருக்கு';

  @override
  String get compressingPdf => 'PDF சுருக்கப்படுகிறது...';

  @override
  String get convertToWord => 'Word-ஆக மாற்று';

  @override
  String get convertToPdf => 'PDF-ஆக மாற்று';

  @override
  String get viewOptions => 'காட்சி விருப்பங்கள்';

  @override
  String get goToPage => 'பக்கத்திற்குச் செல்';

  @override
  String get printAction => 'அச்சிடு';

  @override
  String get presentInFullscreen => 'முழுத்திரையில் காட்டு';

  @override
  String get exitPresentation => 'வழங்கலை நிறுத்து';

  @override
  String get searchInDocument => 'ஆவணத்தில் தேடு';

  @override
  String get searchInPdf => 'PDF-இல் தேடு';

  @override
  String get searchInPresentation => 'வழங்கலில் தேடு';

  @override
  String get storagePath => 'சேமிப்பகப் பாதை';

  @override
  String get lastModified => 'கடைசியாக மாற்றியது';

  @override
  String get lastViewed => 'கடைசியாக பார்த்தது';

  @override
  String get unableToOpenFile => 'இந்த கோப்பைத் திறக்க முடியவில்லை.';

  @override
  String get unableToShareFile => 'இந்த கோப்பைப் பகிர முடியவில்லை.';

  @override
  String get unableToUpdateBookmark =>
      'புக்மார்க்கைப் புதுப்பிக்க முடியவில்லை.';

  @override
  String get sharingNotAvailable => 'இந்த சாதனத்தில் பகிர்வு வசதி இல்லை.';

  @override
  String get printingNotAvailablePdf => 'PDF அச்சிடல் Android-இல் கிடைக்கிறது.';

  @override
  String get sharingNotAvailablePdf => 'PDF பகிர்வு Android-இல் கிடைக்கிறது.';

  @override
  String get printingNotAvailableExcel =>
      'Excel கோப்புகளை அச்சிடுதல் இன்னும் கிடைக்கவில்லை.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint கோப்புகளை அச்சிடுதல் இன்னும் கிடைக்கவில்லை.';

  @override
  String get printingNotAvailableTxt =>
      'உரை கோப்புகளை அச்சிடுதல் இன்னும் கிடைக்கவில்லை.';

  @override
  String get printingNotAvailableWord =>
      'Word ஆவணங்களை அச்சிடுதல் இன்னும் கிடைக்கவில்லை.';

  @override
  String get couldNotSaveConvertedPdf =>
      'மாற்றப்பட்ட PDF-ஐ சேமிக்க முடியவில்லை.';

  @override
  String get crop => 'வெட்டு';

  @override
  String get doodle => 'வரைதல்';

  @override
  String get textTool => 'உரை';

  @override
  String get leftLabel => 'இடது';

  @override
  String get rightLabel => 'வலது';

  @override
  String get removePage => 'பக்கத்தை நீக்கு';

  @override
  String addPagesCount(int count) {
    return '$count பக்கங்கள் சேர்';
  }

  @override
  String get couldNotLoadImage => 'இந்தப் படத்தை ஏற்ற முடியவில்லை.';

  @override
  String get couldNotCropImages => 'தேர்ந்தெடுத்த படங்களை வெட்ட முடியவில்லை.';

  @override
  String get couldNotExportDoodle => 'வரைபடத்தை ஏற்றுமதி செய்ய முடியவில்லை.';

  @override
  String get couldNotFinishProcessingImages =>
      'படச் செயலாக்கத்தை முடிக்க முடியவில்லை.';

  @override
  String get couldNotOpenDoodleEditor =>
      'வரைதல் திருத்தியைத் திறக்க முடியவில்லை.';

  @override
  String get couldNotOpenTextEditor => 'உரை திருத்தியைத் திறக்க முடியவில்லை.';
}
