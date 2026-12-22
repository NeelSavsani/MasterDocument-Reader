// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ठीक है';

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get apply => 'लागू करें';

  @override
  String get save => 'सहेजें';

  @override
  String get done => 'पूर्ण';

  @override
  String get create => 'बनाएँ';

  @override
  String get next => 'आगे';

  @override
  String get start => 'शुरू करें';

  @override
  String get back => 'पीछे';

  @override
  String get close => 'बंद करें';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get tryAgain => 'फिर प्रयास करें';

  @override
  String get open => 'खोलें';

  @override
  String get share => 'साझा करें';

  @override
  String get details => 'विवरण';

  @override
  String get search => 'खोजें';

  @override
  String get undo => 'पूर्ववत करें';

  @override
  String get redo => 'दोहराएँ';

  @override
  String get delete => 'हटाएँ';

  @override
  String get duplicate => 'डुप्लिकेट';

  @override
  String get edit => 'संपादित करें';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get rotate => 'घुमाएँ';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get discard => 'छोड़ें';

  @override
  String get keepEditing => 'संपादन जारी रखें';

  @override
  String get gotIt => 'समझ गया';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get moreOptions => 'अधिक विकल्प';

  @override
  String get exitPrompt => 'क्या आप वाकई बाहर निकलना चाहते हैं?';

  @override
  String get permissionRequiredTitle => 'अनुमति आवश्यक है';

  @override
  String get permissionRequiredBodyBefore =>
      'अपने डिवाइस पर दस्तावेज़ पढ़ने और संपादित करने के लिए, कृपया ';

  @override
  String get permissionRequiredBodyAfter =>
      ' को अपनी सभी फ़ाइलों तक पहुँचने की अनुमति दें';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android अनुमति सेटिंग्स खोली नहीं जा सकीं';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get searchLanguages => 'भाषाएँ खोजें';

  @override
  String get confirmLanguage => 'भाषा की पुष्टि करें';

  @override
  String get applyLanguage => 'लागू करें';

  @override
  String get systemDefault => 'डिफ़ॉल्ट';

  @override
  String get systemDefaultSubtitle => 'सिस्टम भाषा का उपयोग करें';

  @override
  String get currentlyApplied => 'वर्तमान';

  @override
  String get noMatchingLanguages => 'कोई मेल खाने वाली भाषा नहीं मिली';

  @override
  String get translationComplete => 'पूर्ण अनुवाद';

  @override
  String get translationPartial => 'आंशिक अनुवाद (अंग्रेज़ी फ़ॉलबैक)';

  @override
  String get translationAwaiting => 'अंग्रेज़ी फ़ॉलबैक (अनुवाद लंबित)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language के लिए पूर्ण अनुवाद अभी उपलब्ध नहीं है। अनुवाद संसाधन जुड़ने तक ऐप इंटरफ़ेस अंग्रेज़ी में रहेगा।';
  }

  @override
  String get allFiles => 'सभी फ़ाइलें';

  @override
  String get directories => 'फ़ोल्डर';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get converterSection => 'कन्वर्टर';

  @override
  String get toolsSection => 'टूल्स';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें',
      one: '$countString फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'अनुमति आवश्यक';

  @override
  String get waitingForStorageAccess => 'स्टोरेज अनुमति की प्रतीक्षा…';

  @override
  String get allowStorageAccessToCount =>
      'फ़ाइलें गिनने के लिए स्टोरेज अनुमति दें';

  @override
  String get cameraPermissionRequired => 'कैमरा अनुमति आवश्यक है';

  @override
  String get cameraPermissionMessage =>
      'दस्तावेज़ स्कैन करने के लिए सेटिंग्स में कैमरा अनुमति दें।';

  @override
  String get cameraAccessNeeded =>
      'दस्तावेज़ स्कैन करने के लिए कैमरा पहुँच आवश्यक है।';

  @override
  String get couldNotOpenCamera => 'कैमरा खोला नहीं जा सका। पुनः प्रयास करें।';

  @override
  String get categoryAll => 'सभी';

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
  String get categoryBookmark => 'बुकमार्क';

  @override
  String get categoryRecent => 'हालिया';

  @override
  String get toolImageToPdf => 'छवि से PDF';

  @override
  String get toolScanToPdf => 'स्कैन से PDF';

  @override
  String get toolCreatePdf => 'PDF बनाएँ';

  @override
  String get toolPdfToWord => 'PDF से Word';

  @override
  String get toolWordToPdf => 'Word से PDF';

  @override
  String get toolPdfToImage => 'PDF से छवि';

  @override
  String get toolPptToPdf => 'PPT से PDF';

  @override
  String get toolEditText => 'टेक्स्ट संपादित करें';

  @override
  String get toolAnnotatePdf => 'PDF एनोटेट करें';

  @override
  String get toolAddText => 'टेक्स्ट जोड़ें';

  @override
  String get toolFillSignPdf => 'PDF भरें और हस्ताक्षर करें';

  @override
  String get toolMergePdf => 'PDF मर्ज करें';

  @override
  String get toolSplitPdf => 'PDF विभाजित करें';

  @override
  String get toolManagePages => 'पेज प्रबंधित करें';

  @override
  String get toolCompressPdf => 'PDF संपीड़ित करें';

  @override
  String get toolRecycleBin => 'रीसायकल बिन';

  @override
  String get sortFiles => 'फ़ाइलें क्रमबद्ध करें';

  @override
  String get sortBy => 'क्रमबद्ध करें';

  @override
  String get sortOrder => 'क्रम';

  @override
  String get sortName => 'नाम';

  @override
  String get sortDate => 'दिनांक';

  @override
  String get sortFileSize => 'फ़ाइल आकार';

  @override
  String get sortFileType => 'फ़ाइल प्रकार';

  @override
  String get sortAscending => 'आरोही';

  @override
  String get sortDescending => 'अवरोही';

  @override
  String get storageAccessNeededToShowFiles =>
      'फ़ाइलें दिखाने के लिए स्टोरेज अनुमति आवश्यक है';

  @override
  String get waitingForAccess => 'अनुमति की प्रतीक्षा…';

  @override
  String get allowStorageAccess => 'स्टोरेज अनुमति दें';

  @override
  String get noRecentFiles => 'कोई हालिया फ़ाइल नहीं है';

  @override
  String get noBookmarkedFiles => 'कोई बुकमार्क फ़ाइल नहीं है';

  @override
  String noCategoryFilesFound(String category) {
    return 'कोई $category फ़ाइल नहीं मिली';
  }

  @override
  String get searchForFiles => 'फ़ाइलें खोजें...';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get storageAccessNeededToSearch =>
      'फ़ाइलें खोजने के लिए स्टोरेज अनुमति आवश्यक है';

  @override
  String get noFilesFound => 'कोई फ़ाइल नहीं मिली';

  @override
  String get noMatchingFiles => 'कोई मेल खाने वाली फ़ाइल नहीं मिली';

  @override
  String get searchFolders => 'फ़ोल्डर खोजें';

  @override
  String get internalStorage => 'आंतरिक स्टोरेज';

  @override
  String get storageAccessNeededDirectories =>
      'फ़ोल्डर दिखाने के लिए स्टोरेज अनुमति आवश्यक है';

  @override
  String get noMatchingFoldersOrFiles =>
      'कोई मेल खाने वाला फ़ोल्डर या फ़ाइल नहीं मिली';

  @override
  String get emptyDirectory => 'यहाँ कोई फ़ोल्डर या दस्तावेज़ नहीं है';

  @override
  String get generalSection => 'सामान्य';

  @override
  String get othersSection => 'अन्य';

  @override
  String get appTheme => 'ऐप थीम';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get rateUs => 'हमें रेट करें';

  @override
  String get feedbackOrSuggestions => 'प्रतिक्रिया या सुझाव';

  @override
  String get moreApps => 'अन्य ऐप्स';

  @override
  String get privacyAndPolicy => 'गोपनीयता नीति';

  @override
  String get shareApp => 'ऐप साझा करें';

  @override
  String get searchSettings => 'सेटिंग्स खोजें...';

  @override
  String get closeSearch => 'खोज बंद करें';

  @override
  String get noMatchingSettings => 'कोई मेल खाने वाली सेटिंग नहीं मिली';

  @override
  String get themeSystemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get applyTheme => 'थीम लागू करें';

  @override
  String get unableOpenFileAccessSettings =>
      'Android फ़ाइल पहुँच सेटिंग्स खोली नहीं जा सकीं।';

  @override
  String get noEmailAppAvailable => 'इस डिवाइस पर कोई ईमेल ऐप उपलब्ध नहीं है।';

  @override
  String get unableOpenEmailApp => 'ईमेल ऐप खोला नहीं जा सका।';

  @override
  String get selectAFile => 'एक फ़ाइल चुनें';

  @override
  String get searchPdfs => 'PDF खोजें';

  @override
  String get searchWordDocuments => 'Word दस्तावेज़ खोजें';

  @override
  String get searchPowerPointFiles => 'PowerPoint फ़ाइलें खोजें';

  @override
  String get couldNotAccessDeviceFiles =>
      'डिवाइस की फ़ाइलों तक पहुँच नहीं हो सकी।';

  @override
  String get couldNotScanEditableText =>
      'संपादन योग्य टेक्स्ट के लिए इस PDF को स्कैन नहीं किया जा सका।';

  @override
  String get noEditingTextFound =>
      'कोई संपादन योग्य टेक्स्ट नहीं मिला। कृपया दूसरी फ़ाइल चुनें';

  @override
  String get couldNotOpenManagePages =>
      'पेज प्रबंधन के लिए यह PDF खोला नहीं जा सका।';

  @override
  String get couldNotOpenAnnotate => 'एनोटेशन के लिए यह PDF खोला नहीं जा सका।';

  @override
  String get couldNotOpenFillSign =>
      'भरने और हस्ताक्षर के लिए यह PDF खोला नहीं जा सका।';

  @override
  String get couldNotOpenAddText => 'संपादन के लिए यह PDF खोला नहीं जा सका।';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF पेज अपडेट हो गए और Downloads में सहेजे गए।';

  @override
  String get fileName => 'फ़ाइल का नाम';

  @override
  String get enterFileName => 'फ़ाइल का नाम दर्ज करें';

  @override
  String get validPdfFilename => 'मान्य PDF फ़ाइल नाम दर्ज करें।';

  @override
  String get clearFilename => 'फ़ाइल नाम साफ़ करें';

  @override
  String get pageSize => 'पेज आकार';

  @override
  String get pageColor => 'पेज रंग';

  @override
  String get orientation => 'दिशा';

  @override
  String get pageCount => 'पेज संख्या';

  @override
  String get portrait => 'पोर्ट्रेट';

  @override
  String get landscape => 'लैंडस्केप';

  @override
  String get addPage => 'पेज जोड़ें';

  @override
  String get addText => 'टेक्स्ट जोड़ें';

  @override
  String get addImage => 'छवि जोड़ें';

  @override
  String get annotate => 'एनोटेट करें';

  @override
  String get fillAndSign => 'भरें और हस्ताक्षर करें';

  @override
  String get closeEditor => 'संपादक बंद करें';

  @override
  String get help => 'सहायता';

  @override
  String get createPdf => 'PDF बनाएँ';

  @override
  String get addSelectedImages => 'चयनित छवियाँ जोड़ें';

  @override
  String get useSignature => 'हस्ताक्षर उपयोग करें';

  @override
  String get tapToAddSymbol => 'चिह्न जोड़ने के लिए कहीं भी टैप करें';

  @override
  String get textCopied => 'टेक्स्ट क्लिपबोर्ड पर कॉपी हो गया';

  @override
  String get pdfEditedSuccessfully => 'PDF सफलतापूर्वक संपादित हो गया';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF सफलतापूर्वक भरा और हस्ताक्षरित हुआ';

  @override
  String get enterText => 'टेक्स्ट दर्ज करें';

  @override
  String get autoFit => 'ऑटो फ़िट';

  @override
  String get bold => 'बोल्ड';

  @override
  String get italic => 'इटैलिक';

  @override
  String get underline => 'अंडरलाइन';

  @override
  String get strikethrough => 'स्ट्राइकथ्रू';

  @override
  String get chooseColor => 'रंग चुनें';

  @override
  String get useColor => 'रंग उपयोग करें';

  @override
  String get customColor => 'कस्टम रंग';

  @override
  String get eraser => 'इरेज़र';

  @override
  String get clearAnnotationsOnPage => 'इस पेज के सभी एनोटेशन हटाएँ';

  @override
  String get smallSize => 'छोटा आकार';

  @override
  String get mediumSize => 'मध्यम आकार';

  @override
  String get largeSize => 'बड़ा आकार';

  @override
  String get lowQuality => 'कम गुणवत्ता';

  @override
  String get goodQuality => 'अच्छी गुणवत्ता';

  @override
  String get bestQuality => 'सर्वोत्तम गुणवत्ता';

  @override
  String get customRange => 'कस्टम रेंज';

  @override
  String get customRangeSubtitle => 'कस्टम रेंज के अनुसार विभाजित करें';

  @override
  String get fixedRange => 'निश्चित रेंज';

  @override
  String get fixedRangeSubtitle => 'निश्चित पेज अंतराल से विभाजित करें';

  @override
  String get addPdfs => 'PDF जोड़ें';

  @override
  String removeItem(String name) {
    return '$name हटाएँ';
  }

  @override
  String get removeOutput => 'आउटपुट हटाएँ';

  @override
  String get editFilename => 'फ़ाइल नाम संपादित करें';

  @override
  String renameType(String fileType) {
    return '$fileType का नाम बदलें';
  }

  @override
  String get backToDashboard => 'डैशबोर्ड पर वापस जाएँ';

  @override
  String get viewLocally => 'स्थानीय रूप से देखें';

  @override
  String get compress => 'संपीड़ित करें';

  @override
  String get compressingPdf => 'PDF संपीड़ित हो रहा है...';

  @override
  String get convertToWord => 'Word में बदलें';

  @override
  String get convertToPdf => 'PDF में बदलें';

  @override
  String get viewOptions => 'देखने के विकल्प';

  @override
  String get goToPage => 'पेज पर जाएँ';

  @override
  String get printAction => 'प्रिंट करें';

  @override
  String get presentInFullscreen => 'फ़ुलस्क्रीन में प्रस्तुत करें';

  @override
  String get exitPresentation => 'प्रस्तुति से बाहर निकलें';

  @override
  String get searchInDocument => 'दस्तावेज़ में खोजें';

  @override
  String get searchInPdf => 'PDF में खोजें';

  @override
  String get searchInPresentation => 'प्रस्तुति में खोजें';

  @override
  String get storagePath => 'स्टोरेज पथ';

  @override
  String get lastModified => 'अंतिम संशोधन';

  @override
  String get lastViewed => 'अंतिम बार देखा गया';

  @override
  String get unableToOpenFile => 'यह फ़ाइल खोली नहीं जा सकी।';

  @override
  String get unableToShareFile => 'यह फ़ाइल साझा नहीं की जा सकी।';

  @override
  String get unableToUpdateBookmark => 'बुकमार्क अपडेट नहीं हो सका।';

  @override
  String get sharingNotAvailable => 'इस डिवाइस पर साझा करना उपलब्ध नहीं है।';

  @override
  String get printingNotAvailablePdf =>
      'PDF प्रिंटिंग केवल Android पर उपलब्ध है।';

  @override
  String get sharingNotAvailablePdf =>
      'PDF साझा करना केवल Android पर उपलब्ध है।';

  @override
  String get printingNotAvailableExcel =>
      'Excel फ़ाइल प्रिंटिंग अभी उपलब्ध नहीं है।';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint फ़ाइल प्रिंटिंग अभी उपलब्ध नहीं है।';

  @override
  String get printingNotAvailableTxt =>
      'टेक्स्ट फ़ाइल प्रिंटिंग अभी उपलब्ध नहीं है।';

  @override
  String get printingNotAvailableWord =>
      'Word दस्तावेज़ प्रिंटिंग अभी उपलब्ध नहीं है।';

  @override
  String get couldNotSaveConvertedPdf => 'परिवर्तित PDF सहेजा नहीं जा सका।';

  @override
  String get crop => 'क्रॉप करें';

  @override
  String get doodle => 'डूडल';

  @override
  String get textTool => 'टेक्स्ट';

  @override
  String get leftLabel => 'बायाँ';

  @override
  String get rightLabel => 'दायाँ';

  @override
  String get removePage => 'पेज हटाएँ';

  @override
  String addPagesCount(int count) {
    return '$count पेज जोड़ें';
  }

  @override
  String get couldNotLoadImage => 'यह छवि लोड नहीं की जा सकी।';

  @override
  String get couldNotCropImages => 'चयनित छवियाँ क्रॉप नहीं की जा सकीं।';

  @override
  String get couldNotExportDoodle => 'डूडल एक्सपोर्ट नहीं किया जा सका।';

  @override
  String get couldNotFinishProcessingImages =>
      'छवियों की प्रोसेसिंग पूरी नहीं हो सकी।';

  @override
  String get couldNotOpenDoodleEditor => 'डूडल संपादक खोला नहीं जा सका।';

  @override
  String get couldNotOpenTextEditor => 'टेक्स्ट संपादक खोला नहीं जा सका।';

  @override
  String get brushSize => 'ब्रश का आकार';

  @override
  String get createSignature => 'हस्ताक्षर बनाएँ';

  @override
  String get discardChangesTitle => 'परिवर्तन छोड़ें?';

  @override
  String get unsavedEditsMessage =>
      'आपके दस्तावेज़ के बदलाव सहेजे नहीं गए हैं।';

  @override
  String get splitMethod => 'विभाजन विधि';

  @override
  String get intervalSettings => 'अंतराल सेटिंग';

  @override
  String get convertedSuccessfully => 'सफलतापूर्वक परिवर्तित';

  @override
  String get continueAction => 'जारी रखें';

  @override
  String get selectPages => 'पृष्ठ चुनें';

  @override
  String get applyToAll => 'सभी पर लागू करें';

  @override
  String get tapToEnter => 'दर्ज करने के लिए टैप करें';

  @override
  String get opacity => 'अपारदर्शिता';

  @override
  String get fontSize => 'फ़ॉन्ट आकार';

  @override
  String get selectedImagesLabel => 'चयनित छवियाँ:';

  @override
  String get brushTool => 'ब्रश';

  @override
  String get lineTool => 'रेखा';

  @override
  String get arrowTool => 'तीर';

  @override
  String get rectangleTool => 'आयत';

  @override
  String get roundedRectangleTool => 'गोल कोनों वाला आयत';

  @override
  String get circleTool => 'वृत्त';

  @override
  String get starTool => 'तारा';

  @override
  String get triangleTool => 'त्रिभुज';

  @override
  String get sizeLabel => 'आकार';

  @override
  String get pdfNameAlreadyExists =>
      'इस नाम की PDF पहले से मौजूद है। दूसरा नाम चुनें।';

  @override
  String get longPressToSort =>
      'मैन्युअल रूप से क्रमबद्ध करने के लिए देर तक दबाएँ';

  @override
  String get keepOnePage => 'PDF सहेजने के लिए कम से कम एक पृष्ठ रखें।';

  @override
  String get addOneImage => 'PDF बनाने के लिए कम से कम एक छवि जोड़ें।';

  @override
  String get chooseAlbum => 'एल्बम चुनें';

  @override
  String get editorTips => 'एडिटर सुझाव';

  @override
  String get editorTipsDescription =>
      'टेक्स्ट, चित्र, मुक्तहस्त टिप्पणियाँ या हस्ताक्षर जोड़ने के लिए टूलबार का उपयोग करें। किसी ऑब्जेक्ट को चुनने के लिए टैप करें, उसे खिसकाने के लिए खींचें और आकार बदलने के लिए कोने के हैंडल का उपयोग करें। पूर्ववत और फिर से करें ऊपर की पट्टी में हैं। PDF बनाने के लिए पुष्टि करें।';

  @override
  String pageOfTotal(int current, int total) {
    return 'पृष्ठ $current / $total';
  }

  @override
  String get tapToEdit => 'संपादित करने के लिए टैप करें';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count छवियाँ बनाई गईं',
      one: '1 छवि बनाई गई',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'टेक्स्ट और पैराग्राफ इस डिवाइस पर बदले गए। चित्र और जटिल लेआउट अलग हो सकते हैं।';

  @override
  String renameFileType(String fileType) {
    return '$fileType का नाम बदलें';
  }

  @override
  String savedBytes(String size) {
    return '$size बचाए';
  }

  @override
  String get noSpaceSaved => 'कोई जगह नहीं बची';

  @override
  String reductionPercent(String percent) {
    return '$percent% कमी';
  }

  @override
  String get outputLargerThanOriginal => 'आउटपुट मूल से बड़ा है';

  @override
  String get outputUnchanged => 'आउटपुट का आकार नहीं बदला';

  @override
  String get originalPdfLabel => 'मूल PDF';

  @override
  String get originalSizeLabel => 'मूल आकार';

  @override
  String get compressedSizeLabel => 'संपीड़ित आकार';

  @override
  String get spaceSavedLabel => 'बचाई गई जगह';

  @override
  String get reductionLabel => 'कमी';

  @override
  String get convertedImagePreview => 'रूपांतरित छवि का पूर्वावलोकन';

  @override
  String get sourcePdfPreview => 'स्रोत PDF का पूर्वावलोकन';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType का नाम सफलतापूर्वक बदला गया';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'इस नाम की $fileType पहले से मौजूद है';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'बनाई गई $fileType नहीं मिली';
  }

  @override
  String get pdfHasNoPages => 'PDF में कोई पृष्ठ नहीं है';

  @override
  String get pdfPreviewRenderFailed => 'PDF पूर्वावलोकन रेंडर नहीं हो सका';

  @override
  String get pdfPreviewEncodeFailed => 'PDF पूर्वावलोकन एन्कोड नहीं हो सका';

  @override
  String get invalidFileNameCharacters => 'फ़ाइल नाम में अमान्य अक्षर हैं';

  @override
  String get renameUnavailable => 'इस डिवाइस पर नाम बदलना उपलब्ध नहीं है';

  @override
  String get pdfUnavailable => 'PDF फ़ाइल उपलब्ध नहीं है';

  @override
  String get downloadsUnavailable => 'डाउनलोड नहीं खुल सके';

  @override
  String get fileManagerUnavailable =>
      'इस डिवाइस पर फ़ाइल मैनेजर उपलब्ध नहीं है';

  @override
  String get openFileInAppFailed => 'इस ऐप में फ़ाइल नहीं खुल सकी';

  @override
  String get compressionLabel => 'संपीड़न';

  @override
  String get compressedSuccessfully => 'सफलतापूर्वक संपीड़ित';

  @override
  String get imagesConvertedSuccessfully => 'छवियाँ सफलतापूर्वक परिवर्तित हुईं';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileType का नाम नहीं बदला जा सका';
  }

  @override
  String get saveChanges => 'बदलाव सहेजें';

  @override
  String get addPages => 'पेज जोड़ें';

  @override
  String pageNumber(int number) {
    return 'पृष्ठ $number';
  }

  @override
  String get couldNotAccessStorage => 'स्टोरेज तक पहुँच नहीं हो सकी।';

  @override
  String get pdfNoLongerAvailable => 'यह PDF अब उपलब्ध नहीं है।';

  @override
  String get unableToOpenThisPdf => 'यह PDF नहीं खुल सकी।';

  @override
  String get storageAccessNeededToShowPdfs =>
      'PDF दिखाने के लिए स्टोरेज की अनुमति आवश्यक है';

  @override
  String get noPdfFilesFound => 'कोई PDF फ़ाइल नहीं मिली';

  @override
  String get noMatchingPdfsFound => 'कोई मिलती-जुलती PDF फ़ाइल नहीं मिली';

  @override
  String get addedToBookmark => 'बुकमार्क में जोड़ा गया';

  @override
  String get removedFromBookmark => 'बुकमार्क से हटाया गया';

  @override
  String get removeBookmark => 'बुकमार्क हटाएँ';

  @override
  String get pageByPageHorizontal => 'पेज-दर-पेज - क्षैतिज';

  @override
  String get pageByPageVertical => 'पेज-दर-पेज - ऊर्ध्वाधर';

  @override
  String get continuousHorizontal => 'निरंतर - क्षैतिज';

  @override
  String get continuousVerticalDefault => 'निरंतर - ऊर्ध्वाधर (डिफ़ॉल्ट)';

  @override
  String get unableToSharePdf => 'यह PDF साझा नहीं की जा सकी।';

  @override
  String get unableToPrintPdf => 'यह PDF प्रिंट नहीं की जा सकी।';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF सफलतापूर्वक संपीड़ित करके Downloads में सहेजी गई।';

  @override
  String get couldNotSaveCompressedPdf => 'संपीड़ित PDF सहेजी नहीं जा सकी।';

  @override
  String get couldNotChooseUnusedFilename =>
      'उपयोग में न होने वाला फ़ाइल नाम नहीं चुना जा सका।';

  @override
  String get couldNotSafelyCompressPdf =>
      'इस PDF को सुरक्षित रूप से संपीड़ित नहीं किया जा सका। मूल फ़ाइल नहीं बदली गई।';

  @override
  String get wordFileAlreadyExists =>
      'इस नाम की Word फ़ाइल पहले से मौजूद है। दूसरा नाम चुनें।';

  @override
  String get couldNotSaveWordFile =>
      'Word फ़ाइल सहेजी नहीं जा सकी। फिर से कोशिश करें।';

  @override
  String get savedDocxCouldNotBeVerified =>
      'सहेजी गई DOCX फ़ाइल सत्यापित नहीं हो सकी।';

  @override
  String get notEnoughStorageForWord =>
      'Word दस्तावेज़ बनाने के लिए पर्याप्त स्टोरेज नहीं है।';

  @override
  String get pdfToWordConversionFailed => 'PDF से Word रूपांतरण विफल हुआ।';

  @override
  String get couldNotReadPdfForWord =>
      'यह PDF पढ़ी नहीं जा सकी। यह क्षतिग्रस्त या पासवर्ड से सुरक्षित हो सकती है।';

  @override
  String get convertingToWord => 'Word में रूपांतरण हो रहा है...';

  @override
  String get enterPageNumberToJump => 'जाने के लिए पेज नंबर दर्ज करें';

  @override
  String pageNumberRange(int count) {
    return 'पेज नंबर दर्ज करें (1 से $count तक):';
  }

  @override
  String get readingLayoutAndAppearance => 'रीडिंग लेआउट और दिखावट';

  @override
  String get compressionNoReduction =>
      'फ़ाइल के आकार में कोई उल्लेखनीय कमी नहीं हुई। PDF पहले से अनुकूलित हो सकती है या इसमें असमर्थित सुविधाएँ हो सकती हैं। मूल फ़ाइल नहीं बदली गई।';

  @override
  String get pptSlidesExportNotice =>
      'स्लाइड रेंडर की गई छवियों के रूप में निर्यात होती हैं। PDF में टेक्स्ट चुना नहीं जा सकता।';

  @override
  String get couldNotReadPresentation => 'चुनी गई प्रस्तुति पढ़ी नहीं जा सकती।';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'पासवर्ड से सुरक्षित प्रस्तुतियों को रूपांतरित नहीं किया जा सकता।';

  @override
  String get couldNotConvertPresentation =>
      'यह प्रस्तुति रूपांतरित नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get convertingToPdf => 'PDF में रूपांतरण हो रहा है...';

  @override
  String get enterSlideNumberToJump => 'जाने के लिए स्लाइड नंबर दर्ज करें';

  @override
  String slideNumberRange(int count) {
    return 'स्लाइड नंबर दर्ज करें (1 से $count तक):';
  }

  @override
  String get unableToReadTextFile => 'यह टेक्स्ट फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get continuousVertical => 'निरंतर - ऊर्ध्वाधर';

  @override
  String get unableToReadRtfFile => 'यह RTF फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get wordViewerPdfExportNotice =>
      'यह व्यूअर रेंडर किए गए पेज निर्यात करता है। PDF में टेक्स्ट चुना नहीं जा सकता।';

  @override
  String get couldNotReadWordDocument =>
      'चुना गया Word दस्तावेज़ पढ़ा नहीं जा सकता।';

  @override
  String get passwordProtectedWordCannotConvert =>
      'पासवर्ड से सुरक्षित Word दस्तावेज़ों को रूपांतरित नहीं किया जा सकता।';

  @override
  String get couldNotConvertWordDocument =>
      'यह Word दस्तावेज़ रूपांतरित नहीं हो सका। फिर से कोशिश करें।';

  @override
  String galleryImageCount(int count) {
    return 'चित्र: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'चयनित: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'हस्ताक्षर $number';
  }

  @override
  String get createNewSignature => 'नया हस्ताक्षर बनाएँ';

  @override
  String get templateBlank => 'खाली';

  @override
  String get templateCornell => 'कॉर्नेल';

  @override
  String get templateNotes => 'नोट्स';

  @override
  String get paperLetter => 'लेटर';

  @override
  String get paperLegal => 'लीगल';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height मिमी';
  }

  @override
  String get decreasePageCount => 'पृष्ठों की संख्या घटाएँ';

  @override
  String get increasePageCount => 'पृष्ठों की संख्या बढ़ाएँ';

  @override
  String imageOfTotal(int current, int total) {
    return 'चित्र $current / $total';
  }

  @override
  String get filterOriginal => 'मूल';

  @override
  String get filterAuto => 'स्वचालित';

  @override
  String get filterDocs => 'दस्तावेज़';

  @override
  String get filterColor => 'रंग';

  @override
  String get filterImage => 'छवि';

  @override
  String get filterSuper => 'सुपर';

  @override
  String get filterEnhance => 'बेहतर करें';

  @override
  String get filterEnhance2 => 'बेहतर करें 2';

  @override
  String get filterBlackWhite => 'श्वेत-श्याम';

  @override
  String get filterBlackWhite2 => 'श्वेत-श्याम 2';

  @override
  String get filterGray => 'धूसर';

  @override
  String get filterInvert => 'उलटें';

  @override
  String get couldNotProcessImage => 'इस छवि को संसाधित नहीं किया जा सका।';

  @override
  String get couldNotLoadGalleryImages =>
      'छवियाँ लोड नहीं हो सकीं। फ़ोटो की अनुमति जाँचें और फिर कोशिश करें।';

  @override
  String get closeAlbums => 'एल्बम बंद करें';

  @override
  String get allImages => 'सभी छवियाँ';

  @override
  String get deselectAll => 'सभी का चयन हटाएँ';

  @override
  String get selectAll => 'सभी चुनें';

  @override
  String get noImagesInAlbum => 'इस एल्बम में कोई छवि नहीं है';

  @override
  String get deselectImage => 'छवि का चयन हटाएँ';

  @override
  String get selectImage => 'छवि चुनें';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'चुना गया पृष्ठ क्रम अमान्य है।';

  @override
  String get couldNotSafelyReorderPdf =>
      'इस PDF के पृष्ठों को सुरक्षित रूप से दोबारा क्रम में नहीं रखा जा सका। मूल फ़ाइल नहीं बदली गई।';

  @override
  String get couldNotSavePdf => 'PDF सहेजा नहीं जा सका। फिर कोशिश करें।';

  @override
  String brushSizeValue(String size) {
    return 'ब्रश $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'इरेज़र $size';
  }

  @override
  String get eraserActive => 'इरेज़र सक्रिय है';

  @override
  String get pdfAnnotatedSuccessfully =>
      'PDF पर टिप्पणियाँ सफलतापूर्वक जोड़ी गईं।';

  @override
  String get addAnnotationBeforeSaving => 'सहेजने से पहले एक टिप्पणी जोड़ें।';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'टिप्पणी संपादक खुला होने के दौरान PDF के पृष्ठ बदल गए।';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDF का पृष्ठ $page लोड नहीं हो सका।';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'पृष्ठ $page को अंतिम रूप नहीं दिया जा सका।';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'टिप्पणियों वाला PDF सहेजा नहीं जा सका। मूल फ़ाइल नहीं बदली गई।';

  @override
  String get switchToNavigationMode => 'नेविगेशन मोड पर जाएँ';

  @override
  String get switchToDrawingMode => 'ड्रॉइंग मोड पर जाएँ';

  @override
  String get signatureLabel => 'हस्ताक्षर';

  @override
  String get checkSymbol => 'सही का निशान';

  @override
  String get crossSymbol => 'क्रॉस';

  @override
  String get squareSymbol => 'वर्ग';

  @override
  String get horizontalLine => 'क्षैतिज रेखा';

  @override
  String get chooseImage => 'एक छवि चुनें';

  @override
  String get noGalleryImages => 'गैलरी में कोई छवि नहीं मिली।';

  @override
  String get tapToPlaceImage => 'छवि रखने के लिए कहीं भी टैप करें';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'छवि गैलरी नहीं खोली जा सकी: $error';
  }

  @override
  String get couldNotAddImage => 'यह छवि नहीं जोड़ी जा सकी।';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'यह PDF सहेजा नहीं जा सका। मूल फ़ाइल नहीं बदली गई।';

  @override
  String get couldNotSaveFilledPdf => 'भरी हुई PDF सहेजी नहीं जा सकी।';

  @override
  String get selectedPdfUnavailable => 'चुनी गई PDF उपलब्ध नहीं है।';

  @override
  String get invalidAnnotatedPdf => 'PDFium मान्य PDF नहीं बना सका।';

  @override
  String get annotatedPdfPageCountInvalid =>
      'टिप्पणियों वाली PDF के पृष्ठों की संख्या का सत्यापन विफल हुआ।';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'टिप्पणी जोड़ने के लिए यह PDF नहीं खुल सकी। यह सुरक्षित या क्षतिग्रस्त हो सकती है।';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium टिप्पणियों वाली प्रति सहेज नहीं सका।';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF दिखाए गए क्रम में जोड़ी गईं।';
  }

  @override
  String mergeCount(int count) {
    return 'जोड़ें ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'कम से कम दो PDF जोड़ें';

  @override
  String get unreadablePdf => 'अपठनीय PDF';

  @override
  String get readingPdfPages => 'पृष्ठ पढ़े जा रहे हैं…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पृष्ठ',
      one: '1 पृष्ठ',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'इस नाम की फ़ाइल पहले से मौजूद है। फिर कोशिश करें।';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'जोड़ी गई PDF को डाउनलोड में सहेजा नहीं जा सका।';

  @override
  String get couldNotReadPdfsForMerge =>
      'एक या अधिक PDF पढ़ी नहीं जा सकीं। वे क्षतिग्रस्त या पासवर्ड से सुरक्षित हो सकती हैं।';

  @override
  String get selectValidPdfs => 'मान्य PDF चुनें।';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'जोड़ने के लिए कम से कम दो PDF फ़ाइलें चुनें।';

  @override
  String get pdfSelectedMoreThanOnce => 'एक PDF को एक से अधिक बार चुना गया है।';

  @override
  String get invalidMergedPdf => 'जोड़ा गया दस्तावेज़ मान्य PDF नहीं है।';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” में पढ़ने योग्य पृष्ठ नहीं हैं।';
  }

  @override
  String get editText => 'टेक्स्ट संपादित करें';

  @override
  String get scanningPdfForEditableText =>
      'संपादन योग्य टेक्स्ट के लिए PDF की जाँच हो रही है…';

  @override
  String continueWithCount(int count) {
    return 'जारी रखें ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'यह PDF नहीं खुल सकी। यह क्षतिग्रस्त या पासवर्ड से सुरक्षित हो सकती है।';

  @override
  String get outputFilenameAlreadyUsed =>
      'दूसरा आउटपुट पहले से इस फ़ाइल नाम का उपयोग करता है।';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF बनाई गईं और डाउनलोड में सहेजी गईं।',
      one: '1 PDF बनाई गई और डाउनलोड में सहेजी गई।',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'इस नाम की फ़ाइल पहले से मौजूद है।';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'विभाजित PDF को डाउनलोड में सहेजा नहीं जा सका।';

  @override
  String get couldNotSplitPdf =>
      'PDF को विभाजित नहीं किया जा सका। यह क्षतिग्रस्त या सुरक्षित हो सकती है।';

  @override
  String get invalidSelectedPageNumber => 'चुना गया एक पृष्ठ नंबर अमान्य है।';

  @override
  String get invalidExtractedPdf => 'निकाला गया दस्तावेज़ मान्य PDF नहीं है।';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed आउटपुट PDF पहले ही डाउनलोड में सहेजी जा चुकी हैं।',
      one: '1 आउटपुट PDF पहले ही डाउनलोड में सहेजी जा चुकी है।',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'पृष्ठ: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'कोई आउटपुट PDF नहीं चुनी गई';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'बनाया जा रहा है $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'विभाजित करें ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'इस PDF के पृष्ठ लोड नहीं हो सके।';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'निकाली गई PDF को डाउनलोड में सहेजा नहीं जा सका।';

  @override
  String get couldNotExtractPdfPages => 'PDF के वे पृष्ठ निकाले नहीं जा सके।';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name से $count चुने हुए पृष्ठ निकाले गए।',
      one: '$name से 1 चुना हुआ पृष्ठ निकाला गया।',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'यह PDF नहीं खुल सकी। यह क्षतिग्रस्त या सुरक्षित हो सकती है।';

  @override
  String get decreaseSplitCount => 'PDF की संख्या घटाएँ';

  @override
  String get increaseSplitCount => 'PDF की संख्या बढ़ाएँ';

  @override
  String get wordDocumentLabel => 'Word दस्तावेज़';

  @override
  String get imagesLabel => 'छवियाँ';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'सहेजने से पहले टेक्स्ट संपादित करें या हटाएँ।';

  @override
  String get editedPdfPageCountInvalid =>
      'संपादित PDF के पृष्ठों की संख्या का सत्यापन विफल रहा।';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'टेक्स्ट संपादित करने के लिए यह PDF नहीं खोली जा सकी।';

  @override
  String get couldNotSaveEditedPdf => 'संपादित PDF सहेजी नहीं जा सकी।';

  @override
  String get convertAction => 'कनवर्ट करें';

  @override
  String get converting => 'कनवर्ट हो रहा है…';

  @override
  String convertSelectedCount(int count) {
    return 'कनवर्ट करें ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'पृष्ठ $current / $total कनवर्ट हो रहा है';
  }

  @override
  String get couldNotConvertPdf =>
      'यह PDF कनवर्ट नहीं हो सकी। फिर प्रयास करें।';

  @override
  String get couldNotSaveConvertedImages =>
      'कनवर्ट की गई छवियाँ सहेजी नहीं जा सकीं।';

  @override
  String get imageAlreadyExistsDownloads =>
      'इस नाम की एक छवि डाउनलोड में पहले से मौजूद है।';

  @override
  String get selectAtLeastOnePdfPage => 'कम से कम एक PDF पृष्ठ चुनें।';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDF का पृष्ठ $page रेंडर नहीं हो सका।';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDF का पृष्ठ $page एन्कोड नहीं हो सका।';
  }

  @override
  String get presentationUnavailable => 'यह प्रस्तुति उपलब्ध नहीं है।';

  @override
  String get unableToOpenPresentation => 'यह प्रस्तुति नहीं खोली जा सकी।';

  @override
  String get storageAccessNeededToShowPresentations =>
      'प्रस्तुतियाँ दिखाने के लिए स्टोरेज की अनुमति आवश्यक है';

  @override
  String get noPowerPointFilesFound => 'कोई PowerPoint फ़ाइल नहीं मिली';

  @override
  String get noMatchingPresentationsFound => 'कोई मेल खाती प्रस्तुति नहीं मिली';

  @override
  String get noCameraAvailable => 'कोई कैमरा उपलब्ध नहीं है।';

  @override
  String get otherCameraUnavailable => 'दूसरा कैमरा उपलब्ध नहीं है।';

  @override
  String get couldNotSwitchCamera => 'कैमरा नहीं बदला जा सका। फिर प्रयास करें।';

  @override
  String get flashUnavailable => 'फ़्लैश उपलब्ध नहीं है।';

  @override
  String get couldNotCaptureImage => 'छवि कैप्चर नहीं हो सकी। फिर प्रयास करें।';

  @override
  String get captureAtLeastOneImage => 'पहले कम से कम एक छवि कैप्चर करें।';

  @override
  String get couldNotContinueWithImages =>
      'इन छवियों के साथ आगे नहीं बढ़ा जा सका।';

  @override
  String get scannedPages => 'स्कैन किए गए पृष्ठ';

  @override
  String get closeCamera => 'कैमरा बंद करें';

  @override
  String get turnFlashOff => 'फ़्लैश बंद करें';

  @override
  String get turnFlashOn => 'फ़्लैश चालू करें';

  @override
  String get hideGrid => 'ग्रिड छिपाएँ';

  @override
  String get showGrid => 'ग्रिड दिखाएँ';

  @override
  String get switchCamera => 'कैमरा बदलें';

  @override
  String get capturePage => 'पृष्ठ कैप्चर करें';

  @override
  String get editSelectedText => 'चुना हुआ टेक्स्ट संपादित करें';

  @override
  String get deleteSelectedText => 'चुना हुआ टेक्स्ट हटाएँ';

  @override
  String get couldNotExportTextOverlay =>
      'टेक्स्ट की परत निर्यात नहीं की जा सकी।';

  @override
  String get wordDocumentUnavailable => 'यह Word दस्तावेज़ उपलब्ध नहीं है।';

  @override
  String get unableToOpenWordDocument => 'यह Word दस्तावेज़ नहीं खोला जा सका।';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Word दस्तावेज़ दिखाने के लिए स्टोरेज की अनुमति चाहिए';

  @override
  String get noWordDocumentsFound => 'कोई Word दस्तावेज़ नहीं मिला';

  @override
  String get noMatchingWordDocumentsFound =>
      'कोई मेल खाता Word दस्तावेज़ नहीं मिला';

  @override
  String permissionRequiredBody(String appName) {
    return 'अपने डिवाइस पर दस्तावेज़ पढ़ने और संपादित करने के लिए, कृपया $appName को अपनी सभी फ़ाइलों तक पहुँचने की अनुमति दें।';
  }

  @override
  String get feedbackEmailSubject =>
      'प्रतिक्रिया या सुझाव - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'रीसायकल बिन में ले जाएँ?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'रीसायकल बिन में रखी गई फ़ाइलें $days दिनों तक रहेंगी।';
  }

  @override
  String get moveToRecycleBin => 'रीसायकल बिन में ले जाएँ';

  @override
  String get deletePermanently => 'हमेशा के लिए मिटाएँ';

  @override
  String get recycleBinEmptyTitle => 'रीसायकल बिन खाली है';

  @override
  String get recycleBinEmptyDescription =>
      '30 दिनों के भीतर हटाई गई फ़ाइलें रीसायकल बिन से पुनर्स्थापित की जा सकती हैं';

  @override
  String get movedToRecycleBin => 'रीसायकल बिन में ले जाया गया';

  @override
  String get fileDeletedPermanently => 'फ़ाइल स्थायी रूप से हटाई गई';

  @override
  String get couldNotMoveToRecycleBin =>
      'फ़ाइल को रीसायकल बिन में नहीं ले जाया जा सका।';

  @override
  String get couldNotDeleteFile => 'फ़ाइल हटाई नहीं जा सकी।';

  @override
  String get deletePermanentlyConfirmMessage =>
      'यह फ़ाइल स्थायी रूप से हटा दी जाएगी और इसे पुनर्प्राप्त नहीं किया जा सकता।';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन शेष',
      one: '1 दिन शेष',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return '$date को हटाया गया';
  }

  @override
  String get deleteConfirmTitle => 'क्या आप वाकई हटाना चाहते हैं?';

  @override
  String get deleteConfirmMessage =>
      'एक बार हटाने के बाद, फ़ाइल(फ़ाइलें) पुनर्स्थापित नहीं की जा सकतीं।';

  @override
  String get restore => 'पुनर्स्थापित करें';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें पुनर्स्थापित की गईं',
      one: '1 फ़ाइल पुनर्स्थापित की गई',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें स्थायी रूप से हटाई गईं',
      one: '1 फ़ाइल स्थायी रूप से हटाई गई',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'फ़ाइल पुनर्स्थापित नहीं की जा सकी।';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'रीसायकल बिन में मौजूद फ़ाइलें $days दिनों के बाद स्थायी रूप से हटा दी जाएँगी।';
  }
}
