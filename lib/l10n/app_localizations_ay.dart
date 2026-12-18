// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Aymara (`ay`).
class AppLocalizationsAy extends AppLocalizations {
  AppLocalizationsAy([String locale = 'ay']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'Waliki';

  @override
  String get yes => 'Jisa';

  @override
  String get no => 'Jani';

  @override
  String get cancel => 'Sayt\'ayaña';

  @override
  String get apply => 'Luraña';

  @override
  String get save => 'Imaña';

  @override
  String get done => 'Tukuyata';

  @override
  String get create => 'Luraña';

  @override
  String get next => 'Jutiri';

  @override
  String get start => 'Qalltaña';

  @override
  String get back => 'Kutt\'aña';

  @override
  String get close => 'Jist\'antaña';

  @override
  String get clear => 'Q\'umachaña';

  @override
  String get retry => 'Wasitata yant\'aña';

  @override
  String get tryAgain => 'Wasitata yant\'am';

  @override
  String get open => 'Jist\'araña';

  @override
  String get share => 'Churaña';

  @override
  String get details => 'Juk\'ampi yatiyäwi';

  @override
  String get search => 'Thaqhaña';

  @override
  String get undo => 'Jan luraña';

  @override
  String get redo => 'Wasitata luraña';

  @override
  String get delete => 'Chhaqtayaña';

  @override
  String get duplicate => 'Payachaña';

  @override
  String get edit => 'Mayjt\'ayaña';

  @override
  String get copy => 'Qillqaqaña';

  @override
  String get rotate => 'Muyuyaña';

  @override
  String get confirm => 'Iyaw saña';

  @override
  String get discard => 'Jaytaña';

  @override
  String get keepEditing => 'Mayjt\'askakiña';

  @override
  String get gotIt => 'Amuyta';

  @override
  String get allow => 'Iyaw saña';

  @override
  String get openSettings => 'Wakichäwinaka jist\'araña';

  @override
  String get moreOptions => 'Juk\'ampi ajlliñanaka';

  @override
  String get exitPrompt => 'Are you sure you want to quit?';

  @override
  String get permissionRequiredTitle => 'Iyawsäwi munasi';

  @override
  String get permissionRequiredBodyBefore =>
      'To read and edit documents on your device, please allow ';

  @override
  String get permissionRequiredBodyAfter => ' to access all your files';

  @override
  String get couldNotOpenPermissionSettings =>
      'Could not open Android permission settings';

  @override
  String get languageTitle => 'Aru';

  @override
  String get searchLanguages => 'Arunaka thaqhaña';

  @override
  String get confirmLanguage => 'Aru chiqanchayaña';

  @override
  String get applyLanguage => 'Aru apnaqaña';

  @override
  String get systemDefault => 'Nayrïri wakichata';

  @override
  String get systemDefaultSubtitle => 'Sistema aru apnaqaña';

  @override
  String get currentlyApplied => 'Jichha apnaqata';

  @override
  String get noMatchingLanguages => 'Janiw uka aru jikiskiti';

  @override
  String get translationComplete => 'Full translation';

  @override
  String get translationPartial =>
      'Mä juk\'a jaqukipata (yaqhipasti inglés aruni)';

  @override
  String get translationAwaiting => 'English fallback (translation pending)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Full translation is not available yet for $language. The app interface will use English until translated resources are added.';
  }

  @override
  String get allFiles => 'Taqi qillqatanaka';

  @override
  String get directories => 'Carpetanaka';

  @override
  String get settings => 'Wakichäwinaka';

  @override
  String get toolsSection => 'Yänaka';

  @override
  String filesCount(String count) {
    return '$count files';
  }

  @override
  String get accessNeeded => 'Access needed';

  @override
  String get waitingForStorageAccess => 'Waiting for storage access…';

  @override
  String get allowStorageAccessToCount => 'Allow storage access to count files';

  @override
  String get cameraPermissionRequired => 'Camera permission required';

