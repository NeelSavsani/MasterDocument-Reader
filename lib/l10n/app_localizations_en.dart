// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get create => 'Create';

  @override
  String get next => 'Next';

  @override
  String get start => 'Start';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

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
  String get search => 'Search';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get delete => 'Delete';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get edit => 'Edit';

  @override
  String get copy => 'Copy';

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
  String get allow => 'Allow';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get moreOptions => 'More options';

  @override
  String get exitPrompt => 'Are you sure you want to quit?';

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
  String get languageTitle => 'Language';

  @override
  String get searchLanguages => 'Search languages';

  @override
  String get confirmLanguage => 'Confirm language';

  @override
  String get applyLanguage => 'Apply';

  @override
  String get systemDefault => 'Default';

  @override
  String get systemDefaultSubtitle => 'Use system language';

  @override
  String get currentlyApplied => 'Current';

  @override
  String get noMatchingLanguages => 'No matching languages';

  @override
  String get translationComplete => 'Full translation';

  @override
  String get translationPartial => 'Partial translation (English fallback)';

  @override
  String get translationAwaiting => 'English fallback (translation pending)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Full translation is not available yet for $language. The app interface will use English until translated resources are added.';
  }

  @override
  String get allFiles => 'All Files';

  @override
  String get directories => 'Directories';

  @override
  String get settings => 'Settings';

  @override
  String get converterSection => 'Converter';

  @override
  String get toolsSection => 'Tools';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files',
      one: '$countString file',
    );
    return '$_temp0';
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
  String get categoryAll => 'All';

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
  String get categoryBookmark => 'Bookmark';

  @override
  String get categoryRecent => 'Recent';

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
  String get toolRecycleBin => 'Recycle Bin';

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
  String get generalSection => 'General';

  @override
  String get othersSection => 'Others';

  @override
  String get appTheme => 'App Theme';

  @override
  String get appLanguage => 'App Language';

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
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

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

  @override
  String get brushSize => 'Brush size';

  @override
  String get createSignature => 'Create signature';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get unsavedEditsMessage => 'Your document edits have not been saved.';

  @override
  String get splitMethod => 'Split method';

  @override
  String get intervalSettings => 'Interval settings';

  @override
  String get convertedSuccessfully => 'Converted Successfully';

  @override
  String get continueAction => 'Continue';

  @override
  String get selectPages => 'Select pages';

  @override
  String get applyToAll => 'Apply to all';

  @override
  String get tapToEnter => 'Tap to enter';

  @override
  String get opacity => 'Opacity';

  @override
  String get fontSize => 'Font size';

  @override
  String get selectedImagesLabel => 'Selected Images:';

  @override
  String get brushTool => 'Brush';

  @override
  String get lineTool => 'Line';

  @override
  String get arrowTool => 'Arrow';

  @override
  String get rectangleTool => 'Rectangle';

  @override
  String get roundedRectangleTool => 'Rounded Rectangle';

  @override
  String get circleTool => 'Circle';

  @override
  String get starTool => 'Star';

  @override
  String get triangleTool => 'Triangle';

  @override
  String get sizeLabel => 'Size';

  @override
  String get pdfNameAlreadyExists =>
      'A PDF with this name already exists. Choose another name.';

  @override
  String get longPressToSort => 'Long press to sort manually';

  @override
  String get keepOnePage => 'Keep at least one page to save the PDF.';

  @override
  String get addOneImage => 'Add at least one image to create a PDF.';

  @override
  String get chooseAlbum => 'Choose an album';

  @override
  String get editorTips => 'Editor tips';

  @override
  String get editorTipsDescription =>
      'Use the toolbar to add text, images, freehand annotations, or a signature. Tap an object to select it, drag it to move it, and use its corner handle to resize it. Undo and redo are in the top bar. Confirm to create your PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get tapToEdit => 'Tap to edit';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images generated',
      one: '1 image generated',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'Text and paragraphs were converted on this device. Images and complex layouts may differ.';

  @override
  String renameFileType(String fileType) {
    return 'Rename $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'Saved $size';
  }

  @override
  String get noSpaceSaved => 'No space saved';

  @override
  String reductionPercent(String percent) {
    return '$percent% reduction';
  }

  @override
  String get outputLargerThanOriginal => 'Output is larger than the original';

  @override
  String get outputUnchanged => 'Output size is unchanged';

  @override
  String get originalPdfLabel => 'Original PDF';

  @override
  String get originalSizeLabel => 'Original size';

  @override
  String get compressedSizeLabel => 'Compressed size';

  @override
  String get spaceSavedLabel => 'Space saved';

  @override
  String get reductionLabel => 'Reduction';

  @override
  String get convertedImagePreview => 'Converted image preview';

  @override
  String get sourcePdfPreview => 'Source PDF preview';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType renamed successfully';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'A $fileType with that name already exists';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'Generated $fileType not found';
  }

  @override
  String get pdfHasNoPages => 'The PDF has no pages';

  @override
  String get pdfPreviewRenderFailed => 'Could not render PDF preview';

  @override
  String get pdfPreviewEncodeFailed => 'Could not encode PDF preview';

  @override
  String get invalidFileNameCharacters =>
      'The file name contains invalid characters';

  @override
  String get renameUnavailable => 'Renaming is unavailable on this device';

  @override
  String get pdfUnavailable => 'PDF file is unavailable';

  @override
  String get downloadsUnavailable => 'Could not open Downloads';

  @override
  String get fileManagerUnavailable =>
      'File manager is unavailable on this device';

  @override
  String get openFileInAppFailed => 'Could not open the file in this app';

  @override
  String get compressionLabel => 'Compression';

  @override
  String get compressedSuccessfully => 'Compressed Successfully';

  @override
  String get imagesConvertedSuccessfully => 'Images Converted Successfully';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Could not rename the $fileType';
  }

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get addPages => 'Add Pages';

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get couldNotAccessStorage => 'Could not access storage.';

  @override
  String get pdfNoLongerAvailable => 'This PDF is no longer available.';

  @override
  String get unableToOpenThisPdf => 'Unable to open this PDF.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'Storage access is needed to show PDFs';

  @override
  String get noPdfFilesFound => 'No PDF files found';

  @override
  String get noMatchingPdfsFound => 'No matching PDFs found';

  @override
  String get addedToBookmark => 'Added to Bookmark';

  @override
  String get removedFromBookmark => 'Removed from bookmark';

  @override
  String get removeBookmark => 'Remove Bookmark';

  @override
  String get pageByPageHorizontal => 'Page By Page - Horizontal';

  @override
  String get pageByPageVertical => 'Page By Page - Vertical';

  @override
  String get continuousHorizontal => 'Continuous - Horizontal';

  @override
  String get continuousVerticalDefault => 'Continuous - Vertical (default)';

  @override
  String get unableToSharePdf => 'Unable to share this PDF.';

  @override
  String get unableToPrintPdf => 'Unable to print this PDF.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF compressed successfully and saved in Downloads.';

  @override
  String get couldNotSaveCompressedPdf => 'Could not save the compressed PDF.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Could not choose an unused output filename.';

  @override
  String get couldNotSafelyCompressPdf =>
      'Could not safely compress this PDF. The original file was not changed.';

  @override
  String get wordFileAlreadyExists =>
      'A Word file with this name already exists. Choose another name.';

  @override
  String get couldNotSaveWordFile =>
      'Could not save the Word file. Please try again.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'The saved DOCX could not be verified.';

  @override
  String get notEnoughStorageForWord =>
      'Not enough storage to create the Word document.';

  @override
  String get pdfToWordConversionFailed => 'PDF to Word conversion failed.';

  @override
  String get couldNotReadPdfForWord =>
      'Could not read this PDF. It may be damaged or password protected.';

  @override
  String get convertingToWord => 'Converting to Word...';

  @override
  String get enterPageNumberToJump => 'Enter Page Number to Jump';

  @override
  String pageNumberRange(int count) {
    return 'Enter the page number (1 to $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Reading layout and Appearance';

  @override
  String get compressionNoReduction =>
      'No meaningful file-size reduction was achieved. The PDF may already be optimized or contain unsupported features. The original file was not changed.';

  @override
  String get pptSlidesExportNotice =>
      'Slides are exported as rendered images. Text in the PDF is not selectable.';

  @override
  String get couldNotReadPresentation =>
      'The selected presentation cannot be read.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Password-protected presentations cannot be converted.';

  @override
  String get couldNotConvertPresentation =>
      'Could not convert this presentation. Please try again.';

  @override
  String get convertingToPdf => 'Converting to PDF...';

  @override
  String get enterSlideNumberToJump => 'Enter Slide Number to Jump';

  @override
  String slideNumberRange(int count) {
    return 'Enter the slide number (1 to $count):';
  }

  @override
  String get unableToReadTextFile => 'Unable to read this text file';

  @override
  String get continuousVertical => 'Continuous - Vertical';

  @override
  String get unableToReadRtfFile => 'Unable to read this RTF file';

  @override
  String get wordViewerPdfExportNotice =>
      'This viewer exports rendered pages. Text in the PDF is not selectable';

  @override
  String get couldNotReadWordDocument =>
      'The selected Word document cannot be read';

  @override
  String get passwordProtectedWordCannotConvert =>
      'Password-protected Word documents cannot be converted';

  @override
  String get couldNotConvertWordDocument =>
      'Could not convert this Word document. Please try again.';

  @override
  String galleryImageCount(int count) {
    return 'Images: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Selected: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Signature $number';
  }

  @override
  String get createNewSignature => 'Create new signature';

  @override
  String get templateBlank => 'Blank';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Notes';

  @override
  String get paperLetter => 'Letter';

  @override
  String get paperLegal => 'Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Decrease page count';

  @override
  String get increasePageCount => 'Increase page count';

  @override
  String imageOfTotal(int current, int total) {
    return 'Image $current of $total';
  }

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocs => 'Docs';

  @override
  String get filterColor => 'Color';

  @override
  String get filterImage => 'Image';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Enhance';

  @override
  String get filterEnhance2 => 'Enhance 2';

  @override
  String get filterBlackWhite => 'B&W';

  @override
  String get filterBlackWhite2 => 'B&W 2';

  @override
  String get filterGray => 'Gray';

  @override
  String get filterInvert => 'Invert';

  @override
  String get couldNotProcessImage => 'Could not process this image.';

  @override
  String get couldNotLoadGalleryImages =>
      'Could not load images. Check photo access and try again.';

  @override
  String get closeAlbums => 'Close albums';

  @override
  String get allImages => 'All Images';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get selectAll => 'Select all';

  @override
  String get noImagesInAlbum => 'No images in this album';

  @override
  String get deselectImage => 'Deselect image';

  @override
  String get selectImage => 'Select image';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'The selected page order is invalid.';

  @override
  String get couldNotSafelyReorderPdf =>
      'This PDF could not be safely reordered. The original was not changed.';

  @override
  String get couldNotSavePdf => 'Could not save the PDF. Please try again.';

  @override
  String brushSizeValue(String size) {
    return 'Brush $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Eraser $size';
  }

  @override
  String get eraserActive => 'Eraser active';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF annotated successfully.';

  @override
  String get addAnnotationBeforeSaving => 'Add an annotation before saving.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'The PDF pages changed while the annotation editor was open.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Could not load PDF page $page.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Could not finalize page $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'Could not save the annotated PDF. The original was not changed.';

  @override
  String get switchToNavigationMode => 'Switch to navigation mode';

  @override
  String get switchToDrawingMode => 'Switch to drawing mode';

  @override
  String get signatureLabel => 'Signature';

  @override
  String get checkSymbol => 'Check';

  @override
  String get crossSymbol => 'Cross';

  @override
  String get squareSymbol => 'Square';

  @override
  String get horizontalLine => 'Horizontal line';

  @override
  String get chooseImage => 'Choose an image';

  @override
  String get noGalleryImages => 'No images were found in the gallery.';

  @override
  String get tapToPlaceImage => 'Tap anywhere to place image';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Could not open the image gallery: $error';
  }

  @override
  String get couldNotAddImage => 'Could not add this image.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'Could not save this PDF. The original was not changed.';

  @override
  String get couldNotSaveFilledPdf => 'Could not save the filled PDF.';

  @override
  String get selectedPdfUnavailable => 'The selected PDF is unavailable.';

  @override
  String get invalidAnnotatedPdf => 'PDFium did not create a valid PDF.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'The annotated PDF failed page-count validation.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'This PDF could not be opened for annotation. It may be protected or damaged.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium could not save the annotated copy.';

  @override
  String mergedPdfsNotice(int count) {
    return 'Merged $count PDFs in the order shown.';
  }

  @override
  String mergeCount(int count) {
    return 'Merge ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Add at least two PDFs';

  @override
  String get unreadablePdf => 'Unreadable PDF';

  @override
  String get readingPdfPages => 'Reading pages…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'A file with that name already exists. Try again.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'Could not save the merged PDF to Downloads.';

  @override
  String get couldNotReadPdfsForMerge =>
      'One or more PDFs could not be read. They may be damaged or password-protected.';

  @override
  String get selectValidPdfs => 'Select valid PDFs.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Select at least two PDF files to merge.';

  @override
  String get pdfSelectedMoreThanOnce =>
      'A PDF has been selected more than once.';

  @override
  String get invalidMergedPdf => 'The merged document is not a valid PDF.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” has no readable pages.';
  }

  @override
  String get editText => 'Edit Text';

  @override
  String get scanningPdfForEditableText => 'Scanning PDF for editable text…';

  @override
  String continueWithCount(int count) {
    return 'Continue ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'This PDF could not be opened. It may be damaged or password-protected.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Another output already uses this filename.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split into $count PDFs. They are saved in Downloads.',
      one: 'Split into 1 PDF. It is saved in Downloads.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'A file with that name already exists.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'Could not save the split PDFs to Downloads.';

  @override
  String get couldNotSplitPdf =>
      'Could not split the PDF. It may be damaged or protected.';

  @override
  String get invalidSelectedPageNumber => 'A selected page number is invalid.';

  @override
  String get invalidExtractedPdf =>
      'The extracted document is not a valid PDF.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed output PDFs were already saved in Downloads.',
      one: '1 output PDF was already saved in Downloads.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Pages: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'No output PDFs selected';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Creating $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Split ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'Could not load pages from this PDF.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'Could not save the extracted PDF to Downloads.';

  @override
  String get couldNotExtractPdfPages => 'Could not extract those PDF pages.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Extracted $count selected pages from $name.',
      one: 'Extracted 1 selected page from $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'Could not open this PDF. It may be damaged or protected.';

  @override
  String get decreaseSplitCount => 'Decrease number of PDFs';

  @override
  String get increaseSplitCount => 'Increase number of PDFs';

  @override
  String get wordDocumentLabel => 'Word document';

  @override
  String get imagesLabel => 'images';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Edit or delete text before saving.';

  @override
  String get editedPdfPageCountInvalid =>
      'The edited PDF failed page-count validation.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'This PDF could not be opened for text editing.';

  @override
  String get couldNotSaveEditedPdf => 'Could not save the edited PDF.';

  @override
  String get convertAction => 'Convert';

  @override
  String get converting => 'Converting…';

  @override
  String convertSelectedCount(int count) {
    return 'Convert ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Converting page $current of $total';
  }

  @override
  String get couldNotConvertPdf =>
      'Could not convert this PDF. Please try again.';

  @override
  String get couldNotSaveConvertedImages =>
      'Could not save the converted images.';

  @override
  String get imageAlreadyExistsDownloads =>
      'An image with this name already exists in Downloads.';

  @override
  String get selectAtLeastOnePdfPage => 'Select at least one PDF page.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'Could not render PDF page $page.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'Could not encode PDF page $page.';
  }

  @override
  String get presentationUnavailable => 'This presentation is unavailable.';

  @override
  String get unableToOpenPresentation => 'Unable to open this presentation.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'Storage access is needed to show presentations';

  @override
  String get noPowerPointFilesFound => 'No PowerPoint files found';

  @override
  String get noMatchingPresentationsFound => 'No matching presentations found';

  @override
  String get noCameraAvailable => 'No camera is available.';

  @override
  String get otherCameraUnavailable => 'The other camera is unavailable.';

  @override
  String get couldNotSwitchCamera => 'Could not switch camera. Try again.';

  @override
  String get flashUnavailable => 'Flash is unavailable.';

  @override
  String get couldNotCaptureImage => 'Could not capture the image. Try again.';

  @override
  String get captureAtLeastOneImage => 'Capture at least one image first.';

  @override
  String get couldNotContinueWithImages =>
      'Could not continue with these images.';

  @override
  String get scannedPages => 'Scanned pages';

  @override
  String get closeCamera => 'Close camera';

  @override
  String get turnFlashOff => 'Turn flash off';

  @override
  String get turnFlashOn => 'Turn flash on';

  @override
  String get hideGrid => 'Hide grid';

  @override
  String get showGrid => 'Show grid';

  @override
  String get switchCamera => 'Switch camera';

  @override
  String get capturePage => 'Capture page';

  @override
  String get editSelectedText => 'Edit selected text';

  @override
  String get deleteSelectedText => 'Delete selected text';

  @override
  String get couldNotExportTextOverlay => 'Could not export the text overlay.';

  @override
  String get wordDocumentUnavailable => 'This Word document is unavailable.';

  @override
  String get unableToOpenWordDocument => 'Unable to open this Word document.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Storage access is needed to show Word documents';

  @override
  String get noWordDocumentsFound => 'No Word documents found';

  @override
  String get noMatchingWordDocumentsFound => 'No matching Word documents found';

  @override
  String permissionRequiredBody(String appName) {
    return 'To read and edit documents on your device, please allow $appName to access all your files.';
  }

  @override
  String get feedbackEmailSubject =>
      'Feedback or Suggestions - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'Move to Recycle bin?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'Files moved to the Recycle Bin will be kept for $days days.';
  }

  @override
  String get moveToRecycleBin => 'Move to Recycle Bin';

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get recycleBinEmptyTitle => 'The recycle bin is empty';

  @override
  String get recycleBinEmptyDescription =>
      'Files deleted within 30 days can be restored from the recycle bin';

  @override
  String get movedToRecycleBin => 'Moved to Recycle Bin';

  @override
  String get fileDeletedPermanently => 'File deleted permanently';

  @override
  String get couldNotMoveToRecycleBin => 'Could not move file to Recycle Bin.';

  @override
  String get couldNotDeleteFile => 'Could not delete file.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'This file will be permanently deleted and cannot be recovered.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return 'Deleted $date';
  }

  @override
  String get deleteConfirmTitle => 'Are you sure you want to delete?';

  @override
  String get deleteConfirmMessage =>
      'Once deleted, the file(s) can’t be restored.';

  @override
  String get restore => 'Restore';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files restored',
      one: '1 file restored',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files deleted permanently',
      one: '1 file deleted permanently',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'Could not restore file.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'Files in the recycle bin will be permanently deleted after $days days.';
  }
}
