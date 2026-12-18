// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get yes => 'হ্যাঁ';

  @override
  String get no => 'না';

  @override
  String get cancel => 'বাতিল';

  @override
  String get apply => 'প্রয়োগ করুন';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get create => 'তৈরি করুন';

  @override
  String get next => 'পরবর্তী';

  @override
  String get start => 'শুরু করুন';

  @override
  String get back => 'পিছনে';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get clear => 'মুছুন';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get tryAgain => 'পুনরায় চেষ্টা করুন';

  @override
  String get open => 'খুলুন';

  @override
  String get share => 'শেয়ার করুন';

  @override
  String get details => 'বিবরণ';

  @override
  String get search => 'অনুসন্ধান';

  @override
  String get undo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get redo => 'পুনরায় করুন';

  @override
  String get delete => 'মুছে ফেলুন';

  @override
  String get duplicate => 'অনুলিপি';

  @override
  String get edit => 'সম্পাদনা করুন';

  @override
  String get copy => 'কপি করুন';

  @override
  String get rotate => 'ঘোরান';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get discard => 'বাতিল করুন';

  @override
  String get keepEditing => 'সম্পাদনা চালিয়ে যান';

  @override
  String get gotIt => 'বুঝেছি';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get moreOptions => 'আরও বিকল্প';

  @override
  String get exitPrompt => 'আপনি কি নিশ্চিত যে প্রস্থান করতে চান?';

  @override
  String get permissionRequiredTitle => 'অনুমতি প্রয়োজন';

  @override
  String get permissionRequiredBodyBefore =>
      'আপনার ডিভাইসে নথি পড়তে এবং সম্পাদনা করতে, অনুগ্রহ করে ';

  @override
  String get permissionRequiredBodyAfter =>
      '-কে আপনার সব ফাইল অ্যাক্সেস করার অনুমতি দিন';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android অনুমতি সেটিংস খোলা যায়নি';

  @override
  String get languageTitle => 'ভাষা';

  @override
  String get searchLanguages => 'ভাষা খুঁজুন';

  @override
  String get confirmLanguage => 'ভাষা নিশ্চিত করুন';

  @override
  String get applyLanguage => 'প্রয়োগ করুন';

  @override
  String get systemDefault => 'ডিফল্ট';

  @override
  String get systemDefaultSubtitle => 'সিস্টেমের ভাষা ব্যবহার করুন';

  @override
  String get currentlyApplied => 'বর্তমান';

  @override
  String get noMatchingLanguages => 'কোনো মিল থাকা ভাষা পাওয়া যায়নি';

  @override
  String get translationComplete => 'সম্পূর্ণ অনুবাদ';

  @override
  String get translationPartial => 'আংশিক অনুবাদ (ইংরেজি ফলোব্যাক)';

  @override
  String get translationAwaiting => 'ইংরেজি ফলোব্যাক (অনুবাদ অপেক্ষমাণ)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language-এর জন্য সম্পূর্ণ অনুবাদ এখনও উপলব্ধ নয়। অনুবাদ যোগ না হওয়া পর্যন্ত অ্যাপটি ইংরেজিতে প্রদর্শিত হবে।';
  }

  @override
  String get allFiles => 'সব ফাইল';

  @override
  String get directories => 'ফোল্ডার';

  @override
  String get settings => 'সেটিংস';

  @override
  String get toolsSection => 'টুলস';

  @override
  String filesCount(String count) {
    return '$countটি ফাইল';
  }

  @override
  String get accessNeeded => 'অ্যাক্সেস প্রয়োজন';

  @override
  String get waitingForStorageAccess => 'স্টোরেজ অ্যাক্সেসের অপেক্ষায়…';

  @override
  String get allowStorageAccessToCount =>
      'ফাইল গুনতে স্টোরেজ অ্যাক্সেসের অনুমতি দিন';

  @override
  String get cameraPermissionRequired => 'ক্যামেরার অনুমতি প্রয়োজন';

  @override
  String get cameraPermissionMessage =>
      'নথি স্ক্যান করতে সেটিংস থেকে ক্যামেরার অনুমতি দিন।';

  @override
  String get cameraAccessNeeded =>
      'নথি স্ক্যান করতে ক্যামেরা অ্যাক্সেস প্রয়োজন।';

  @override
  String get couldNotOpenCamera => 'ক্যামেরা খোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get categoryAll => 'সব';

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
  String get categoryBookmark => 'বুকমার্ক';

  @override
  String get categoryRecent => 'সাম্প্রতিক';

  @override
  String get toolImageToPdf => 'ছবি থেকে PDF';

  @override
  String get toolScanToPdf => 'স্ক্যান থেকে PDF';

  @override
  String get toolCreatePdf => 'PDF তৈরি করুন';

  @override
  String get toolPdfToWord => 'PDF থেকে Word';

  @override
  String get toolWordToPdf => 'Word থেকে PDF';

  @override
  String get toolPdfToImage => 'PDF থেকে ছবি';

  @override
  String get toolPptToPdf => 'PPT থেকে PDF';

  @override
  String get toolEditText => 'টেক্সট সম্পাদনা';

  @override
  String get toolAnnotatePdf => 'PDF টীকা';

  @override
  String get toolAddText => 'টেক্সট যোগ করুন';

  @override
  String get toolFillSignPdf => 'PDF পূরণ ও স্বাক্ষর';

  @override
  String get toolMergePdf => 'PDF একত্রিত করুন';

  @override
  String get toolSplitPdf => 'PDF ভাগ করুন';

  @override
  String get toolManagePages => 'পৃষ্ঠা পরিচালনা';

  @override
  String get toolCompressPdf => 'PDF সংকুচিত করুন';

  @override
  String get sortFiles => 'ফাইল সাজান';

  @override
  String get sortBy => 'সাজানোর ভিত্তি';

  @override
  String get sortOrder => 'ক্রম';

  @override
  String get sortName => 'নাম';

  @override
  String get sortDate => 'তারিখ';

  @override
  String get sortFileSize => 'ফাইলের আকার';

  @override
  String get sortFileType => 'ফাইলের ধরন';

  @override
  String get sortAscending => 'আরোহী';

  @override
  String get sortDescending => 'অবরোহী';

  @override
  String get storageAccessNeededToShowFiles =>
      'ফাইল দেখাতে স্টোরেজ অ্যাক্সেস প্রয়োজন';

  @override
  String get waitingForAccess => 'অ্যাক্সেসের অপেক্ষায়…';

  @override
  String get allowStorageAccess => 'স্টোরেজ অ্যাক্সেস দিন';

  @override
  String get noRecentFiles => 'কোনো সাম্প্রতিক ফাইল নেই';

  @override
  String get noBookmarkedFiles => 'কোনো বুকমার্ক ফাইল নেই';

  @override
  String noCategoryFilesFound(String category) {
    return 'কোনো $category ফাইল পাওয়া যায়নি';
  }

  @override
  String get searchForFiles => 'ফাইল খুঁজুন...';

  @override
  String get clearSearch => 'অনুসন্ধান মুছুন';

  @override
  String get storageAccessNeededToSearch =>
      'ফাইল খুঁজতে স্টোরেজ অ্যাক্সেস প্রয়োজন';

  @override
  String get noFilesFound => 'কোনো ফাইল পাওয়া যায়নি';

  @override
  String get noMatchingFiles => 'কোনো মিল থাকা ফাইল নেই';

  @override
  String get searchFolders => 'ফোল্ডার খুঁজুন';

  @override
  String get internalStorage => 'অভ্যন্তরীণ স্টোরেজ';

  @override
  String get storageAccessNeededDirectories =>
      'ফোল্ডার দেখাতে স্টোরেজ অ্যাক্সেস প্রয়োজন';

  @override
  String get noMatchingFoldersOrFiles => 'কোনো মিল থাকা ফোল্ডার বা ফাইল নেই';

  @override
  String get emptyDirectory => 'এখানে কোনো ফোল্ডার বা নথি নেই';

  @override
  String get generalSection => 'সাধারণ';

  @override
  String get othersSection => 'অন্যান্য';

  @override
  String get appTheme => 'অ্যাপ থিম';

  @override
  String get appLanguage => 'অ্যাপের ভাষা';

  @override
  String get rateUs => 'রেট দিন';

  @override
  String get feedbackOrSuggestions => 'মতামত বা পরামর্শ';

  @override
  String get moreApps => 'আরও অ্যাপ';

  @override
  String get privacyAndPolicy => 'গোপনীয়তা নীতি';

  @override
  String get shareApp => 'অ্যাপ শেয়ার করুন';

  @override
  String get searchSettings => 'সেটিংস খুঁজুন...';

  @override
  String get closeSearch => 'অনুসন্ধান বন্ধ করুন';

  @override
  String get noMatchingSettings => 'কোনো মিল থাকা সেটিং নেই';

  @override
  String get themeSystemDefault => 'সিস্টেম ডিফল্ট';

  @override
  String get themeLight => 'হালকা';

  @override
  String get themeDark => 'গাঢ়';

  @override
  String get applyTheme => 'থিম প্রয়োগ করুন';

  @override
  String get unableOpenFileAccessSettings =>
      'Android ফাইল অ্যাক্সেস সেটিংস খোলা যায়নি।';

  @override
  String get noEmailAppAvailable => 'এই ডিভাইসে কোনো ইমেল অ্যাপ উপলব্ধ নেই।';

  @override
  String get unableOpenEmailApp => 'ইমেল অ্যাপ খোলা যায়নি।';

  @override
  String get selectAFile => 'একটি ফাইল নির্বাচন করুন';

  @override
  String get searchPdfs => 'PDF খুঁজুন';

  @override
  String get searchWordDocuments => 'Word নথি খুঁজুন';

  @override
  String get searchPowerPointFiles => 'PowerPoint ফাইল খুঁজুন';

  @override
  String get couldNotAccessDeviceFiles => 'ডিভাইস ফাইল অ্যাক্সেস করা যায়নি।';

  @override
  String get couldNotScanEditableText =>
      'সম্পাদনাযোগ্য টেক্সটের জন্য এই PDF স্ক্যান করা যায়নি।';

  @override
  String get noEditingTextFound =>
      'সম্পাদনাযোগ্য কোনো টেক্সট পাওয়া যায়নি। অনুগ্রহ করে অন্য ফাইল নির্বাচন করুন';

  @override
  String get couldNotOpenManagePages =>
      'পৃষ্ঠা পরিচালনার জন্য এই PDF খোলা যায়নি।';

  @override
  String get couldNotOpenAnnotate => 'টীকা যোগ করতে এই PDF খোলা যায়নি।';

  @override
  String get couldNotOpenFillSign => 'পূরণ ও স্বাক্ষর করতে এই PDF খোলা যায়নি।';

  @override
  String get couldNotOpenAddText => 'সম্পাদনার জন্য এই PDF খোলা যায়নি।';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF পৃষ্ঠাগুলো আপডেট হয়েছে এবং Downloads-এ সংরক্ষিত হয়েছে।';

  @override
  String get fileName => 'ফাইলের নাম';

  @override
  String get enterFileName => 'ফাইলের নাম লিখুন';

  @override
  String get validPdfFilename => 'একটি বৈধ PDF ফাইলের নাম লিখুন।';

  @override
  String get clearFilename => 'ফাইলের নাম মুছুন';

  @override
  String get pageSize => 'পৃষ্ঠার আকার';

  @override
  String get pageColor => 'পৃষ্ঠার রঙ';

  @override
  String get orientation => 'দিক';

  @override
  String get pageCount => 'পৃষ্ঠা সংখ্যা';

  @override
  String get portrait => 'উল্লম্ব';

  @override
  String get landscape => 'অনুভূমিক';

  @override
  String get addPage => 'পৃষ্ঠা যোগ করুন';

  @override
  String get addText => 'টেক্সট যোগ করুন';

  @override
  String get addImage => 'ছবি যোগ করুন';

  @override
  String get annotate => 'টীকা';

  @override
  String get fillAndSign => 'পূরণ ও স্বাক্ষর';

  @override
  String get closeEditor => 'সম্পাদক বন্ধ করুন';

  @override
  String get help => 'সহায়তা';

  @override
  String get createPdf => 'PDF তৈরি করুন';

  @override
  String get addSelectedImages => 'নির্বাচিত ছবি যোগ করুন';

  @override
  String get useSignature => 'স্বাক্ষর ব্যবহার করুন';

  @override
  String get tapToAddSymbol => 'চিহ্ন যোগ করতে যেকোনো জায়গায় ট্যাপ করুন';

  @override
  String get textCopied => 'টেক্সট ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String get pdfEditedSuccessfully => 'PDF সফলভাবে সম্পাদিত হয়েছে';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF সফলভাবে পূরণ ও স্বাক্ষরিত হয়েছে';

  @override
  String get enterText => 'টেক্সট লিখুন';

  @override
  String get autoFit => 'অটো ফিট';

  @override
  String get bold => 'বোল্ড';

  @override
  String get italic => 'ইটালিক';

  @override
  String get underline => 'আন্ডারলাইন';

  @override
  String get strikethrough => 'স্ট্রাইকথ্রু';

  @override
  String get chooseColor => 'রঙ নির্বাচন করুন';

  @override
  String get useColor => 'রঙ ব্যবহার করুন';

  @override
  String get customColor => 'কাস্টম রঙ';

  @override
  String get eraser => 'ইরেজার';

  @override
  String get clearAnnotationsOnPage => 'এই পৃষ্ঠার সব টীকা মুছুন';

  @override
  String get smallSize => 'ছোট আকার';

  @override
  String get mediumSize => 'মাঝারি আকার';

  @override
  String get largeSize => 'বড় আকার';

  @override
  String get lowQuality => 'নিম্ন মান';

  @override
  String get goodQuality => 'ভালো মান';

  @override
  String get bestQuality => 'সেরা মান';

  @override
  String get customRange => 'কাস্টম পরিসীমা';

  @override
  String get customRangeSubtitle => 'কাস্টম পরিসীমা অনুযায়ী ভাগ করুন';

  @override
  String get fixedRange => 'নির্দিষ্ট পরিসীমা';

  @override
  String get fixedRangeSubtitle => 'নির্দিষ্ট পৃষ্ঠা বিরতিতে ভাগ করুন';

  @override
  String get addPdfs => 'PDF যোগ করুন';

  @override
  String removeItem(String name) {
    return '$name সরান';
  }

  @override
  String get removeOutput => 'আউটপুট সরান';

  @override
  String get editFilename => 'ফাইলের নাম সম্পাদনা করুন';

  @override
  String renameType(String fileType) {
    return '$fileType নাম পরিবর্তন করুন';
  }

  @override
  String get backToDashboard => 'ড্যাশবোর্ডে ফিরুন';

  @override
  String get viewLocally => 'স্থানীয়ভাবে দেখুন';

  @override
  String get compress => 'সংকুচিত করুন';

  @override
  String get compressingPdf => 'PDF সংকুচিত হচ্ছে...';

  @override
  String get convertToWord => 'Word-এ রূপান্তর করুন';

  @override
  String get convertToPdf => 'PDF-এ রূপান্তর করুন';

  @override
  String get viewOptions => 'দেখার বিকল্প';

  @override
  String get goToPage => 'পৃষ্ঠায় যান';

  @override
  String get printAction => 'প্রিন্ট করুন';

  @override
  String get presentInFullscreen => 'পূর্ণস্ক্রিনে উপস্থাপন করুন';

  @override
  String get exitPresentation => 'উপস্থাপনা শেষ করুন';

  @override
  String get searchInDocument => 'নথিতে খুঁজুন';

  @override
  String get searchInPdf => 'PDF-এ খুঁজুন';

  @override
  String get searchInPresentation => 'উপস্থাপনায় খুঁজুন';

  @override
  String get storagePath => 'স্টোরেজ পাথ';

  @override
  String get lastModified => 'সর্বশেষ পরিবর্তন';

  @override
  String get lastViewed => 'সর্বশেষ দেখা';

  @override
  String get unableToOpenFile => 'এই ফাইলটি খোলা যায়নি।';

  @override
  String get unableToShareFile => 'এই ফাইলটি শেয়ার করা যায়নি।';

  @override
  String get unableToUpdateBookmark => 'বুকমার্ক আপডেট করা যায়নি।';

  @override
  String get sharingNotAvailable => 'এই ডিভাইসে শেয়ারিং উপলব্ধ নয়।';

  @override
  String get printingNotAvailablePdf => 'PDF প্রিন্টিং Android-এ উপলব্ধ।';

  @override
  String get sharingNotAvailablePdf => 'PDF শেয়ারিং Android-এ উপলব্ধ।';

  @override
  String get printingNotAvailableExcel =>
      'Excel ফাইল প্রিন্টিং এখনও উপলব্ধ নয়।';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint ফাইল প্রিন্টিং এখনও উপলব্ধ নয়।';

  @override
  String get printingNotAvailableTxt =>
      'টেক্সট ফাইল প্রিন্টিং এখনও উপলব্ধ নয়।';

  @override
  String get printingNotAvailableWord => 'Word নথি প্রিন্টিং এখনও উপলব্ধ নয়।';

  @override
  String get couldNotSaveConvertedPdf => 'রূপান্তরিত PDF সংরক্ষণ করা যায়নি।';

  @override
  String get crop => 'ক্রপ';

  @override
  String get doodle => 'ডুডল';

  @override
  String get textTool => 'টেক্সট';

  @override
  String get leftLabel => 'বাম';

  @override
  String get rightLabel => 'ডান';

  @override
  String get removePage => 'পৃষ্ঠা সরান';

  @override
  String addPagesCount(int count) {
    return '$countটি পৃষ্ঠা যোগ করুন';
  }

  @override
  String get couldNotLoadImage => 'এই ছবি লোড করা যায়নি।';

  @override
  String get couldNotCropImages => 'নির্বাচিত ছবিগুলো ক্রপ করা যায়নি।';

  @override
  String get couldNotExportDoodle => 'ডুডল রপ্তানি করা যায়নি।';

  @override
  String get couldNotFinishProcessingImages =>
      'ছবি প্রক্রিয়াকরণ সম্পন্ন করা যায়নি।';

  @override
  String get couldNotOpenDoodleEditor => 'ডুডল সম্পাদক খোলা যায়নি।';

  @override
  String get couldNotOpenTextEditor => 'টেক্সট সম্পাদক খোলা যায়নি।';
}