  @override
  String get cameraPermissionMessage =>
      'Allow camera access in Settings to scan documents.';

  @override
  String get cameraAccessNeeded => 'Camera access is needed to scan documents.';

  @override
  String get couldNotOpenCamera => 'Could not open the camera. Try again.';

  @override
  String get categoryAll => 'Taqi';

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
  String get categoryBookmark => 'Nayraqat uñt\'ayata';

  @override
  String get categoryRecent => 'Jichha';

  @override
  String get toolImageToPdf => 'Ilimpita PDF';

  @override
  String get toolScanToPdf => 'PDF ukar scan luraña';

  @override
  String get toolCreatePdf => 'PDF luraña';

  @override
  String get toolPdfToWord => 'PDF ukata Word';

  @override
  String get toolWordToPdf => 'Word ukata PDF';

  @override
  String get toolPdfToImage => 'PDF ukata ilimi';

  @override
  String get toolPptToPdf => 'PPT ukata PDF';

  @override
  String get toolEditText => 'Edit Text';

  @override
  String get toolAnnotatePdf => 'Annotate PDF';

  @override
  String get toolAddText => 'Add Text';

  @override
  String get toolFillSignPdf => 'Fill & Sign PDF';

  @override
  String get toolMergePdf => 'Merge PDF';

  @override
  String get toolSplitPdf => 'Split PDF';

  @override
  String get toolManagePages => 'Manage Pages';

  @override
  String get toolCompressPdf => 'Compress PDF';

  @override
  String get sortFiles => 'Qillqatanaka siqiña';

  @override
  String get sortBy => 'Kunjama siqita';

  @override
  String get sortOrder => 'Siqi';

  @override
  String get sortName => 'Suti';

  @override
  String get sortDate => 'Uru';

  @override
  String get sortFileSize => 'Qillqata jach\'äwi';

  @override
  String get sortFileType => 'Qillqata kasta';

  @override
  String get sortAscending => 'Juk\'ata jach\'aru';

  @override
  String get sortDescending => 'Jach\'ata juk\'aru';

  @override
  String get storageAccessNeededToShowFiles =>
      'Storage access is needed to show files';

  @override
  String get waitingForAccess => 'Waiting for access…';

  @override
  String get allowStorageAccess => 'Allow storage access';

  @override
  String get noRecentFiles => 'Janiw jichha qillqatanakax utjkiti';

  @override
  String get noBookmarkedFiles =>
      'Janiw nayraqat uñt\'ayata qillqatanakax utjkiti';

  @override
  String noCategoryFilesFound(String category) {
    return 'No $category files found';
  }

  @override
  String get searchForFiles => 'Qillqatanaka thaqhaña...';

  @override
  String get clearSearch => 'Thaqhaña chhaqtayaña';

  @override
  String get storageAccessNeededToSearch =>
      'Storage access is needed to search files';

  @override
  String get noFilesFound => 'Janiw qillqatanakax jikiskiti';

  @override
  String get noMatchingFiles => 'No matching files';

  @override
  String get searchFolders => 'Carpetanaka thaqhaña';

  @override
  String get internalStorage => 'Manqha imawi';

  @override
  String get storageAccessNeededDirectories =>
      'Storage access is needed to show directories';

  @override
  String get noMatchingFoldersOrFiles => 'No matching folders or files';

  @override
  String get emptyDirectory => 'No folders or documents here';

  @override
  String get generalSection => 'Taqpacha';

  @override
  String get othersSection => 'Yaqhanaka';

  @override
  String get appTheme => 'Aplicación uñnaqa';

  @override
  String get appLanguage => 'Aplicación aru';

  @override
  String get rateUs => 'Rate Us';

  @override
  String get feedbackOrSuggestions => 'Feedback or Suggestions';

  @override
  String get moreApps => 'More Apps';

  @override
  String get privacyAndPolicy => 'Privacy and Policy';

  @override
  String get shareApp => 'Share App';

  @override
  String get searchSettings => 'Search settings...';

