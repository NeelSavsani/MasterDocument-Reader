// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ОК';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get cancel => 'Отмена';

  @override
  String get apply => 'Применить';

  @override
  String get save => 'Сохранить';

  @override
  String get done => 'Готово';

  @override
  String get create => 'Создать';

  @override
  String get next => 'Далее';

  @override
  String get start => 'Начать';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрыть';

  @override
  String get clear => 'Очистить';

  @override
  String get retry => 'Повторить';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get open => 'Открыть';

  @override
  String get share => 'Поделиться';

  @override
  String get details => 'Сведения';

  @override
  String get search => 'Поиск';

  @override
  String get undo => 'Отменить';

  @override
  String get redo => 'Повторить';

  @override
  String get delete => 'Удалить';

  @override
  String get duplicate => 'Дублировать';

  @override
  String get edit => 'Изменить';

  @override
  String get copy => 'Копировать';

  @override
  String get rotate => 'Повернуть';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get discard => 'Отменить изменения';

  @override
  String get keepEditing => 'Продолжить';

  @override
  String get gotIt => 'Понятно';

  @override
  String get allow => 'Разрешить';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get moreOptions => 'Ещё';

  @override
  String get exitPrompt => 'Вы уверены, что хотите выйти?';

  @override
  String get permissionRequiredTitle => 'Требуется разрешение';

  @override
  String get permissionRequiredBodyBefore =>
      'Чтобы читать и редактировать документы на устройстве, разрешите ';

  @override
  String get permissionRequiredBodyAfter => ' доступ ко всем файлам';

  @override
  String get couldNotOpenPermissionSettings =>
      'Не удалось открыть настройки разрешений Android';

  @override
  String get languageTitle => 'Язык';

  @override
  String get searchLanguages => 'Поиск языков';

  @override
  String get confirmLanguage => 'Подтвердить язык';

  @override
  String get applyLanguage => 'Применить';

  @override
  String get systemDefault => 'По умолчанию';

  @override
  String get systemDefaultSubtitle => 'Язык системы';

  @override
  String get currentlyApplied => 'Текущий';

  @override
  String get noMatchingLanguages => 'Языки не найдены';

  @override
  String get translationComplete => 'Полный перевод';

  @override
  String get translationPartial => 'Частичный перевод (резерв: английский)';

  @override
  String get translationAwaiting => 'Английский (перевод ожидается)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Полный перевод для языка $language пока недоступен. Интерфейс будет отображаться на английском.';
  }

  @override
  String get allFiles => 'Все файлы';

  @override
  String get directories => 'Папки';

  @override
  String get settings => 'Настройки';

  @override
  String get toolsSection => 'Инструменты';

  @override
  String filesCount(String count) {
    return '$count файлов';
  }

  @override
  String get accessNeeded => 'Нужен доступ';

  @override
  String get waitingForStorageAccess => 'Ожидание доступа к хранилищу…';

  @override
  String get allowStorageAccessToCount =>
      'Разрешите доступ к хранилищу для подсчёта файлов';

  @override
  String get cameraPermissionRequired => 'Требуется доступ к камере';

  @override
  String get cameraPermissionMessage =>
      'Разрешите доступ к камере в настройках для сканирования документов.';

  @override
  String get cameraAccessNeeded =>
      'Для сканирования документов нужен доступ к камере.';

  @override
  String get couldNotOpenCamera =>
      'Не удалось открыть камеру. Попробуйте снова.';

  @override
  String get categoryAll => 'Все';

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
  String get categoryRecent => 'Недавние';

  @override
  String get toolImageToPdf => 'Фото в PDF';

  @override
  String get toolScanToPdf => 'Скан в PDF';

  @override
  String get toolCreatePdf => 'Создать PDF';

  @override
  String get toolPdfToWord => 'PDF в Word';

  @override
  String get toolWordToPdf => 'Word в PDF';

  @override
  String get toolPdfToImage => 'PDF в фото';

  @override
  String get toolPptToPdf => 'PPT в PDF';

  @override
  String get toolEditText => 'Редактировать текст';

  @override
  String get toolAnnotatePdf => 'Аннотации PDF';

  @override
  String get toolAddText => 'Добавить текст';

  @override
  String get toolFillSignPdf => 'Заполнить и подписать';

  @override
  String get toolMergePdf => 'Объединить PDF';

  @override
  String get toolSplitPdf => 'Разделить PDF';

  @override
  String get toolManagePages => 'Страницы PDF';

  @override
  String get toolCompressPdf => 'Сжать PDF';

  @override
  String get sortFiles => 'Сортировать файлы';

  @override
  String get sortBy => 'Сортировка';

  @override
  String get sortOrder => 'Порядок';

  @override
  String get sortName => 'Имя';

  @override
  String get sortDate => 'Дата';

  @override
  String get sortFileSize => 'Размер';

  @override
  String get sortFileType => 'Тип файла';

  @override
  String get sortAscending => 'По возрастанию';

  @override
  String get sortDescending => 'По убыванию';

  @override
  String get storageAccessNeededToShowFiles =>
      'Для показа файлов требуется доступ к хранилищу';

  @override
  String get waitingForAccess => 'Ожидание доступа…';

  @override
  String get allowStorageAccess => 'Разрешить доступ к хранилищу';

  @override
  String get noRecentFiles => 'Нет недавних файлов';

  @override
  String get noBookmarkedFiles => 'Нет файлов в закладках';

  @override
  String noCategoryFilesFound(String category) {
    return 'Файлы $category не найдены';
  }

  @override
  String get searchForFiles => 'Поиск файлов...';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get storageAccessNeededToSearch =>
      'Для поиска файлов требуется доступ к хранилищу';

  @override
  String get noFilesFound => 'Файлы не найдены';

  @override
  String get noMatchingFiles => 'Совпадающие файлы не найдены';

  @override
  String get searchFolders => 'Поиск папок';

  @override
  String get internalStorage => 'Внутренняя память';

  @override
  String get storageAccessNeededDirectories =>
      'Для показа папок требуется доступ к хранилищу';

  @override
  String get noMatchingFoldersOrFiles => 'Подходящие папки и файлы не найдены';

  @override
  String get emptyDirectory => 'Здесь нет папок или документов';

  @override
  String get generalSection => 'Основные';

  @override
  String get othersSection => 'Прочее';

  @override
  String get appTheme => 'Тема приложения';

  @override
  String get appLanguage => 'Язык приложения';

  @override
  String get rateUs => 'Оценить нас';

  @override
  String get feedbackOrSuggestions => 'Отзывы и предложения';

  @override
  String get moreApps => 'Другие приложения';

  @override
  String get privacyAndPolicy => 'Политика конфиденциальности';

  @override
  String get shareApp => 'Поделиться приложением';

  @override
  String get searchSettings => 'Поиск настроек...';

  @override
  String get closeSearch => 'Закрыть поиск';

  @override
  String get noMatchingSettings => 'Подходящие настройки не найдены';

  @override
  String get themeSystemDefault => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get applyTheme => 'Применить тему';

  @override
  String get unableOpenFileAccessSettings =>
      'Не удалось открыть настройки доступа к файлам Android.';

  @override
  String get noEmailAppAvailable => 'На устройстве нет почтового приложения.';

  @override
  String get unableOpenEmailApp => 'Не удалось открыть почтовое приложение.';

  @override
  String get selectAFile => 'Выберите файл';

  @override
  String get searchPdfs => 'Поиск PDF';

  @override
  String get searchWordDocuments => 'Поиск документов Word';

  @override
  String get searchPowerPointFiles => 'Поиск презентаций PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Не удалось получить доступ к файлам устройства.';

  @override
  String get couldNotScanEditableText =>
      'Не удалось найти редактируемый текст в этом PDF.';

  @override
  String get noEditingTextFound =>
      'Редактируемый текст не найден. Выберите другой файл';

  @override
  String get couldNotOpenManagePages =>
      'Не удалось открыть PDF для управления страницами.';

  @override
  String get couldNotOpenAnnotate =>
      'Не удалось открыть PDF для аннотирования.';

  @override
  String get couldNotOpenFillSign =>
      'Не удалось открыть PDF для заполнения и подписи.';

  @override
  String get couldNotOpenAddText =>
      'Не удалось открыть PDF для редактирования.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Страницы PDF обновлены и сохранены в Загрузки.';

  @override
  String get fileName => 'Имя файла';

  @override
  String get enterFileName => 'Введите имя файла';

  @override
  String get validPdfFilename => 'Введите корректное имя PDF-файла.';

  @override
  String get clearFilename => 'Очистить имя';

  @override
  String get pageSize => 'Размер страницы';

  @override
  String get pageColor => 'Цвет страницы';

  @override
  String get orientation => 'Ориентация';

  @override
  String get pageCount => 'Число страниц';

  @override
  String get portrait => 'Книжная';

  @override
  String get landscape => 'Альбомная';

  @override
  String get addPage => 'Добавить страницу';

  @override
  String get addText => 'Добавить текст';

  @override
  String get addImage => 'Добавить фото';

  @override
  String get annotate => 'Аннотация';

  @override
  String get fillAndSign => 'Заполнить и подписать';

  @override
  String get closeEditor => 'Закрыть редактор';

  @override
  String get help => 'Справка';

  @override
  String get createPdf => 'Создать PDF';

  @override
  String get addSelectedImages => 'Добавить выбранные фото';

  @override
  String get useSignature => 'Использовать подпись';

  @override
  String get tapToAddSymbol => 'Нажмите в любом месте, чтобы добавить символ';

  @override
  String get textCopied => 'Текст скопирован в буфер обмена';

  @override
  String get pdfEditedSuccessfully => 'PDF успешно отредактирован';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF успешно заполнен и подписан';

  @override
  String get enterText => 'Введите текст';

  @override
  String get autoFit => 'Авторазмер';

  @override
  String get bold => 'Жирный';

  @override
  String get italic => 'Курсив';

  @override
  String get underline => 'Подчёркнутый';

  @override
  String get strikethrough => 'Зачёркнутый';

  @override
  String get chooseColor => 'Выбрать цвет';

  @override
  String get useColor => 'Выбрать';

  @override
  String get customColor => 'Свой цвет';

  @override
  String get eraser => 'Ластик';

  @override
  String get clearAnnotationsOnPage => 'Очистить аннотации на странице';

  @override
  String get smallSize => 'Малый размер';

  @override
  String get mediumSize => 'Средний размер';

  @override
  String get largeSize => 'Большой размер';

  @override
  String get lowQuality => 'Низкое качество';

  @override
  String get goodQuality => 'Хорошее качество';

  @override
  String get bestQuality => 'Лучшее качество';

  @override
  String get customRange => 'Свой диапазон';

  @override
  String get customRangeSubtitle => 'Разделить по выбранному диапазону';

  @override
  String get fixedRange => 'Фиксированный шаг';

  @override
  String get fixedRangeSubtitle => 'Разделить по равному числу страниц';

  @override
  String get addPdfs => 'Добавить PDF';

  @override
  String removeItem(String name) {
    return 'Удалить $name';
  }

  @override
  String get removeOutput => 'Удалить файл';

  @override
  String get editFilename => 'Изменить имя файла';

  @override
  String renameType(String fileType) {
    return 'Переименовать $fileType';
  }

  @override
  String get backToDashboard => 'На главную';

  @override
  String get viewLocally => 'Открыть локально';

  @override
  String get compress => 'Сжать';

  @override
  String get compressingPdf => 'Сжатие PDF...';

  @override
  String get convertToWord => 'В Word';

  @override
  String get convertToPdf => 'В PDF';

  @override
  String get viewOptions => 'Параметры просмотра';

  @override
  String get goToPage => 'Перейти к странице';

  @override
  String get printAction => 'Печать';

  @override
  String get presentInFullscreen => 'Полноэкранный показ';

  @override
  String get exitPresentation => 'Выйти из показа';

  @override
  String get searchInDocument => 'Поиск в документе';

  @override
  String get searchInPdf => 'Поиск в PDF';

  @override
  String get searchInPresentation => 'Поиск в презентации';

  @override
  String get storagePath => 'Путь хранения';

  @override
  String get lastModified => 'Изменено';

  @override
  String get lastViewed => 'Просмотрено';

  @override
  String get unableToOpenFile => 'Не удалось открыть файл.';

  @override
  String get unableToShareFile => 'Не удалось поделиться файлом.';

  @override
  String get unableToUpdateBookmark => 'Не удалось обновить закладку.';

  @override
  String get sharingNotAvailable =>
      'Обмен файлами недоступен на этом устройстве.';

  @override
  String get printingNotAvailablePdf => 'Печать PDF доступна на Android.';

  @override
  String get sharingNotAvailablePdf => 'Отправка PDF доступна на Android.';

  @override
  String get printingNotAvailableExcel =>
      'Печать файлов Excel пока недоступна.';

  @override
  String get printingNotAvailablePpt =>
      'Печать презентаций PowerPoint пока недоступна.';

  @override
  String get printingNotAvailableTxt =>
      'Печать текстовых файлов пока недоступна.';

  @override
  String get printingNotAvailableWord =>
      'Печать документов Word пока недоступна.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Не удалось сохранить преобразованный PDF.';

  @override
  String get crop => 'Обрезать';

  @override
  String get doodle => 'Рисунок';

  @override
  String get textTool => 'Текст';

  @override
  String get leftLabel => 'Влево';

  @override
  String get rightLabel => 'Вправо';

  @override
  String get removePage => 'Удалить страницу';

  @override
  String addPagesCount(int count) {
    return 'Добавить $count стр.';
  }

  @override
  String get couldNotLoadImage => 'Не удалось загрузить изображение.';

  @override
  String get couldNotCropImages => 'Не удалось обрезать выбранные изображения.';

  @override
  String get couldNotExportDoodle => 'Не удалось экспортировать рисунок.';

  @override
  String get couldNotFinishProcessingImages =>
      'Не удалось завершить обработку изображений.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Не удалось открыть редактор рисования.';

  @override
  String get couldNotOpenTextEditor => 'Не удалось открыть текстовый редактор.';
}
