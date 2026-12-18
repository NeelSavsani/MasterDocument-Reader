// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'సరే';

  @override
  String get yes => 'అవును';

  @override
  String get no => 'కాదు';

  @override
  String get cancel => 'రద్దు చేయండి';

  @override
  String get apply => 'వర్తించండి';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get done => 'పూర్తయింది';

  @override
  String get create => 'సృష్టించండి';

  @override
  String get next => 'తరువాత';

  @override
  String get start => 'ప్రారంభించండి';

  @override
  String get back => 'వెనక్కి';

  @override
  String get close => 'మూసివేయండి';

  @override
  String get clear => 'క్లియర్ చేయండి';

  @override
  String get retry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get tryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get open => 'తెరవండి';

  @override
  String get share => 'షేర్ చేయండి';

  @override
  String get details => 'వివరాలు';

  @override
  String get search => 'వెతకండి';

  @override
  String get undo => 'రద్దు చేయండి';

  @override
  String get redo => 'మళ్లీ చేయండి';

  @override
  String get delete => 'తొలగించండి';

  @override
  String get duplicate => 'నకిలీ చేయండి';

  @override
  String get edit => 'సవరించండి';

  @override
  String get copy => 'కాపీ చేయండి';

  @override
  String get rotate => 'తిప్పండి';

  @override
  String get confirm => 'నిర్ధారించండి';

  @override
  String get discard => 'విస్మరించండి';

  @override
  String get keepEditing => 'సవరణ కొనసాగించండి';

  @override
  String get gotIt => 'అర్థమైంది';

  @override
  String get allow => 'అనుమతించండి';

  @override
  String get openSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get moreOptions => 'మరిన్ని ఎంపికలు';

  @override
  String get exitPrompt => 'మీరు ఖచ్చితంగా నిష్క్రమించాలనుకుంటున్నారా?';

  @override
  String get permissionRequiredTitle => 'అనుమతి అవసరం';

  @override
  String get permissionRequiredBodyBefore =>
      'మీ పరికరంలో డాక్యుమెంట్‌లను చదవడానికి మరియు సవరించడానికి, దయచేసి ';

  @override
  String get permissionRequiredBodyAfter =>
      ' మీ అన్ని ఫైల్‌లను యాక్సెస్ చేయడానికి అనుమతించండి';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android అనుమతి సెట్టింగ్‌లు తెరవడం సాధ్యం కాలేదు';

  @override
  String get languageTitle => 'భాష';

  @override
  String get searchLanguages => 'భాషలను వెతకండి';

  @override
  String get confirmLanguage => 'భాషను నిర్ధారించండి';

  @override
  String get applyLanguage => 'వర్తించండి';

  @override
  String get systemDefault => 'డిఫాల్ట్';

  @override
  String get systemDefaultSubtitle => 'సిస్టమ్ భాషను ఉపయోగించండి';

  @override
  String get currentlyApplied => 'ప్రస్తుతం';

  @override
  String get noMatchingLanguages => 'సరిపోలే భాషలు లేవు';

  @override
  String get translationComplete => 'పూర్తి అనువాదం';

  @override
  String get translationPartial => 'పాక్షిక అనువాదం (ఆంగ్ల ఫాల్‌బ్యాక్)';

  @override
  String get translationAwaiting => 'ఆంగ్ల ఫాల్‌బ్యాక్ (అనువాదం పెండింగ్)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language కోసం పూర్తి అనువాదం ఇంకా అందుబాటులో లేదు. అనువాదాలు జోడించబడే వరకు యాప్ ఇంటర్‌ఫేస్ ఆంగ్లంలో ఉంటుంది.';
  }

  @override
  String get allFiles => 'అన్ని ఫైల్‌లు';

  @override
  String get directories => 'ఫోల్డర్‌లు';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get toolsSection => 'సాధనాలు';

  @override
  String filesCount(String count) {
    return '$count ఫైల్‌లు';
  }

  @override
  String get accessNeeded => 'అనుమతి అవసరం';

  @override
  String get waitingForStorageAccess => 'స్టోరేజ్ యాక్సెస్ కోసం వేచి ఉంది…';

  @override
  String get allowStorageAccessToCount =>
      'ఫైల్‌లను లెక్కించడానికి స్టోరేజ్ అనుమతి ఇవ్వండి';

  @override
  String get cameraPermissionRequired => 'కెమెరా అనుమతి అవసరం';

  @override
  String get cameraPermissionMessage =>
      'డాక్యుమెంట్‌లను స్కాన్ చేయడానికి సెట్టింగ్‌లలో కెమెరా అనుమతి ఇవ్వండి.';

  @override
  String get cameraAccessNeeded =>
      'డాక్యుమెంట్‌లను స్కాన్ చేయడానికి కెమెరా యాక్సెస్ అవసరం.';

  @override
  String get couldNotOpenCamera => 'కెమెరా తెరవలేకపోయాము. మళ్లీ ప్రయత్నించండి.';

  @override
  String get categoryAll => 'అన్నీ';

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
  String get categoryBookmark => 'బుక్‌మార్క్';

  @override
  String get categoryRecent => 'ఇటీవలి';

  @override
  String get toolImageToPdf => 'చిత్రం నుండి PDF';

  @override
  String get toolScanToPdf => 'స్కాన్ నుండి PDF';

  @override
  String get toolCreatePdf => 'PDF సృష్టించండి';

  @override
  String get toolPdfToWord => 'PDF నుండి Word';

  @override
  String get toolWordToPdf => 'Word నుండి PDF';

  @override
  String get toolPdfToImage => 'PDF నుండి చిత్రం';

  @override
  String get toolPptToPdf => 'PPT నుండి PDF';

  @override
  String get toolEditText => 'టెక్స్ట్ సవరించండి';

  @override
  String get toolAnnotatePdf => 'PDF వ్యాఖ్యలు';

  @override
  String get toolAddText => 'టెక్స్ట్ జోడించండి';

  @override
  String get toolFillSignPdf => 'PDF పూరించండి & సంతకం';

  @override
  String get toolMergePdf => 'PDF కలపండి';

  @override
  String get toolSplitPdf => 'PDF విభజించండి';

  @override
  String get toolManagePages => 'పేజీలను నిర్వహించండి';

  @override
  String get toolCompressPdf => 'PDF కుదించండి';

  @override
  String get sortFiles => 'ఫైల్‌లను క్రమబద్ధీకరించండి';

  @override
  String get sortBy => 'క్రమం ప్రకారం';

  @override
  String get sortOrder => 'క్రమం';

  @override
  String get sortName => 'పేరు';

  @override
  String get sortDate => 'తేదీ';

  @override
  String get sortFileSize => 'ఫైల్ పరిమాణం';

  @override
  String get sortFileType => 'ఫైల్ రకం';

  @override
  String get sortAscending => 'ఆరోహణ';

  @override
  String get sortDescending => 'అవరోహణ';

  @override
  String get storageAccessNeededToShowFiles =>
      'ఫైల్‌లను చూపడానికి స్టోరేజ్ యాక్సెస్ అవసరం';

  @override
  String get waitingForAccess => 'యాక్సెస్ కోసం వేచి ఉంది…';

  @override
  String get allowStorageAccess => 'స్టోరేజ్ యాక్సెస్ అనుమతించండి';

  @override
  String get noRecentFiles => 'ఇటీవలి ఫైల్‌లు లేవు';

  @override
  String get noBookmarkedFiles => 'బుక్‌మార్క్ చేసిన ఫైల్‌లు లేవు';

  @override
  String noCategoryFilesFound(String category) {
    return '$category ఫైల్‌లు కనుగొనబడలేదు';
  }

  @override
  String get searchForFiles => 'ఫైల్‌లను వెతకండి...';

  @override
  String get clearSearch => 'శోధనను క్లియర్ చేయండి';

  @override
  String get storageAccessNeededToSearch =>
      'ఫైల్‌లను వెతకడానికి స్టోరేజ్ యాక్సెస్ అవసరం';

  @override
  String get noFilesFound => 'ఫైల్‌లు కనుగొనబడలేదు';

  @override
  String get noMatchingFiles => 'సరిపోలే ఫైల్‌లు లేవు';

  @override
  String get searchFolders => 'ఫోల్డర్‌లను వెతకండి';

  @override
  String get internalStorage => 'అంతర్గత స్టోరేజ్';

  @override
  String get storageAccessNeededDirectories =>
      'ఫోల్డర్‌లను చూపడానికి స్టోరేజ్ యాక్సెస్ అవసరం';

  @override
  String get noMatchingFoldersOrFiles => 'సరిపోలే ఫోల్డర్‌లు లేదా ఫైల్‌లు లేవు';

  @override
  String get emptyDirectory => 'ఇక్కడ ఫోల్డర్‌లు లేదా డాక్యుమెంట్‌లు లేవు';

  @override
  String get generalSection => 'సాధారణం';

  @override
  String get othersSection => 'ఇతరాలు';

  @override
  String get appTheme => 'యాప్ థీమ్';

  @override
  String get appLanguage => 'యాప్ భాష';

  @override
  String get rateUs => 'రేట్ చేయండి';

  @override
  String get feedbackOrSuggestions => 'అభిప్రాయం లేదా సూచనలు';

  @override
  String get moreApps => 'మరిన్ని యాప్‌లు';

  @override
  String get privacyAndPolicy => 'గోప్యతా విధానం';

  @override
  String get shareApp => 'యాప్ షేర్ చేయండి';

  @override
  String get searchSettings => 'సెట్టింగ్‌లను వెతకండి...';

  @override
  String get closeSearch => 'శోధనను మూసివేయండి';

  @override
  String get noMatchingSettings => 'సరిపోలే సెట్టింగ్‌లు లేవు';

  @override
  String get themeSystemDefault => 'సిస్టమ్ డిఫాల్ట్';

  @override
  String get themeLight => 'లైట్';

  @override
  String get themeDark => 'డార్క్';

  @override
  String get applyTheme => 'థీమ్ వర్తించండి';

  @override
  String get unableOpenFileAccessSettings =>
      'Android ఫైల్ యాక్సెస్ సెట్టింగ్‌లు తెరవడం సాధ్యం కాలేదు.';

  @override
  String get noEmailAppAvailable => 'ఈ పరికరంలో ఇమెయిల్ యాప్ అందుబాటులో లేదు.';

  @override
  String get unableOpenEmailApp => 'ఇమెయిల్ యాప్ తెరవడం సాధ్యం కాలేదు.';

  @override
  String get selectAFile => 'ఫైల్‌ను ఎంచుకోండి';

  @override
  String get searchPdfs => 'PDFలను వెతకండి';

  @override
  String get searchWordDocuments => 'Word డాక్యుమెంట్‌లను వెతకండి';

  @override
  String get searchPowerPointFiles => 'PowerPoint ఫైల్‌లను వెతకండి';

  @override
  String get couldNotAccessDeviceFiles =>
      'పరికర ఫైల్‌లను యాక్సెస్ చేయలేకపోయాము.';

  @override
  String get couldNotScanEditableText =>
      'సవరించగల టెక్స్ట్ కోసం ఈ PDFని స్కాన్ చేయలేకపోయాము.';

  @override
  String get noEditingTextFound =>
      'సవరించగల టెక్స్ట్ ఏదీ దొరకలేదు. దయచేసి వేరే ఫైల్ ఎంచుకోండి';

  @override
  String get couldNotOpenManagePages =>
      'పేజీ నిర్వహణ కోసం ఈ PDFని తెరవలేకపోయాము.';

  @override
  String get couldNotOpenAnnotate => 'వ్యాఖ్యల కోసం ఈ PDFని తెరవలేకపోయాము.';

  @override
  String get couldNotOpenFillSign =>
      'పూరించడానికి & సంతకం చేయడానికి ఈ PDFని తెరవలేకపోయాము.';

  @override
  String get couldNotOpenAddText => 'సవరించడానికి ఈ PDFని తెరవలేకపోయాము.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF పేజీలు నవీకరించబడి Downloadsలో సేవ్ చేయబడ్డాయి.';

  @override
  String get fileName => 'ఫైల్ పేరు';

  @override
  String get enterFileName => 'ఫైల్ పేరు నమోదు చేయండి';

  @override
  String get validPdfFilename =>
      'చెల్లుబాటు అయ్యే PDF ఫైల్ పేరును నమోదు చేయండి.';

  @override
  String get clearFilename => 'ఫైల్ పేరు క్లియర్ చేయండి';

  @override
  String get pageSize => 'పేజీ పరిమాణం';

  @override
  String get pageColor => 'పేజీ రంగు';

  @override
  String get orientation => 'దిశ';

  @override
  String get pageCount => 'పేజీల సంఖ్య';

  @override
  String get portrait => 'నిలువు';

  @override
  String get landscape => 'అడ్డం';

  @override
  String get addPage => 'పేజీ జోడించండి';

  @override
  String get addText => 'టెక్స్ట్ జోడించండి';

  @override
  String get addImage => 'చిత్రం జోడించండి';

  @override
  String get annotate => 'వ్యాఖ్య';

  @override
  String get fillAndSign => 'పూరించండి & సంతకం';

  @override
  String get closeEditor => 'ఎడిటర్ మూసివేయండి';

  @override
  String get help => 'సహాయం';

  @override
  String get createPdf => 'PDF సృష్టించండి';

  @override
  String get addSelectedImages => 'ఎంచుకున్న చిత్రాలను జోడించండి';

  @override
  String get useSignature => 'సంతకం ఉపయోగించండి';

  @override
  String get tapToAddSymbol => 'చిహ్నాన్ని జోడించడానికి ఎక్కడైనా నొక్కండి';

  @override
  String get textCopied => 'టెక్స్ట్ క్లిప్‌బోర్డ్‌కు కాపీ చేయబడింది';

  @override
  String get pdfEditedSuccessfully => 'PDF విజయవంతంగా సవరించబడింది';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF విజయవంతంగా పూరించబడింది & సంతకం చేయబడింది';

  @override
  String get enterText => 'టెక్స్ట్ నమోదు చేయండి';

  @override
  String get autoFit => 'ఆటో ఫిట్';

  @override
  String get bold => 'బోల్డ్';

  @override
  String get italic => 'ఇటాలిక్';

  @override
  String get underline => 'అండర్‌లైన్';

  @override
  String get strikethrough => 'స్ట్రైక్‌త్రూ';

  @override
  String get chooseColor => 'రంగు ఎంచుకోండి';

  @override
  String get useColor => 'రంగు ఉపయోగించండి';

  @override
  String get customColor => 'కస్టమ్ రంగు';

  @override
  String get eraser => 'ఎరేజర్';

  @override
  String get clearAnnotationsOnPage =>
      'ఈ పేజీలోని అన్ని వ్యాఖ్యలను క్లియర్ చేయండి';

  @override
  String get smallSize => 'చిన్న పరిమాణం';

  @override
  String get mediumSize => 'మధ్యస్థ పరిమాణం';

  @override
  String get largeSize => 'పెద్ద పరిమాణం';

  @override
  String get lowQuality => 'తక్కువ నాణ్యత';

  @override
  String get goodQuality => 'మంచి నాణ్యత';

  @override
  String get bestQuality => 'ఉత్తమ నాణ్యత';

  @override
  String get customRange => 'కస్టమ్ పరిధి';

  @override
  String get customRangeSubtitle => 'కస్టమ్ పరిధి ప్రకారం విభజించండి';

  @override
  String get fixedRange => 'స్థిర పరిధి';

  @override
  String get fixedRangeSubtitle => 'స్థిర పేజీ విరామం ప్రకారం విభజించండి';

  @override
  String get addPdfs => 'PDFలను జోడించండి';

  @override
  String removeItem(String name) {
    return '$name తొలగించండి';
  }

  @override
  String get removeOutput => 'అవుట్‌పుట్ తొలగించండి';

  @override
  String get editFilename => 'ఫైల్ పేరు సవరించండి';

  @override
  String renameType(String fileType) {
    return '$fileType పేరు మార్చండి';
  }

  @override
  String get backToDashboard => 'డాష్‌బోర్డ్‌కు తిరిగి వెళ్ళండి';

  @override
  String get viewLocally => 'స్థానికంగా చూడండి';

  @override
  String get compress => 'కుదించండి';

  @override
  String get compressingPdf => 'PDF కుదిస్తోంది...';

  @override
  String get convertToWord => 'Wordకి మార్చండి';

  @override
  String get convertToPdf => 'PDFకి మార్చండి';

  @override
  String get viewOptions => 'వీక్షణ ఎంపికలు';

  @override
  String get goToPage => 'పేజీకి వెళ్ళండి';

  @override
  String get printAction => 'ప్రింట్ చేయండి';

  @override
  String get presentInFullscreen => 'ఫుల్‌స్క్రీన్‌లో ప్రదర్శించండి';

  @override
  String get exitPresentation => 'ప్రదర్శనను ముగించండి';

  @override
  String get searchInDocument => 'డాక్యుమెంట్‌లో వెతకండి';

  @override
  String get searchInPdf => 'PDFలో వెతకండి';

  @override
  String get searchInPresentation => 'ప్రదర్శనలో వెతకండి';

  @override
  String get storagePath => 'స్టోరేజ్ మార్గం';

  @override
  String get lastModified => 'చివరి సవరణ';

  @override
  String get lastViewed => 'చివరిగా చూసినది';

  @override
  String get unableToOpenFile => 'ఈ ఫైల్ తెరవడం సాధ్యం కాలేదు.';

  @override
  String get unableToShareFile => 'ఈ ఫైల్ షేర్ చేయడం సాధ్యం కాలేదు.';

  @override
  String get unableToUpdateBookmark => 'బుక్‌మార్క్ నవీకరించడం సాధ్యం కాలేదు.';

  @override
  String get sharingNotAvailable => 'ఈ పరికరంలో షేరింగ్ అందుబాటులో లేదు.';

  @override
  String get printingNotAvailablePdf =>
      'PDF ప్రింటింగ్ Androidలో అందుబాటులో ఉంది.';

  @override
  String get sharingNotAvailablePdf => 'PDF షేరింగ్ Androidలో అందుబాటులో ఉంది.';

  @override
  String get printingNotAvailableExcel =>
      'Excel ఫైల్‌ల ప్రింటింగ్ ఇంకా అందుబాటులో లేదు.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint ఫైల్‌ల ప్రింటింగ్ ఇంకా అందుబాటులో లేదు.';

  @override
  String get printingNotAvailableTxt =>
      'టెక్స్ట్ ఫైల్‌ల ప్రింటింగ్ ఇంకా అందుబాటులో లేదు.';

  @override
  String get printingNotAvailableWord =>
      'Word డాక్యుమెంట్‌ల ప్రింటింగ్ ఇంకా అందుబాటులో లేదు.';

  @override
  String get couldNotSaveConvertedPdf => 'మార్చబడిన PDFని సేవ్ చేయలేకపోయాము.';

  @override
  String get crop => 'క్రాప్';

  @override
  String get doodle => 'డూడుల్';

  @override
  String get textTool => 'టెక్స్ట్';

  @override
  String get leftLabel => 'ఎడమ';

  @override
  String get rightLabel => 'కుడి';

  @override
  String get removePage => 'పేజీని తొలగించండి';

  @override
  String addPagesCount(int count) {
    return '$count పేజీ(లు) జోడించండి';
  }

  @override
  String get couldNotLoadImage => 'ఈ చిత్రాన్ని లోడ్ చేయలేకపోయాము.';

  @override
  String get couldNotCropImages => 'ఎంచుకున్న చిత్రాలను క్రాప్ చేయలేకపోయాము.';

  @override
  String get couldNotExportDoodle => 'డూడుల్ ఎగుమతి చేయలేకపోయాము.';

  @override
  String get couldNotFinishProcessingImages =>
      'చిత్రాల ప్రాసెసింగ్ పూర్తి చేయలేకపోయాము.';

  @override
  String get couldNotOpenDoodleEditor => 'డూడుల్ ఎడిటర్ తెరవలేకపోయాము.';

  @override
  String get couldNotOpenTextEditor => 'టెక్స్ట్ ఎడిటర్ తెరవలేకపోయాము.';
}
