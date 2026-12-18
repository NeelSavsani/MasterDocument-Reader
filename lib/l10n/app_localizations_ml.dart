// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ശരി';

  @override
  String get yes => 'അതെ';

  @override
  String get no => 'അല്ല';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get apply => 'പ്രയോഗിക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get done => 'പൂർത്തിയായി';

  @override
  String get create => 'സൃഷ്ടിക്കുക';

  @override
  String get next => 'അടുത്തത്';

  @override
  String get start => 'ആരംഭിക്കുക';

  @override
  String get back => 'പിന്നോട്ട്';

  @override
  String get close => 'അടയ്ക്കുക';

  @override
  String get clear => 'മായ്ക്കുക';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get open => 'തുറക്കുക';

  @override
  String get share => 'പങ്കിടുക';

  @override
  String get details => 'വിവരങ്ങൾ';

  @override
  String get search => 'തിരയുക';

  @override
  String get undo => 'പഴയപടിയാക്കുക';

  @override
  String get redo => 'വീണ്ടും ചെയ്യുക';

  @override
  String get delete => 'ഇല്ലാതാക്കുക';

  @override
  String get duplicate => 'ഡ്യൂപ്ലിക്കേറ്റ്';

  @override
  String get edit => 'എഡിറ്റ് ചെയ്യുക';

  @override
  String get copy => 'പകർത്തുക';

  @override
  String get rotate => 'തിരിക്കുക';

  @override
  String get confirm => 'സ്ഥിരീകരിക്കുക';

  @override
  String get discard => 'ഒഴിവാക്കുക';

  @override
  String get keepEditing => 'എഡിറ്റിംഗ് തുടരുക';

  @override
  String get gotIt => 'മനസ്സിലായി';

  @override
  String get allow => 'അനുവദിക്കുക';

  @override
  String get openSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get moreOptions => 'കൂടുതൽ ഓപ്ഷനുകൾ';

  @override
  String get exitPrompt => 'തീർച്ചയായും പുറത്തുകടക്കണോ?';

  @override
  String get permissionRequiredTitle => 'അനുമതി ആവശ്യമാണ്';

  @override
  String get permissionRequiredBodyBefore =>
      'നിങ്ങളുടെ ഉപകരണത്തിൽ രേഖകൾ വായിക്കാനും എഡിറ്റ് ചെയ്യാനും, ദയവായി ';

  @override
  String get permissionRequiredBodyAfter =>
      '-ന് എല്ലാ ഫയലുകളിലേക്കും പ്രവേശനം നൽകുക';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android അനുമതി ക്രമീകരണങ്ങൾ തുറക്കാനായില്ല';

  @override
  String get languageTitle => 'ഭാഷ';

  @override
  String get searchLanguages => 'ഭാഷകൾ തിരയുക';

  @override
  String get confirmLanguage => 'ഭാഷ സ്ഥിരീകരിക്കുക';

  @override
  String get applyLanguage => 'പ്രയോഗിക്കുക';

  @override
  String get systemDefault => 'ഡിഫോൾട്ട്';

  @override
  String get systemDefaultSubtitle => 'സിസ്റ്റം ഭാഷ ഉപയോഗിക്കുക';

  @override
  String get currentlyApplied => 'നിലവിലുള്ളത്';

  @override
  String get noMatchingLanguages => 'പൊരുത്തപ്പെടുന്ന ഭാഷകളൊന്നുമില്ല';

  @override
  String get translationComplete => 'പൂർണ്ണ വിവർത്തനം';

  @override
  String get translationPartial => 'ഭാഗിക വിവർത്തനം (ഇംഗ്ലീഷ് ഫാൾബാക്ക്)';

  @override
  String get translationAwaiting =>
      'ഇംഗ്ലീഷ് ഫാൾബാക്ക് (വിവർത്തനം കാത്തിരിക്കുന്നു)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language ഭാഷയ്ക്കുള്ള പൂർണ്ണ വിവർത്തനം ഇതുവരെ ലഭ്യമല്ല. വിവർത്തനങ്ങൾ ചേർക്കുന്നത് വരെ ഇന്റർഫേസ് ഇംഗ്ലീഷിൽ ആയിരിക്കും.';
  }

  @override
  String get allFiles => 'എല്ലാ ഫയലുകളും';

  @override
  String get directories => 'ഫോൾഡറുകൾ';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get toolsSection => 'ടൂളുകൾ';

  @override
  String filesCount(String count) {
    return '$count ഫയലുകൾ';
  }

  @override
  String get accessNeeded => 'പ്രവേശനം ആവശ്യമാണ്';

  @override
  String get waitingForStorageAccess =>
      'സ്റ്റോറേജ് പ്രവേശനത്തിനായി കാത്തിരിക്കുന്നു…';

  @override
  String get allowStorageAccessToCount =>
      'ഫയലുകൾ എണ്ണാൻ സ്റ്റോറേജ് അനുമതി നൽകുക';

  @override
  String get cameraPermissionRequired => 'ക്യാമറ അനുമതി ആവശ്യമാണ്';

  @override
  String get cameraPermissionMessage =>
      'രേഖകൾ സ്കാൻ ചെയ്യാൻ ക്രമീകരണങ്ങളിൽ ക്യാമറ അനുമതി നൽകുക.';

  @override
  String get cameraAccessNeeded =>
      'രേഖകൾ സ്കാൻ ചെയ്യാൻ ക്യാമറ ആക്സസ് ആവശ്യമാണ്.';

  @override
  String get couldNotOpenCamera => 'ക്യാമറ തുറക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get categoryAll => 'എല്ലാം';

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
  String get categoryBookmark => 'ബുക്ക്‌മാർക്ക്';

  @override
  String get categoryRecent => 'സമീപകാല';

  @override
  String get toolImageToPdf => 'ചിത്രത്തിൽ നിന്ന് PDF';

  @override
  String get toolScanToPdf => 'സ്കാനിൽ നിന്ന് PDF';

  @override
  String get toolCreatePdf => 'PDF സൃഷ്ടിക്കുക';

  @override
  String get toolPdfToWord => 'PDF നിന്ന് Word';

  @override
  String get toolWordToPdf => 'Word നിന്ന് PDF';

  @override
  String get toolPdfToImage => 'PDF നിന്ന് ചിത്രം';

  @override
  String get toolPptToPdf => 'PPT നിന്ന് PDF';

  @override
  String get toolEditText => 'ടെക്സ്റ്റ് എഡിറ്റ്';

  @override
  String get toolAnnotatePdf => 'PDF കുറിപ്പ്';

  @override
  String get toolAddText => 'ടെക്സ്റ്റ് ചേർക്കുക';

  @override
  String get toolFillSignPdf => 'PDF പൂരിപ്പിച്ച് ഒപ്പിടുക';

  @override
  String get toolMergePdf => 'PDF ലയിപ്പിക്കുക';

  @override
  String get toolSplitPdf => 'PDF വിഭജിക്കുക';

  @override
  String get toolManagePages => 'പേജുകൾ നിയന്ത്രിക്കുക';

  @override
  String get toolCompressPdf => 'PDF കംപ്രസ് ചെയ്യുക';

  @override
  String get sortFiles => 'ഫയലുകൾ ക്രമീകരിക്കുക';

  @override
  String get sortBy => 'ക്രമീകരിക്കേണ്ട വിധം';

  @override
  String get sortOrder => 'ക്രമം';

  @override
  String get sortName => 'പേര്';

  @override
  String get sortDate => 'തീയതി';

  @override
  String get sortFileSize => 'ഫയൽ വലുപ്പം';

  @override
  String get sortFileType => 'ഫയൽ തരം';

  @override
  String get sortAscending => 'ആരോഹണം';

  @override
  String get sortDescending => 'അവരോഹണം';

  @override
  String get storageAccessNeededToShowFiles =>
      'ഫയലുകൾ കാണിക്കാൻ സ്റ്റോറേജ് അനുമതി ആവശ്യമാണ്';

  @override
  String get waitingForAccess => 'അനുമതിക്കായി കാത്തിരിക്കുന്നു…';

  @override
  String get allowStorageAccess => 'സ്റ്റോറേജ് അനുമതി നൽകുക';

  @override
  String get noRecentFiles => 'സമീപകാല ഫയലുകളൊന്നുമില്ല';

  @override
  String get noBookmarkedFiles => 'ബുക്ക്‌മാർക്ക് ചെയ്ത ഫയലുകളൊന്നുമില്ല';

  @override
  String noCategoryFilesFound(String category) {
    return '$category ഫയലുകളൊന്നും കണ്ടെത്തിയില്ല';
  }

  @override
  String get searchForFiles => 'ഫയലുകൾ തിരയുക...';

  @override
  String get clearSearch => 'തിരയൽ മായ്ക്കുക';

  @override
  String get storageAccessNeededToSearch =>
      'ഫയലുകൾ തിരയാൻ സ്റ്റോറേജ് അനുമതി ആവശ്യമാണ്';

  @override
  String get noFilesFound => 'ഫയലുകളൊന്നും കണ്ടെത്തിയില്ല';

  @override
  String get noMatchingFiles => 'പൊരുത്തപ്പെടുന്ന ഫയലുകളൊന്നുമില്ല';

  @override
  String get searchFolders => 'ഫോൾഡറുകൾ തിരയുക';

  @override
  String get internalStorage => 'ഇന്റേണൽ സ്റ്റോറേജ്';

  @override
  String get storageAccessNeededDirectories =>
      'ഫോൾഡറുകൾ കാണിക്കാൻ സ്റ്റോറേജ് അനുമതി ആവശ്യമാണ്';

  @override
  String get noMatchingFoldersOrFiles =>
      'പൊരുത്തപ്പെടുന്ന ഫോൾഡറുകളോ ഫയലുകളോ ഇല്ല';

  @override
  String get emptyDirectory => 'ഇവിടെ ഫോൾഡറുകളോ രേഖകളോ ഇല്ല';

  @override
  String get generalSection => 'പൊതുവായത്';

  @override
  String get othersSection => 'മറ്റുള്ളവ';

  @override
  String get appTheme => 'ആപ്പ് തീം';

  @override
  String get appLanguage => 'ആപ്പ് ഭാഷ';

  @override
  String get rateUs => 'ഞങ്ങളെ റേറ്റ് ചെയ്യുക';

  @override
  String get feedbackOrSuggestions => 'അഭിപ്രായങ്ങളും നിർദ്ദേശങ്ങളും';

  @override
  String get moreApps => 'കൂടുതൽ ആപ്പുകൾ';

  @override
  String get privacyAndPolicy => 'സ്വകാര്യതാ നയം';

  @override
  String get shareApp => 'ആപ്പ് പങ്കിടുക';

  @override
  String get searchSettings => 'ക്രമീകരണങ്ങൾ തിരയുക...';

  @override
  String get closeSearch => 'തിരയൽ അടയ്ക്കുക';

  @override
  String get noMatchingSettings => 'പൊരുത്തപ്പെടുന്ന ക്രമീകരണങ്ങളില്ല';

  @override
  String get themeSystemDefault => 'സിസ്റ്റം ഡിഫോൾട്ട്';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get applyTheme => 'തീം പ്രയോഗിക്കുക';

  @override
  String get unableOpenFileAccessSettings =>
      'Android ഫയൽ പ്രവേശന ക്രമീകരണങ്ങൾ തുറക്കാനായില്ല.';

  @override
  String get noEmailAppAvailable => 'ഈ ഉപകരണത്തിൽ ഇമെയിൽ ആപ്പ് ലഭ്യമല്ല.';

  @override
  String get unableOpenEmailApp => 'ഇമെയിൽ ആപ്പ് തുറക്കാനായില്ല.';

  @override
  String get selectAFile => 'ഒരു ഫയൽ തിരഞ്ഞെടുക്കുക';

  @override
  String get searchPdfs => 'PDF-കൾ തിരയുക';

  @override
  String get searchWordDocuments => 'Word രേഖകൾ തിരയുക';

  @override
  String get searchPowerPointFiles => 'PowerPoint ഫയലുകൾ തിരയുക';

  @override
  String get couldNotAccessDeviceFiles =>
      'ഉപകരണ ഫയലുകളിലേക്ക് പ്രവേശിക്കാനായില്ല.';

  @override
  String get couldNotScanEditableText =>
      'എഡിറ്റ് ചെയ്യാവുന്ന ടെക്സ്റ്റിനായി ഈ PDF സ്കാൻ ചെയ്യാനായില്ല.';

  @override
  String get noEditingTextFound =>
      'എഡിറ്റ് ചെയ്യാവുന്ന ടെക്സ്റ്റ് കണ്ടെത്തിയില്ല. മറ്റൊരു ഫയൽ തിരഞ്ഞെടുക്കുക';

  @override
  String get couldNotOpenManagePages =>
      'പേജ് മാനേജ്മെന്റിനായി ഈ PDF തുറക്കാനായില്ല.';

  @override
  String get couldNotOpenAnnotate => 'കുറിപ്പുകൾക്കായി ഈ PDF തുറക്കാനായില്ല.';

  @override
  String get couldNotOpenFillSign =>
      'പൂരിപ്പിക്കാനും ഒപ്പിടാനുമായി ഈ PDF തുറക്കാനായില്ല.';

  @override
  String get couldNotOpenAddText => 'എഡിറ്റിംഗിനായി ഈ PDF തുറക്കാനായില്ല.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF പേജുകൾ അപ്‌ഡേറ്റ് ചെയ്ത് Downloads-ൽ സേവ് ചെയ്തു.';

  @override
  String get fileName => 'ഫയൽ പേര്';

  @override
  String get enterFileName => 'ഫയൽ പേര് നൽകുക';

  @override
  String get validPdfFilename => 'സാധുവായ PDF ഫയൽ പേര് നൽകുക.';

  @override
  String get clearFilename => 'ഫയൽ പേര് മായ്ക്കുക';

  @override
  String get pageSize => 'പേജ് വലുപ്പം';

  @override
  String get pageColor => 'പേജ് നിറം';

  @override
  String get orientation => 'ദിശ';

  @override
  String get pageCount => 'പേജുകളുടെ എണ്ണം';

  @override
  String get portrait => 'പോർട്രെയ്റ്റ്';

  @override
  String get landscape => 'ലാൻഡ്‌സ്‌കേപ്പ്';

  @override
  String get addPage => 'പേജ് ചേർക്കുക';

  @override
  String get addText => 'ടെക്സ്റ്റ് ചേർക്കുക';

  @override
  String get addImage => 'ചിത്രം ചേർക്കുക';

  @override
  String get annotate => 'കുറിപ്പ്';

  @override
  String get fillAndSign => 'പൂരിപ്പിച്ച് ഒപ്പിടുക';

  @override
  String get closeEditor => 'എഡിറ്റർ അടയ്ക്കുക';

  @override
  String get help => 'സഹായം';

  @override
  String get createPdf => 'PDF സൃഷ്ടിക്കുക';

  @override
  String get addSelectedImages => 'തിരഞ്ഞെടുത്ത ചിത്രങ്ങൾ ചേർക്കുക';

  @override
  String get useSignature => 'ഒപ്പ് ഉപയോഗിക്കുക';

  @override
  String get tapToAddSymbol => 'ചിഹ്നം ചേർക്കാൻ എവിടെയെങ്കിലും ടാപ്പ് ചെയ്യുക';

  @override
  String get textCopied => 'ടെക്സ്റ്റ് ക്ലിപ്പ്ബോർഡിലേക്ക് പകർത്തി';

  @override
  String get pdfEditedSuccessfully => 'PDF വിജയകരമായി എഡിറ്റ് ചെയ്തു';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF വിജയകരമായി പൂരിപ്പിച്ച് ഒപ്പിട്ടു';

  @override
  String get enterText => 'ടെക്സ്റ്റ് നൽകുക';

  @override
  String get autoFit => 'ഓട്ടോ ഫിറ്റ്';

  @override
  String get bold => 'ബോൾഡ്';

  @override
  String get italic => 'ഇറ്റാലിക്';

  @override
  String get underline => 'അടിവര';

  @override
  String get strikethrough => 'വെട്ടിക്കളയൽ';

  @override
  String get chooseColor => 'നിറം തിരഞ്ഞെടുക്കുക';

  @override
  String get useColor => 'നിറം ഉപയോഗിക്കുക';

  @override
  String get customColor => 'കസ്റ്റം നിറം';

  @override
  String get eraser => 'ഇറേസർ';

  @override
  String get clearAnnotationsOnPage => 'ഈ പേജിലെ എല്ലാ കുറിപ്പുകളും മായ്ക്കുക';

  @override
  String get smallSize => 'ചെറിയ വലുപ്പം';

  @override
  String get mediumSize => 'ഇടത്തരം വലുപ്പം';

  @override
  String get largeSize => 'വലിയ വലുപ്പം';

  @override
  String get lowQuality => 'കുറഞ്ഞ ഗുണമേന്മ';

  @override
  String get goodQuality => 'നല്ല ഗുണമേന്മ';

  @override
  String get bestQuality => 'മികച്ച ഗുണമേന്മ';

  @override
  String get customRange => 'കസ്റ്റം പരിധി';

  @override
  String get customRangeSubtitle => 'കസ്റ്റം പരിധി അനുസരിച്ച് വിഭജിക്കുക';

  @override
  String get fixedRange => 'നിശ്ചിത പരിധി';

  @override
  String get fixedRangeSubtitle => 'നിശ്ചിത പേജ് ഇടവേള അനുസരിച്ച് വിഭജിക്കുക';

  @override
  String get addPdfs => 'PDF-കൾ ചേർക്കുക';

  @override
  String removeItem(String name) {
    return '$name നീക്കം ചെയ്യുക';
  }

  @override
  String get removeOutput => 'ഔട്ട്പുട്ട് നീക്കം ചെയ്യുക';

  @override
  String get editFilename => 'ഫയൽ പേര് എഡിറ്റ് ചെയ്യുക';

  @override
  String renameType(String fileType) {
    return '$fileType പേര് മാറ്റുക';
  }

  @override
  String get backToDashboard => 'ഡാഷ്‌ബോർഡിലേക്ക് മടങ്ങുക';

  @override
  String get viewLocally => 'പ്രാദേശികമായി കാണുക';

  @override
  String get compress => 'കംപ്രസ് ചെയ്യുക';

  @override
  String get compressingPdf => 'PDF കംപ്രസ് ചെയ്യുന്നു...';

  @override
  String get convertToWord => 'Word ആക്കി മാറ്റുക';

  @override
  String get convertToPdf => 'PDF ആക്കി മാറ്റുക';

  @override
  String get viewOptions => 'കാഴ്ച ഓപ്ഷനുകൾ';

  @override
  String get goToPage => 'പേജിലേക്ക് പോകുക';

  @override
  String get printAction => 'പ്രിന്റ് ചെയ്യുക';

  @override
  String get presentInFullscreen => 'പൂർണ്ണ സ്ക്രീനിൽ അവതരിപ്പിക്കുക';

  @override
  String get exitPresentation => 'അവതരണം അവസാനിപ്പിക്കുക';

  @override
  String get searchInDocument => 'രേഖയിൽ തിരയുക';

  @override
  String get searchInPdf => 'PDF-ൽ തിരയുക';

  @override
  String get searchInPresentation => 'അവതരണത്തിൽ തിരയുക';

  @override
  String get storagePath => 'സ്റ്റോറേജ് പാത്ത്';

  @override
  String get lastModified => 'അവസാനം മാറ്റിയത്';

  @override
  String get lastViewed => 'അവസാനം കണ്ടത്';

  @override
  String get unableToOpenFile => 'ഈ ഫയൽ തുറക്കാനായില്ല.';

  @override
  String get unableToShareFile => 'ഈ ഫയൽ പങ്കിടാനായില്ല.';

  @override
  String get unableToUpdateBookmark =>
      'ബുക്ക്‌മാർക്ക് അപ്‌ഡേറ്റ് ചെയ്യാനായില്ല.';

  @override
  String get sharingNotAvailable => 'ഈ ഉപകരണത്തിൽ പങ്കിടൽ ലഭ്യമല്ല.';

  @override
  String get printingNotAvailablePdf => 'PDF പ്രിന്റിംഗ് Android-ൽ ലഭ്യമാണ്.';

  @override
  String get sharingNotAvailablePdf => 'PDF പങ്കിടൽ Android-ൽ ലഭ്യമാണ്.';

  @override
  String get printingNotAvailableExcel =>
      'Excel ഫയലുകൾ പ്രിന്റ് ചെയ്യുന്നത് ഇതുവരെ ലഭ്യമല്ല.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint ഫയലുകൾ പ്രിന്റ് ചെയ്യുന്നത് ഇതുവരെ ലഭ്യമല്ല.';

  @override
  String get printingNotAvailableTxt =>
      'ടെക്സ്റ്റ് ഫയലുകൾ പ്രിന്റ് ചെയ്യുന്നത് ഇതുവരെ ലഭ്യമല്ല.';

  @override
  String get printingNotAvailableWord =>
      'Word രേഖകൾ പ്രിന്റ് ചെയ്യുന്നത് ഇതുവരെ ലഭ്യമല്ല.';

  @override
  String get couldNotSaveConvertedPdf =>
      'പരിവർത്തനം ചെയ്ത PDF സേവ് ചെയ്യാനായില്ല.';

  @override
  String get crop => 'ക്രോപ്പ്';

  @override
  String get doodle => 'വരയ്ക്കൽ';

  @override
  String get textTool => 'ടെക്സ്റ്റ്';

  @override
  String get leftLabel => 'ഇടത്';

  @override
  String get rightLabel => 'വലത്';

  @override
  String get removePage => 'പേജ് നീക്കം ചെയ്യുക';

  @override
  String addPagesCount(int count) {
    return '$count പേജ് ചേർക്കുക';
  }

  @override
  String get couldNotLoadImage => 'ഈ ചിത്രം ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String get couldNotCropImages =>
      'തിരഞ്ഞെടുത്ത ചിത്രങ്ങൾ ക്രോപ്പ് ചെയ്യാനായില്ല.';

  @override
  String get couldNotExportDoodle => 'ചിത്രം എക്സ്പോർട്ട് ചെയ്യാനായില്ല.';

  @override
  String get couldNotFinishProcessingImages =>
      'ചിത്രങ്ങളുടെ പ്രോസസ്സിംഗ് പൂർത്തിയാക്കാനായില്ല.';

  @override
  String get couldNotOpenDoodleEditor => 'വരയ്ക്കൽ എഡിറ്റർ തുറക്കാനായില്ല.';

  @override
  String get couldNotOpenTextEditor => 'ടെക്സ്റ്റ് എഡിറ്റർ തുറക്കാനായില്ല.';
}
