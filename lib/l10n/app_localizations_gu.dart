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
  String get create => 'બનાવો';

  @override
  String get next => 'આગળ';

  @override
  String get start => 'શરૂ કરો';

  @override
  String get back => 'પાછળ';

  @override
  String get close => 'બંધ કરો';

  @override
  String get clear => 'સાફ કરો';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get tryAgain => 'ફરીથી પ્રયાસ કરો';

  @override
  String get open => 'ખોલો';

  @override
  String get share => 'શેર કરો';

  @override
  String get details => 'વિગતો';

  @override
  String get search => 'શોધો';

  @override
  String get undo => 'પૂર્વવત્ કરો';

  @override
  String get redo => 'ફરી કરો';

  @override
  String get delete => 'કાઢી નાખો';

  @override
  String get duplicate => 'ડુપ્લિકેટ';

  @override
  String get edit => 'સંપાદિત કરો';

  @override
  String get copy => 'કૉપિ કરો';

  @override
  String get rotate => 'ફેરવો';

  @override
  String get confirm => 'પુષ્ટિ કરો';

  @override
  String get discard => 'છોડો';

  @override
  String get keepEditing => 'સંપાદન ચાલુ રાખો';

  @override
  String get gotIt => 'સમજાઈ ગયું';

  @override
  String get allow => 'મંજૂરી આપો';

  @override
  String get openSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get moreOptions => 'વધુ વિકલ્પો';

  @override
  String get exitPrompt => 'શું તમે ખરેખર બહાર નીકળવા માંગો છો?';

  @override
  String get permissionRequiredTitle => 'પરવાનગી જરૂરી છે';

  @override
  String get permissionRequiredBodyBefore =>
      'તમારા ઉપકરણ પર દસ્તાવેજો વાંચવા અને સંપાદિત કરવા માટે, કૃપા કરીને ';

  @override
  String get permissionRequiredBodyAfter =>
      ' ને તમારી બધી ફાઇલો ઍક્સેસ કરવાની મંજૂરી આપો';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android પરવાનગી સેટિંગ્સ ખોલી શકાયાં નહીં';

  @override
  String get languageTitle => 'ભાષા';

  @override
  String get searchLanguages => 'ભાષાઓ શોધો';

  @override
  String get confirmLanguage => 'ભાષાની પુષ્ટિ કરો';

  @override
  String get applyLanguage => 'લાગુ કરો';

  @override
  String get systemDefault => 'ડિફૉલ્ટ';

  @override
  String get systemDefaultSubtitle => 'સિસ્ટમ ભાષા વાપરો';

  @override
  String get currentlyApplied => 'વર્તમાન';

  @override
  String get noMatchingLanguages => 'કોઈ મેળ ખાતી ભાષા મળી નથી';

  @override
  String get translationComplete => 'સંપૂર્ણ અનુવાદ';

  @override
  String get translationPartial => 'આંશિક અનુવાદ (અંગ્રેજી ફોલબેક)';

  @override
  String get translationAwaiting => 'અંગ્રેજી ફોલબેક (અનુવાદ બાકી)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language માટે સંપૂર્ણ અનુવાદ હજી ઉપલબ્ધ નથી. અનુવાદ ઉમેરાય ત્યાં સુધી એપ ઇન્ટરફેસ અંગ્રેજીમાં રહેશે.';
  }

  @override
  String get allFiles => 'બધી ફાઇલો';

  @override
  String get directories => 'ફોલ્ડર્સ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get converterSection => 'કન્વર્ટર';

  @override
  String get toolsSection => 'ટૂલ્સ';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ફાઇલો',
      one: '$countString ફાઇલ',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'ઍક્સેસ જરૂરી';

  @override
  String get waitingForStorageAccess => 'સ્ટોરેજ ઍક્સેસની રાહ જોઈ રહ્યાં છીએ…';

  @override
  String get allowStorageAccessToCount => 'ફાઇલો ગણવા માટે સ્ટોરેજ ઍક્સેસ આપો';

  @override
  String get cameraPermissionRequired => 'કેમેરા પરવાનગી જરૂરી છે';

  @override
  String get cameraPermissionMessage =>
      'દસ્તાવેજો સ્કેન કરવા માટે સેટિંગ્સમાં કેમેરા મંજૂરી આપો.';

  @override
  String get cameraAccessNeeded =>
      'દસ્તાવેજો સ્કેન કરવા માટે કેમેરા ઍક્સેસ જરૂરી છે.';

  @override
  String get couldNotOpenCamera => 'કેમેરા ખોલી શકાયો નહીં. ફરી પ્રયાસ કરો.';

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
  String get toolImageToPdf => 'છબીથી PDF';

  @override
  String get toolScanToPdf => 'સ્કેનથી PDF';

  @override
  String get toolCreatePdf => 'PDF બનાવો';

  @override
  String get toolPdfToWord => 'PDFથી Word';

  @override
  String get toolWordToPdf => 'Wordથી PDF';

  @override
  String get toolPdfToImage => 'PDFથી છબી';

  @override
  String get toolPptToPdf => 'PPTથી PDF';

  @override
  String get toolEditText => 'ટેક્સ્ટ સંપાદિત કરો';

  @override
  String get toolAnnotatePdf => 'PDF એનોટેટ કરો';

  @override
  String get toolAddText => 'ટેક્સ્ટ ઉમેરો';

  @override
  String get toolFillSignPdf => 'PDF ભરો અને સહી કરો';

  @override
  String get toolMergePdf => 'PDF મર્જ કરો';

  @override
  String get toolSplitPdf => 'PDF વિભાજિત કરો';

  @override
  String get toolManagePages => 'પેજ મેનેજ કરો';

  @override
  String get toolCompressPdf => 'PDF સંકુચિત કરો';

  @override
  String get toolRecycleBin => 'રિસાયકલ બિન';

  @override
  String get sortFiles => 'ફાઇલો ગોઠવો';

  @override
  String get sortBy => 'ક્રમ મુજબ';

  @override
  String get sortOrder => 'ક્રમ';

  @override
  String get sortName => 'નામ';

  @override
  String get sortDate => 'તારીખ';

  @override
  String get sortFileSize => 'ફાઇલ કદ';

  @override
  String get sortFileType => 'ફાઇલ પ્રકાર';

  @override
  String get sortAscending => 'ચઢતો ક્રમ';

  @override
  String get sortDescending => 'ઉતરતો ક્રમ';

  @override
  String get storageAccessNeededToShowFiles =>
      'ફાઇલો બતાવવા માટે સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get waitingForAccess => 'ઍક્સેસની રાહ જોઈ રહ્યાં છીએ…';

  @override
  String get allowStorageAccess => 'સ્ટોરેજ ઍક્સેસ આપો';

  @override
  String get noRecentFiles => 'કોઈ તાજેતરની ફાઇલ નથી';

  @override
  String get noBookmarkedFiles => 'કોઈ બુકમાર્ક કરેલી ફાઇલ નથી';

  @override
  String noCategoryFilesFound(String category) {
    return 'કોઈ $category ફાઇલ મળી નથી';
  }

  @override
  String get searchForFiles => 'ફાઇલો શોધો...';

  @override
  String get clearSearch => 'શોધ સાફ કરો';

  @override
  String get storageAccessNeededToSearch =>
      'ફાઇલો શોધવા માટે સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get noFilesFound => 'કોઈ ફાઇલ મળી નથી';

  @override
  String get noMatchingFiles => 'કોઈ મેળ ખાતી ફાઇલ મળી નથી';

  @override
  String get searchFolders => 'ફોલ્ડર્સ શોધો';

  @override
  String get internalStorage => 'આંતરિક સ્ટોરેજ';

  @override
  String get storageAccessNeededDirectories =>
      'ફોલ્ડર્સ બતાવવા માટે સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get noMatchingFoldersOrFiles => 'કોઈ મેળ ખાતું ફોલ્ડર કે ફાઇલ મળી નથી';

  @override
  String get emptyDirectory => 'અહીં કોઈ ફોલ્ડર કે દસ્તાવેજ નથી';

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
  String get closeSearch => 'શોધ બંધ કરો';

  @override
  String get noMatchingSettings => 'કોઈ મેળ ખાતું સેટિંગ મળ્યું નથી';

  @override
  String get themeSystemDefault => 'સિસ્ટમ ડિફૉલ્ટ';

  @override
  String get themeLight => 'લાઇટ';

  @override
  String get themeDark => 'ડાર્ક';

  @override
  String get applyTheme => 'થીમ લાગુ કરો';

  @override
  String get unableOpenFileAccessSettings =>
      'Android ફાઇલ ઍક્સેસ સેટિંગ્સ ખોલી શકાયાં નહીં.';

  @override
  String get noEmailAppAvailable => 'આ ઉપકરણ પર કોઈ ઇમેઇલ એપ ઉપલબ્ધ નથી.';

  @override
  String get unableOpenEmailApp => 'ઇમેઇલ એપ્લિકેશન ખોલી શકાઈ નહીં.';

  @override
  String get selectAFile => 'ફાઇલ પસંદ કરો';

  @override
  String get searchPdfs => 'PDF શોધો';

  @override
  String get searchWordDocuments => 'Word દસ્તાવેજો શોધો';

  @override
  String get searchPowerPointFiles => 'PowerPoint ફાઇલો શોધો';

  @override
  String get couldNotAccessDeviceFiles => 'ઉપકરણની ફાઇલો ઍક્સેસ થઈ શકી નહીં.';

  @override
  String get couldNotScanEditableText =>
      'સંપાદનયોગ્ય ટેક્સ્ટ માટે આ PDF સ્કેન થઈ શકી નહીં.';

  @override
  String get noEditingTextFound =>
      'કોઈ સંપાદનયોગ્ય ટેક્સ્ટ મળ્યું નથી. કૃપા કરીને બીજી ફાઇલ પસંદ કરો';

  @override
  String get couldNotOpenManagePages =>
      'પેજ મેનેજમેન્ટ માટે આ PDF ખોલી શકાઈ નહીં.';

  @override
  String get couldNotOpenAnnotate => 'એનોટેશન માટે આ PDF ખોલી શકાઈ નહીં.';

  @override
  String get couldNotOpenFillSign =>
      'ભરવા અને સહી કરવા માટે આ PDF ખોલી શકાઈ નહીં.';

  @override
  String get couldNotOpenAddText => 'સંપાદન માટે આ PDF ખોલી શકાઈ નહીં.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF પેજ અપડેટ થયા અને Downloads માં સાચવ્યા.';

  @override
  String get fileName => 'ફાઇલ નામ';

  @override
  String get enterFileName => 'ફાઇલ નામ દાખલ કરો';

  @override
  String get validPdfFilename => 'માન્ય PDF ફાઇલ નામ દાખલ કરો.';

  @override
  String get clearFilename => 'ફાઇલ નામ સાફ કરો';

  @override
  String get pageSize => 'પેજ કદ';

  @override
  String get pageColor => 'પેજ રંગ';

  @override
  String get orientation => 'દિશા';

  @override
  String get pageCount => 'પેજ સંખ્યા';

  @override
  String get portrait => 'પોર્ટ્રેટ';

  @override
  String get landscape => 'લેન્ડસ્કેપ';

  @override
  String get addPage => 'પેજ ઉમેરો';

  @override
  String get addText => 'ટેક્સ્ટ ઉમેરો';

  @override
  String get addImage => 'છબી ઉમેરો';

  @override
  String get annotate => 'એનોટેટ';

  @override
  String get fillAndSign => 'ભરો અને સહી';

  @override
  String get closeEditor => 'એડિટર બંધ કરો';

  @override
  String get help => 'મદદ';

  @override
  String get createPdf => 'PDF બનાવો';

  @override
  String get addSelectedImages => 'પસંદ કરેલી છબીઓ ઉમેરો';

  @override
  String get useSignature => 'સહી વાપરો';

  @override
  String get tapToAddSymbol => 'ચિહ્ન ઉમેરવા ગમે ત્યાં ટેપ કરો';

  @override
  String get textCopied => 'ટેક્સ્ટ ક્લિપબોર્ડ પર કૉપિ થયું';

  @override
  String get pdfEditedSuccessfully => 'PDF સફળતાપૂર્વક સંપાદિત થઈ';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF સફળતાપૂર્વક ભરાઈ અને સહી થઈ';

  @override
  String get enterText => 'ટેક્સ્ટ દાખલ કરો';

  @override
  String get autoFit => 'ઓટો ફિટ';

  @override
  String get bold => 'બોલ્ડ';

  @override
  String get italic => 'ઇટાલિક';

  @override
  String get underline => 'અન્ડરલાઇન';

  @override
  String get strikethrough => 'સ્ટ્રાઇકથ્રૂ';

  @override
  String get chooseColor => 'રંગ પસંદ કરો';

  @override
  String get useColor => 'રંગ વાપરો';

  @override
  String get customColor => 'કસ્ટમ રંગ';

  @override
  String get eraser => 'ઇરેઝર';

  @override
  String get clearAnnotationsOnPage => 'આ પેજ પરના બધા એનોટેશન સાફ કરો';

  @override
  String get smallSize => 'નાનું કદ';

  @override
  String get mediumSize => 'મધ્યમ કદ';

  @override
  String get largeSize => 'મોટું કદ';

  @override
  String get lowQuality => 'ઓછી ગુણવત્તા';

  @override
  String get goodQuality => 'સારી ગુણવત્તા';

  @override
  String get bestQuality => 'શ્રેષ્ઠ ગુણવત્તા';

  @override
  String get customRange => 'કસ્ટમ રેન્જ';

  @override
  String get customRangeSubtitle => 'કસ્ટમ રેન્જ મુજબ વિભાજિત કરો';

  @override
  String get fixedRange => 'નિશ્ચિત રેન્જ';

  @override
  String get fixedRangeSubtitle => 'નિશ્ચિત પેજ અંતરે વિભાજિત કરો';

  @override
  String get addPdfs => 'PDF ઉમેરો';

  @override
  String removeItem(String name) {
    return '$name દૂર કરો';
  }

  @override
  String get removeOutput => 'આઉટપુટ દૂર કરો';

  @override
  String get editFilename => 'ફાઇલ નામ સંપાદિત કરો';

  @override
  String renameType(String fileType) {
    return '$fileType નું નામ બદલો';
  }

  @override
  String get backToDashboard => 'ડેશબોર્ડ પર પાછા જાઓ';

  @override
  String get viewLocally => 'સ્થાનિક રીતે જુઓ';

  @override
  String get compress => 'સંકુચિત કરો';

  @override
  String get compressingPdf => 'PDF સંકુચિત થઈ રહી છે...';

  @override
  String get convertToWord => 'Word માં ફેરવો';

  @override
  String get convertToPdf => 'PDF માં ફેરવો';

  @override
  String get viewOptions => 'જોવાના વિકલ્પો';

  @override
  String get goToPage => 'પેજ પર જાઓ';

  @override
  String get printAction => 'પ્રિન્ટ કરો';

  @override
  String get presentInFullscreen => 'ફુલસ્ક્રીનમાં રજૂ કરો';

  @override
  String get exitPresentation => 'પ્રસ્તુતિ બંધ કરો';

  @override
  String get searchInDocument => 'દસ્તાવેજમાં શોધો';

  @override
  String get searchInPdf => 'PDF માં શોધો';

  @override
  String get searchInPresentation => 'પ્રસ્તુતિમાં શોધો';

  @override
  String get storagePath => 'સ્ટોરેજ પાથ';

  @override
  String get lastModified => 'છેલ્લો ફેરફાર';

  @override
  String get lastViewed => 'છેલ્લે જોયેલ';

  @override
  String get unableToOpenFile => 'આ ફાઇલ ખોલી શકાઈ નહીં.';

  @override
  String get unableToShareFile => 'આ ફાઇલ શેર કરી શકાઈ નહીં.';

  @override
  String get unableToUpdateBookmark => 'બુકમાર્ક અપડેટ કરી શકાયું નહીં.';

  @override
  String get sharingNotAvailable => 'આ ઉપકરણ પર શેરિંગ ઉપલબ્ધ નથી.';

  @override
  String get printingNotAvailablePdf =>
      'PDF પ્રિન્ટિંગ માત્ર Android પર ઉપલબ્ધ છે.';

  @override
  String get sharingNotAvailablePdf => 'PDF શેરિંગ માત્ર Android પર ઉપલબ્ધ છે.';

  @override
  String get printingNotAvailableExcel =>
      'Excel ફાઇલો પ્રિન્ટ કરવી હજી ઉપલબ્ધ નથી.';

  @override
  String get printingNotAvailablePpt =>
      'PowerPoint ફાઇલો પ્રિન્ટ કરવી હજી ઉપલબ્ધ નથી.';

  @override
  String get printingNotAvailableTxt =>
      'ટેક્સ્ટ ફાઇલો પ્રિન્ટ કરવી હજી ઉપલબ્ધ નથી.';

  @override
  String get printingNotAvailableWord =>
      'Word દસ્તાવેજો પ્રિન્ટ કરવા હજી ઉપલબ્ધ નથી.';

  @override
  String get couldNotSaveConvertedPdf => 'રૂપાંતરિત PDF સાચવી શકાઈ નહીં.';

  @override
  String get crop => 'ક્રોપ';

  @override
  String get doodle => 'ડૂડલ';

  @override
  String get textTool => 'ટેક્સ્ટ';

  @override
  String get leftLabel => 'ડાબું';

  @override
  String get rightLabel => 'જમણું';

  @override
  String get removePage => 'પેજ દૂર કરો';

  @override
  String addPagesCount(int count) {
    return '$count પેજ ઉમેરો';
  }

  @override
  String get couldNotLoadImage => 'આ છબી લોડ કરી શકાઈ નહીં.';

  @override
  String get couldNotCropImages => 'પસંદ કરેલી છબીઓ ક્રોપ થઈ શકી નહીં.';

  @override
  String get couldNotExportDoodle => 'ડૂડલ નિકાસ કરી શકાયું નહીં.';

  @override
  String get couldNotFinishProcessingImages =>
      'છબીઓની પ્રક્રિયા પૂર્ણ થઈ શકી નહીં.';

  @override
  String get couldNotOpenDoodleEditor => 'ડૂડલ એડિટર ખોલી શકાયું નહીં.';

  @override
  String get couldNotOpenTextEditor => 'ટેક્સ્ટ એડિટર ખોલી શકાયું નહીં.';

  @override
  String get brushSize => 'બ્રશનું કદ';

  @override
  String get createSignature => 'સહી બનાવો';

  @override
  String get discardChangesTitle => 'ફેરફારો છોડવા છે?';

  @override
  String get unsavedEditsMessage => 'દસ્તાવેજના ફેરફારો સાચવાયા નથી.';

  @override
  String get splitMethod => 'વિભાજન પદ્ધતિ';

  @override
  String get intervalSettings => 'અંતરાલ સેટિંગ્સ';

  @override
  String get convertedSuccessfully => 'રૂપાંતરણ સફળ થયું';

  @override
  String get continueAction => 'ચાલુ રાખો';

  @override
  String get selectPages => 'પૃષ્ઠો પસંદ કરો';

  @override
  String get applyToAll => 'બધા પર લાગુ કરો';

  @override
  String get tapToEnter => 'દાખલ કરવા ટેપ કરો';

  @override
  String get opacity => 'અપારદર્શકતા';

  @override
  String get fontSize => 'ફોન્ટનું કદ';

  @override
  String get selectedImagesLabel => 'પસંદ કરેલી છબીઓ:';

  @override
  String get brushTool => 'બ્રશ';

  @override
  String get lineTool => 'રેખા';

  @override
  String get arrowTool => 'તીર';

  @override
  String get rectangleTool => 'લંબચોરસ';

  @override
  String get roundedRectangleTool => 'ગોળ ખૂણાવાળો લંબચોરસ';

  @override
  String get circleTool => 'વર્તુળ';

  @override
  String get starTool => 'તારો';

  @override
  String get triangleTool => 'ત્રિકોણ';

  @override
  String get sizeLabel => 'કદ';

  @override
  String get pdfNameAlreadyExists =>
      'આ નામની PDF પહેલેથી છે. બીજું નામ પસંદ કરો.';

  @override
  String get longPressToSort => 'મેન્યુઅલી ગોઠવવા માટે લાંબું દબાવો';

  @override
  String get keepOnePage => 'PDF સાચવવા માટે ઓછામાં ઓછું એક પૃષ્ઠ રાખો.';

  @override
  String get addOneImage => 'PDF બનાવવા માટે ઓછામાં ઓછી એક છબી ઉમેરો.';

  @override
  String get chooseAlbum => 'આલ્બમ પસંદ કરો';

  @override
  String get editorTips => 'એડિટર માટેની ટિપ્સ';

  @override
  String get editorTipsDescription =>
      'ટૂલબારથી લખાણ, છબીઓ, મુક્તહસ્ત નોંધો અથવા સહી ઉમેરો. વસ્તુ પસંદ કરવા તેને ટેપ કરો, ખસેડવા ખેંચો અને કદ બદલવા ખૂણાના હેન્ડલનો ઉપયોગ કરો. પૂર્વવત્ અને ફરીથી ઉપરના બારમાં છે. PDF બનાવવા પુષ્ટિ કરો.';

  @override
  String pageOfTotal(int current, int total) {
    return 'પૃષ્ઠ $current / $total';
  }

  @override
  String get tapToEdit => 'સંપાદિત કરવા ટેપ કરો';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count છબીઓ બનાવાઈ',
      one: '1 છબી બનાવાઈ',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'લખાણ અને ફકરાઓ આ ઉપકરણ પર રૂપાંતરિત થયા. છબીઓ અને જટિલ લેઆઉટ અલગ હોઈ શકે છે.';

  @override
  String renameFileType(String fileType) {
    return '$fileTypeનું નામ બદલો';
  }

  @override
  String savedBytes(String size) {
    return '$size બચાવ્યા';
  }

  @override
  String get noSpaceSaved => 'જગ્યા બચી નથી';

  @override
  String reductionPercent(String percent) {
    return '$percent% ઘટાડો';
  }

  @override
  String get outputLargerThanOriginal => 'આઉટપુટ મૂળ કરતાં મોટું છે';

  @override
  String get outputUnchanged => 'આઉટપુટનું કદ બદલાયું નથી';

  @override
  String get originalPdfLabel => 'મૂળ PDF';

  @override
  String get originalSizeLabel => 'મૂળ કદ';

  @override
  String get compressedSizeLabel => 'સંકુચિત કદ';

  @override
  String get spaceSavedLabel => 'બચાવેલી જગ્યા';

  @override
  String get reductionLabel => 'ઘટાડો';

  @override
  String get convertedImagePreview => 'રૂપાંતરિત છબીનું પૂર્વાવલોકન';

  @override
  String get sourcePdfPreview => 'સ્રોત PDFનું પૂર્વાવલોકન';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileTypeનું નામ સફળતાપૂર્વક બદલાયું';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'આ નામની $fileType પહેલેથી છે';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'બનાવેલ $fileType મળ્યું નથી';
  }

  @override
  String get pdfHasNoPages => 'PDFમાં પૃષ્ઠો નથી';

  @override
  String get pdfPreviewRenderFailed => 'PDF પૂર્વાવલોકન બનાવી શકાયું નથી';

  @override
  String get pdfPreviewEncodeFailed => 'PDF પૂર્વાવલોકન એન્કોડ થઈ શક્યું નથી';

  @override
  String get invalidFileNameCharacters => 'ફાઇલના નામમાં અમાન્ય અક્ષરો છે';

  @override
  String get renameUnavailable => 'આ ઉપકરણ પર નામ બદલવું ઉપલબ્ધ નથી';

  @override
  String get pdfUnavailable => 'PDF ફાઇલ ઉપલબ્ધ નથી';

  @override
  String get downloadsUnavailable => 'ડાઉનલોડ્સ ખોલી શકાયા નથી';

  @override
  String get fileManagerUnavailable => 'આ ઉપકરણ પર ફાઇલ મેનેજર ઉપલબ્ધ નથી';

  @override
  String get openFileInAppFailed => 'આ એપમાં ફાઇલ ખોલી શકાઈ નથી';

  @override
  String get compressionLabel => 'સંકોચન';

  @override
  String get compressedSuccessfully => 'સફળતાપૂર્વક સંકુચિત થયું';

  @override
  String get imagesConvertedSuccessfully => 'છબીઓ સફળતાપૂર્વક રૂપાંતરિત થઈ';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileTypeનું નામ બદલી શકાયું નથી';
  }

  @override
  String get saveChanges => 'ફેરફારો સાચવો';

  @override
  String get addPages => 'પૃષ્ઠો ઉમેરો';

  @override
  String pageNumber(int number) {
    return 'પૃષ્ઠ $number';
  }

  @override
  String get couldNotAccessStorage => 'સ્ટોરેજ ઍક્સેસ કરી શકાયું નથી.';

  @override
  String get pdfNoLongerAvailable => 'આ PDF હવે ઉપલબ્ધ નથી.';

  @override
  String get unableToOpenThisPdf => 'આ PDF ખોલી શકાયું નથી.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'PDF બતાવવા માટે સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get noPdfFilesFound => 'કોઈ PDF ફાઇલ મળી નથી';

  @override
  String get noMatchingPdfsFound => 'કોઈ મેળ ખાતી PDF ફાઇલ મળી નથી';

  @override
  String get addedToBookmark => 'બુકમાર્કમાં ઉમેર્યું';

  @override
  String get removedFromBookmark => 'બુકમાર્કમાંથી દૂર કર્યું';

  @override
  String get removeBookmark => 'બુકમાર્ક દૂર કરો';

  @override
  String get pageByPageHorizontal => 'પૃષ્ઠ પ્રમાણે - આડું';

  @override
  String get pageByPageVertical => 'પૃષ્ઠ પ્રમાણે - ઊભું';

  @override
  String get continuousHorizontal => 'સતત - આડું';

  @override
  String get continuousVerticalDefault => 'સતત - ઊભું (ડિફૉલ્ટ)';

  @override
  String get unableToSharePdf => 'આ PDF શેર કરી શકાયું નથી.';

  @override
  String get unableToPrintPdf => 'આ PDF છાપી શકાયું નથી.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF સફળતાપૂર્વક સંકુચિત કરીને Downloadsમાં સાચવ્યું.';

  @override
  String get couldNotSaveCompressedPdf => 'સંકુચિત PDF સાચવી શકાયું નથી.';

  @override
  String get couldNotChooseUnusedFilename =>
      'ઉપયોગમાં ન હોય એવું ફાઇલ નામ પસંદ કરી શકાયું નથી.';

  @override
  String get couldNotSafelyCompressPdf =>
      'આ PDF સુરક્ષિત રીતે સંકુચિત કરી શકાયું નથી. મૂળ ફાઇલ બદલાઈ નથી.';

  @override
  String get wordFileAlreadyExists =>
      'આ નામની Word ફાઇલ પહેલેથી છે. બીજું નામ પસંદ કરો.';

  @override
  String get couldNotSaveWordFile =>
      'Word ફાઇલ સાચવી શકાઈ નથી. ફરી પ્રયાસ કરો.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'સાચવેલી DOCX ફાઇલની ચકાસણી થઈ શકી નથી.';

  @override
  String get notEnoughStorageForWord =>
      'Word દસ્તાવેજ બનાવવા માટે પૂરતી સ્ટોરેજ જગ્યા નથી.';

  @override
  String get pdfToWordConversionFailed => 'PDF થી Word રૂપાંતર નિષ્ફળ ગયું.';

  @override
  String get couldNotReadPdfForWord =>
      'આ PDF વાંચી શકાઈ નથી. કદાચ તે ક્ષતિગ્રસ્ત છે અથવા પાસવર્ડથી સુરક્ષિત છે.';

  @override
  String get convertingToWord => 'Wordમાં રૂપાંતર થઈ રહ્યું છે...';

  @override
  String get enterPageNumberToJump => 'જવા માટે પૃષ્ઠ નંબર દાખલ કરો';

  @override
  String pageNumberRange(int count) {
    return 'પૃષ્ઠ નંબર દાખલ કરો (1 થી $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'વાંચન લેઆઉટ અને દેખાવ';

  @override
  String get compressionNoReduction =>
      'ફાઇલના કદમાં નોંધપાત્ર ઘટાડો થયો નથી. કદાચ PDF પહેલેથી ઑપ્ટિમાઇઝ છે અથવા તેમાં અસર્થિત સુવિધાઓ છે. મૂળ ફાઇલ બદલાઈ નથી.';

  @override
  String get pptSlidesExportNotice =>
      'સ્લાઇડ્સ રેન્ડર કરેલી છબીઓ તરીકે નિકાસ થાય છે. PDFમાંનો ટેક્સ્ટ પસંદ કરી શકાતો નથી.';

  @override
  String get couldNotReadPresentation =>
      'પસંદ કરેલી પ્રેઝન્ટેશન વાંચી શકાતી નથી.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'પાસવર્ડથી સુરક્ષિત પ્રેઝન્ટેશન રૂપાંતરિત કરી શકાતી નથી.';

  @override
  String get couldNotConvertPresentation =>
      'આ પ્રેઝન્ટેશન રૂપાંતરિત થઈ શકી નથી. ફરી પ્રયાસ કરો.';

  @override
  String get convertingToPdf => 'PDFમાં રૂપાંતર થઈ રહ્યું છે...';

  @override
  String get enterSlideNumberToJump => 'જવા માટે સ્લાઇડ નંબર દાખલ કરો';

  @override
  String slideNumberRange(int count) {
    return 'સ્લાઇડ નંબર દાખલ કરો (1 થી $count):';
  }

  @override
  String get unableToReadTextFile => 'આ લખાણ ફાઇલ વાંચી શકાઈ નથી.';

  @override
  String get continuousVertical => 'સતત - ઊભું';

  @override
  String get unableToReadRtfFile => 'આ RTF ફાઇલ વાંચી શકાતી નથી.';

  @override
  String get wordViewerPdfExportNotice =>
      'આ વ્યૂઅર રેન્ડર કરેલા પૃષ્ઠો નિકાસ કરે છે. PDFમાંનો ટેક્સ્ટ પસંદ કરી શકાતો નથી.';

  @override
  String get couldNotReadWordDocument =>
      'પસંદ કરેલો Word દસ્તાવેજ વાંચી શકાતો નથી.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'પાસવર્ડથી સુરક્ષિત Word દસ્તાવેજો રૂપાંતરિત કરી શકાતા નથી.';

  @override
  String get couldNotConvertWordDocument =>
      'આ Word દસ્તાવેજ રૂપાંતરિત થઈ શક્યો નથી. ફરી પ્રયાસ કરો.';

  @override
  String galleryImageCount(int count) {
    return 'છબીઓ: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'પસંદ કરેલ: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'સહી $number';
  }

  @override
  String get createNewSignature => 'નવી સહી બનાવો';

  @override
  String get templateBlank => 'ખાલી';

  @override
  String get templateCornell => 'કોર્નેલ';

  @override
  String get templateNotes => 'નોંધો';

  @override
  String get paperLetter => 'લેટર';

  @override
  String get paperLegal => 'લીગલ';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height મિમી';
  }

  @override
  String get decreasePageCount => 'પાનાંની સંખ્યા ઘટાડો';

  @override
  String get increasePageCount => 'પાનાંની સંખ્યા વધારો';

  @override
  String imageOfTotal(int current, int total) {
    return 'ચિત્ર $current / $total';
  }

  @override
  String get filterOriginal => 'મૂળ';

  @override
  String get filterAuto => 'સ્વચાલિત';

  @override
  String get filterDocs => 'દસ્તાવેજો';

  @override
  String get filterColor => 'રંગ';

  @override
  String get filterImage => 'છબી';

  @override
  String get filterSuper => 'સુપર';

  @override
  String get filterEnhance => 'સુધારો';

  @override
  String get filterEnhance2 => 'સુધારો 2';

  @override
  String get filterBlackWhite => 'કાળું અને સફેદ';

  @override
  String get filterBlackWhite2 => 'કાળું અને સફેદ 2';

  @override
  String get filterGray => 'રાખોડી';

  @override
  String get filterInvert => 'ઉલટાવો';

  @override
  String get couldNotProcessImage => 'આ છબી પર પ્રક્રિયા કરી શકાઈ નથી.';

  @override
  String get couldNotLoadGalleryImages =>
      'છબીઓ લોડ થઈ શકી નથી. ફોટાની ઍક્સેસ તપાસો અને ફરી પ્રયાસ કરો.';

  @override
  String get closeAlbums => 'આલ્બમ બંધ કરો';

  @override
  String get allImages => 'બધી છબીઓ';

  @override
  String get deselectAll => 'બધાંની પસંદગી દૂર કરો';

  @override
  String get selectAll => 'બધું પસંદ કરો';

  @override
  String get noImagesInAlbum => 'આ આલ્બમમાં કોઈ છબી નથી';

  @override
  String get deselectImage => 'છબીની પસંદગી દૂર કરો';

  @override
  String get selectImage => 'છબી પસંદ કરો';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'પસંદ કરેલો પાનાંનો ક્રમ માન્ય નથી.';

  @override
  String get couldNotSafelyReorderPdf =>
      'આ PDFનાં પાનાં સુરક્ષિત રીતે ફરી ગોઠવી શકાયાં નથી. મૂળ ફાઇલ બદલાઈ નથી.';

  @override
  String get couldNotSavePdf => 'PDF સાચવી શકાયો નથી. ફરી પ્રયાસ કરો.';

  @override
  String brushSizeValue(String size) {
    return 'બ્રશ $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'ઇરેઝર $size';
  }

  @override
  String get eraserActive => 'ઇરેઝર સક્રિય છે';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF પર ટિપ્પણીઓ સફળતાપૂર્વક ઉમેરાઈ.';

  @override
  String get addAnnotationBeforeSaving => 'સાચવતા પહેલાં ટિપ્પણી ઉમેરો.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'ટિપ્પણી સંપાદક ખુલ્લું હતું ત્યારે PDFનાં પાનાં બદલાઈ ગયાં.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDFનું પાનું $page લોડ થઈ શક્યું નથી.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'પાનું $page પૂર્ણ કરી શકાયું નથી.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'ટિપ્પણીઓવાળી PDF સાચવી શકાઈ નથી. મૂળ ફાઇલ બદલાઈ નથી.';

  @override
  String get switchToNavigationMode => 'નેવિગેશન મોડ પર સ્વિચ કરો';

  @override
  String get switchToDrawingMode => 'દોરવાના મોડ પર સ્વિચ કરો';

  @override
  String get signatureLabel => 'સહી';

  @override
  String get checkSymbol => 'ચેક ચિહ્ન';

  @override
  String get crossSymbol => 'ક્રોસ';

  @override
  String get squareSymbol => 'ચોરસ';

  @override
  String get horizontalLine => 'આડી રેખા';

  @override
  String get chooseImage => 'છબી પસંદ કરો';

  @override
  String get noGalleryImages => 'ગેલેરીમાં કોઈ છબી મળી નથી.';

  @override
  String get tapToPlaceImage => 'છબી મૂકવા માટે કોઈ પણ જગ્યાએ ટૅપ કરો';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'છબીઓની ગેલેરી ખોલી શકાઈ નથી: $error';
  }

  @override
  String get couldNotAddImage => 'આ છબી ઉમેરી શકાઈ નથી.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'આ PDF સાચવી શકાઈ નથી. મૂળ ફાઇલ બદલાઈ નથી.';

  @override
  String get couldNotSaveFilledPdf => 'ભરેલી PDF સાચવી શકાઈ નથી.';

  @override
  String get selectedPdfUnavailable => 'પસંદ કરેલી PDF ઉપલબ્ધ નથી.';

  @override
  String get invalidAnnotatedPdf => 'PDFium માન્ય PDF બનાવી શક્યું નથી.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'નોંધોવાળી PDFની પૃષ્ઠસંખ્યા ચકાસણી નિષ્ફળ ગઈ.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'નોંધ ઉમેરવા માટે આ PDF ખોલી શકાઈ નથી. તે સુરક્ષિત અથવા ક્ષતિગ્રસ્ત હોઈ શકે છે.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium નોંધોવાળી નકલ સાચવી શક્યું નથી.';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF દર્શાવેલા ક્રમમાં જોડવામાં આવ્યા.';
  }

  @override
  String mergeCount(int count) {
    return 'જોડો ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'ઓછામાં ઓછી બે PDF ઉમેરો';

  @override
  String get unreadablePdf => 'ન વાંચી શકાય તેવી PDF';

  @override
  String get readingPdfPages => 'પૃષ્ઠો વંચાઈ રહ્યાં છે…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પૃષ્ઠો',
      one: '1 પૃષ્ઠ',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'આ નામની ફાઇલ પહેલેથી છે. ફરી પ્રયાસ કરો.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'જોડેલી PDF ડાઉનલોડ્સમાં સાચવી શકાઈ નથી.';

  @override
  String get couldNotReadPdfsForMerge =>
      'એક અથવા વધુ PDF વાંચી શકાઈ નથી. તે ક્ષતિગ્રસ્ત અથવા પાસવર્ડથી સુરક્ષિત હોઈ શકે છે.';

  @override
  String get selectValidPdfs => 'માન્ય PDF પસંદ કરો.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'જોડવા માટે ઓછામાં ઓછી બે PDF ફાઇલો પસંદ કરો.';

  @override
  String get pdfSelectedMoreThanOnce => 'એક PDF એકથી વધુ વાર પસંદ થઈ છે.';

  @override
  String get invalidMergedPdf => 'જોડાયેલો દસ્તાવેજ માન્ય PDF નથી.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” માં વાંચી શકાય તેવાં પૃષ્ઠો નથી.';
  }

  @override
  String get editText => 'લખાણ સંપાદિત કરો';

  @override
  String get scanningPdfForEditableText =>
      'સંપાદિત કરી શકાય તેવા લખાણ માટે PDF તપાસાઈ રહી છે…';

  @override
  String continueWithCount(int count) {
    return 'આગળ વધો ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'આ PDF ખોલી શકાઈ નથી. તે ક્ષતિગ્રસ્ત અથવા પાસવર્ડથી સુરક્ષિત હોઈ શકે છે.';

  @override
  String get outputFilenameAlreadyUsed =>
      'બીજું આઉટપુટ આ ફાઇલનામ પહેલેથી વાપરે છે.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF બનાવવામાં આવી અને ડાઉનલોડ્સમાં સાચવાઈ.',
      one: '1 PDF બનાવવામાં આવી અને ડાઉનલોડ્સમાં સાચવાઈ.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'આ નામની ફાઇલ પહેલેથી છે.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'વિભાજિત PDF ડાઉનલોડ્સમાં સાચવી શકાઈ નથી.';

  @override
  String get couldNotSplitPdf =>
      'PDFનું વિભાજન થઈ શક્યું નથી. તે ક્ષતિગ્રસ્ત અથવા સુરક્ષિત હોઈ શકે છે.';

  @override
  String get invalidSelectedPageNumber => 'પસંદ કરેલો એક પૃષ્ઠ નંબર અમાન્ય છે.';

  @override
  String get invalidExtractedPdf => 'કાઢેલો દસ્તાવેજ માન્ય PDF નથી.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed આઉટપુટ PDF ડાઉનલોડ્સમાં પહેલેથી સાચવાઈ છે.',
      one: '1 આઉટપુટ PDF ડાઉનલોડ્સમાં પહેલેથી સાચવાઈ છે.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'પૃષ્ઠો: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'કોઈ આઉટપુટ PDF પસંદ નથી';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'બનાવી રહ્યાં છીએ $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'વિભાજિત કરો ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'આ PDFનાં પૃષ્ઠો લોડ થઈ શક્યાં નથી.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'કાઢેલી PDF ડાઉનલોડ્સમાં સાચવી શકાઈ નથી.';

  @override
  String get couldNotExtractPdfPages =>
      'પસંદ કરેલાં PDF પૃષ્ઠો કાઢી શકાયાં નથી.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name માંથી $count પસંદ કરેલાં પૃષ્ઠો કાઢવામાં આવ્યાં.',
      one: '$name માંથી 1 પસંદ કરેલું પૃષ્ઠ કાઢવામાં આવ્યું.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'આ PDF ખોલી શકાઈ નથી. તે ક્ષતિગ્રસ્ત અથવા સુરક્ષિત હોઈ શકે છે.';

  @override
  String get decreaseSplitCount => 'PDFની સંખ્યા ઘટાડો';

  @override
  String get increaseSplitCount => 'PDFની સંખ્યા વધારો';

  @override
  String get wordDocumentLabel => 'Word દસ્તાવેજ';

  @override
  String get imagesLabel => 'છબીઓ';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'સાચવતા પહેલાં લખાણ સંપાદિત કરો અથવા કાઢી નાખો.';

  @override
  String get editedPdfPageCountInvalid =>
      'સંપાદિત PDFની પૃષ્ઠ સંખ્યાની ચકાસણી નિષ્ફળ ગઈ.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'લખાણ સંપાદિત કરવા આ PDF ખોલી શકાઈ નથી.';

  @override
  String get couldNotSaveEditedPdf => 'સંપાદિત PDF સાચવી શકાઈ નથી.';

  @override
  String get convertAction => 'રૂપાંતર કરો';

  @override
  String get converting => 'રૂપાંતર થઈ રહ્યું છે…';

  @override
  String convertSelectedCount(int count) {
    return 'રૂપાંતર કરો ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'પૃષ્ઠ $current / $totalનું રૂપાંતર થઈ રહ્યું છે';
  }

  @override
  String get couldNotConvertPdf =>
      'આ PDFનું રૂપાંતર થઈ શક્યું નથી. ફરી પ્રયાસ કરો.';

  @override
  String get couldNotSaveConvertedImages => 'રૂપાંતરિત છબીઓ સાચવી શકાઈ નથી.';

  @override
  String get imageAlreadyExistsDownloads =>
      'આ નામની છબી ડાઉનલોડ્સમાં પહેલેથી છે.';

  @override
  String get selectAtLeastOnePdfPage => 'ઓછામાં ઓછું એક PDF પૃષ્ઠ પસંદ કરો.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDFનું પૃષ્ઠ $page રેન્ડર થઈ શક્યું નથી.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDFના પૃષ્ઠ $pageને એન્કોડ કરી શકાયું નથી.';
  }

  @override
  String get presentationUnavailable => 'આ પ્રસ્તુતિ ઉપલબ્ધ નથી.';

  @override
  String get unableToOpenPresentation => 'આ પ્રસ્તુતિ ખોલી શકાઈ નથી.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'પ્રસ્તુતિઓ બતાવવા સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get noPowerPointFilesFound => 'કોઈ PowerPoint ફાઇલો મળી નથી';

  @override
  String get noMatchingPresentationsFound => 'કોઈ મેળ ખાતી પ્રસ્તુતિઓ મળી નથી';

  @override
  String get noCameraAvailable => 'કોઈ કેમેરો ઉપલબ્ધ નથી.';

  @override
  String get otherCameraUnavailable => 'બીજો કેમેરો ઉપલબ્ધ નથી.';

  @override
  String get couldNotSwitchCamera => 'કેમેરો બદલી શકાયો નથી. ફરી પ્રયાસ કરો.';

  @override
  String get flashUnavailable => 'ફ્લેશ ઉપલબ્ધ નથી.';

  @override
  String get couldNotCaptureImage => 'છબી કૅપ્ચર થઈ શકી નથી. ફરી પ્રયાસ કરો.';

  @override
  String get captureAtLeastOneImage => 'પહેલાં ઓછામાં ઓછી એક છબી કૅપ્ચર કરો.';

  @override
  String get couldNotContinueWithImages => 'આ છબીઓ સાથે આગળ વધી શકાયું નથી.';

  @override
  String get scannedPages => 'સ્કેન કરેલાં પૃષ્ઠો';

  @override
  String get closeCamera => 'કેમેરો બંધ કરો';

  @override
  String get turnFlashOff => 'ફ્લેશ બંધ કરો';

  @override
  String get turnFlashOn => 'ફ્લેશ ચાલુ કરો';

  @override
  String get hideGrid => 'ગ્રીડ છુપાવો';

  @override
  String get showGrid => 'ગ્રીડ બતાવો';

  @override
  String get switchCamera => 'કેમેરો બદલો';

  @override
  String get capturePage => 'પૃષ્ઠ કૅપ્ચર કરો';

  @override
  String get editSelectedText => 'પસંદ કરેલું લખાણ સંપાદિત કરો';

  @override
  String get deleteSelectedText => 'પસંદ કરેલું લખાણ કાઢી નાખો';

  @override
  String get couldNotExportTextOverlay => 'લખાણનું સ્તર નિકાસ કરી શકાયું નથી.';

  @override
  String get wordDocumentUnavailable => 'આ Word દસ્તાવેજ ઉપલબ્ધ નથી.';

  @override
  String get unableToOpenWordDocument => 'આ Word દસ્તાવેજ ખોલી શકાયો નથી.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Word દસ્તાવેજો બતાવવા માટે સ્ટોરેજ ઍક્સેસ જરૂરી છે';

  @override
  String get noWordDocumentsFound => 'કોઈ Word દસ્તાવેજ મળ્યા નથી';

  @override
  String get noMatchingWordDocumentsFound =>
      'કોઈ મેળ ખાતા Word દસ્તાવેજ મળ્યા નથી';

  @override
  String permissionRequiredBody(String appName) {
    return 'તમારા ઉપકરણ પર દસ્તાવેજો વાંચવા અને સંપાદિત કરવા માટે, કૃપા કરીને $appName ને તમારી બધી ફાઇલો ઍક્સેસ કરવાની મંજૂરી આપો.';
  }

  @override
  String get feedbackEmailSubject =>
      'પ્રતિસાદ અથવા સૂચનો - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'રિસાયકલ બિનમાં ખસેડવું છે?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'રિસાયકલ બિનમાં ખસેડેલી ફાઇલો $days દિવસ સુધી રાખવામાં આવશે.';
  }

  @override
  String get moveToRecycleBin => 'રિસાયકલ બિનમાં ખસેડો';

  @override
  String get deletePermanently => 'કાયમ માટે કાઢી નાખો';

  @override
  String get recycleBinEmptyTitle => 'રિસાયકલ બિન ખાલી છે';

  @override
  String get recycleBinEmptyDescription =>
      '30 દિવસની અંદર કાઢી નાખેલી ફાઇલો રિસાયકલ બિનમાંથી પુનઃસ્થાપિત કરી શકાય છે';

  @override
  String get movedToRecycleBin => 'રિસાયકલ બિનમાં ખસેડવામાં આવ્યું';

  @override
  String get fileDeletedPermanently => 'ફાઇલ કાયમ માટે કાઢી નાખવામાં આવી';

  @override
  String get couldNotMoveToRecycleBin =>
      'ફાઇલને રિસાયકલ બિનમાં ખસેડી શકાઈ નથી.';

  @override
  String get couldNotDeleteFile => 'ફાઇલ કાઢી શકાઈ નથી.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'આ ફાઇલ કાયમ માટે કાઢી નાખવામાં આવશે અને પુનઃપ્રાપ્ત કરી શકાશે નહીં.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days દિવસ બાકી',
      one: '1 દિવસ બાકી',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return '$date ના રોજ કાઢી નાખ્યું';
  }

  @override
  String get deleteConfirmTitle => 'શું તમે ખરેખર કાઢી નાખવા માંગો છો?';

  @override
  String get deleteConfirmMessage =>
      'એકવાર કાઢી નાખ્યા પછી, ફાઇલ(ઓ) પુનઃસ્થાપિત કરી શકાતી નથી.';

  @override
  String get restore => 'પુનઃસ્થાપિત કરો';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફાઇલો પુનઃસ્થાપિત થઈ',
      one: '1 ફાઇલ પુનઃસ્થાપિત થઈ',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફાઇલો કાયમ માટે કાઢી નાખવામાં આવી',
      one: '1 ફાઇલ કાયમ માટે કાઢી નાખવામાં આવી',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'ફાઇલ પુનઃસ્થાપિત કરી શકાઈ નથી.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'રિસાયકલ બિનમાં રહેલી ફાઇલો $days દિવસ પછી કાયમ માટે કાઢી નાખવામાં આવશે.';
  }
}
