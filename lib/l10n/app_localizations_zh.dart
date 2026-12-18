// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => '确定';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get cancel => '取消';

  @override
  String get apply => '应用';

  @override
  String get save => '保存';

  @override
  String get done => '完成';

  @override
  String get create => '创建';

  @override
  String get next => '下一步';

  @override
  String get start => '开始';

  @override
  String get back => '返回';

  @override
  String get close => '关闭';

  @override
  String get clear => '清除';

  @override
  String get retry => '重试';

  @override
  String get tryAgain => '再试一次';

  @override
  String get open => '打开';

  @override
  String get share => '分享';

  @override
  String get details => '详情';

  @override
  String get search => '搜索';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get delete => '删除';

  @override
  String get duplicate => '复制';

  @override
  String get edit => '编辑';

  @override
  String get copy => '复制文本';

  @override
  String get rotate => '旋转';

  @override
  String get confirm => '确认';

  @override
  String get discard => '放弃';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get gotIt => '知道了';

  @override
  String get allow => '允许';

  @override
  String get openSettings => '打开设置';

  @override
  String get moreOptions => '更多选项';

  @override
  String get exitPrompt => '确定要退出吗？';

  @override
  String get permissionRequiredTitle => '需要权限';

  @override
  String get permissionRequiredBodyBefore => '要在您的设备上读取和编辑文档，请允许 ';

  @override
  String get permissionRequiredBodyAfter => ' 访问您的所有文件';

  @override
  String get couldNotOpenPermissionSettings => '无法打开 Android 权限设置';

  @override
  String get languageTitle => '语言';

  @override
  String get searchLanguages => '搜索语言';

  @override
  String get confirmLanguage => '确认语言';

  @override
  String get applyLanguage => '应用';

  @override
  String get systemDefault => '默认';

  @override
  String get systemDefaultSubtitle => '使用系统语言';

  @override
  String get currentlyApplied => '当前';

  @override
  String get noMatchingLanguages => '未找到匹配的语言';

  @override
  String get translationComplete => '完整翻译';

  @override
  String get translationPartial => '部分翻译（英文回退）';

  @override
  String get translationAwaiting => '英文回退（翻译待补充）';

  @override
  String translationAwaitingNotice(String language) {
    return '$language 的完整翻译暂不可用。在添加翻译资源之前，应用界面将使用英文。';
  }

  @override
  String get allFiles => '所有文件';

  @override
  String get directories => '文件夹';

  @override
  String get settings => '设置';

  @override
  String get toolsSection => '工具';

  @override
  String filesCount(String count) {
    return '$count 个文件';
  }

  @override
  String get accessNeeded => '需要权限';

  @override
  String get waitingForStorageAccess => '正在等待存储权限…';

  @override
  String get allowStorageAccessToCount => '允许存储访问以统计文件数量';

  @override
  String get cameraPermissionRequired => '需要相机权限';

  @override
  String get cameraPermissionMessage => '请在设置中允许相机权限以扫描文档。';

  @override
  String get cameraAccessNeeded => '扫描文档需要相机访问权限。';

  @override
  String get couldNotOpenCamera => '无法打开相机，请重试。';

  @override
  String get categoryAll => '全部';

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
  String get categoryBookmark => '书签';

  @override
  String get categoryRecent => '最近';

  @override
  String get toolImageToPdf => '图片转 PDF';

  @override
  String get toolScanToPdf => '扫描为 PDF';

  @override
  String get toolCreatePdf => '创建 PDF';

  @override
  String get toolPdfToWord => 'PDF 转 Word';

  @override
  String get toolWordToPdf => 'Word 转 PDF';

  @override
  String get toolPdfToImage => 'PDF 转图片';

  @override
  String get toolPptToPdf => 'PPT 转 PDF';

  @override
  String get toolEditText => '编辑文本';

  @override
  String get toolAnnotatePdf => 'PDF 批注';

  @override
  String get toolAddText => '添加文本';

  @override
  String get toolFillSignPdf => '填写并签名 PDF';

  @override
  String get toolMergePdf => '合并 PDF';

  @override
  String get toolSplitPdf => '拆分 PDF';

  @override
  String get toolManagePages => '页面管理';

  @override
  String get toolCompressPdf => '压缩 PDF';

  @override
  String get sortFiles => '排序文件';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortOrder => '顺序';

  @override
  String get sortName => '名称';

  @override
  String get sortDate => '日期';

  @override
  String get sortFileSize => '文件大小';

  @override
  String get sortFileType => '文件类型';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';

  @override
  String get storageAccessNeededToShowFiles => '需要存储权限才能显示文件';

  @override
  String get waitingForAccess => '正在等待访问权限…';

  @override
  String get allowStorageAccess => '允许存储访问';

  @override
  String get noRecentFiles => '暂无最近文件';

  @override
  String get noBookmarkedFiles => '暂无书签文件';

  @override
  String noCategoryFilesFound(String category) {
    return '未找到 $category 文件';
  }

  @override
  String get searchForFiles => '搜索文件...';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get storageAccessNeededToSearch => '需要存储权限才能搜索文件';

  @override
  String get noFilesFound => '未找到文件';

  @override
  String get noMatchingFiles => '没有匹配的文件';

  @override
  String get searchFolders => '搜索文件夹';

  @override
  String get internalStorage => '内部存储';

  @override
  String get storageAccessNeededDirectories => '需要存储权限才能显示文件夹';

  @override
  String get noMatchingFoldersOrFiles => '未找到匹配的文件夹或文件';

  @override
  String get emptyDirectory => '此处没有文件夹或文档';

  @override
  String get generalSection => '通用';

  @override
  String get othersSection => '其他';

  @override
  String get appTheme => '应用主题';

  @override
  String get appLanguage => '应用语言';

  @override
  String get rateUs => '给我们评分';

  @override
  String get feedbackOrSuggestions => '反馈或建议';

  @override
  String get moreApps => '更多应用';

  @override
  String get privacyAndPolicy => '隐私与政策';

  @override
  String get shareApp => '分享应用';

  @override
  String get searchSettings => '搜索设置...';

  @override
  String get closeSearch => '关闭搜索';

  @override
  String get noMatchingSettings => '没有匹配的设置';

  @override
  String get themeSystemDefault => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get applyTheme => '应用主题';

  @override
  String get unableOpenFileAccessSettings => '无法打开 Android 文件访问设置。';

  @override
  String get noEmailAppAvailable => '此设备上没有可用的电子邮件应用。';

  @override
  String get unableOpenEmailApp => '无法打开电子邮件应用。';

  @override
  String get selectAFile => '选择文件';

  @override
  String get searchPdfs => '搜索 PDF';

  @override
  String get searchWordDocuments => '搜索 Word 文档';

  @override
  String get searchPowerPointFiles => '搜索 PowerPoint 文件';

  @override
  String get couldNotAccessDeviceFiles => '无法访问设备文件。';

  @override
  String get couldNotScanEditableText => '无法扫描此 PDF 的可编辑文本。';

  @override
  String get noEditingTextFound => '未找到可编辑文本，请选择其他文件';

  @override
  String get couldNotOpenManagePages => '无法打开此 PDF 进行页面管理。';

  @override
  String get couldNotOpenAnnotate => '无法打开此 PDF 进行批注。';

  @override
  String get couldNotOpenFillSign => '无法打开此 PDF 进行填写和签名。';

  @override
  String get couldNotOpenAddText => '无法打开此 PDF 进行编辑。';

  @override
  String get pdfPagesUpdatedNotice => 'PDF 页面已更新并保存到下载文件夹。';

  @override
  String get fileName => '文件名';

  @override
  String get enterFileName => '输入文件名';

  @override
  String get validPdfFilename => '请输入有效的 PDF 文件名。';

  @override
  String get clearFilename => '清除文件名';

  @override
  String get pageSize => '页面大小';

  @override
  String get pageColor => '页面颜色';

  @override
  String get orientation => '方向';

  @override
  String get pageCount => '页数';

  @override
  String get portrait => '纵向';

  @override
  String get landscape => '横向';

  @override
  String get addPage => '添加页面';

  @override
  String get addText => '添加文本';

  @override
  String get addImage => '添加图片';

  @override
  String get annotate => '批注';

  @override
  String get fillAndSign => '填写并签名';

  @override
  String get closeEditor => '关闭编辑器';

  @override
  String get help => '帮助';

  @override
  String get createPdf => '创建 PDF';

  @override
  String get addSelectedImages => '添加所选图片';

  @override
  String get useSignature => '使用签名';

  @override
  String get tapToAddSymbol => '点击任意位置添加符号';

  @override
  String get textCopied => '文本已复制到剪贴板';

  @override
  String get pdfEditedSuccessfully => 'PDF 编辑成功';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF 填写并签名成功';

  @override
  String get enterText => '输入文本';

  @override
  String get autoFit => '自动适应';

  @override
  String get bold => '加粗';

  @override
  String get italic => '斜体';

  @override
  String get underline => '下划线';

  @override
  String get strikethrough => '删除线';

  @override
  String get chooseColor => '选择颜色';

  @override
  String get useColor => '使用颜色';

  @override
  String get customColor => '自定义颜色';

  @override
  String get eraser => '橡皮擦';

  @override
  String get clearAnnotationsOnPage => '清除本页所有批注';

  @override
  String get smallSize => '小尺寸';

  @override
  String get mediumSize => '中等尺寸';

  @override
  String get largeSize => '大尺寸';

  @override
  String get lowQuality => '低质量';

  @override
  String get goodQuality => '良好质量';

  @override
  String get bestQuality => '最佳质量';

  @override
  String get customRange => '自定义范围';

  @override
  String get customRangeSubtitle => '按自定义页码范围拆分';

  @override
  String get fixedRange => '固定范围';

  @override
  String get fixedRangeSubtitle => '按固定页数间隔拆分';

  @override
  String get addPdfs => '添加 PDF';

  @override
  String removeItem(String name) {
    return '移除 $name';
  }

  @override
  String get removeOutput => '移除输出';

  @override
  String get editFilename => '编辑文件名';

  @override
  String renameType(String fileType) {
    return '重命名 $fileType';
  }

  @override
  String get backToDashboard => '返回首页';

  @override
  String get viewLocally => '本地查看';

  @override
  String get compress => '压缩';

  @override
  String get compressingPdf => '正在压缩 PDF...';

  @override
  String get convertToWord => '转换为 Word';

  @override
  String get convertToPdf => '转换为 PDF';

  @override
  String get viewOptions => '视图选项';

  @override
  String get goToPage => '跳转到页面';

  @override
  String get printAction => '打印';

  @override
  String get presentInFullscreen => '全屏演示';

  @override
  String get exitPresentation => '退出演示';

  @override
  String get searchInDocument => '在文档中搜索';

  @override
  String get searchInPdf => '在 PDF 中搜索';

  @override
  String get searchInPresentation => '在演示文稿中搜索';

  @override
  String get storagePath => '存储路径';

  @override
  String get lastModified => '上次修改';

  @override
  String get lastViewed => '上次查看';

  @override
  String get unableToOpenFile => '无法打开此文件。';

  @override
  String get unableToShareFile => '无法分享此文件。';

  @override
  String get unableToUpdateBookmark => '无法更新书签。';

  @override
  String get sharingNotAvailable => '此设备不支持分享功能。';

  @override
  String get printingNotAvailablePdf => 'Android 支持 PDF 打印功能。';

  @override
  String get sharingNotAvailablePdf => 'Android 支持 PDF 分享功能。';

  @override
  String get printingNotAvailableExcel => '暂不支持打印 Excel 文件。';

  @override
  String get printingNotAvailablePpt => '暂不支持打印 PowerPoint 文件。';

  @override
  String get printingNotAvailableTxt => '暂不支持打印文本文件。';

  @override
  String get printingNotAvailableWord => '暂不支持打印 Word 文档。';

  @override
  String get couldNotSaveConvertedPdf => '无法保存转换后的 PDF。';

  @override
  String get crop => '裁剪';

  @override
  String get doodle => '涂鸦';

  @override
  String get textTool => '文本';

  @override
  String get leftLabel => '左侧';

  @override
  String get rightLabel => '右侧';

  @override
  String get removePage => '删除页面';

  @override
  String addPagesCount(int count) {
    return '添加 $count 页';
  }

  @override
  String get couldNotLoadImage => '无法加载此图片。';

  @override
  String get couldNotCropImages => '无法裁剪所选图片。';

  @override
  String get couldNotExportDoodle => '无法导出涂鸦。';

  @override
  String get couldNotFinishProcessingImages => '无法完成图片处理。';

  @override
  String get couldNotOpenDoodleEditor => '无法打开涂鸦编辑器。';

  @override
  String get couldNotOpenTextEditor => '无法打开文本编辑器。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => '确定';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get cancel => '取消';

  @override
  String get apply => '应用';

  @override
  String get save => '保存';

  @override
  String get done => '完成';

  @override
  String get create => '创建';

  @override
  String get next => '下一步';

  @override
  String get start => '开始';

  @override
  String get back => '返回';

  @override
  String get close => '关闭';

  @override
  String get clear => '清除';

  @override
  String get retry => '重试';

  @override
  String get tryAgain => '再试一次';

  @override
  String get open => '打开';

  @override
  String get share => '分享';

  @override
  String get details => '详情';

  @override
  String get search => '搜索';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get delete => '删除';

  @override
  String get duplicate => '复制';

  @override
  String get edit => '编辑';

  @override
  String get copy => '复制文本';

  @override
  String get rotate => '旋转';

  @override
  String get confirm => '确认';

  @override
  String get discard => '放弃';

  @override
  String get keepEditing => '继续编辑';

  @override
  String get gotIt => '知道了';

  @override
  String get allow => '允许';

  @override
  String get openSettings => '打开设置';

  @override
  String get moreOptions => '更多选项';

  @override
  String get exitPrompt => '确定要退出吗？';

  @override
  String get permissionRequiredTitle => '需要权限';

  @override
  String get permissionRequiredBodyBefore => '要在您的设备上读取和编辑文档，请允许 ';

  @override
  String get permissionRequiredBodyAfter => ' 访问您的所有文件';

  @override
  String get couldNotOpenPermissionSettings => '无法打开 Android 权限设置';

  @override
  String get languageTitle => '语言';

  @override
  String get searchLanguages => '搜索语言';

  @override
  String get confirmLanguage => '确认语言';

  @override
  String get applyLanguage => '应用';

  @override
  String get systemDefault => '默认';

  @override
  String get systemDefaultSubtitle => '使用系统语言';

  @override
  String get currentlyApplied => '当前';

  @override
  String get noMatchingLanguages => '未找到匹配的语言';

  @override
  String get translationComplete => '完整翻译';

  @override
  String get translationPartial => '部分翻译（英文回退）';

  @override
  String get translationAwaiting => '英文回退（翻译待补充）';

  @override
  String translationAwaitingNotice(String language) {
    return '$language 的完整翻译暂不可用。在添加翻译资源之前，应用界面将使用英文。';
  }

  @override
  String get allFiles => '所有文件';

  @override
  String get directories => '文件夹';

  @override
  String get settings => '设置';

  @override
  String get toolsSection => '工具';

  @override
  String filesCount(String count) {
    return '$count 个文件';
  }

  @override
  String get accessNeeded => '需要权限';

  @override
  String get waitingForStorageAccess => '正在等待存储权限…';

  @override
  String get allowStorageAccessToCount => '允许存储访问以统计文件数量';

  @override
  String get cameraPermissionRequired => '需要相机权限';

  @override
  String get cameraPermissionMessage => '请在设置中允许相机权限以扫描文档。';

  @override
  String get cameraAccessNeeded => '扫描文档需要相机访问权限。';

  @override
  String get couldNotOpenCamera => '无法打开相机，请重试。';

  @override
  String get categoryAll => '全部';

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
  String get categoryBookmark => '书签';

  @override
  String get categoryRecent => '最近';

  @override
  String get toolImageToPdf => '图片转 PDF';

  @override
  String get toolScanToPdf => '扫描为 PDF';

  @override
  String get toolCreatePdf => '创建 PDF';

  @override
  String get toolPdfToWord => 'PDF 转 Word';

  @override
  String get toolWordToPdf => 'Word 转 PDF';

  @override
  String get toolPdfToImage => 'PDF 转图片';

  @override
  String get toolPptToPdf => 'PPT 转 PDF';

  @override
  String get toolEditText => '编辑文本';

  @override
  String get toolAnnotatePdf => 'PDF 批注';

  @override
  String get toolAddText => '添加文本';

  @override
  String get toolFillSignPdf => '填写并签名 PDF';

  @override
  String get toolMergePdf => '合并 PDF';

  @override
  String get toolSplitPdf => '拆分 PDF';

  @override
  String get toolManagePages => '页面管理';

  @override
  String get toolCompressPdf => '压缩 PDF';

  @override
  String get sortFiles => '排序文件';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortOrder => '顺序';

  @override
  String get sortName => '名称';

  @override
  String get sortDate => '日期';

  @override
  String get sortFileSize => '文件大小';

  @override
  String get sortFileType => '文件类型';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';

  @override
  String get storageAccessNeededToShowFiles => '需要存储权限才能显示文件';

  @override
  String get waitingForAccess => '正在等待访问权限…';

  @override
  String get allowStorageAccess => '允许存储访问';

  @override
  String get noRecentFiles => '暂无最近文件';

  @override
  String get noBookmarkedFiles => '暂无书签文件';

  @override
  String noCategoryFilesFound(String category) {
    return '未找到 $category 文件';
  }

  @override
  String get searchForFiles => '搜索文件...';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get storageAccessNeededToSearch => '需要存储权限才能搜索文件';

  @override
  String get noFilesFound => '未找到文件';

  @override
  String get noMatchingFiles => '没有匹配的文件';

  @override
  String get searchFolders => '搜索文件夹';

  @override
  String get internalStorage => '内部存储';

  @override
  String get storageAccessNeededDirectories => '需要存储权限才能显示文件夹';

  @override
  String get noMatchingFoldersOrFiles => '未找到匹配的文件夹或文件';

  @override
  String get emptyDirectory => '此处没有文件夹或文档';

  @override
  String get generalSection => '通用';

  @override
  String get othersSection => '其他';

  @override
  String get appTheme => '应用主题';

  @override
  String get appLanguage => '应用语言';

  @override
  String get rateUs => '给我们评分';

  @override
  String get feedbackOrSuggestions => '反馈或建议';

  @override
  String get moreApps => '更多应用';

  @override
  String get privacyAndPolicy => '隐私与政策';

  @override
  String get shareApp => '分享应用';

  @override
  String get searchSettings => '搜索设置...';

  @override
  String get closeSearch => '关闭搜索';

  @override
  String get noMatchingSettings => '没有匹配的设置';

  @override
  String get themeSystemDefault => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get applyTheme => '应用主题';

  @override
  String get unableOpenFileAccessSettings => '无法打开 Android 文件访问设置。';

  @override
  String get noEmailAppAvailable => '此设备上没有可用的电子邮件应用。';

  @override
  String get unableOpenEmailApp => '无法打开电子邮件应用。';

  @override
  String get selectAFile => '选择文件';

  @override
  String get searchPdfs => '搜索 PDF';

  @override
  String get searchWordDocuments => '搜索 Word 文档';

  @override
  String get searchPowerPointFiles => '搜索 PowerPoint 文件';

  @override
  String get couldNotAccessDeviceFiles => '无法访问设备文件。';

  @override
  String get couldNotScanEditableText => '无法扫描此 PDF 的可编辑文本。';

  @override
  String get noEditingTextFound => '未找到可编辑文本，请选择其他文件';

  @override
  String get couldNotOpenManagePages => '无法打开此 PDF 进行页面管理。';

  @override
  String get couldNotOpenAnnotate => '无法打开此 PDF 进行批注。';

  @override
  String get couldNotOpenFillSign => '无法打开此 PDF 进行填写和签名。';

  @override
  String get couldNotOpenAddText => '无法打开此 PDF 进行编辑。';

  @override
  String get pdfPagesUpdatedNotice => 'PDF 页面已更新并保存到下载文件夹。';

  @override
  String get fileName => '文件名';

  @override
  String get enterFileName => '输入文件名';

  @override
  String get validPdfFilename => '请输入有效的 PDF 文件名。';

  @override
  String get clearFilename => '清除文件名';

  @override
  String get pageSize => '页面大小';

  @override
  String get pageColor => '页面颜色';

  @override
  String get orientation => '方向';

  @override
  String get pageCount => '页数';

  @override
  String get portrait => '纵向';

  @override
  String get landscape => '横向';

  @override
  String get addPage => '添加页面';

  @override
  String get addText => '添加文本';

  @override
  String get addImage => '添加图片';

  @override
  String get annotate => '批注';

  @override
  String get fillAndSign => '填写并签名';

  @override
  String get closeEditor => '关闭编辑器';

  @override
  String get help => '帮助';

  @override
  String get createPdf => '创建 PDF';

  @override
  String get addSelectedImages => '添加所选图片';

  @override
  String get useSignature => '使用签名';

  @override
  String get tapToAddSymbol => '点击任意位置添加符号';

  @override
  String get textCopied => '文本已复制到剪贴板';

  @override
  String get pdfEditedSuccessfully => 'PDF 编辑成功';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF 填写并签名成功';

  @override
  String get enterText => '输入文本';

  @override
  String get autoFit => '自动适应';

  @override
  String get bold => '加粗';

  @override
  String get italic => '斜体';

  @override
  String get underline => '下划线';

  @override
  String get strikethrough => '删除线';

  @override
  String get chooseColor => '选择颜色';

  @override
  String get useColor => '使用颜色';

  @override
  String get customColor => '自定义颜色';

  @override
  String get eraser => '橡皮擦';

  @override
  String get clearAnnotationsOnPage => '清除本页所有批注';

  @override
  String get smallSize => '小尺寸';

  @override
  String get mediumSize => '中等尺寸';

  @override
  String get largeSize => '大尺寸';

  @override
  String get lowQuality => '低质量';

  @override
  String get goodQuality => '良好质量';

  @override
  String get bestQuality => '最佳质量';

  @override
  String get customRange => '自定义范围';

  @override
  String get customRangeSubtitle => '按自定义页码范围拆分';

  @override
  String get fixedRange => '固定范围';

  @override
  String get fixedRangeSubtitle => '按固定页数间隔拆分';

  @override
  String get addPdfs => '添加 PDF';

  @override
  String removeItem(String name) {
    return '移除 $name';
  }

  @override
  String get removeOutput => '移除输出';

  @override
  String get editFilename => '编辑文件名';

  @override
  String renameType(String fileType) {
    return '重命名 $fileType';
  }

  @override
  String get backToDashboard => '返回首页';

  @override
  String get viewLocally => '本地查看';

  @override
  String get compress => '压缩';

  @override
  String get compressingPdf => '正在压缩 PDF...';

  @override
  String get convertToWord => '转换为 Word';

  @override
  String get convertToPdf => '转换为 PDF';

  @override
  String get viewOptions => '视图选项';

  @override
  String get goToPage => '跳转到页面';

  @override
  String get printAction => '打印';

  @override
  String get presentInFullscreen => '全屏演示';

  @override
  String get exitPresentation => '退出演示';

  @override
  String get searchInDocument => '在文档中搜索';

  @override
  String get searchInPdf => '在 PDF 中搜索';

  @override
  String get searchInPresentation => '在演示文稿中搜索';

  @override
  String get storagePath => '存储路径';

  @override
  String get lastModified => '上次修改';

  @override
  String get lastViewed => '上次查看';

  @override
  String get unableToOpenFile => '无法打开此文件。';

  @override
  String get unableToShareFile => '无法分享此文件。';

  @override
  String get unableToUpdateBookmark => '无法更新书签。';

  @override
  String get sharingNotAvailable => '此设备不支持分享功能。';

  @override
  String get printingNotAvailablePdf => 'Android 支持 PDF 打印功能。';

  @override
  String get sharingNotAvailablePdf => 'Android 支持 PDF 分享功能。';

  @override
  String get printingNotAvailableExcel => '暂不支持打印 Excel 文件。';

  @override
  String get printingNotAvailablePpt => '暂不支持打印 PowerPoint 文件。';

  @override
  String get printingNotAvailableTxt => '暂不支持打印文本文件。';

  @override
  String get printingNotAvailableWord => '暂不支持打印 Word 文档。';

  @override
  String get couldNotSaveConvertedPdf => '无法保存转换后的 PDF。';

  @override
  String get crop => '裁剪';

  @override
  String get doodle => '涂鸦';

  @override
  String get textTool => '文本';

  @override
  String get leftLabel => '左侧';

  @override
  String get rightLabel => '右侧';

  @override
  String get removePage => '删除页面';

  @override
  String addPagesCount(int count) {
    return '添加 $count 页';
  }

  @override
  String get couldNotLoadImage => '无法加载此图片。';

  @override
  String get couldNotCropImages => '无法裁剪所选图片。';

  @override
  String get couldNotExportDoodle => '无法导出涂鸦。';

  @override
  String get couldNotFinishProcessingImages => '无法完成图片处理。';

  @override
  String get couldNotOpenDoodleEditor => '无法打开涂鸦编辑器。';

  @override
  String get couldNotOpenTextEditor => '无法打开文本编辑器。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => '確定';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get cancel => '取消';

  @override
  String get apply => '套用';

  @override
  String get save => '儲存';

  @override
  String get done => '完成';

  @override
  String get create => '建立';

  @override
  String get next => '下一步';

  @override
  String get start => '開始';

  @override
  String get back => '返回';

  @override
  String get close => '關閉';

  @override
  String get clear => '清除';

  @override
  String get retry => '重試';

  @override
  String get tryAgain => '再試一次';

  @override
  String get open => '開啟';

  @override
  String get share => '分享';

  @override
  String get details => '詳細資訊';

  @override
  String get search => '搜尋';

  @override
  String get undo => '復原';

  @override
  String get redo => '重做';

  @override
  String get delete => '刪除';

  @override
  String get duplicate => '複製';

  @override
  String get edit => '編輯';

  @override
  String get copy => '複製文字';

  @override
  String get rotate => '旋轉';

  @override
  String get confirm => '確認';

  @override
  String get discard => '捨棄';

  @override
  String get keepEditing => '繼續編輯';

  @override
  String get gotIt => '知道了';

  @override
  String get allow => '允許';

  @override
  String get openSettings => '開啟設定';

  @override
  String get moreOptions => '更多選項';

  @override
  String get exitPrompt => '確定要離開嗎？';

  @override
  String get permissionRequiredTitle => '需要權限';

  @override
  String get permissionRequiredBodyBefore => '若要在裝置上閱讀與編輯文件，請允許 ';

  @override
  String get permissionRequiredBodyAfter => ' 存取您的所有檔案';

  @override
  String get couldNotOpenPermissionSettings => '無法開啟 Android 權限設定';

  @override
  String get languageTitle => '語言';

  @override
  String get searchLanguages => '搜尋語言';

  @override
  String get confirmLanguage => '確認語言';

  @override
  String get applyLanguage => '套用';

  @override
  String get systemDefault => '預設';

  @override
  String get systemDefaultSubtitle => '使用系統語言';

  @override
  String get currentlyApplied => '目前';

  @override
  String get noMatchingLanguages => '找不到相符的語言';

  @override
  String get translationComplete => '完整翻譯';

  @override
  String get translationPartial => '部分翻譯（英文備援）';

  @override
  String get translationAwaiting => '英文備援（待補充翻譯）';

  @override
  String translationAwaitingNotice(String language) {
    return '$language 的完整翻譯尚不可用。在新增翻譯資源前，介面將維持英文顯示。';
  }

  @override
  String get allFiles => '所有檔案';

  @override
  String get directories => '資料夾';

  @override
  String get settings => '設定';

  @override
  String get toolsSection => '工具';

  @override
  String filesCount(String count) {
    return '$count 個檔案';
  }

  @override
  String get accessNeeded => '需要權限';

  @override
  String get waitingForStorageAccess => '正在等待儲存空間權限…';

  @override
  String get allowStorageAccessToCount => '允許存取儲存空間以計算檔案數量';

  @override
  String get cameraPermissionRequired => '需要相機權限';

  @override
  String get cameraPermissionMessage => '請在設定中允許相機權限以掃描文件。';

  @override
  String get cameraAccessNeeded => '掃描文件需要相機存取權限。';

  @override
  String get couldNotOpenCamera => '無法開啟相機，請重試。';

  @override
  String get categoryAll => '全部';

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
  String get categoryBookmark => '書籤';

  @override
  String get categoryRecent => '最近';

  @override
  String get toolImageToPdf => '圖片轉 PDF';

  @override
  String get toolScanToPdf => '掃描成 PDF';

  @override
  String get toolCreatePdf => '建立 PDF';

  @override
  String get toolPdfToWord => 'PDF 轉 Word';

  @override
  String get toolWordToPdf => 'Word 轉 PDF';

  @override
  String get toolPdfToImage => 'PDF 轉圖片';

  @override
  String get toolPptToPdf => 'PPT 轉 PDF';

  @override
  String get toolEditText => '編輯文字';

  @override
  String get toolAnnotatePdf => 'PDF 註解';

  @override
  String get toolAddText => '新增文字';

  @override
  String get toolFillSignPdf => '填寫與簽署 PDF';

  @override
  String get toolMergePdf => '合併 PDF';

  @override
  String get toolSplitPdf => '分割 PDF';

  @override
  String get toolManagePages => '管理頁面';

  @override
  String get toolCompressPdf => '壓縮 PDF';

  @override
  String get sortFiles => '排序檔案';

  @override
  String get sortBy => '排序依據';

  @override
  String get sortOrder => '順序';

  @override
  String get sortName => '名稱';

  @override
  String get sortDate => '日期';

  @override
  String get sortFileSize => '檔案大小';

  @override
  String get sortFileType => '檔案類型';

  @override
  String get sortAscending => '遞增';

  @override
  String get sortDescending => '遞減';

  @override
  String get storageAccessNeededToShowFiles => '需要儲存空間權限以顯示檔案';

  @override
  String get waitingForAccess => '正在等待權限…';

  @override
  String get allowStorageAccess => '允許儲存空間存取';

  @override
  String get noRecentFiles => '尚無最近檔案';

  @override
  String get noBookmarkedFiles => '尚無書籤檔案';

  @override
  String noCategoryFilesFound(String category) {
    return '找不到 $category 檔案';
  }

  @override
  String get searchForFiles => '搜尋檔案...';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get storageAccessNeededToSearch => '需要儲存空間權限才能搜尋檔案';

  @override
  String get noFilesFound => '找不到檔案';

  @override
  String get noMatchingFiles => '沒有相符的檔案';

  @override
  String get searchFolders => '搜尋資料夾';

  @override
  String get internalStorage => '內部儲存空間';

  @override
  String get storageAccessNeededDirectories => '需要儲存空間權限以顯示資料夾';

  @override
  String get noMatchingFoldersOrFiles => '找不到相符的資料夾或檔案';

  @override
  String get emptyDirectory => '此處沒有資料夾或文件';

  @override
  String get generalSection => '一般';

  @override
  String get othersSection => '其他';

  @override
  String get appTheme => '應用程式主題';

  @override
  String get appLanguage => '應用程式語言';

  @override
  String get rateUs => '為我們評分';

  @override
  String get feedbackOrSuggestions => '意見回饋或建議';

  @override
  String get moreApps => '更多應用程式';

  @override
  String get privacyAndPolicy => '隱私權政策';

  @override
  String get shareApp => '分享應用程式';

  @override
  String get searchSettings => '搜尋設定...';

  @override
  String get closeSearch => '關閉搜尋';

  @override
  String get noMatchingSettings => '沒有相符的設定';

  @override
  String get themeSystemDefault => '系統預設';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get applyTheme => '套用主題';

  @override
  String get unableOpenFileAccessSettings => '無法開啟 Android 檔案存取設定。';

  @override
  String get noEmailAppAvailable => '此裝置上沒有可用的電子郵件應用程式。';

  @override
  String get unableOpenEmailApp => '無法開啟電子郵件應用程式。';

  @override
  String get selectAFile => '選擇檔案';

  @override
  String get searchPdfs => '搜尋 PDF';

  @override
  String get searchWordDocuments => '搜尋 Word 文件';

  @override
  String get searchPowerPointFiles => '搜尋 PowerPoint 檔案';

  @override
  String get couldNotAccessDeviceFiles => '無法存取裝置檔案。';

  @override
  String get couldNotScanEditableText => '無法掃描此 PDF 中的可編輯文字。';

  @override
  String get noEditingTextFound => '找不到可編輯的文字，請選擇其他檔案';

  @override
  String get couldNotOpenManagePages => '無法開啟此 PDF 進行頁面管理。';

  @override
  String get couldNotOpenAnnotate => '無法開啟此 PDF 進行註解。';

  @override
  String get couldNotOpenFillSign => '無法開啟此 PDF 進行填寫與簽署。';

  @override
  String get couldNotOpenAddText => '無法開啟此 PDF 進行編輯。';

  @override
  String get pdfPagesUpdatedNotice => 'PDF 頁面已更新並儲存至下載資料夾。';

  @override
  String get fileName => '檔案名稱';

  @override
  String get enterFileName => '輸入檔案名稱';

  @override
  String get validPdfFilename => '請輸入有效的 PDF 檔案名稱。';

  @override
  String get clearFilename => '清除檔案名稱';

  @override
  String get pageSize => '頁面大小';

  @override
  String get pageColor => '頁面色彩';

  @override
  String get orientation => '方向';

  @override
  String get pageCount => '頁數';

  @override
  String get portrait => '直向';

  @override
  String get landscape => '橫向';

  @override
  String get addPage => '新增頁面';

  @override
  String get addText => '新增文字';

  @override
  String get addImage => '新增圖片';

  @override
  String get annotate => '註解';

  @override
  String get fillAndSign => '填寫並簽署';

  @override
  String get closeEditor => '關閉編輯器';

  @override
  String get help => '說明';

  @override
  String get createPdf => '建立 PDF';

  @override
  String get addSelectedImages => '加入已選圖片';

  @override
  String get useSignature => '使用簽名';

  @override
  String get tapToAddSymbol => '輕觸任何位置以新增符號';

  @override
  String get textCopied => '文字已複製到剪貼簿';

  @override
  String get pdfEditedSuccessfully => 'PDF 編輯成功';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF 填寫並簽署成功';

  @override
  String get enterText => '輸入文字';

  @override
  String get autoFit => '自動調整';

  @override
  String get bold => '粗體';

  @override
  String get italic => '斜體';

  @override
  String get underline => '底線';

  @override
  String get strikethrough => '刪除線';

  @override
  String get chooseColor => '選擇色彩';

  @override
  String get useColor => '使用色彩';

  @override
  String get customColor => '自訂色彩';

  @override
  String get eraser => '橡皮擦';

  @override
  String get clearAnnotationsOnPage => '清除此頁所有註解';

  @override
  String get smallSize => '小尺寸';

  @override
  String get mediumSize => '中尺寸';

  @override
  String get largeSize => '大尺寸';

  @override
  String get lowQuality => '低品質';

  @override
  String get goodQuality => '良好品質';

  @override
  String get bestQuality => '最佳品質';

  @override
  String get customRange => '自訂範圍';

  @override
  String get customRangeSubtitle => '依自訂頁碼範圍分割';

  @override
  String get fixedRange => '固定範圍';

  @override
  String get fixedRangeSubtitle => '依固定頁數間隔分割';

  @override
  String get addPdfs => '新增 PDF';

  @override
  String removeItem(String name) {
    return '移除 $name';
  }

  @override
  String get removeOutput => '移除輸出';

  @override
  String get editFilename => '編輯檔案名稱';

  @override
  String renameType(String fileType) {
    return '重新命名 $fileType';
  }

  @override
  String get backToDashboard => '返回主畫面';

  @override
  String get viewLocally => '本機檢視';

  @override
  String get compress => '壓縮';

  @override
  String get compressingPdf => '正在壓縮 PDF...';

  @override
  String get convertToWord => '轉換為 Word';

  @override
  String get convertToPdf => '轉換為 PDF';

  @override
  String get viewOptions => '檢視選項';

  @override
  String get goToPage => '前往頁面';

  @override
  String get printAction => '列印';

  @override
  String get presentInFullscreen => '全螢幕簡報';

  @override
  String get exitPresentation => '結束簡報';

  @override
  String get searchInDocument => '在文件中搜尋';

  @override
  String get searchInPdf => '在 PDF 中搜尋';

  @override
  String get searchInPresentation => '在簡報中搜尋';

  @override
  String get storagePath => '儲存路徑';

  @override
  String get lastModified => '上次修改';

  @override
  String get lastViewed => '上次檢視';

  @override
  String get unableToOpenFile => '無法開啟此檔案。';

  @override
  String get unableToShareFile => '無法分享此檔案。';

  @override
  String get unableToUpdateBookmark => '無法更新書籤。';

  @override
  String get sharingNotAvailable => '此裝置不支援分享功能。';

  @override
  String get printingNotAvailablePdf => 'Android 支援 PDF 列印功能。';

  @override
  String get sharingNotAvailablePdf => 'Android 支援 PDF 分享功能。';

  @override
  String get printingNotAvailableExcel => '尚不支援列印 Excel 檔案。';

  @override
  String get printingNotAvailablePpt => '尚不支援列印 PowerPoint 檔案。';

  @override
  String get printingNotAvailableTxt => '尚不支援列印文字檔案。';

  @override
  String get printingNotAvailableWord => '尚不支援列印 Word 文件。';

  @override
  String get couldNotSaveConvertedPdf => '無法儲存轉換後的 PDF。';

  @override
  String get crop => '裁切';

  @override
  String get doodle => '塗鴉';

  @override
  String get textTool => '文字';

  @override
  String get leftLabel => '左側';

  @override
  String get rightLabel => '右側';

  @override
  String get removePage => '移除頁面';

  @override
  String addPagesCount(int count) {
    return '新增 $count 頁';
  }

  @override
  String get couldNotLoadImage => '無法載入此圖片。';

  @override
  String get couldNotCropImages => '無法裁切所選圖片。';

  @override
  String get couldNotExportDoodle => '無法匯出塗鴉。';

  @override
  String get couldNotFinishProcessingImages => '無法完成圖片處理。';

  @override
  String get couldNotOpenDoodleEditor => '無法開啟塗鴉編輯器。';

  @override
  String get couldNotOpenTextEditor => '無法開啟文字編輯器。';
}
