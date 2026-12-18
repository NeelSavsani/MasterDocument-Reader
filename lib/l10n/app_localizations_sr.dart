// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'У реду';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Не';

  @override
  String get cancel => 'Откажи';

  @override
  String get apply => 'Примени';

  @override
  String get save => 'Сачувај';

  @override
  String get done => 'Готово';

  @override
  String get create => 'Направи';

  @override
  String get next => 'Даље';

  @override
  String get start => 'Почни';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Затвори';

  @override
  String get clear => 'Обриши';

  @override
  String get retry => 'Покушај поново';

  @override
  String get tryAgain => 'Покушај поново';

  @override
  String get open => 'Отвори';

  @override
  String get share => 'Дели';

  @override
  String get details => 'Детаљи';

  @override
  String get search => 'Претрага';

  @override
  String get undo => 'Опозови';

  @override
  String get redo => 'Понови';

  @override
  String get delete => 'Избриши';

  @override
  String get duplicate => 'Дуплирај';

  @override
  String get edit => 'Уреди';

  @override
  String get copy => 'Копирај';

  @override
  String get rotate => 'Ротирај';

  @override
  String get confirm => 'Потврди';

  @override
  String get discard => 'Одбаци';

  @override
  String get keepEditing => 'Настави уређивање';

  @override
  String get gotIt => 'Разумем';

  @override
  String get allow => 'Дозволи';

  @override
  String get openSettings => 'Отвори подешавања';

  @override
  String get moreOptions => 'Више опција';

  @override
  String get exitPrompt => 'Да ли сте сигурни да желите да изађете?';

  @override
  String get permissionRequiredTitle => 'Потребна дозвола';

  @override
  String get permissionRequiredBodyBefore =>
      'Да бисте читали и уређивали документе на уређају, дозволите апликацији ';

  @override
  String get permissionRequiredBodyAfter => ' приступ свим фајловима';

  @override
  String get couldNotOpenPermissionSettings =>
      'Није могуће отворити Android подешавања дозвола';

  @override
  String get languageTitle => 'Језик';

  @override
  String get searchLanguages => 'Претражи језике';

  @override
  String get confirmLanguage => 'Потврди језик';

  @override
  String get applyLanguage => 'Примени';

  @override
  String get systemDefault => 'Подразумевано';

  @override
  String get systemDefaultSubtitle => 'Користи језик система';

  @override
  String get currentlyApplied => 'Тренутни';

  @override
  String get noMatchingLanguages => 'Нема одговарајућих језика';

  @override
  String get translationComplete => 'Потпуни превод';

  @override
  String get translationPartial => 'Делимични превод (енглески резервни)';

  @override
  String get translationAwaiting => 'Енглески резервни (превод на чекању)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Потпуни превод за $language још није доступан. Апликација ће користити енглески док се преводи не додају.';
  }

  @override
  String get allFiles => 'Сви фајлови';

  @override
  String get directories => 'Фасцикле';

  @override
  String get settings => 'Подешавања';

  @override
  String get toolsSection => 'Алати';

  @override
  String filesCount(String count) {
    return '$count фајлова';
  }

  @override
  String get accessNeeded => 'Потребан приступ';

  @override
  String get waitingForStorageAccess => 'Чекање на приступ складишту…';

  @override
  String get allowStorageAccessToCount =>
      'Дозволите приступ складишту да бисте пребројали фајлове';

  @override
  String get cameraPermissionRequired => 'Потребна дозвола за камеру';

  @override
  String get cameraPermissionMessage =>
      'Дозволите приступ камери у Подешавањима за скенирање докумената.';

  @override
  String get cameraAccessNeeded =>
      'Приступ камери је потребан за скенирање докумената.';

  @override
  String get couldNotOpenCamera =>
      'Није могуће отворити камеру. Покушајте поново.';

  @override
  String get categoryAll => 'Све';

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
  String get categoryBookmark => 'Обележивачи';

  @override
  String get categoryRecent => 'Недавно';

  @override
  String get toolImageToPdf => 'Слика у PDF';

  @override
  String get toolScanToPdf => 'Скенирај у PDF';

  @override
  String get toolCreatePdf => 'Направи PDF';

  @override
  String get toolPdfToWord => 'PDF у Word';

  @override
  String get toolWordToPdf => 'Word у PDF';

  @override
  String get toolPdfToImage => 'PDF у слику';

  @override
  String get toolPptToPdf => 'PPT у PDF';

  @override
  String get toolEditText => 'Уреди текст';

  @override
  String get toolAnnotatePdf => 'Белешке у PDF';

  @override
  String get toolAddText => 'Додај текст';

  @override
  String get toolFillSignPdf => 'Попуни и потпиши';

  @override
  String get toolMergePdf => 'Споји PDF';

  @override
  String get toolSplitPdf => 'Подели PDF';

  @override
  String get toolManagePages => 'Управљај странама';

  @override
  String get toolCompressPdf => 'Компресуј PDF';

  @override
  String get sortFiles => 'Сортирај фајлове';

  @override
  String get sortBy => 'Сортирај по';

  @override
  String get sortOrder => 'Редослед';

  @override
  String get sortName => 'Назив';

  @override
  String get sortDate => 'Датум';

  @override
  String get sortFileSize => 'Величина';

  @override
  String get sortFileType => 'Тип фајла';

  @override
  String get sortAscending => 'Растуће';

  @override
  String get sortDescending => 'Опадајуће';

  @override
  String get storageAccessNeededToShowFiles =>
      'Приступ складишту је потребан за приказ фајлова';

  @override
  String get waitingForAccess => 'Чекање на приступ…';

  @override
  String get allowStorageAccess => 'Дозволи приступ складишту';

  @override
  String get noRecentFiles => 'Нема недавних фајлова';

  @override
  String get noBookmarkedFiles => 'Нема обележених фајлова';

  @override
  String noCategoryFilesFound(String category) {
    return 'Нису пронађени $category фајлови';
  }

  @override
  String get searchForFiles => 'Претражи фајлове...';

  @override
  String get clearSearch => 'Обриши претрагу';

  @override
  String get storageAccessNeededToSearch =>
      'Приступ складишту је потребан за претрагу фајлова';

  @override
  String get noFilesFound => 'Нису пронађени фајлови';

  @override
  String get noMatchingFiles => 'Нема одговарајућих фајлова';

  @override
  String get searchFolders => 'Претражи фасцикле';

  @override
  String get internalStorage => 'Интерна меморија';

  @override
  String get storageAccessNeededDirectories =>
      'Приступ складишту је потребан за приказ фасцикли';

  @override
  String get noMatchingFoldersOrFiles =>
      'Нема одговарајућих фасцикли или фајлова';

  @override
  String get emptyDirectory => 'Овде нема фасцикли ни докумената';

  @override
  String get generalSection => 'Опште';

  @override
  String get othersSection => 'Остало';

  @override
  String get appTheme => 'Тема апликације';

  @override
  String get appLanguage => 'Језик апликације';

  @override
  String get rateUs => 'Оцените нас';

  @override
  String get feedbackOrSuggestions => 'Повратне информације или предлози';

  @override
  String get moreApps => 'Још апликација';

  @override
  String get privacyAndPolicy => 'Приватност и политика';

  @override
  String get shareApp => 'Дели апликацију';

  @override
  String get searchSettings => 'Претражи подешавања...';

  @override
  String get closeSearch => 'Затвори претрагу';

  @override
  String get noMatchingSettings => 'Нема одговарајућих подешавања';

  @override
  String get themeSystemDefault => 'Системска';

  @override
  String get themeLight => 'Светла';

  @override
  String get themeDark => 'Тамна';

  @override
  String get applyTheme => 'Примени тему';

  @override
  String get unableOpenFileAccessSettings =>
      'Није могуће отворити Android подешавања приступа фајловима.';

  @override
  String get noEmailAppAvailable =>
      'На уређају нема доступне апликације за е-пошту.';

  @override
  String get unableOpenEmailApp =>
      'Није могуће отворити апликацију за е-пошту.';

  @override
  String get selectAFile => 'Изаберите фајл';

  @override
  String get searchPdfs => 'Претражи PDF';

  @override
  String get searchWordDocuments => 'Претражи Word документе';

  @override
  String get searchPowerPointFiles => 'Претражи PowerPoint фајлове';

  @override
  String get couldNotAccessDeviceFiles =>
      'Није могуће приступити фајловима уређаја.';

  @override
  String get couldNotScanEditableText =>
      'Није могуће скенирати овај PDF за текст који се може уређивати.';

  @override
  String get noEditingTextFound =>
      'Није пронађен текст за уређивање. Изаберите други фајл';

  @override
  String get couldNotOpenManagePages =>
      'Није могуће отворити овај PDF за управљање странама.';

  @override
  String get couldNotOpenAnnotate =>
      'Није могуће отворити овај PDF за белешке.';

  @override
  String get couldNotOpenFillSign =>
      'Није могуће отворити овај PDF за попуњавање и потпис.';

  @override
  String get couldNotOpenAddText =>
      'Није могуће отворити овај PDF за уређивање.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF стране су ажуриране и сачуване у Преузимањима.';

  @override
  String get fileName => 'Назив фајла';

  @override
  String get enterFileName => 'Унесите назив фајла';

  @override
  String get validPdfFilename => 'Унесите исправан назив PDF фајла.';

  @override
  String get clearFilename => 'Обриши назив';

  @override
  String get pageSize => 'Величина стране';

  @override
  String get pageColor => 'Боја стране';

  @override
  String get orientation => 'Оријентација';

  @override
  String get pageCount => 'Број страна';

  @override
  String get portrait => 'Усправно';

  @override
  String get landscape => 'Положено';

  @override
  String get addPage => 'Додај страну';

  @override
  String get addText => 'Додај текст';

  @override
  String get addImage => 'Додај слику';

  @override
  String get annotate => 'Белешке';

  @override
  String get fillAndSign => 'Попуни и потпиши';

  @override
  String get closeEditor => 'Затвори уређивач';

  @override
  String get help => 'Помоћ';

  @override
  String get createPdf => 'Направи PDF';

  @override
  String get addSelectedImages => 'Додај изабране слике';

  @override
  String get useSignature => 'Користи потпис';

  @override
  String get tapToAddSymbol => 'Додирните било где да додате симбол';

  @override
  String get textCopied => 'Текст је копиран у привремену меморију';

  @override
  String get pdfEditedSuccessfully => 'PDF је успешно уређен';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF је успешно попуњен и потписан';

  @override
  String get enterText => 'Унесите текст';

  @override
  String get autoFit => 'Аутоматско прилагођавање';

  @override
  String get bold => 'Подебљано';

  @override
  String get italic => 'Курзив';

  @override
  String get underline => 'Подвучено';

  @override
  String get strikethrough => 'Прецртано';

  @override
  String get chooseColor => 'Изабери боју';

  @override
  String get useColor => 'Користи боју';

  @override
  String get customColor => 'Прилагођена боја';

  @override
  String get eraser => 'Гумица';

  @override
  String get clearAnnotationsOnPage => 'Обриши све белешке на овој страни';

  @override
  String get smallSize => 'Мала величина';

  @override
  String get mediumSize => 'Средња величина';

  @override
  String get largeSize => 'Велика величина';

  @override
  String get lowQuality => 'Низак квалитет';

  @override
  String get goodQuality => 'Добар квалитет';

  @override
  String get bestQuality => 'Најбољи квалитет';

  @override
  String get customRange => 'Прилагођени опсег';

  @override
  String get customRangeSubtitle => 'Подели по прилагођеном опсегу';

  @override
  String get fixedRange => 'Фиксни опсег';

  @override
  String get fixedRangeSubtitle => 'Подели по фиксном интервалу страна';

  @override
  String get addPdfs => 'Додај PDF-ове';

  @override
  String removeItem(String name) {
    return 'Уклони $name';
  }

  @override
  String get removeOutput => 'Уклони излаз';

  @override
  String get editFilename => 'Уреди назив фајла';

  @override
  String renameType(String fileType) {
    return 'Преименуј $fileType';
  }

  @override
  String get backToDashboard => 'Назад на почетну';

  @override
  String get viewLocally => 'Погледај локално';

  @override
  String get compress => 'Компресуј';

  @override
  String get compressingPdf => 'Компресовање PDF-а...';

  @override
  String get convertToWord => 'Конвертуј у Word';

  @override
  String get convertToPdf => 'Конвертуј у PDF';

  @override
  String get viewOptions => 'Опције приказа';

  @override
  String get goToPage => 'Иди на страну';

  @override
  String get printAction => 'Штампај';

  @override
  String get presentInFullscreen => 'Прикажи преко целог екрана';

  @override
  String get exitPresentation => 'Изађи из презентације';

  @override
  String get searchInDocument => 'Претражи у документу';

  @override
  String get searchInPdf => 'Претражи у PDF-у';

  @override
  String get searchInPresentation => 'Претражи у презентацији';

  @override
  String get storagePath => 'Путања складишта';

  @override
  String get lastModified => 'Последња измена';

  @override
  String get lastViewed => 'Последњи приказ';

  @override
  String get unableToOpenFile => 'Није могуће отворити овај фајл.';

  @override
  String get unableToShareFile => 'Није могуће делити овај фајл.';

  @override
  String get unableToUpdateBookmark => 'Није могуће ажурирати обележивач.';

  @override
  String get sharingNotAvailable => 'Дељење није доступно на овом уређају.';

  @override
  String get printingNotAvailablePdf =>
      'Штампање PDF-а је доступно на Android-у.';

  @override
  String get sharingNotAvailablePdf => 'Дељење PDF-а је доступно на Android-у.';

  @override
  String get printingNotAvailableExcel =>
      'Штампање Excel фајлова још није доступно.';

  @override
  String get printingNotAvailablePpt =>
      'Штампање PowerPoint фајлова још није доступно.';

  @override
  String get printingNotAvailableTxt =>
      'Штампање текстуалних фајлова још није доступно.';

  @override
  String get printingNotAvailableWord =>
      'Штампање Word докумената још није доступно.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Није могуће сачувати конвертовани PDF.';

  @override
  String get crop => 'Исеци';

  @override
  String get doodle => 'Цртање';

  @override
  String get textTool => 'Текст';

  @override
  String get leftLabel => 'Лево';

  @override
  String get rightLabel => 'Десно';

  @override
  String get removePage => 'Уклони страну';

  @override
  String addPagesCount(int count) {
    return 'Додај $count стр.';
  }

  @override
  String get couldNotLoadImage => 'Није могуће учитати ову слику.';

  @override
  String get couldNotCropImages => 'Није могуће исећи изабране слике.';

  @override
  String get couldNotExportDoodle => 'Није могуће извести цртеж.';

  @override
  String get couldNotFinishProcessingImages =>
      'Није могуће завршити обраду слика.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Није могуће отворити уређивач цртања.';

  @override
  String get couldNotOpenTextEditor => 'Није могуће отворити уређивач текста.';
}