  @override
  String get closeSearch => 'Close search';

  @override
  String get noMatchingSettings => 'No matching settings';

  @override
  String get themeSystemDefault => 'System Default';

  @override
  String get themeLight => 'Qhana';

  @override
  String get themeDark => 'Ch\'amaka';

  @override
  String get applyTheme => 'Uñnaq apnaqaña';

  @override
  String get unableOpenFileAccessSettings =>
      'Unable to open Android file access settings.';

  @override
  String get noEmailAppAvailable => 'No email app is available on this device.';

  @override
  String get unableOpenEmailApp => 'Unable to open email application.';

  @override
  String get selectAFile => 'Maya qillqata ajlliñamawa';

  @override
  String get searchPdfs => 'Search PDFs';

  @override
  String get searchWordDocuments => 'Search Word documents';

  @override
  String get searchPowerPointFiles => 'Search PowerPoint files';

  @override
  String get couldNotAccessDeviceFiles => 'Could not access device files.';

  @override
  String get couldNotScanEditableText =>
      'Could not scan this PDF for editable text.';

  @override
  String get noEditingTextFound =>
      'No editing text found. Please select another file';

  @override
  String get couldNotOpenManagePages =>
      'Could not open this PDF for page management.';

  @override
  String get couldNotOpenAnnotate => 'Could not open this PDF for annotation.';

  @override
  String get couldNotOpenFillSign => 'Could not open this PDF for Fill & Sign.';

  @override
  String get couldNotOpenAddText => 'Could not open this PDF for editing.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF pages updated and saved in Downloads.';

  @override
  String get fileName => 'Qillqatan suti';

  @override
  String get enterFileName => 'Qillqatan suti qillqantaña';

  @override
  String get validPdfFilename => 'Enter a valid PDF filename.';

  @override
  String get clearFilename => 'Clear filename';

  @override
  String get pageSize => 'Laphin jach\'äwi';

  @override
  String get pageColor => 'Laphin samipa';

  @override
  String get orientation => 'Uñtaña';

  @override
  String get pageCount => 'Laphin jakhu';

  @override
  String get portrait => 'Sayt\'ata';

  @override
  String get landscape => 'Ikiñata';

  @override
  String get addPage => 'Maya lapi yapxataña';

  @override
  String get addText => 'Qillqa yapxataña';

  @override
  String get addImage => 'Ilimi yapxataña';

  @override
  String get annotate => 'Qillqt\'aña';

  @override
  String get fillAndSign => 'Phuqhantaña ukat siqichaña';

  @override
  String get closeEditor => 'Editor jist\'antaña';

  @override
  String get help => 'Yanapa';

  @override
  String get createPdf => 'PDF luraña';

  @override
  String get addSelectedImages => 'Ajllit iliminaka yapxataña';

  @override
  String get useSignature => 'Use signature';

  @override
  String get tapToAddSymbol => 'Tap anywhere to add a symbol';

  @override
  String get textCopied => 'Text copied to clipboard';

  @override
  String get pdfEditedSuccessfully => 'PDF edited successfully';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF Filled & Signed Successfully';

  @override
  String get enterText => 'Qillqa qillqantaña';

  @override
  String get autoFit => 'Jach\'äw chiqachaña';

  @override
  String get bold => 'Thuru';

  @override
  String get italic => 'K\'ask\'ata';

  @override
  String get underline => 'Manqha siqi';

  @override
  String get strikethrough => 'Taypi siqi';

  @override
  String get chooseColor => 'Sami ajlliña';

  @override
  String get useColor => 'Sami apnaqaña';

  @override
  String get customColor => 'Mayja sami';

  @override
  String get eraser => 'Q\'umachiri';

  @override
  String get clearAnnotationsOnPage => 'Clear annotations on this page';

  @override
  String get smallSize => 'Jisk\'a jach\'äwi';

  @override
  String get mediumSize => 'Taypi jach\'äwi';

