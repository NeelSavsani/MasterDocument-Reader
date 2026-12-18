// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ОК';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String get cancel => 'Скасувати';

  @override
  String get apply => 'Застосувати';

  @override
  String get save => 'Зберегти';

  @override
  String get done => 'Готово';

  @override
  String get create => 'Створити';

  @override
  String get next => 'Далі';

  @override
  String get start => 'Почати';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрити';

  @override
  String get clear => 'Очистити';

  @override
  String get retry => 'Повторити';

  @override
  String get tryAgain => 'Спробувати знову';

  @override
  String get open => 'Відкрити';

  @override
  String get share => 'Поділитися';

  @override
  String get details => 'Деталі';

  @override
  String get search => 'Пошук';

  @override
  String get undo => 'Скасувати дію';

  @override
  String get redo => 'Повторити дію';

  @override
  String get delete => 'Видалити';

  @override
  String get duplicate => 'Дублювати';

  @override
  String get edit => 'Редагувати';

  @override
  String get copy => 'Копіювати';

  @override
  String get rotate => 'Повернути';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get discard => 'Відхилити';

  @override
  String get keepEditing => 'Продовжити редагування';

  @override
  String get gotIt => 'Зрозуміло';

  @override
  String get allow => 'Дозволити';

  @override
  String get openSettings => 'Відкрити налаштування';

  @override
  String get moreOptions => 'Більше опцій';

  @override
  String get exitPrompt => 'Ви впевнені, що хочете вийти?';

  @override
  String get permissionRequiredTitle => 'Потрібен дозвіл';

  @override
  String get permissionRequiredBodyBefore =>
      'Щоб читати та редагувати документи на пристрої, дозвольте ';

  @override
  String get permissionRequiredBodyAfter => ' доступ до всіх файлів';

  @override
  String get couldNotOpenPermissionSettings =>
      'Не вдалося відкрити налаштування дозволів Android';

  @override
  String get languageTitle => 'Мова';

  @override
  String get searchLanguages => 'Пошук мов';

  @override
  String get confirmLanguage => 'Підтвердити мову';

  @override
  String get applyLanguage => 'Застосувати';

  @override
  String get systemDefault => 'За замовчуванням';

  @override
  String get systemDefaultSubtitle => 'Мова системи';

  @override
  String get currentlyApplied => 'Поточна';

  @override
  String get noMatchingLanguages => 'Відповідних мов не знайдено';

  @override
  String get translationComplete => 'Повний переклад';

  @override
  String get translationPartial => 'Частковий переклад (резерв: англійська)';

  @override
  String get translationAwaiting => 'Англійська (очікує на переклад)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Повний переклад для $language ще недоступний. Інтерфейс використовуватиме англійську, доки не додадуться переклади.';
  }

  @override
  String get allFiles => 'Усі файли';

  @override
  String get directories => 'Папки';

  @override
  String get settings => 'Налаштування';

  @override
  String get toolsSection => 'Інструменти';

  @override
  String filesCount(String count) {
    return '$count файлів';
  }

  @override
  String get accessNeeded => 'Потрібен доступ';

  @override
  String get waitingForStorageAccess => 'Очікування доступу до пам\'яті…';

  @override
  String get allowStorageAccessToCount =>
      'Надайте доступ до сховища для підрахунку файлів';

  @override
  String get cameraPermissionRequired => 'Потрібен доступ до камери';

  @override
  String get cameraPermissionMessage =>
      'Дозвольте доступ до камери в налаштуваннях, щоб сканувати документи.';

  @override
  String get cameraAccessNeeded =>
      'Для сканування документів потрібен доступ до камери.';

  @override
  String get couldNotOpenCamera =>
      'Не вдалося відкрити камеру. Спробуйте знову.';

  @override
  String get categoryAll => 'Усі';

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
  String get categoryBookmark => 'Закладки';

  @override
  String get categoryRecent => 'Останні';

  @override
  String get toolImageToPdf => 'Фото у PDF';

  @override
  String get toolScanToPdf => 'Скан у PDF';

  @override
  String get toolCreatePdf => 'Створити PDF';

  @override
  String get toolPdfToWord => 'PDF у Word';

  @override
  String get toolWordToPdf => 'Word у PDF';

  @override
  String get toolPdfToImage => 'PDF у фото';

  @override
  String get toolPptToPdf => 'PPT у PDF';

  @override
  String get toolEditText => 'Редагувати текст';

  @override
  String get toolAnnotatePdf => 'Анотувати PDF';

  @override
  String get toolAddText => 'Додати текст';

  @override
  String get toolFillSignPdf => 'Заповнити й підписати';

  @override
  String get toolMergePdf => 'Об\'єднати PDF';

  @override
  String get toolSplitPdf => 'Розділити PDF';

  @override
  String get toolManagePages => 'Керувати сторінками';

  @override
  String get toolCompressPdf => 'Стиснути PDF';

  @override
  String get sortFiles => 'Сортувати файли';

  @override
  String get sortBy => 'Сортувати за';

  @override
  String get sortOrder => 'Порядок';

  @override
  String get sortName => 'Назва';

  @override
  String get sortDate => 'Дата';

  @override
  String get sortFileSize => 'Розмір файлу';

  @override
  String get sortFileType => 'Тип файлу';

  @override
  String get sortAscending => 'За зростанням';

  @override
  String get sortDescending => 'За спаданням';

  @override
  String get storageAccessNeededToShowFiles =>
      'Для показу файлів потрібен доступ до пам\'яті';

  @override
  String get waitingForAccess => 'Очікування доступу…';

  @override
  String get allowStorageAccess => 'Дозволити доступ до пам\'яті';

  @override
  String get noRecentFiles => 'Немає останніх файлів';

  @override
  String get noBookmarkedFiles => 'Немає закладок';

  @override
  String noCategoryFilesFound(String category) {
    return 'Файли $category не знайдено';
  }

  @override
  String get searchForFiles => 'Пошук файлів...';

  @override
  String get clearSearch => 'Очистити пошук';

  @override
  String get storageAccessNeededToSearch =>
      'Для пошуку файлів потрібен доступ до пам\'яті';

  @override
  String get noFilesFound => 'Файли не знайдено';

  @override
  String get noMatchingFiles => 'Немає відповідних файлів';

  @override
  String get searchFolders => 'Пошук папок';

  @override
  String get internalStorage => 'Внутрішня пам\'ять';

  @override
  String get storageAccessNeededDirectories =>
      'Для показу папок потрібен доступ до пам\'яті';

  @override
  String get noMatchingFoldersOrFiles =>
      'Відповідні папки або файли не знайдено';

  @override
  String get emptyDirectory => 'Тут немає папок чи документів';

  @override
  String get generalSection => 'Загальні';

  @override
  String get othersSection => 'Інше';

  @override
  String get appTheme => 'Тема застосунку';

  @override
  String get appLanguage => 'Мова застосунку';

  @override
  String get rateUs => 'Оцінити нас';

  @override
  String get feedbackOrSuggestions => 'Відгуки та пропозиції';

  @override
  String get moreApps => 'Інші застосунки';

  @override
  String get privacyAndPolicy => 'Політика конфіденційності';

  @override
  String get shareApp => 'Поділитися застосунком';

  @override
  String get searchSettings => 'Пошук налаштувань...';

  @override
  String get closeSearch => 'Закрити пошук';

  @override
  String get noMatchingSettings => 'Відповідні налаштування не знайдено';

  @override
  String get themeSystemDefault => 'Системна';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get applyTheme => 'Застосувати тему';

  @override
  String get unableOpenFileAccessSettings =>
      'Не вдалося відкрити налаштування доступу до файлів Android.';

  @override
  String get noEmailAppAvailable => 'На пристрої немає поштового клієнта.';

  @override
  String get unableOpenEmailApp => 'Не вдалося відкрити поштовий застосунок.';

  @override
  String get selectAFile => 'Виберіть файл';

  @override
  String get searchPdfs => 'Пошук PDF';

  @override
  String get searchWordDocuments => 'Пошук документів Word';

  @override
  String get searchPowerPointFiles => 'Пошук файлів PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Не вдалося отримати доступ до файлів пристрою.';

  @override
  String get couldNotScanEditableText =>
      'Не вдалося просканувати цей PDF на наявність тексту.';

  @override
  String get noEditingTextFound =>
      'Текст для редагування не знайдено. Виберіть інший файл';

  @override
  String get couldNotOpenManagePages =>
      'Не вдалося відкрити PDF для керування сторінками.';

  @override
  String get couldNotOpenAnnotate => 'Не вдалося відкрити PDF для анотування.';

  @override
  String get couldNotOpenFillSign =>
      'Не вдалося відкрити PDF для заповнення та підпису.';

  @override
  String get couldNotOpenAddText => 'Не вдалося відкрити PDF для редагування.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Сторінки PDF оновлено та збережено в Завантаження.';

  @override
  String get fileName => 'Назва файлу';

  @override
  String get enterFileName => 'Введіть назву файлу';

  @override
  String get validPdfFilename => 'Введіть дійсну назву PDF-файлу.';

  @override
  String get clearFilename => 'Очистити назву';

  @override
  String get pageSize => 'Розмір сторінки';

  @override
  String get pageColor => 'Колір сторінки';

  @override
  String get orientation => 'Орієнтація';

  @override
  String get pageCount => 'Кількість сторінок';

  @override
  String get portrait => 'Книжкова';

  @override
  String get landscape => 'Альбомна';

  @override
  String get addPage => 'Додати сторінку';

  @override
  String get addText => 'Додати текст';

  @override
  String get addImage => 'Додати фото';

  @override
  String get annotate => 'Анотація';

  @override
  String get fillAndSign => 'Заповнити й підписати';

  @override
  String get closeEditor => 'Закрити редактор';

  @override
  String get help => 'Довідка';

  @override
  String get createPdf => 'Створити PDF';

  @override
  String get addSelectedImages => 'Додати вибрані фото';

  @override
  String get useSignature => 'Використати підпис';

  @override
  String get tapToAddSymbol => 'Натисніть будь-де, щоб додати символ';

  @override
  String get textCopied => 'Текст скопійовано в буфер обміну';

  @override
  String get pdfEditedSuccessfully => 'PDF успішно відредаговано';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF успішно заповнено й підписано';

  @override
  String get enterText => 'Введіть текст';

  @override
  String get autoFit => 'Авторозмір';

  @override
  String get bold => 'Жирний';

  @override
  String get italic => 'Курсив';

  @override
  String get underline => 'Підкреслений';

  @override
  String get strikethrough => 'Закреслений';

  @override
  String get chooseColor => 'Вибрати колір';

  @override
  String get useColor => 'Використати колір';

  @override
  String get customColor => 'Власний колір';

  @override
  String get eraser => 'Гумка';

  @override
  String get clearAnnotationsOnPage => 'Очистити анотації на цій сторінці';

  @override
  String get smallSize => 'Малий розмір';

  @override
  String get mediumSize => 'Середній розмір';

  @override
  String get largeSize => 'Великий розмір';

  @override
  String get lowQuality => 'Низька якість';

  @override
  String get goodQuality => 'Добра якість';

  @override
  String get bestQuality => 'Найкраща якість';

  @override
  String get customRange => 'Власний діапазон';

  @override
  String get customRangeSubtitle => 'Розділити за власним діапазоном';

  @override
  String get fixedRange => 'Фіксований крок';

  @override
  String get fixedRangeSubtitle => 'Розділити за фіксованим інтервалом';

  @override
  String get addPdfs => 'Додати PDF';

  @override
  String removeItem(String name) {
    return 'Видалити $name';
  }

  @override
  String get removeOutput => 'Видалити результат';

  @override
  String get editFilename => 'Змінити назву файлу';

  @override
  String renameType(String fileType) {
    return 'Перейменувати $fileType';
  }

  @override
  String get backToDashboard => 'До головного меню';

  @override
  String get viewLocally => 'Відкрити локально';

  @override
  String get compress => 'Стиснути';

  @override
  String get compressingPdf => 'Стиснення PDF...';

  @override
  String get convertToWord => 'У Word';

  @override
  String get convertToPdf => 'У PDF';

  @override
  String get viewOptions => 'Параметри перегляду';

  @override
  String get goToPage => 'Перейти до сторінки';

  @override
  String get printAction => 'Друк';

  @override
  String get presentInFullscreen => 'На весь екран';

  @override
  String get exitPresentation => 'Вийти з показу';

  @override
  String get searchInDocument => 'Пошук у документі';

  @override
  String get searchInPdf => 'Пошук у PDF';

  @override
  String get searchInPresentation => 'Пошук у презентації';

  @override
  String get storagePath => 'Шлях збереження';

  @override
  String get lastModified => 'Змінено';

  @override
  String get lastViewed => 'Переглянуто';

  @override
  String get unableToOpenFile => 'Не вдалося відкрити файл.';

  @override
  String get unableToShareFile => 'Не вдалося поділитися файлом.';

  @override
  String get unableToUpdateBookmark => 'Не вдалося оновити закладку.';

  @override
  String get sharingNotAvailable =>
      'Спільний доступ недоступний на цьому пристрої.';

  @override
  String get printingNotAvailablePdf => 'Друк PDF доступний на Android.';

  @override
  String get sharingNotAvailablePdf => 'Надсилання PDF доступне на Android.';

  @override
  String get printingNotAvailableExcel => 'Друк файлів Excel ще недоступний.';

  @override
  String get printingNotAvailablePpt =>
      'Друк файлів PowerPoint ще недоступний.';

  @override
  String get printingNotAvailableTxt => 'Друк текстових файлів ще недоступний.';

  @override
  String get printingNotAvailableWord => 'Друк документів Word ще недоступний.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Не вдалося зберегти перетворений PDF.';

  @override
  String get crop => 'Обітнути';

  @override
  String get doodle => 'Малюнок';

  @override
  String get textTool => 'Текст';

  @override
  String get leftLabel => 'Ліворуч';

  @override
  String get rightLabel => 'Праворуч';

  @override
  String get removePage => 'Видалити сторінку';

  @override
  String addPagesCount(int count) {
    return 'Додати $count стор.';
  }

  @override
  String get couldNotLoadImage => 'Не вдалося завантажити зображення.';

  @override
  String get couldNotCropImages => 'Не вдалося обітнути вибрані зображення.';

  @override
  String get couldNotExportDoodle => 'Не вдалося експортувати малюнок.';

  @override
  String get couldNotFinishProcessingImages =>
      'Не вдалося завершити обробку зображень.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Не вдалося відкрити редактор малювання.';

  @override
  String get couldNotOpenTextEditor =>
      'Не вдалося відкрити текстовий редактор.';
}
