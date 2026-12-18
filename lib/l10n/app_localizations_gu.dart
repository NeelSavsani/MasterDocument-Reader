// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'બરાબર';

  @override
  String get yes => 'હા';

  @override
  String get no => 'ના';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get apply => 'લાગુ કરો';

  @override
  String get save => 'સાચવો';

  @override
  String get done => 'પૂર્ણ';

  @override
  String get create => 'Create';

  @override
  String get next => 'આગળ';

  @override
  String get start => 'શરૂ કરો';

  @override
  String get back => 'પાછળ';

  @override
  String get close => 'બંધ કરો';

  @override
  String get clear => 'Clear';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get open => 'Open';

  @override
  String get share => 'Share';

  @override
  String get details => 'Details';

  @override
  String get search => 'શોધો';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get delete => 'કાઢી નાખો';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get edit => 'સંપાદિત કરો';

  @override
  String get copy => 'કૉપિ કરો';

  @override
  String get rotate => 'Rotate';

  @override
  String get confirm => 'Confirm';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get gotIt => 'Got it';

  @override
  String get allow => 'મંજૂરી આપો';

  @override
  String get openSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get moreOptions => 'More options';

  @override
  String get exitPrompt => 'શું તમે ખરેખર બહાર નીકળવા માંગો છો?';

  @override
  String get permissionRequiredTitle => 'Permission Required';

  @override
  String get permissionRequiredBodyBefore =>
      'To read and edit documents on your device, please allow ';

  @override
  String get permissionRequiredBodyAfter => ' to access all your files';

  @override
  String get couldNotOpenPermissionSettings =>
      'Could not open Android permission settings';

  @override
  String get languageTitle => 'ભાષા';

  @override
  String get searchLanguages => 'ભાષાઓ શોધો';

  @override
  String get confirmLanguage => 'Confirm language';

  @override
  String get applyLanguage => 'લાગુ કરો';

  @override
  String get systemDefault => 'ડિફૉલ્ટ';

  @override
  String get systemDefaultSubtitle => 'Use system language';

  @override
  String get currentlyApplied => 'વર્તમાન';

  @override
  String get noMatchingLanguages => 'કોઈ મેળ ખાતી ભાષા મળી નથી';

  @override
  String get translationComplete => 'Full translation';

  @override
  String get translationPartial => 'આંશિક અનુવાદ (અંગ્રેજી ફોલબેક)';

  @override
  String get translationAwaiting => 'English fallback (translation pending)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Full translation is not available yet for $language. The app interface will use English until translated resources are added.';
  }

  @override
  String get allFiles => 'બધી ફાઇલો';

  @override
  String get directories => 'ફોલ્ડર્સ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get toolsSection => 'ટૂલ્સ';

  @override
  String filesCount(String count) {
    return '$count ફાઇલો';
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
  String get categoryAll => 'બધી';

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
  String get categoryBookmark => 'બુકમાર્ક';

  @override
  String get categoryRecent => 'તાજેતરની';

  @override
  String get toolImageToPdf => 'Image to PDF';

  @override
  String get toolScanToPdf => 'Scan to PDF';

  @override
  String get toolCreatePdf => 'Create PDF';

  @override
  String get toolPdfToWord => 'PDF to Word';

  @override
  String get toolWordToPdf => 'Word to PDF';

  @override
  String get toolPdfToImage => 'PDF to Image';

  @override
  String get toolPptToPdf => 'PPT to PDF';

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
  String get sortFiles => 'Sort files';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortOrder => 'Order';

  @override
  String get sortName => 'Name';

  @override
  String get sortDate => 'Date';

  @override
  String get sortFileSize => 'File Size';

  @override
  String get sortFileType => 'File Type';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get storageAccessNeededToShowFiles =>
      'Storage access is needed to show files';

  @override
  String get waitingForAccess => 'Waiting for access…';

  @override
  String get allowStorageAccess => 'Allow storage access';

  @override
  String get noRecentFiles => 'No recent files';

  @override
  String get noBookmarkedFiles => 'No bookmarked files';

  @override
  String noCategoryFilesFound(String category) {
    return 'No $category files found';
  }

  @override
  String get searchForFiles => 'Search for files...';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get storageAccessNeededToSearch =>
      'Storage access is needed to search files';

  @override
  String get noFilesFound => 'No files found';

  @override
  String get noMatchingFiles => 'No matching files';

  @override
  String get searchFolders => 'Search folders';

  @override
  String get internalStorage => 'Internal Storage';

  @override
  String get storageAccessNeededDirectories =>
      'Storage access is needed to show directories';

  @override
  String get noMatchingFoldersOrFiles => 'No matching folders or files';

  @override
  String get emptyDirectory => 'No folders or documents here';

  @override
  String get generalSection => 'સામાન્ય';

  @override
  String get othersSection => 'અન્ય';

  @override
  String get appTheme => 'એપ થીમ';

  @override
  String get appLanguage => 'એપની ભાષા';

  @override
  String get rateUs => 'અમને રેટ કરો';

  @override
  String get feedbackOrSuggestions => 'પ્રતિસાદ અથવા સૂચનો';

  @override
  String get moreApps => 'વધુ એપ્સ';

  @override
  String get privacyAndPolicy => 'ગોપનીયતા નીતિ';

  @override
  String get shareApp => 'એપ શેર કરો';

  @override
  String get searchSettings => 'સેટિંગ્સ શોધો...';

  @override
  String get closeSearch => 'Close search';

  @override
  String get noMatchingSettings => 'કોઈ મેળ ખાતું સેટિંગ મળ્યું નથી';

  @override
  String get themeSystemDefault => 'સિસ્ટમ ડિફૉલ્ટ';

  @override
  String get themeLight => 'લાઇટ';

  @override
  String get themeDark => 'ડાર્ક';

  @override
  String get applyTheme => 'Apply theme';

  @override
  String get unableOpenFileAccessSettings =>
      'Unable to open Android file access settings.';

  @override
  String get noEmailAppAvailable => 'No email app is available on this device.';

  @override
  String get unableOpenEmailApp => 'Unable to open email application.';

  @override
  String get selectAFile => 'Select a file';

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
  String get fileName => 'File Name';

  @override
  String get enterFileName => 'Enter file name';

  @override
  String get validPdfFilename => 'Enter a valid PDF filename.';

  @override
  String get clearFilename => 'Clear filename';

  @override
  String get pageSize => 'Page size';

  @override
  String get pageColor => 'Page Color';

  @override
  String get orientation => 'Orientation';

  @override
  String get pageCount => 'Page Count';

  @override
  String get portrait => 'Portrait';

  @override
  String get landscape => 'Landscape';

  @override
  String get addPage => 'Add Page';

  @override
  String get addText => 'Add Text';

  @override
  String get addImage => 'Add Image';

  @override
  String get annotate => 'Annotate';

  @override
  String get fillAndSign => 'Fill & Sign';

  @override
  String get closeEditor => 'Close editor';

  @override
  String get help => 'Help';

  @override
  String get createPdf => 'Create PDF';

  @override
  String get addSelectedImages => 'Add selected images';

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
  String get enterText => 'Enter text';

  @override
  String get autoFit => 'Auto fit';

  @override
  String get bold => 'Bold';

  @override
  String get italic => 'Italic';

  @override
  String get underline => 'Underline';

  @override
  String get strikethrough => 'Strikethrough';

  @override
  String get chooseColor => 'Choose color';

  @override
  String get useColor => 'Use color';

  @override
  String get customColor => 'Custom color';

  @override
  String get eraser => 'Eraser';

  @override
  String get clearAnnotationsOnPage => 'Clear annotations on this page';

  @override
  String get smallSize => 'Small size';

  @override
  String get mediumSize => 'Medium size';

  @override
  String get largeSize => 'Large size';

  @override
  String get lowQuality => 'Low quality';

  @override
  String get goodQuality => 'Good quality';

  @override
  String get bestQuality => 'Best quality';

  @override
  String get customRange => 'Custom range';

  @override
  String get customRangeSubtitle => 'Split by custom range';

  @override
  String get fixedRange => 'Fixed range';

  @override
  String get fixedRangeSubtitle => 'Split by fixed page interval';

  @override
  String get addPdfs => 'Add PDFs';

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String get removeOutput => 'Remove output';

  @override
  String get editFilename => 'Edit filename';

  @override
  String renameType(String fileType) {
    return 'Rename $fileType';
  }

  @override
  String get backToDashboard => 'Back to dashboard';

  @override
  String get viewLocally => 'View locally';

  @override
  String get compress => 'Compress';

  @override
  String get compressingPdf => 'Compressing PDF...';

  @override
  String get convertToWord => 'Convert to Word';

  @override
  String get convertToPdf => 'Convert to PDF';

  @override
  String get viewOptions => 'View Options';

  @override
  String get goToPage => 'Go to Page';

  @override
  String get printAction => 'Print';

  @override
  String get presentInFullscreen => 'Present in fullscreen';

  @override
  String get exitPresentation => 'Exit presentation';

  @override
  String get searchInDocument => 'Search in document';

  @override
  String get searchInPdf => 'Search in PDF';

  @override
  String get searchInPresentation => 'Search in presentation';

  @override
  String get storagePath => 'Storage path';

  @override
  String get lastModified => 'Last Modified';

  @override
  String get lastViewed => 'Last Viewed';

  @override
  String get unableToOpenFile => 'Unable to open this file.';

  @override
  String get unableToShareFile => 'Unable to share this file.';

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
  String get crop => 'Crop';

  @override
  String get doodle => 'Doodle';

  @override
  String get textTool => 'Text';

  @override
  String get leftLabel => 'Left';

  @override
  String get rightLabel => 'Right';

  @override
  String get removePage => 'Remove page';

  @override
  String addPagesCount(int count) {
    return 'Add $count page(s)';
  }

  @override
  String get couldNotLoadImage => 'Could not load this image.';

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
