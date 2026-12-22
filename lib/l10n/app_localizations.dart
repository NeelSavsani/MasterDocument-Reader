import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('gu'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ur'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Master Document Reader'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @exitPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to quit?'**
  String get exitPrompt;

  /// No description provided for @permissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequiredTitle;

  /// No description provided for @permissionRequiredBodyBefore.
  ///
  /// In en, this message translates to:
  /// **'To read and edit documents on your device, please allow '**
  String get permissionRequiredBodyBefore;

  /// No description provided for @permissionRequiredBodyAfter.
  ///
  /// In en, this message translates to:
  /// **' to access all your files'**
  String get permissionRequiredBodyAfter;

  /// No description provided for @couldNotOpenPermissionSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not open Android permission settings'**
  String get couldNotOpenPermissionSettings;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No description provided for @confirmLanguage.
  ///
  /// In en, this message translates to:
  /// **'Confirm language'**
  String get confirmLanguage;

  /// No description provided for @applyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLanguage;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get systemDefault;

  /// No description provided for @systemDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use system language'**
  String get systemDefaultSubtitle;

  /// No description provided for @currentlyApplied.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentlyApplied;

  /// No description provided for @noMatchingLanguages.
  ///
  /// In en, this message translates to:
  /// **'No matching languages'**
  String get noMatchingLanguages;

  /// No description provided for @translationComplete.
  ///
  /// In en, this message translates to:
  /// **'Full translation'**
  String get translationComplete;

  /// No description provided for @translationPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial translation (English fallback)'**
  String get translationPartial;

  /// No description provided for @translationAwaiting.
  ///
  /// In en, this message translates to:
  /// **'English fallback (translation pending)'**
  String get translationAwaiting;

  /// No description provided for @translationAwaitingNotice.
  ///
  /// In en, this message translates to:
  /// **'Full translation is not available yet for {language}. The app interface will use English until translated resources are added.'**
  String translationAwaitingNotice(String language);

  /// No description provided for @allFiles.
  ///
  /// In en, this message translates to:
  /// **'All Files'**
  String get allFiles;

  /// No description provided for @directories.
  ///
  /// In en, this message translates to:
  /// **'Directories'**
  String get directories;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @converterSection.
  ///
  /// In en, this message translates to:
  /// **'Converter'**
  String get converterSection;

  /// No description provided for @toolsSection.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsSection;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file} other{{count} files}}'**
  String filesCount(int count);

  /// No description provided for @accessNeeded.
  ///
  /// In en, this message translates to:
  /// **'Access needed'**
  String get accessNeeded;

  /// No description provided for @waitingForStorageAccess.
  ///
  /// In en, this message translates to:
  /// **'Waiting for storage access…'**
  String get waitingForStorageAccess;

  /// No description provided for @allowStorageAccessToCount.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access to count files'**
  String get allowStorageAccessToCount;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in Settings to scan documents.'**
  String get cameraPermissionMessage;

  /// No description provided for @cameraAccessNeeded.
  ///
  /// In en, this message translates to:
  /// **'Camera access is needed to scan documents.'**
  String get cameraAccessNeeded;

  /// No description provided for @couldNotOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. Try again.'**
  String get couldNotOpenCamera;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get categoryPdf;

  /// No description provided for @categoryWord.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get categoryWord;

  /// No description provided for @categoryExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get categoryExcel;

  /// No description provided for @categoryPpt.
  ///
  /// In en, this message translates to:
  /// **'PPT'**
  String get categoryPpt;

  /// No description provided for @categoryTxt.
  ///
  /// In en, this message translates to:
  /// **'TXT'**
  String get categoryTxt;

  /// No description provided for @categoryBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get categoryBookmark;

  /// No description provided for @categoryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get categoryRecent;

  /// No description provided for @toolImageToPdf.
  ///
  /// In en, this message translates to:
  /// **'Image to PDF'**
  String get toolImageToPdf;

  /// No description provided for @toolScanToPdf.
  ///
  /// In en, this message translates to:
  /// **'Scan to PDF'**
  String get toolScanToPdf;

  /// No description provided for @toolCreatePdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get toolCreatePdf;

  /// No description provided for @toolPdfToWord.
  ///
  /// In en, this message translates to:
  /// **'PDF to Word'**
  String get toolPdfToWord;

  /// No description provided for @toolWordToPdf.
  ///
  /// In en, this message translates to:
  /// **'Word to PDF'**
  String get toolWordToPdf;

  /// No description provided for @toolPdfToImage.
  ///
  /// In en, this message translates to:
  /// **'PDF to Image'**
  String get toolPdfToImage;

  /// No description provided for @toolPptToPdf.
  ///
  /// In en, this message translates to:
  /// **'PPT to PDF'**
  String get toolPptToPdf;

  /// No description provided for @toolEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get toolEditText;

  /// No description provided for @toolAnnotatePdf.
  ///
  /// In en, this message translates to:
  /// **'Annotate PDF'**
  String get toolAnnotatePdf;

  /// No description provided for @toolAddText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get toolAddText;

  /// No description provided for @toolFillSignPdf.
  ///
  /// In en, this message translates to:
  /// **'Fill & Sign PDF'**
  String get toolFillSignPdf;

  /// No description provided for @toolMergePdf.
  ///
  /// In en, this message translates to:
  /// **'Merge PDF'**
  String get toolMergePdf;

  /// No description provided for @toolSplitPdf.
  ///
  /// In en, this message translates to:
  /// **'Split PDF'**
  String get toolSplitPdf;

  /// No description provided for @toolManagePages.
  ///
  /// In en, this message translates to:
  /// **'Manage Pages'**
  String get toolManagePages;

  /// No description provided for @toolCompressPdf.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get toolCompressPdf;

  /// No description provided for @toolRecycleBin.
  ///
  /// In en, this message translates to:
  /// **'Recycle Bin'**
  String get toolRecycleBin;

  /// No description provided for @sortFiles.
  ///
  /// In en, this message translates to:
  /// **'Sort files'**
  String get sortFiles;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get sortOrder;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDate;

  /// No description provided for @sortFileSize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get sortFileSize;

  /// No description provided for @sortFileType.
  ///
  /// In en, this message translates to:
  /// **'File Type'**
  String get sortFileType;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @storageAccessNeededToShowFiles.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show files'**
  String get storageAccessNeededToShowFiles;

  /// No description provided for @waitingForAccess.
  ///
  /// In en, this message translates to:
  /// **'Waiting for access…'**
  String get waitingForAccess;

  /// No description provided for @allowStorageAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access'**
  String get allowStorageAccess;

  /// No description provided for @noRecentFiles.
  ///
  /// In en, this message translates to:
  /// **'No recent files'**
  String get noRecentFiles;

  /// No description provided for @noBookmarkedFiles.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked files'**
  String get noBookmarkedFiles;

  /// No description provided for @noCategoryFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No {category} files found'**
  String noCategoryFilesFound(String category);

  /// No description provided for @searchForFiles.
  ///
  /// In en, this message translates to:
  /// **'Search for files...'**
  String get searchForFiles;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @storageAccessNeededToSearch.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to search files'**
  String get storageAccessNeededToSearch;

  /// No description provided for @noFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No files found'**
  String get noFilesFound;

  /// No description provided for @noMatchingFiles.
  ///
  /// In en, this message translates to:
  /// **'No matching files'**
  String get noMatchingFiles;

  /// No description provided for @searchFolders.
  ///
  /// In en, this message translates to:
  /// **'Search folders'**
  String get searchFolders;

  /// No description provided for @internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal Storage'**
  String get internalStorage;

  /// No description provided for @storageAccessNeededDirectories.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show directories'**
  String get storageAccessNeededDirectories;

  /// No description provided for @noMatchingFoldersOrFiles.
  ///
  /// In en, this message translates to:
  /// **'No matching folders or files'**
  String get noMatchingFoldersOrFiles;

  /// No description provided for @emptyDirectory.
  ///
  /// In en, this message translates to:
  /// **'No folders or documents here'**
  String get emptyDirectory;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @othersSection.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get othersSection;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateUs;

  /// No description provided for @feedbackOrSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Feedback or Suggestions'**
  String get feedbackOrSuggestions;

  /// No description provided for @moreApps.
  ///
  /// In en, this message translates to:
  /// **'More Apps'**
  String get moreApps;

  /// No description provided for @privacyAndPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and Policy'**
  String get privacyAndPolicy;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @searchSettings.
  ///
  /// In en, this message translates to:
  /// **'Search settings...'**
  String get searchSettings;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @noMatchingSettings.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get noMatchingSettings;

  /// No description provided for @themeSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get themeSystemDefault;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @applyTheme.
  ///
  /// In en, this message translates to:
  /// **'Apply theme'**
  String get applyTheme;

  /// No description provided for @unableOpenFileAccessSettings.
  ///
  /// In en, this message translates to:
  /// **'Unable to open Android file access settings.'**
  String get unableOpenFileAccessSettings;

  /// No description provided for @noEmailAppAvailable.
  ///
  /// In en, this message translates to:
  /// **'No email app is available on this device.'**
  String get noEmailAppAvailable;

  /// No description provided for @unableOpenEmailApp.
  ///
  /// In en, this message translates to:
  /// **'Unable to open email application.'**
  String get unableOpenEmailApp;

  /// No description provided for @selectAFile.
  ///
  /// In en, this message translates to:
  /// **'Select a file'**
  String get selectAFile;

  /// No description provided for @searchPdfs.
  ///
  /// In en, this message translates to:
  /// **'Search PDFs'**
  String get searchPdfs;

  /// No description provided for @searchWordDocuments.
  ///
  /// In en, this message translates to:
  /// **'Search Word documents'**
  String get searchWordDocuments;

  /// No description provided for @searchPowerPointFiles.
  ///
  /// In en, this message translates to:
  /// **'Search PowerPoint files'**
  String get searchPowerPointFiles;

  /// No description provided for @couldNotAccessDeviceFiles.
  ///
  /// In en, this message translates to:
  /// **'Could not access device files.'**
  String get couldNotAccessDeviceFiles;

  /// No description provided for @couldNotScanEditableText.
  ///
  /// In en, this message translates to:
  /// **'Could not scan this PDF for editable text.'**
  String get couldNotScanEditableText;

  /// No description provided for @noEditingTextFound.
  ///
  /// In en, this message translates to:
  /// **'No editing text found. Please select another file'**
  String get noEditingTextFound;

  /// No description provided for @couldNotOpenManagePages.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for page management.'**
  String get couldNotOpenManagePages;

  /// No description provided for @couldNotOpenAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for annotation.'**
  String get couldNotOpenAnnotate;

  /// No description provided for @couldNotOpenFillSign.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for Fill & Sign.'**
  String get couldNotOpenFillSign;

  /// No description provided for @couldNotOpenAddText.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for editing.'**
  String get couldNotOpenAddText;

  /// No description provided for @pdfPagesUpdatedNotice.
  ///
  /// In en, this message translates to:
  /// **'PDF pages updated and saved in Downloads.'**
  String get pdfPagesUpdatedNotice;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileName;

  /// No description provided for @enterFileName.
  ///
  /// In en, this message translates to:
  /// **'Enter file name'**
  String get enterFileName;

  /// No description provided for @validPdfFilename.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid PDF filename.'**
  String get validPdfFilename;

  /// No description provided for @clearFilename.
  ///
  /// In en, this message translates to:
  /// **'Clear filename'**
  String get clearFilename;

  /// No description provided for @pageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get pageSize;

  /// No description provided for @pageColor.
  ///
  /// In en, this message translates to:
  /// **'Page Color'**
  String get pageColor;

  /// No description provided for @orientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get orientation;

  /// No description provided for @pageCount.
  ///
  /// In en, this message translates to:
  /// **'Page Count'**
  String get pageCount;

  /// No description provided for @portrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get portrait;

  /// No description provided for @landscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get landscape;

  /// No description provided for @addPage.
  ///
  /// In en, this message translates to:
  /// **'Add Page'**
  String get addPage;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get addText;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImage;

  /// No description provided for @annotate.
  ///
  /// In en, this message translates to:
  /// **'Annotate'**
  String get annotate;

  /// No description provided for @fillAndSign.
  ///
  /// In en, this message translates to:
  /// **'Fill & Sign'**
  String get fillAndSign;

  /// No description provided for @closeEditor.
  ///
  /// In en, this message translates to:
  /// **'Close editor'**
  String get closeEditor;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @createPdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get createPdf;

  /// No description provided for @addSelectedImages.
  ///
  /// In en, this message translates to:
  /// **'Add selected images'**
  String get addSelectedImages;

  /// No description provided for @useSignature.
  ///
  /// In en, this message translates to:
  /// **'Use signature'**
  String get useSignature;

  /// No description provided for @tapToAddSymbol.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to add a symbol'**
  String get tapToAddSymbol;

  /// No description provided for @textCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied to clipboard'**
  String get textCopied;

  /// No description provided for @pdfEditedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'PDF edited successfully'**
  String get pdfEditedSuccessfully;

  /// No description provided for @pdfFilledSignedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'PDF Filled & Signed Successfully'**
  String get pdfFilledSignedSuccessfully;

  /// No description provided for @enterText.
  ///
  /// In en, this message translates to:
  /// **'Enter text'**
  String get enterText;

  /// No description provided for @autoFit.
  ///
  /// In en, this message translates to:
  /// **'Auto fit'**
  String get autoFit;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// No description provided for @underline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get underline;

  /// No description provided for @strikethrough.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get strikethrough;

  /// No description provided for @chooseColor.
  ///
  /// In en, this message translates to:
  /// **'Choose color'**
  String get chooseColor;

  /// No description provided for @useColor.
  ///
  /// In en, this message translates to:
  /// **'Use color'**
  String get useColor;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @eraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get eraser;

  /// No description provided for @clearAnnotationsOnPage.
  ///
  /// In en, this message translates to:
  /// **'Clear annotations on this page'**
  String get clearAnnotationsOnPage;

  /// No description provided for @smallSize.
  ///
  /// In en, this message translates to:
  /// **'Small size'**
  String get smallSize;

  /// No description provided for @mediumSize.
  ///
  /// In en, this message translates to:
  /// **'Medium size'**
  String get mediumSize;

  /// No description provided for @largeSize.
  ///
  /// In en, this message translates to:
  /// **'Large size'**
  String get largeSize;

  /// No description provided for @lowQuality.
  ///
  /// In en, this message translates to:
  /// **'Low quality'**
  String get lowQuality;

  /// No description provided for @goodQuality.
  ///
  /// In en, this message translates to:
  /// **'Good quality'**
  String get goodQuality;

  /// No description provided for @bestQuality.
  ///
  /// In en, this message translates to:
  /// **'Best quality'**
  String get bestQuality;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get customRange;

  /// No description provided for @customRangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split by custom range'**
  String get customRangeSubtitle;

  /// No description provided for @fixedRange.
  ///
  /// In en, this message translates to:
  /// **'Fixed range'**
  String get fixedRange;

  /// No description provided for @fixedRangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split by fixed page interval'**
  String get fixedRangeSubtitle;

  /// No description provided for @addPdfs.
  ///
  /// In en, this message translates to:
  /// **'Add PDFs'**
  String get addPdfs;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeItem(String name);

  /// No description provided for @removeOutput.
  ///
  /// In en, this message translates to:
  /// **'Remove output'**
  String get removeOutput;

  /// No description provided for @editFilename.
  ///
  /// In en, this message translates to:
  /// **'Edit filename'**
  String get editFilename;

  /// No description provided for @renameType.
  ///
  /// In en, this message translates to:
  /// **'Rename {fileType}'**
  String renameType(String fileType);

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboard;

  /// No description provided for @viewLocally.
  ///
  /// In en, this message translates to:
  /// **'View locally'**
  String get viewLocally;

  /// No description provided for @compress.
  ///
  /// In en, this message translates to:
  /// **'Compress'**
  String get compress;

  /// No description provided for @compressingPdf.
  ///
  /// In en, this message translates to:
  /// **'Compressing PDF...'**
  String get compressingPdf;

  /// No description provided for @convertToWord.
  ///
  /// In en, this message translates to:
  /// **'Convert to Word'**
  String get convertToWord;

  /// No description provided for @convertToPdf.
  ///
  /// In en, this message translates to:
  /// **'Convert to PDF'**
  String get convertToPdf;

  /// No description provided for @viewOptions.
  ///
  /// In en, this message translates to:
  /// **'View Options'**
  String get viewOptions;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to Page'**
  String get goToPage;

  /// No description provided for @printAction.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printAction;

  /// No description provided for @presentInFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Present in fullscreen'**
  String get presentInFullscreen;

  /// No description provided for @exitPresentation.
  ///
  /// In en, this message translates to:
  /// **'Exit presentation'**
  String get exitPresentation;

  /// No description provided for @searchInDocument.
  ///
  /// In en, this message translates to:
  /// **'Search in document'**
  String get searchInDocument;

  /// No description provided for @searchInPdf.
  ///
  /// In en, this message translates to:
  /// **'Search in PDF'**
  String get searchInPdf;

  /// No description provided for @searchInPresentation.
  ///
  /// In en, this message translates to:
  /// **'Search in presentation'**
  String get searchInPresentation;

  /// No description provided for @storagePath.
  ///
  /// In en, this message translates to:
  /// **'Storage path'**
  String get storagePath;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Last Modified'**
  String get lastModified;

  /// No description provided for @lastViewed.
  ///
  /// In en, this message translates to:
  /// **'Last Viewed'**
  String get lastViewed;

  /// No description provided for @unableToOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this file.'**
  String get unableToOpenFile;

  /// No description provided for @unableToShareFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to share this file.'**
  String get unableToShareFile;

  /// No description provided for @unableToUpdateBookmark.
  ///
  /// In en, this message translates to:
  /// **'Unable to update bookmark.'**
  String get unableToUpdateBookmark;

  /// No description provided for @sharingNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not available on this device.'**
  String get sharingNotAvailable;

  /// No description provided for @printingNotAvailablePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF printing is available on Android.'**
  String get printingNotAvailablePdf;

  /// No description provided for @sharingNotAvailablePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF sharing is available on Android.'**
  String get sharingNotAvailablePdf;

  /// No description provided for @printingNotAvailableExcel.
  ///
  /// In en, this message translates to:
  /// **'Printing Excel files is not available yet.'**
  String get printingNotAvailableExcel;

  /// No description provided for @printingNotAvailablePpt.
  ///
  /// In en, this message translates to:
  /// **'Printing PowerPoint files is not available yet.'**
  String get printingNotAvailablePpt;

  /// No description provided for @printingNotAvailableTxt.
  ///
  /// In en, this message translates to:
  /// **'Printing text files is not available yet.'**
  String get printingNotAvailableTxt;

  /// No description provided for @printingNotAvailableWord.
  ///
  /// In en, this message translates to:
  /// **'Printing Word documents is not available yet.'**
  String get printingNotAvailableWord;

  /// No description provided for @couldNotSaveConvertedPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the converted PDF.'**
  String get couldNotSaveConvertedPdf;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @doodle.
  ///
  /// In en, this message translates to:
  /// **'Doodle'**
  String get doodle;

  /// No description provided for @textTool.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textTool;

  /// No description provided for @leftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get leftLabel;

  /// No description provided for @rightLabel.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get rightLabel;

  /// No description provided for @removePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page'**
  String get removePage;

  /// No description provided for @addPagesCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count} page(s)'**
  String addPagesCount(int count);

  /// No description provided for @couldNotLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not load this image.'**
  String get couldNotLoadImage;

  /// No description provided for @couldNotCropImages.
  ///
  /// In en, this message translates to:
  /// **'Could not crop the selected images.'**
  String get couldNotCropImages;

  /// No description provided for @couldNotExportDoodle.
  ///
  /// In en, this message translates to:
  /// **'Could not export the doodle.'**
  String get couldNotExportDoodle;

  /// No description provided for @couldNotFinishProcessingImages.
  ///
  /// In en, this message translates to:
  /// **'Could not finish processing images.'**
  String get couldNotFinishProcessingImages;

  /// No description provided for @couldNotOpenDoodleEditor.
  ///
  /// In en, this message translates to:
  /// **'Could not open the doodle editor.'**
  String get couldNotOpenDoodleEditor;

  /// No description provided for @couldNotOpenTextEditor.
  ///
  /// In en, this message translates to:
  /// **'Could not open the text editor.'**
  String get couldNotOpenTextEditor;

  /// No description provided for @brushSize.
  ///
  /// In en, this message translates to:
  /// **'Brush size'**
  String get brushSize;

  /// No description provided for @createSignature.
  ///
  /// In en, this message translates to:
  /// **'Create signature'**
  String get createSignature;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @unsavedEditsMessage.
  ///
  /// In en, this message translates to:
  /// **'Your document edits have not been saved.'**
  String get unsavedEditsMessage;

  /// No description provided for @splitMethod.
  ///
  /// In en, this message translates to:
  /// **'Split method'**
  String get splitMethod;

  /// No description provided for @intervalSettings.
  ///
  /// In en, this message translates to:
  /// **'Interval settings'**
  String get intervalSettings;

  /// No description provided for @convertedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Converted Successfully'**
  String get convertedSuccessfully;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @selectPages.
  ///
  /// In en, this message translates to:
  /// **'Select pages'**
  String get selectPages;

  /// No description provided for @applyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to all'**
  String get applyToAll;

  /// No description provided for @tapToEnter.
  ///
  /// In en, this message translates to:
  /// **'Tap to enter'**
  String get tapToEnter;

  /// No description provided for @opacity.
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get opacity;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @selectedImagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Images:'**
  String get selectedImagesLabel;

  /// No description provided for @brushTool.
  ///
  /// In en, this message translates to:
  /// **'Brush'**
  String get brushTool;

  /// No description provided for @lineTool.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get lineTool;

  /// No description provided for @arrowTool.
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get arrowTool;

  /// No description provided for @rectangleTool.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get rectangleTool;

  /// No description provided for @roundedRectangleTool.
  ///
  /// In en, this message translates to:
  /// **'Rounded Rectangle'**
  String get roundedRectangleTool;

  /// No description provided for @circleTool.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get circleTool;

  /// No description provided for @starTool.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get starTool;

  /// No description provided for @triangleTool.
  ///
  /// In en, this message translates to:
  /// **'Triangle'**
  String get triangleTool;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @pdfNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A PDF with this name already exists. Choose another name.'**
  String get pdfNameAlreadyExists;

  /// No description provided for @longPressToSort.
  ///
  /// In en, this message translates to:
  /// **'Long press to sort manually'**
  String get longPressToSort;

  /// No description provided for @keepOnePage.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one page to save the PDF.'**
  String get keepOnePage;

  /// No description provided for @addOneImage.
  ///
  /// In en, this message translates to:
  /// **'Add at least one image to create a PDF.'**
  String get addOneImage;

  /// No description provided for @chooseAlbum.
  ///
  /// In en, this message translates to:
  /// **'Choose an album'**
  String get chooseAlbum;

  /// No description provided for @editorTips.
  ///
  /// In en, this message translates to:
  /// **'Editor tips'**
  String get editorTips;

  /// No description provided for @editorTipsDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the toolbar to add text, images, freehand annotations, or a signature. Tap an object to select it, drag it to move it, and use its corner handle to resize it. Undo and redo are in the top bar. Confirm to create your PDF.'**
  String get editorTipsDescription;

  /// No description provided for @pageOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pageOfTotal(int current, int total);

  /// No description provided for @tapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get tapToEdit;

  /// No description provided for @imagesGenerated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image generated} other{{count} images generated}}'**
  String imagesGenerated(int count);

  /// No description provided for @wordConversionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Text and paragraphs were converted on this device. Images and complex layouts may differ.'**
  String get wordConversionDisclaimer;

  /// No description provided for @renameFileType.
  ///
  /// In en, this message translates to:
  /// **'Rename {fileType}'**
  String renameFileType(String fileType);

  /// No description provided for @savedBytes.
  ///
  /// In en, this message translates to:
  /// **'Saved {size}'**
  String savedBytes(String size);

  /// No description provided for @noSpaceSaved.
  ///
  /// In en, this message translates to:
  /// **'No space saved'**
  String get noSpaceSaved;

  /// No description provided for @reductionPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% reduction'**
  String reductionPercent(String percent);

  /// No description provided for @outputLargerThanOriginal.
  ///
  /// In en, this message translates to:
  /// **'Output is larger than the original'**
  String get outputLargerThanOriginal;

  /// No description provided for @outputUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Output size is unchanged'**
  String get outputUnchanged;

  /// No description provided for @originalPdfLabel.
  ///
  /// In en, this message translates to:
  /// **'Original PDF'**
  String get originalPdfLabel;

  /// No description provided for @originalSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get originalSizeLabel;

  /// No description provided for @compressedSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Compressed size'**
  String get compressedSizeLabel;

  /// No description provided for @spaceSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Space saved'**
  String get spaceSavedLabel;

  /// No description provided for @reductionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reduction'**
  String get reductionLabel;

  /// No description provided for @convertedImagePreview.
  ///
  /// In en, this message translates to:
  /// **'Converted image preview'**
  String get convertedImagePreview;

  /// No description provided for @sourcePdfPreview.
  ///
  /// In en, this message translates to:
  /// **'Source PDF preview'**
  String get sourcePdfPreview;

  /// No description provided for @fileTypeRenamed.
  ///
  /// In en, this message translates to:
  /// **'{fileType} renamed successfully'**
  String fileTypeRenamed(String fileType);

  /// No description provided for @fileTypeAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A {fileType} with that name already exists'**
  String fileTypeAlreadyExists(String fileType);

  /// No description provided for @generatedFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Generated {fileType} not found'**
  String generatedFileMissing(String fileType);

  /// No description provided for @pdfHasNoPages.
  ///
  /// In en, this message translates to:
  /// **'The PDF has no pages'**
  String get pdfHasNoPages;

  /// No description provided for @pdfPreviewRenderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not render PDF preview'**
  String get pdfPreviewRenderFailed;

  /// No description provided for @pdfPreviewEncodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not encode PDF preview'**
  String get pdfPreviewEncodeFailed;

  /// No description provided for @invalidFileNameCharacters.
  ///
  /// In en, this message translates to:
  /// **'The file name contains invalid characters'**
  String get invalidFileNameCharacters;

  /// No description provided for @renameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Renaming is unavailable on this device'**
  String get renameUnavailable;

  /// No description provided for @pdfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'PDF file is unavailable'**
  String get pdfUnavailable;

  /// No description provided for @downloadsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open Downloads'**
  String get downloadsUnavailable;

  /// No description provided for @fileManagerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File manager is unavailable on this device'**
  String get fileManagerUnavailable;

  /// No description provided for @openFileInAppFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file in this app'**
  String get openFileInAppFailed;

  /// No description provided for @compressionLabel.
  ///
  /// In en, this message translates to:
  /// **'Compression'**
  String get compressionLabel;

  /// No description provided for @compressedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Compressed Successfully'**
  String get compressedSuccessfully;

  /// No description provided for @imagesConvertedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Images Converted Successfully'**
  String get imagesConvertedSuccessfully;

  /// No description provided for @couldNotRenameFileType.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the {fileType}'**
  String couldNotRenameFileType(String fileType);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @addPages.
  ///
  /// In en, this message translates to:
  /// **'Add Pages'**
  String get addPages;

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageNumber(int number);

  /// No description provided for @couldNotAccessStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not access storage.'**
  String get couldNotAccessStorage;

  /// No description provided for @pdfNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This PDF is no longer available.'**
  String get pdfNoLongerAvailable;

  /// No description provided for @unableToOpenThisPdf.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this PDF.'**
  String get unableToOpenThisPdf;

  /// No description provided for @storageAccessNeededToShowPdfs.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show PDFs'**
  String get storageAccessNeededToShowPdfs;

  /// No description provided for @noPdfFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No PDF files found'**
  String get noPdfFilesFound;

  /// No description provided for @noMatchingPdfsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching PDFs found'**
  String get noMatchingPdfsFound;

  /// No description provided for @addedToBookmark.
  ///
  /// In en, this message translates to:
  /// **'Added to Bookmark'**
  String get addedToBookmark;

  /// No description provided for @removedFromBookmark.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmark'**
  String get removedFromBookmark;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get removeBookmark;

  /// No description provided for @pageByPageHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Page By Page - Horizontal'**
  String get pageByPageHorizontal;

  /// No description provided for @pageByPageVertical.
  ///
  /// In en, this message translates to:
  /// **'Page By Page - Vertical'**
  String get pageByPageVertical;

  /// No description provided for @continuousHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Continuous - Horizontal'**
  String get continuousHorizontal;

  /// No description provided for @continuousVerticalDefault.
  ///
  /// In en, this message translates to:
  /// **'Continuous - Vertical (default)'**
  String get continuousVerticalDefault;

  /// No description provided for @unableToSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Unable to share this PDF.'**
  String get unableToSharePdf;

  /// No description provided for @unableToPrintPdf.
  ///
  /// In en, this message translates to:
  /// **'Unable to print this PDF.'**
  String get unableToPrintPdf;

  /// No description provided for @pdfCompressedSavedDownloads.
  ///
  /// In en, this message translates to:
  /// **'PDF compressed successfully and saved in Downloads.'**
  String get pdfCompressedSavedDownloads;

  /// No description provided for @couldNotSaveCompressedPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the compressed PDF.'**
  String get couldNotSaveCompressedPdf;

  /// No description provided for @couldNotChooseUnusedFilename.
  ///
  /// In en, this message translates to:
  /// **'Could not choose an unused output filename.'**
  String get couldNotChooseUnusedFilename;

  /// No description provided for @couldNotSafelyCompressPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not safely compress this PDF. The original file was not changed.'**
  String get couldNotSafelyCompressPdf;

  /// No description provided for @wordFileAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A Word file with this name already exists. Choose another name.'**
  String get wordFileAlreadyExists;

  /// No description provided for @couldNotSaveWordFile.
  ///
  /// In en, this message translates to:
  /// **'Could not save the Word file. Please try again.'**
  String get couldNotSaveWordFile;

  /// No description provided for @savedDocxCouldNotBeVerified.
  ///
  /// In en, this message translates to:
  /// **'The saved DOCX could not be verified.'**
  String get savedDocxCouldNotBeVerified;

  /// No description provided for @notEnoughStorageForWord.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage to create the Word document.'**
  String get notEnoughStorageForWord;

  /// No description provided for @pdfToWordConversionFailed.
  ///
  /// In en, this message translates to:
  /// **'PDF to Word conversion failed.'**
  String get pdfToWordConversionFailed;

  /// No description provided for @couldNotReadPdfForWord.
  ///
  /// In en, this message translates to:
  /// **'Could not read this PDF. It may be damaged or password protected.'**
  String get couldNotReadPdfForWord;

  /// No description provided for @convertingToWord.
  ///
  /// In en, this message translates to:
  /// **'Converting to Word...'**
  String get convertingToWord;

  /// No description provided for @enterPageNumberToJump.
  ///
  /// In en, this message translates to:
  /// **'Enter Page Number to Jump'**
  String get enterPageNumberToJump;

  /// No description provided for @pageNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter the page number (1 to {count}):'**
  String pageNumberRange(int count);

  /// No description provided for @readingLayoutAndAppearance.
  ///
  /// In en, this message translates to:
  /// **'Reading layout and Appearance'**
  String get readingLayoutAndAppearance;

  /// No description provided for @compressionNoReduction.
  ///
  /// In en, this message translates to:
  /// **'No meaningful file-size reduction was achieved. The PDF may already be optimized or contain unsupported features. The original file was not changed.'**
  String get compressionNoReduction;

  /// No description provided for @pptSlidesExportNotice.
  ///
  /// In en, this message translates to:
  /// **'Slides are exported as rendered images. Text in the PDF is not selectable.'**
  String get pptSlidesExportNotice;

  /// No description provided for @couldNotReadPresentation.
  ///
  /// In en, this message translates to:
  /// **'The selected presentation cannot be read.'**
  String get couldNotReadPresentation;

  /// No description provided for @passwordProtectedPresentationCannotConvert.
  ///
  /// In en, this message translates to:
  /// **'Password-protected presentations cannot be converted.'**
  String get passwordProtectedPresentationCannotConvert;

  /// No description provided for @couldNotConvertPresentation.
  ///
  /// In en, this message translates to:
  /// **'Could not convert this presentation. Please try again.'**
  String get couldNotConvertPresentation;

  /// No description provided for @convertingToPdf.
  ///
  /// In en, this message translates to:
  /// **'Converting to PDF...'**
  String get convertingToPdf;

  /// No description provided for @enterSlideNumberToJump.
  ///
  /// In en, this message translates to:
  /// **'Enter Slide Number to Jump'**
  String get enterSlideNumberToJump;

  /// No description provided for @slideNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter the slide number (1 to {count}):'**
  String slideNumberRange(int count);

  /// No description provided for @unableToReadTextFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to read this text file'**
  String get unableToReadTextFile;

  /// No description provided for @continuousVertical.
  ///
  /// In en, this message translates to:
  /// **'Continuous - Vertical'**
  String get continuousVertical;

  /// No description provided for @unableToReadRtfFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to read this RTF file'**
  String get unableToReadRtfFile;

  /// No description provided for @wordViewerPdfExportNotice.
  ///
  /// In en, this message translates to:
  /// **'This viewer exports rendered pages. Text in the PDF is not selectable'**
  String get wordViewerPdfExportNotice;

  /// No description provided for @couldNotReadWordDocument.
  ///
  /// In en, this message translates to:
  /// **'The selected Word document cannot be read'**
  String get couldNotReadWordDocument;

  /// No description provided for @passwordProtectedWordCannotConvert.
  ///
  /// In en, this message translates to:
  /// **'Password-protected Word documents cannot be converted'**
  String get passwordProtectedWordCannotConvert;

  /// No description provided for @couldNotConvertWordDocument.
  ///
  /// In en, this message translates to:
  /// **'Could not convert this Word document. Please try again.'**
  String get couldNotConvertWordDocument;

  /// No description provided for @galleryImageCount.
  ///
  /// In en, this message translates to:
  /// **'Images: {count}'**
  String galleryImageCount(int count);

  /// No description provided for @selectedItemCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedItemCount(int count);

  /// No description provided for @numberedSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature {number}'**
  String numberedSignature(int number);

  /// No description provided for @createNewSignature.
  ///
  /// In en, this message translates to:
  /// **'Create new signature'**
  String get createNewSignature;

  /// No description provided for @templateBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get templateBlank;

  /// No description provided for @templateCornell.
  ///
  /// In en, this message translates to:
  /// **'Cornell'**
  String get templateCornell;

  /// No description provided for @templateNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get templateNotes;

  /// No description provided for @paperLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get paperLetter;

  /// No description provided for @paperLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get paperLegal;

  /// No description provided for @pageDimensions.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height} mm'**
  String pageDimensions(String width, String height);

  /// No description provided for @decreasePageCount.
  ///
  /// In en, this message translates to:
  /// **'Decrease page count'**
  String get decreasePageCount;

  /// No description provided for @increasePageCount.
  ///
  /// In en, this message translates to:
  /// **'Increase page count'**
  String get increasePageCount;

  /// No description provided for @imageOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Image {current} of {total}'**
  String imageOfTotal(int current, int total);

  /// No description provided for @filterOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get filterOriginal;

  /// No description provided for @filterAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get filterAuto;

  /// No description provided for @filterDocs.
  ///
  /// In en, this message translates to:
  /// **'Docs'**
  String get filterDocs;

  /// No description provided for @filterColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get filterColor;

  /// No description provided for @filterImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get filterImage;

  /// No description provided for @filterSuper.
  ///
  /// In en, this message translates to:
  /// **'Super'**
  String get filterSuper;

  /// No description provided for @filterEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get filterEnhance;

  /// No description provided for @filterEnhance2.
  ///
  /// In en, this message translates to:
  /// **'Enhance 2'**
  String get filterEnhance2;

  /// No description provided for @filterBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'B&W'**
  String get filterBlackWhite;

  /// No description provided for @filterBlackWhite2.
  ///
  /// In en, this message translates to:
  /// **'B&W 2'**
  String get filterBlackWhite2;

  /// No description provided for @filterGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get filterGray;

  /// No description provided for @filterInvert.
  ///
  /// In en, this message translates to:
  /// **'Invert'**
  String get filterInvert;

  /// No description provided for @couldNotProcessImage.
  ///
  /// In en, this message translates to:
  /// **'Could not process this image.'**
  String get couldNotProcessImage;

  /// No description provided for @couldNotLoadGalleryImages.
  ///
  /// In en, this message translates to:
  /// **'Could not load images. Check photo access and try again.'**
  String get couldNotLoadGalleryImages;

  /// No description provided for @closeAlbums.
  ///
  /// In en, this message translates to:
  /// **'Close albums'**
  String get closeAlbums;

  /// No description provided for @allImages.
  ///
  /// In en, this message translates to:
  /// **'All Images'**
  String get allImages;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @noImagesInAlbum.
  ///
  /// In en, this message translates to:
  /// **'No images in this album'**
  String get noImagesInAlbum;

  /// No description provided for @deselectImage.
  ///
  /// In en, this message translates to:
  /// **'Deselect image'**
  String get deselectImage;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select image'**
  String get selectImage;

  /// No description provided for @albumImagePosition.
  ///
  /// In en, this message translates to:
  /// **'{album} ({position}/{total})'**
  String albumImagePosition(String album, int position, int total);

  /// No description provided for @invalidPageOrder.
  ///
  /// In en, this message translates to:
  /// **'The selected page order is invalid.'**
  String get invalidPageOrder;

  /// No description provided for @couldNotSafelyReorderPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be safely reordered. The original was not changed.'**
  String get couldNotSafelyReorderPdf;

  /// No description provided for @couldNotSavePdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the PDF. Please try again.'**
  String get couldNotSavePdf;

  /// No description provided for @brushSizeValue.
  ///
  /// In en, this message translates to:
  /// **'Brush {size}'**
  String brushSizeValue(String size);

  /// No description provided for @eraserSizeValue.
  ///
  /// In en, this message translates to:
  /// **'Eraser {size}'**
  String eraserSizeValue(String size);

  /// No description provided for @eraserActive.
  ///
  /// In en, this message translates to:
  /// **'Eraser active'**
  String get eraserActive;

  /// No description provided for @pdfAnnotatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'PDF annotated successfully.'**
  String get pdfAnnotatedSuccessfully;

  /// No description provided for @addAnnotationBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Add an annotation before saving.'**
  String get addAnnotationBeforeSaving;

  /// No description provided for @pdfPagesChangedDuringAnnotation.
  ///
  /// In en, this message translates to:
  /// **'The PDF pages changed while the annotation editor was open.'**
  String get pdfPagesChangedDuringAnnotation;

  /// No description provided for @couldNotLoadPdfPage.
  ///
  /// In en, this message translates to:
  /// **'Could not load PDF page {page}.'**
  String couldNotLoadPdfPage(int page);

  /// No description provided for @couldNotFinalizePdfPage.
  ///
  /// In en, this message translates to:
  /// **'Could not finalize page {page}.'**
  String couldNotFinalizePdfPage(int page);

  /// No description provided for @couldNotSafelySaveAnnotatedPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the annotated PDF. The original was not changed.'**
  String get couldNotSafelySaveAnnotatedPdf;

  /// No description provided for @switchToNavigationMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to navigation mode'**
  String get switchToNavigationMode;

  /// No description provided for @switchToDrawingMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to drawing mode'**
  String get switchToDrawingMode;

  /// No description provided for @signatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signatureLabel;

  /// No description provided for @checkSymbol.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkSymbol;

  /// No description provided for @crossSymbol.
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get crossSymbol;

  /// No description provided for @squareSymbol.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get squareSymbol;

  /// No description provided for @horizontalLine.
  ///
  /// In en, this message translates to:
  /// **'Horizontal line'**
  String get horizontalLine;

  /// No description provided for @chooseImage.
  ///
  /// In en, this message translates to:
  /// **'Choose an image'**
  String get chooseImage;

  /// No description provided for @noGalleryImages.
  ///
  /// In en, this message translates to:
  /// **'No images were found in the gallery.'**
  String get noGalleryImages;

  /// No description provided for @tapToPlaceImage.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to place image'**
  String get tapToPlaceImage;

  /// No description provided for @couldNotOpenImageGallery.
  ///
  /// In en, this message translates to:
  /// **'Could not open the image gallery: {error}'**
  String couldNotOpenImageGallery(String error);

  /// No description provided for @couldNotAddImage.
  ///
  /// In en, this message translates to:
  /// **'Could not add this image.'**
  String get couldNotAddImage;

  /// No description provided for @couldNotSavePdfOriginalUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Could not save this PDF. The original was not changed.'**
  String get couldNotSavePdfOriginalUnchanged;

  /// No description provided for @couldNotSaveFilledPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the filled PDF.'**
  String get couldNotSaveFilledPdf;

  /// No description provided for @selectedPdfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The selected PDF is unavailable.'**
  String get selectedPdfUnavailable;

  /// No description provided for @invalidAnnotatedPdf.
  ///
  /// In en, this message translates to:
  /// **'PDFium did not create a valid PDF.'**
  String get invalidAnnotatedPdf;

  /// No description provided for @annotatedPdfPageCountInvalid.
  ///
  /// In en, this message translates to:
  /// **'The annotated PDF failed page-count validation.'**
  String get annotatedPdfPageCountInvalid;

  /// No description provided for @pdfCouldNotOpenForAnnotation.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be opened for annotation. It may be protected or damaged.'**
  String get pdfCouldNotOpenForAnnotation;

  /// No description provided for @couldNotSaveAnnotatedCopy.
  ///
  /// In en, this message translates to:
  /// **'PDFium could not save the annotated copy.'**
  String get couldNotSaveAnnotatedCopy;

  /// No description provided for @mergedPdfsNotice.
  ///
  /// In en, this message translates to:
  /// **'Merged {count} PDFs in the order shown.'**
  String mergedPdfsNotice(int count);

  /// No description provided for @mergeCount.
  ///
  /// In en, this message translates to:
  /// **'Merge ({count})'**
  String mergeCount(int count);

  /// No description provided for @addAtLeastTwoPdfs.
  ///
  /// In en, this message translates to:
  /// **'Add at least two PDFs'**
  String get addAtLeastTwoPdfs;

  /// No description provided for @unreadablePdf.
  ///
  /// In en, this message translates to:
  /// **'Unreadable PDF'**
  String get unreadablePdf;

  /// No description provided for @readingPdfPages.
  ///
  /// In en, this message translates to:
  /// **'Reading pages…'**
  String get readingPdfPages;

  /// No description provided for @pdfPageCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String pdfPageCountLabel(int count);

  /// No description provided for @mergeFileAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A file with that name already exists. Try again.'**
  String get mergeFileAlreadyExists;

  /// No description provided for @couldNotSaveMergedPdfDownloads.
  ///
  /// In en, this message translates to:
  /// **'Could not save the merged PDF to Downloads.'**
  String get couldNotSaveMergedPdfDownloads;

  /// No description provided for @couldNotReadPdfsForMerge.
  ///
  /// In en, this message translates to:
  /// **'One or more PDFs could not be read. They may be damaged or password-protected.'**
  String get couldNotReadPdfsForMerge;

  /// No description provided for @selectValidPdfs.
  ///
  /// In en, this message translates to:
  /// **'Select valid PDFs.'**
  String get selectValidPdfs;

  /// No description provided for @selectAtLeastTwoPdfsToMerge.
  ///
  /// In en, this message translates to:
  /// **'Select at least two PDF files to merge.'**
  String get selectAtLeastTwoPdfsToMerge;

  /// No description provided for @pdfSelectedMoreThanOnce.
  ///
  /// In en, this message translates to:
  /// **'A PDF has been selected more than once.'**
  String get pdfSelectedMoreThanOnce;

  /// No description provided for @invalidMergedPdf.
  ///
  /// In en, this message translates to:
  /// **'The merged document is not a valid PDF.'**
  String get invalidMergedPdf;

  /// No description provided for @pdfNoReadablePages.
  ///
  /// In en, this message translates to:
  /// **'“{name}” has no readable pages.'**
  String pdfNoReadablePages(String name);

  /// No description provided for @editText.
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get editText;

  /// No description provided for @scanningPdfForEditableText.
  ///
  /// In en, this message translates to:
  /// **'Scanning PDF for editable text…'**
  String get scanningPdfForEditableText;

  /// No description provided for @continueWithCount.
  ///
  /// In en, this message translates to:
  /// **'Continue ({count})'**
  String continueWithCount(int count);

  /// No description provided for @pdfCouldNotOpenForTextDetection.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be opened. It may be damaged or password-protected.'**
  String get pdfCouldNotOpenForTextDetection;

  /// No description provided for @outputFilenameAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Another output already uses this filename.'**
  String get outputFilenameAlreadyUsed;

  /// No description provided for @splitPdfsNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Split into 1 PDF. It is saved in Downloads.} other{Split into {count} PDFs. They are saved in Downloads.}}'**
  String splitPdfsNotice(int count);

  /// No description provided for @splitFileAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A file with that name already exists.'**
  String get splitFileAlreadyExists;

  /// No description provided for @couldNotSaveSplitPdfsDownloads.
  ///
  /// In en, this message translates to:
  /// **'Could not save the split PDFs to Downloads.'**
  String get couldNotSaveSplitPdfsDownloads;

  /// No description provided for @couldNotSplitPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not split the PDF. It may be damaged or protected.'**
  String get couldNotSplitPdf;

  /// No description provided for @invalidSelectedPageNumber.
  ///
  /// In en, this message translates to:
  /// **'A selected page number is invalid.'**
  String get invalidSelectedPageNumber;

  /// No description provided for @invalidExtractedPdf.
  ///
  /// In en, this message translates to:
  /// **'The extracted document is not a valid PDF.'**
  String get invalidExtractedPdf;

  /// No description provided for @splitPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'{message} {completed, plural, =1{1 output PDF was already saved in Downloads.} other{{completed} output PDFs were already saved in Downloads.}}'**
  String splitPartialFailure(String message, int completed);

  /// No description provided for @pageRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pages: {start}–{end}'**
  String pageRangeLabel(int start, int end);

  /// No description provided for @noOutputPdfsSelected.
  ///
  /// In en, this message translates to:
  /// **'No output PDFs selected'**
  String get noOutputPdfsSelected;

  /// No description provided for @creatingPdfProgress.
  ///
  /// In en, this message translates to:
  /// **'Creating {completed}/{total}'**
  String creatingPdfProgress(int completed, int total);

  /// No description provided for @splitCount.
  ///
  /// In en, this message translates to:
  /// **'Split ({count})'**
  String splitCount(int count);

  /// No description provided for @couldNotLoadPdfPages.
  ///
  /// In en, this message translates to:
  /// **'Could not load pages from this PDF.'**
  String get couldNotLoadPdfPages;

  /// No description provided for @couldNotSaveExtractedPdfDownloads.
  ///
  /// In en, this message translates to:
  /// **'Could not save the extracted PDF to Downloads.'**
  String get couldNotSaveExtractedPdfDownloads;

  /// No description provided for @couldNotExtractPdfPages.
  ///
  /// In en, this message translates to:
  /// **'Could not extract those PDF pages.'**
  String get couldNotExtractPdfPages;

  /// No description provided for @extractedSelectedPagesNotice.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Extracted 1 selected page from {name}.} other{Extracted {count} selected pages from {name}.}}'**
  String extractedSelectedPagesNotice(int count, String name);

  /// No description provided for @couldNotOpenPdfDamagedOrProtected.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF. It may be damaged or protected.'**
  String get couldNotOpenPdfDamagedOrProtected;

  /// No description provided for @decreaseSplitCount.
  ///
  /// In en, this message translates to:
  /// **'Decrease number of PDFs'**
  String get decreaseSplitCount;

  /// No description provided for @increaseSplitCount.
  ///
  /// In en, this message translates to:
  /// **'Increase number of PDFs'**
  String get increaseSplitCount;

  /// No description provided for @wordDocumentLabel.
  ///
  /// In en, this message translates to:
  /// **'Word document'**
  String get wordDocumentLabel;

  /// No description provided for @imagesLabel.
  ///
  /// In en, this message translates to:
  /// **'images'**
  String get imagesLabel;

  /// No description provided for @editOrDeleteTextBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete text before saving.'**
  String get editOrDeleteTextBeforeSaving;

  /// No description provided for @editedPdfPageCountInvalid.
  ///
  /// In en, this message translates to:
  /// **'The edited PDF failed page-count validation.'**
  String get editedPdfPageCountInvalid;

  /// No description provided for @pdfCouldNotOpenForTextEditing.
  ///
  /// In en, this message translates to:
  /// **'This PDF could not be opened for text editing.'**
  String get pdfCouldNotOpenForTextEditing;

  /// No description provided for @couldNotSaveEditedPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the edited PDF.'**
  String get couldNotSaveEditedPdf;

  /// No description provided for @convertAction.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertAction;

  /// No description provided for @converting.
  ///
  /// In en, this message translates to:
  /// **'Converting…'**
  String get converting;

  /// No description provided for @convertSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Convert ({count})'**
  String convertSelectedCount(int count);

  /// No description provided for @convertingPageOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Converting page {current} of {total}'**
  String convertingPageOfTotal(int current, int total);

  /// No description provided for @couldNotConvertPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not convert this PDF. Please try again.'**
  String get couldNotConvertPdf;

  /// No description provided for @couldNotSaveConvertedImages.
  ///
  /// In en, this message translates to:
  /// **'Could not save the converted images.'**
  String get couldNotSaveConvertedImages;

  /// No description provided for @imageAlreadyExistsDownloads.
  ///
  /// In en, this message translates to:
  /// **'An image with this name already exists in Downloads.'**
  String get imageAlreadyExistsDownloads;

  /// No description provided for @selectAtLeastOnePdfPage.
  ///
  /// In en, this message translates to:
  /// **'Select at least one PDF page.'**
  String get selectAtLeastOnePdfPage;

  /// No description provided for @couldNotRenderPdfPage.
  ///
  /// In en, this message translates to:
  /// **'Could not render PDF page {page}.'**
  String couldNotRenderPdfPage(int page);

  /// No description provided for @couldNotEncodePdfPage.
  ///
  /// In en, this message translates to:
  /// **'Could not encode PDF page {page}.'**
  String couldNotEncodePdfPage(int page);

  /// No description provided for @presentationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This presentation is unavailable.'**
  String get presentationUnavailable;

  /// No description provided for @unableToOpenPresentation.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this presentation.'**
  String get unableToOpenPresentation;

  /// No description provided for @storageAccessNeededToShowPresentations.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show presentations'**
  String get storageAccessNeededToShowPresentations;

  /// No description provided for @noPowerPointFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No PowerPoint files found'**
  String get noPowerPointFilesFound;

  /// No description provided for @noMatchingPresentationsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching presentations found'**
  String get noMatchingPresentationsFound;

  /// No description provided for @noCameraAvailable.
  ///
  /// In en, this message translates to:
  /// **'No camera is available.'**
  String get noCameraAvailable;

  /// No description provided for @otherCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The other camera is unavailable.'**
  String get otherCameraUnavailable;

  /// No description provided for @couldNotSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Could not switch camera. Try again.'**
  String get couldNotSwitchCamera;

  /// No description provided for @flashUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Flash is unavailable.'**
  String get flashUnavailable;

  /// No description provided for @couldNotCaptureImage.
  ///
  /// In en, this message translates to:
  /// **'Could not capture the image. Try again.'**
  String get couldNotCaptureImage;

  /// No description provided for @captureAtLeastOneImage.
  ///
  /// In en, this message translates to:
  /// **'Capture at least one image first.'**
  String get captureAtLeastOneImage;

  /// No description provided for @couldNotContinueWithImages.
  ///
  /// In en, this message translates to:
  /// **'Could not continue with these images.'**
  String get couldNotContinueWithImages;

  /// No description provided for @scannedPages.
  ///
  /// In en, this message translates to:
  /// **'Scanned pages'**
  String get scannedPages;

  /// No description provided for @closeCamera.
  ///
  /// In en, this message translates to:
  /// **'Close camera'**
  String get closeCamera;

  /// No description provided for @turnFlashOff.
  ///
  /// In en, this message translates to:
  /// **'Turn flash off'**
  String get turnFlashOff;

  /// No description provided for @turnFlashOn.
  ///
  /// In en, this message translates to:
  /// **'Turn flash on'**
  String get turnFlashOn;

  /// No description provided for @hideGrid.
  ///
  /// In en, this message translates to:
  /// **'Hide grid'**
  String get hideGrid;

  /// No description provided for @showGrid.
  ///
  /// In en, this message translates to:
  /// **'Show grid'**
  String get showGrid;

  /// No description provided for @switchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get switchCamera;

  /// No description provided for @capturePage.
  ///
  /// In en, this message translates to:
  /// **'Capture page'**
  String get capturePage;

  /// No description provided for @editSelectedText.
  ///
  /// In en, this message translates to:
  /// **'Edit selected text'**
  String get editSelectedText;

  /// No description provided for @deleteSelectedText.
  ///
  /// In en, this message translates to:
  /// **'Delete selected text'**
  String get deleteSelectedText;

  /// No description provided for @couldNotExportTextOverlay.
  ///
  /// In en, this message translates to:
  /// **'Could not export the text overlay.'**
  String get couldNotExportTextOverlay;

  /// No description provided for @wordDocumentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This Word document is unavailable.'**
  String get wordDocumentUnavailable;

  /// No description provided for @unableToOpenWordDocument.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this Word document.'**
  String get unableToOpenWordDocument;

  /// No description provided for @storageAccessNeededToShowWordDocuments.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show Word documents'**
  String get storageAccessNeededToShowWordDocuments;

  /// No description provided for @noWordDocumentsFound.
  ///
  /// In en, this message translates to:
  /// **'No Word documents found'**
  String get noWordDocumentsFound;

  /// No description provided for @noMatchingWordDocumentsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching Word documents found'**
  String get noMatchingWordDocumentsFound;

  /// No description provided for @permissionRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'To read and edit documents on your device, please allow {appName} to access all your files.'**
  String permissionRequiredBody(String appName);

  /// No description provided for @feedbackEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Feedback or Suggestions - Master Document Reader'**
  String get feedbackEmailSubject;

  /// No description provided for @moveToRecycleBinTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to Recycle bin?'**
  String get moveToRecycleBinTitle;

  /// No description provided for @recycleBinRetentionMessage.
  ///
  /// In en, this message translates to:
  /// **'Files moved to the Recycle Bin will be kept for {days} days.'**
  String recycleBinRetentionMessage(int days);

  /// No description provided for @moveToRecycleBin.
  ///
  /// In en, this message translates to:
  /// **'Move to Recycle Bin'**
  String get moveToRecycleBin;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get deletePermanently;

  /// No description provided for @recycleBinEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The recycle bin is empty'**
  String get recycleBinEmptyTitle;

  /// No description provided for @recycleBinEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Files deleted within 30 days can be restored from the recycle bin'**
  String get recycleBinEmptyDescription;

  /// No description provided for @movedToRecycleBin.
  ///
  /// In en, this message translates to:
  /// **'Moved to Recycle Bin'**
  String get movedToRecycleBin;

  /// No description provided for @fileDeletedPermanently.
  ///
  /// In en, this message translates to:
  /// **'File deleted permanently'**
  String get fileDeletedPermanently;

  /// No description provided for @couldNotMoveToRecycleBin.
  ///
  /// In en, this message translates to:
  /// **'Could not move file to Recycle Bin.'**
  String get couldNotMoveToRecycleBin;

  /// No description provided for @couldNotDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Could not delete file.'**
  String get couldNotDeleteFile;

  /// No description provided for @deletePermanentlyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This file will be permanently deleted and cannot be recovered.'**
  String get deletePermanentlyConfirmMessage;

  /// No description provided for @recycleBinDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 day left} other{{days} days left}}'**
  String recycleBinDaysLeft(int days);

  /// No description provided for @deletedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String deletedOnDate(String date);

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Once deleted, the file(s) can’t be restored.'**
  String get deleteConfirmMessage;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @filesRestoredCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file restored} other{{count} files restored}}'**
  String filesRestoredCount(int count);

  /// No description provided for @filesDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 file deleted permanently} other{{count} files deleted permanently}}'**
  String filesDeletedCount(int count);

  /// No description provided for @couldNotRestoreFile.
  ///
  /// In en, this message translates to:
  /// **'Could not restore file.'**
  String get couldNotRestoreFile;

  /// No description provided for @recycleBinAutoDeleteNotice.
  ///
  /// In en, this message translates to:
  /// **'Files in the recycle bin will be permanently deleted after {days} days.'**
  String recycleBinAutoDeleteNotice(int days);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'gu',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ur',
    'vi',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ur':
      return AppLocalizationsUr();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