  @override
  String get largeSize => 'Jach\'a jach\'äwi';

  @override
  String get lowQuality => 'Jisk\'a suma';

  @override
  String get goodQuality => 'Suma';

  @override
  String get bestQuality => 'Juk\'ampi suma';

  @override
  String get customRange => 'Custom range';

  @override
  String get customRangeSubtitle => 'Split by custom range';

  @override
  String get fixedRange => 'Fixed range';

  @override
  String get fixedRangeSubtitle => 'Split by fixed page interval';

  @override
  String get addPdfs => 'PDF yapxataña';

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String get removeOutput => 'Remove output';

  @override
  String get editFilename => 'Qillqatan suti mayjt\'ayaña';

  @override
  String renameType(String fileType) {
    return 'Rename $fileType';
  }

  @override
  String get backToDashboard => 'Nayrïr pantalla ukar kutt\'aña';

  @override
  String get viewLocally => 'Aka pachan uñtaña';

  @override
  String get compress => 'Jisk\'aptayaña';

  @override
  String get compressingPdf => 'Compressing PDF...';

  @override
  String get convertToWord => 'Word ukar jaqukipaña';

  @override
  String get convertToPdf => 'PDF ukar jaqukipaña';

  @override
  String get viewOptions => 'Uñtañataki ajlliñanaka';

  @override
  String get goToPage => 'Lapi saraña';

  @override
  String get printAction => 'Imprimiña';

  @override
  String get presentInFullscreen => 'Present in fullscreen';

  @override
  String get exitPresentation => 'Exit presentation';

  @override
  String get searchInDocument => 'Qillqatan thaqhaña';

  @override
  String get searchInPdf => 'PDF ukan thaqhaña';

  @override
  String get searchInPresentation => 'Uñacht\'äwin thaqhaña';

  @override
  String get storagePath => 'Imäwi thakhi';

  @override
  String get lastModified => 'Qhipa mayjt\'ayata';

  @override
  String get lastViewed => 'Qhipa uñjata';

  @override
  String get unableToOpenFile => 'Aka qillqata jist\'arañax janiw atiskiti.';

  @override
  String get unableToShareFile => 'Aka qillqata churañax janiw atiskiti.';

  @override
  String get unableToUpdateBookmark => 'Unable to update bookmark.';

  @override
  String get sharingNotAvailable => 'Sharing is not available on this device.';

  @override
  String get printingNotAvailablePdf => 'PDF printing is available on Android.';

  @override
  String get sharingNotAvailablePdf => 'PDF sharing is available on Android.';

  @override
  String get printingNotAvailableExcel =>
      'Printing Excel files is not available yet.';

  @override
  String get printingNotAvailablePpt =>
      'Printing PowerPoint files is not available yet.';

  @override
  String get printingNotAvailableTxt =>
      'Printing text files is not available yet.';

  @override
  String get printingNotAvailableWord =>
      'Printing Word documents is not available yet.';

  @override
  String get couldNotSaveConvertedPdf => 'Could not save the converted PDF.';

  @override
  String get crop => 'Khuchhuña';

  @override
  String get doodle => 'Rixsuta';

  @override
  String get textTool => 'Qillqa';

  @override
  String get leftLabel => 'Ch\'eqa';

  @override
  String get rightLabel => 'Kupïri';

  @override
  String get removePage => 'Lapi apsuña';

  @override
  String addPagesCount(int count) {
    return 'Add $count page(s)';
  }

  @override
  String get couldNotLoadImage => 'Aka ilimi apaqañax janiw atiskiti.';

  @override
  String get couldNotCropImages => 'Could not crop the selected images.';

  @override
  String get couldNotExportDoodle => 'Could not export the doodle.';

  @override
  String get couldNotFinishProcessingImages =>
      'Could not finish processing images.';

  @override
  String get couldNotOpenDoodleEditor => 'Could not open the doodle editor.';

  @override
  String get couldNotOpenTextEditor => 'Could not open the text editor.';
}
