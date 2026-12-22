// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get cancel => 'キャンセル';

  @override
  String get apply => '適用';

  @override
  String get save => '保存';

  @override
  String get done => '完了';

  @override
  String get create => '作成';

  @override
  String get next => '次へ';

  @override
  String get start => '開始';

  @override
  String get back => '戻る';

  @override
  String get close => '閉じる';

  @override
  String get clear => 'クリア';

  @override
  String get retry => '再試行';

  @override
  String get tryAgain => 'もう一度試す';

  @override
  String get open => '開く';

  @override
  String get share => '共有';

  @override
  String get details => '詳細';

  @override
  String get search => '検索';

  @override
  String get undo => '元に戻す';

  @override
  String get redo => 'やり直す';

  @override
  String get delete => '削除';

  @override
  String get duplicate => '複製';

  @override
  String get edit => '編集';

  @override
  String get copy => 'コピー';

  @override
  String get rotate => '回転';

  @override
  String get confirm => '確認';

  @override
  String get discard => '破棄';

  @override
  String get keepEditing => '編集を続ける';

  @override
  String get gotIt => '了解';

  @override
  String get allow => '許可';

  @override
  String get openSettings => '設定を開く';

  @override
  String get moreOptions => 'その他のオプション';

  @override
  String get exitPrompt => '本当に終了しますか？';

  @override
  String get permissionRequiredTitle => '権限が必要です';

  @override
  String get permissionRequiredBodyBefore => 'デバイス上のドキュメントを読み取り・編集するには、';

  @override
  String get permissionRequiredBodyAfter => ' にすべてのファイルへのアクセスを許可してください';

  @override
  String get couldNotOpenPermissionSettings => 'Android の権限設定を開けませんでした';

  @override
  String get languageTitle => '言語';

  @override
  String get searchLanguages => '言語を検索';

  @override
  String get confirmLanguage => '言語を確認';

  @override
  String get applyLanguage => '適用';

  @override
  String get systemDefault => 'デフォルト';

  @override
  String get systemDefaultSubtitle => 'システム言語を使用';

  @override
  String get currentlyApplied => '現在';

  @override
  String get noMatchingLanguages => '一致する言語がありません';

  @override
  String get translationComplete => '完全な翻訳';

  @override
  String get translationPartial => '部分的な翻訳（英語フォールバック）';

  @override
  String get translationAwaiting => '英語フォールバック（翻訳準備中）';

  @override
  String translationAwaitingNotice(String language) {
    return '$language の完全な翻訳はまだ利用できません。翻訳が追加されるまでアプリは英語で表示されます。';
  }

  @override
  String get allFiles => 'すべてのファイル';

  @override
  String get directories => 'フォルダー';

  @override
  String get settings => '設定';

  @override
  String get converterSection => '変換';

  @override
  String get toolsSection => 'ツール';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 件のファイル';
  }

  @override
  String get accessNeeded => '権限が必要';

  @override
  String get waitingForStorageAccess => 'ストレージ権限を待機中…';

  @override
  String get allowStorageAccessToCount => 'ファイル数をカウントするにはストレージアクセスを許可してください';

  @override
  String get cameraPermissionRequired => 'カメラの権限が必要です';

  @override
  String get cameraPermissionMessage =>
      'ドキュメントをスキャンするには、設定でカメラへのアクセスを許可してください。';

  @override
  String get cameraAccessNeeded => 'ドキュメントのスキャンにはカメラアクセスが必要です。';

  @override
  String get couldNotOpenCamera => 'カメラを開けませんでした。もう一度お試しください。';

  @override
  String get categoryAll => 'すべて';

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
  String get categoryBookmark => 'ブックマーク';

  @override
  String get categoryRecent => '最近';

  @override
  String get toolImageToPdf => '画像をPDFに';

  @override
  String get toolScanToPdf => 'スキャンしてPDF';

  @override
  String get toolCreatePdf => 'PDF作成';

  @override
  String get toolPdfToWord => 'PDFをWordに';

  @override
  String get toolWordToPdf => 'WordをPDFに';

  @override
  String get toolPdfToImage => 'PDFを画像に';

  @override
  String get toolPptToPdf => 'PPTをPDFに';

  @override
  String get toolEditText => 'テキスト編集';

  @override
  String get toolAnnotatePdf => 'PDFに注釈';

  @override
  String get toolAddText => 'テキスト追加';

  @override
  String get toolFillSignPdf => 'PDF記入と署名';

  @override
  String get toolMergePdf => 'PDF結合';

  @override
  String get toolSplitPdf => 'PDF分割';

  @override
  String get toolManagePages => 'ページ管理';

  @override
  String get toolCompressPdf => 'PDF圧縮';

  @override
  String get toolRecycleBin => 'ごみ箱';

  @override
  String get sortFiles => 'ファイルを並べ替え';

  @override
  String get sortBy => '並べ替え';

  @override
  String get sortOrder => '順序';

  @override
  String get sortName => '名前';

  @override
  String get sortDate => '日付';

  @override
  String get sortFileSize => 'ファイルサイズ';

  @override
  String get sortFileType => 'ファイル形式';

  @override
  String get sortAscending => '昇順';

  @override
  String get sortDescending => '降順';

  @override
  String get storageAccessNeededToShowFiles => 'ファイルを表示するにはストレージアクセスが必要です';

  @override
  String get waitingForAccess => 'アクセス待機中…';

  @override
  String get allowStorageAccess => 'ストレージアクセスを許可';

  @override
  String get noRecentFiles => '最近のファイルはありません';

  @override
  String get noBookmarkedFiles => 'ブックマークされたファイルはありません';

  @override
  String noCategoryFilesFound(String category) {
    return '$category ファイルが見つかりません';
  }

  @override
  String get searchForFiles => 'ファイルを検索...';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get storageAccessNeededToSearch => 'ファイルを検索するにはストレージアクセスが必要です';

  @override
  String get noFilesFound => 'ファイルが見つかりません';

  @override
  String get noMatchingFiles => '一致するファイルがありません';

  @override
  String get searchFolders => 'フォルダーを検索';

  @override
  String get internalStorage => '内部ストレージ';

  @override
  String get storageAccessNeededDirectories => 'フォルダーを表示するにはストレージアクセスが必要です';

  @override
  String get noMatchingFoldersOrFiles => '一致するフォルダーやファイルがありません';

  @override
  String get emptyDirectory => 'フォルダーやドキュメントがありません';

  @override
  String get generalSection => '一般';

  @override
  String get othersSection => 'その他';

  @override
  String get appTheme => 'アプリテーマ';

  @override
  String get appLanguage => 'アプリの言語';

  @override
  String get rateUs => '評価する';

  @override
  String get feedbackOrSuggestions => 'フィードバック・ご提案';

  @override
  String get moreApps => 'その他のアプリ';

  @override
  String get privacyAndPolicy => 'プライバシーポリシー';

  @override
  String get shareApp => 'アプリを共有';

  @override
  String get searchSettings => '設定を検索...';

  @override
  String get closeSearch => '検索を閉じる';

  @override
  String get noMatchingSettings => '一致する設定がありません';

  @override
  String get themeSystemDefault => 'システムデフォルト';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get applyTheme => 'テーマを適用';

  @override
  String get unableOpenFileAccessSettings => 'Android のファイルアクセス設定を開けませんでした。';

  @override
  String get noEmailAppAvailable => 'このデバイスで利用できるメールアプリがありません。';

  @override
  String get unableOpenEmailApp => 'メールアプリを開けませんでした。';

  @override
  String get selectAFile => 'ファイルを選択';

  @override
  String get searchPdfs => 'PDFを検索';

  @override
  String get searchWordDocuments => 'Word文書を検索';

  @override
  String get searchPowerPointFiles => 'PowerPointファイルを検索';

  @override
  String get couldNotAccessDeviceFiles => 'デバイスファイルにアクセスできませんでした。';

  @override
  String get couldNotScanEditableText => 'このPDFの編集可能テキストをスキャンできませんでした。';

  @override
  String get noEditingTextFound => '編集可能なテキストが見つかりませんでした。別のファイルを選択してください';

  @override
  String get couldNotOpenManagePages => 'ページ管理のためこのPDFを開けませんでした。';

  @override
  String get couldNotOpenAnnotate => '注釈のためこのPDFを開けませんでした。';

  @override
  String get couldNotOpenFillSign => '記入と署名のためこのPDFを開けませんでした。';

  @override
  String get couldNotOpenAddText => '編集のためこのPDFを開けませんでした。';

  @override
  String get pdfPagesUpdatedNotice => 'PDFページが更新され、ダウンロードに保存されました。';

  @override
  String get fileName => 'ファイル名';

  @override
  String get enterFileName => 'ファイル名を入力';

  @override
  String get validPdfFilename => '有効なPDFファイル名を入力してください。';

  @override
  String get clearFilename => 'ファイル名をクリア';

  @override
  String get pageSize => 'ページサイズ';

  @override
  String get pageColor => 'ページの色';

  @override
  String get orientation => '向き';

  @override
  String get pageCount => 'ページ数';

  @override
  String get portrait => '縦向き';

  @override
  String get landscape => '横向き';

  @override
  String get addPage => 'ページ追加';

  @override
  String get addText => 'テキスト追加';

  @override
  String get addImage => '画像追加';

  @override
  String get annotate => '注釈';

  @override
  String get fillAndSign => '記入と署名';

  @override
  String get closeEditor => 'エディターを閉じる';

  @override
  String get help => 'ヘルプ';

  @override
  String get createPdf => 'PDF作成';

  @override
  String get addSelectedImages => '選択した画像を追加';

  @override
  String get useSignature => '署名を使用';

  @override
  String get tapToAddSymbol => '任意の場所をタップして記号を追加';

  @override
  String get textCopied => 'テキストをクリップボードにコピーしました';

  @override
  String get pdfEditedSuccessfully => 'PDFの編集が完了しました';

  @override
  String get pdfFilledSignedSuccessfully => 'PDFの記入と署名が完了しました';

  @override
  String get enterText => 'テキストを入力';

  @override
  String get autoFit => '自動調整';

  @override
  String get bold => '太字';

  @override
  String get italic => '斜体';

  @override
  String get underline => '下線';

  @override
  String get strikethrough => '取り消し線';

  @override
  String get chooseColor => '色を選択';

  @override
  String get useColor => '色を使用';

  @override
  String get customColor => 'カスタムカラー';

  @override
  String get eraser => '消しゴム';

  @override
  String get clearAnnotationsOnPage => 'このページの注釈をすべて消去';

  @override
  String get smallSize => '小サイズ';

  @override
  String get mediumSize => '中サイズ';

  @override
  String get largeSize => '大サイズ';

  @override
  String get lowQuality => '低画質';

  @override
  String get goodQuality => '標準画質';

  @override
  String get bestQuality => '最高画質';

  @override
  String get customRange => 'カスタム範囲';

  @override
  String get customRangeSubtitle => '指定したページ範囲で分割';

  @override
  String get fixedRange => '固定間隔';

  @override
  String get fixedRangeSubtitle => '固定ページ間隔で分割';

  @override
  String get addPdfs => 'PDFを追加';

  @override
  String removeItem(String name) {
    return '$name を削除';
  }

  @override
  String get removeOutput => '出力を削除';

  @override
  String get editFilename => 'ファイル名を編集';

  @override
  String renameType(String fileType) {
    return '$fileType の名前を変更';
  }

  @override
  String get backToDashboard => 'ダッシュボードへ戻る';

  @override
  String get viewLocally => 'ローカルで表示';

  @override
  String get compress => '圧縮';

  @override
  String get compressingPdf => 'PDFを圧縮中...';

  @override
  String get convertToWord => 'Wordに変換';

  @override
  String get convertToPdf => 'PDFに変換';

  @override
  String get viewOptions => '表示オプション';

  @override
  String get goToPage => 'ページへ移動';

  @override
  String get printAction => '印刷';

  @override
  String get presentInFullscreen => '全画面でプレゼン';

  @override
  String get exitPresentation => 'プレゼンを終了';

  @override
  String get searchInDocument => 'ドキュメント内を検索';

  @override
  String get searchInPdf => 'PDF内を検索';

  @override
  String get searchInPresentation => 'プレゼンテーション内を検索';

  @override
  String get storagePath => '保存パス';

  @override
  String get lastModified => '最終更新';

  @override
  String get lastViewed => '最終閲覧';

  @override
  String get unableToOpenFile => 'このファイルを開けませんでした。';

  @override
  String get unableToShareFile => 'このファイルを共有できませんでした。';

  @override
  String get unableToUpdateBookmark => 'ブックマークを更新できませんでした。';

  @override
  String get sharingNotAvailable => 'このデバイスでは共有を利用できません。';

  @override
  String get printingNotAvailablePdf => 'PDF印刷はAndroidで利用できます。';

  @override
  String get sharingNotAvailablePdf => 'PDF共有はAndroidで利用できます。';

  @override
  String get printingNotAvailableExcel => 'Excelファイルの印刷はまだ利用できません。';

  @override
  String get printingNotAvailablePpt => 'PowerPointファイルの印刷はまだ利用できません。';

  @override
  String get printingNotAvailableTxt => 'テキストファイルの印刷はまだ利用できません。';

  @override
  String get printingNotAvailableWord => 'Word文書の印刷はまだ利用できません。';

  @override
  String get couldNotSaveConvertedPdf => '変換されたPDFを保存できませんでした。';

  @override
  String get crop => '切り抜き';

  @override
  String get doodle => '手描き';

  @override
  String get textTool => 'テキスト';

  @override
  String get leftLabel => '左';

  @override
  String get rightLabel => '右';

  @override
  String get removePage => 'ページを削除';

  @override
  String addPagesCount(int count) {
    return '$count ページを追加';
  }

  @override
  String get couldNotLoadImage => 'この画像を読み込めませんでした。';

  @override
  String get couldNotCropImages => '選択した画像を切り抜けませんでした。';

  @override
  String get couldNotExportDoodle => '手描きをエクスポートできませんでした。';

  @override
  String get couldNotFinishProcessingImages => '画像処理を完了できませんでした。';

  @override
  String get couldNotOpenDoodleEditor => '手描きエディターを開けませんでした。';

  @override
  String get couldNotOpenTextEditor => 'テキストエディターを開けませんでした。';

  @override
  String get brushSize => 'ブラシサイズ';

  @override
  String get createSignature => '署名を作成';

  @override
  String get discardChangesTitle => '変更を破棄しますか？';

  @override
  String get unsavedEditsMessage => 'ドキュメントの編集内容は保存されていません。';

  @override
  String get splitMethod => '分割方法';

  @override
  String get intervalSettings => '間隔の設定';

  @override
  String get convertedSuccessfully => '変換しました';

  @override
  String get continueAction => '続行';

  @override
  String get selectPages => 'ページを選択';

  @override
  String get applyToAll => 'すべてに適用';

  @override
  String get tapToEnter => 'タップして入力';

  @override
  String get opacity => '不透明度';

  @override
  String get fontSize => 'フォントサイズ';

  @override
  String get selectedImagesLabel => '選択した画像:';

  @override
  String get brushTool => 'ブラシ';

  @override
  String get lineTool => '線';

  @override
  String get arrowTool => '矢印';

  @override
  String get rectangleTool => '長方形';

  @override
  String get roundedRectangleTool => '角丸長方形';

  @override
  String get circleTool => '円';

  @override
  String get starTool => '星';

  @override
  String get triangleTool => '三角形';

  @override
  String get sizeLabel => 'サイズ';

  @override
  String get pdfNameAlreadyExists => 'この名前のPDFは既に存在します。別の名前を選択してください。';

  @override
  String get longPressToSort => '長押しして手動で並べ替え';

  @override
  String get keepOnePage => 'PDFを保存するには、少なくとも1ページを残してください。';

  @override
  String get addOneImage => 'PDFを作成するには、画像を1枚以上追加してください。';

  @override
  String get chooseAlbum => 'アルバムを選択';

  @override
  String get editorTips => '編集のヒント';

  @override
  String get editorTipsDescription =>
      'ツールバーからテキスト、画像、フリーハンド注釈、署名を追加できます。オブジェクトをタップして選択し、ドラッグして移動、角のハンドルでサイズを変更します。元に戻す／やり直しは上部バーにあります。確認してPDFを作成します。';

  @override
  String pageOfTotal(int current, int total) {
    return '$totalページ中$currentページ';
  }

  @override
  String get tapToEdit => 'タップして編集';

  @override
  String imagesGenerated(int count) {
    return '$count枚の画像を生成しました';
  }

  @override
  String get wordConversionDisclaimer =>
      'テキストと段落はこの端末で変換されました。画像や複雑なレイアウトは異なる場合があります。';

  @override
  String renameFileType(String fileType) {
    return '$fileTypeの名前を変更';
  }

  @override
  String savedBytes(String size) {
    return '$size節約';
  }

  @override
  String get noSpaceSaved => '容量は節約されませんでした';

  @override
  String reductionPercent(String percent) {
    return '$percent%削減';
  }

  @override
  String get outputLargerThanOriginal => '出力サイズは元のファイルより大きくなっています';

  @override
  String get outputUnchanged => '出力サイズに変更はありません';

  @override
  String get originalPdfLabel => '元のPDF';

  @override
  String get originalSizeLabel => '元のサイズ';

  @override
  String get compressedSizeLabel => '圧縮後のサイズ';

  @override
  String get spaceSavedLabel => '節約した容量';

  @override
  String get reductionLabel => '削減率';

  @override
  String get convertedImagePreview => '変換した画像のプレビュー';

  @override
  String get sourcePdfPreview => '元のPDFのプレビュー';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileTypeの名前を変更しました';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'この名前の$fileTypeは既に存在します';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '生成された$fileTypeが見つかりません';
  }

  @override
  String get pdfHasNoPages => 'PDFにページがありません';

  @override
  String get pdfPreviewRenderFailed => 'PDFプレビューを表示できませんでした';

  @override
  String get pdfPreviewEncodeFailed => 'PDFプレビューをエンコードできませんでした';

  @override
  String get invalidFileNameCharacters => 'ファイル名に使用できない文字が含まれています';

  @override
  String get renameUnavailable => 'この端末では名前を変更できません';

  @override
  String get pdfUnavailable => 'PDFファイルを利用できません';

  @override
  String get downloadsUnavailable => 'ダウンロードを開けませんでした';

  @override
  String get fileManagerUnavailable => 'この端末ではファイルマネージャーを利用できません';

  @override
  String get openFileInAppFailed => 'このアプリでファイルを開けませんでした';

  @override
  String get compressionLabel => '圧縮';

  @override
  String get compressedSuccessfully => '圧縮しました';

  @override
  String get imagesConvertedSuccessfully => '画像を変換しました';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileTypeの名前を変更できませんでした';
  }

  @override
  String get saveChanges => '変更を保存';

  @override
  String get addPages => 'ページを追加';

  @override
  String pageNumber(int number) {
    return '$numberページ';
  }

  @override
  String get couldNotAccessStorage => 'ストレージにアクセスできませんでした。';

  @override
  String get pdfNoLongerAvailable => 'このPDFは利用できなくなりました。';

  @override
  String get unableToOpenThisPdf => 'このPDFを開けませんでした。';

  @override
  String get storageAccessNeededToShowPdfs => 'PDFを表示するにはストレージへのアクセスが必要です';

  @override
  String get noPdfFilesFound => 'PDFファイルが見つかりません';

  @override
  String get noMatchingPdfsFound => '一致するPDFファイルが見つかりません';

  @override
  String get addedToBookmark => 'ブックマークに追加しました';

  @override
  String get removedFromBookmark => 'ブックマークから削除しました';

  @override
  String get removeBookmark => 'ブックマークを削除';

  @override
  String get pageByPageHorizontal => 'ページごと - 横';

  @override
  String get pageByPageVertical => 'ページごと - 縦';

  @override
  String get continuousHorizontal => '連続 - 横';

  @override
  String get continuousVerticalDefault => '連続 - 縦（デフォルト）';

  @override
  String get unableToSharePdf => 'このPDFを共有できませんでした。';

  @override
  String get unableToPrintPdf => 'このPDFを印刷できませんでした。';

  @override
  String get pdfCompressedSavedDownloads => 'PDFを圧縮してDownloadsに保存しました。';

  @override
  String get couldNotSaveCompressedPdf => '圧縮したPDFを保存できませんでした。';

  @override
  String get couldNotChooseUnusedFilename => '未使用の出力ファイル名を選択できませんでした。';

  @override
  String get couldNotSafelyCompressPdf =>
      'このPDFを安全に圧縮できませんでした。元のファイルは変更されていません。';

  @override
  String get wordFileAlreadyExists => '同じ名前のWordファイルが既にあります。別の名前を選択してください。';

  @override
  String get couldNotSaveWordFile => 'Wordファイルを保存できませんでした。もう一度お試しください。';

  @override
  String get savedDocxCouldNotBeVerified => '保存したDOCXを検証できませんでした。';

  @override
  String get notEnoughStorageForWord => 'Word文書を作成するためのストレージ容量が不足しています。';

  @override
  String get pdfToWordConversionFailed => 'PDFからWordへの変換に失敗しました。';

  @override
  String get couldNotReadPdfForWord =>
      'このPDFを読み取れませんでした。破損しているか、パスワードで保護されている可能性があります。';

  @override
  String get convertingToWord => 'Wordに変換中...';

  @override
  String get enterPageNumberToJump => '移動するページ番号を入力';

  @override
  String pageNumberRange(int count) {
    return 'ページ番号を入力（1～$count）：';
  }

  @override
  String get readingLayoutAndAppearance => '閲覧レイアウトと表示';

  @override
  String get compressionNoReduction =>
      'ファイルサイズを十分に削減できませんでした。PDFは既に最適化されているか、未対応の機能を含んでいる可能性があります。元のファイルは変更されていません。';

  @override
  String get pptSlidesExportNotice =>
      'スライドはレンダリング画像として書き出されます。PDF内のテキストは選択できません。';

  @override
  String get couldNotReadPresentation => '選択したプレゼンテーションを読み取れません。';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'パスワードで保護されたプレゼンテーションは変換できません。';

  @override
  String get couldNotConvertPresentation =>
      'このプレゼンテーションを変換できませんでした。もう一度お試しください。';

  @override
  String get convertingToPdf => 'PDFに変換中...';

  @override
  String get enterSlideNumberToJump => '移動するスライド番号を入力';

  @override
  String slideNumberRange(int count) {
    return 'スライド番号を入力（1～$count）：';
  }

  @override
  String get unableToReadTextFile => 'このテキストファイルを読み取れませんでした。';

  @override
  String get continuousVertical => '連続 - 縦';

  @override
  String get unableToReadRtfFile => 'このRTFファイルを読み取れませんでした。';

  @override
  String get wordViewerPdfExportNotice =>
      'このビューアはページをレンダリング画像として書き出します。PDF内のテキストは選択できません。';

  @override
  String get couldNotReadWordDocument => '選択したWord文書を読み取れません。';

  @override
  String get passwordProtectedWordCannotConvert => 'パスワードで保護されたWord文書は変換できません。';

  @override
  String get couldNotConvertWordDocument => 'このWord文書を変換できませんでした。もう一度お試しください。';

  @override
  String galleryImageCount(int count) {
    return '画像数：$count';
  }

  @override
  String selectedItemCount(int count) {
    return '選択数：$count';
  }

  @override
  String numberedSignature(int number) {
    return '署名 $number';
  }

  @override
  String get createNewSignature => '新しい署名を作成';

  @override
  String get templateBlank => '白紙';

  @override
  String get templateCornell => 'コーネル';

  @override
  String get templateNotes => 'ノート';

  @override
  String get paperLetter => 'レター';

  @override
  String get paperLegal => 'リーガル';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'ページ数を減らす';

  @override
  String get increasePageCount => 'ページ数を増やす';

  @override
  String imageOfTotal(int current, int total) {
    return '画像 $current / $total';
  }

  @override
  String get filterOriginal => '元画像';

  @override
  String get filterAuto => '自動';

  @override
  String get filterDocs => '文書';

  @override
  String get filterColor => 'カラー';

  @override
  String get filterImage => '画像';

  @override
  String get filterSuper => 'スーパー';

  @override
  String get filterEnhance => '補正';

  @override
  String get filterEnhance2 => '補正 2';

  @override
  String get filterBlackWhite => '白黒';

  @override
  String get filterBlackWhite2 => '白黒 2';

  @override
  String get filterGray => 'グレー';

  @override
  String get filterInvert => '反転';

  @override
  String get couldNotProcessImage => 'この画像を処理できませんでした。';

  @override
  String get couldNotLoadGalleryImages =>
      '画像を読み込めませんでした。写真へのアクセス権を確認して、もう一度お試しください。';

  @override
  String get closeAlbums => 'アルバムを閉じる';

  @override
  String get allImages => 'すべての画像';

  @override
  String get deselectAll => 'すべて選択解除';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get noImagesInAlbum => 'このアルバムに画像はありません';

  @override
  String get deselectImage => '画像の選択を解除';

  @override
  String get selectImage => '画像を選択';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album（$position/$total）';
  }

  @override
  String get invalidPageOrder => '選択したページの順序が無効です。';

  @override
  String get couldNotSafelyReorderPdf =>
      'このPDFのページを安全に並べ替えられませんでした。元のファイルは変更されていません。';

  @override
  String get couldNotSavePdf => 'PDFを保存できませんでした。もう一度お試しください。';

  @override
  String brushSizeValue(String size) {
    return 'ブラシ $size';
  }

  @override
  String eraserSizeValue(String size) {
    return '消しゴム $size';
  }

  @override
  String get eraserActive => '消しゴムが有効';

  @override
  String get pdfAnnotatedSuccessfully => 'PDFに注釈を正常に保存しました。';

  @override
  String get addAnnotationBeforeSaving => '保存する前に注釈を追加してください。';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      '注釈エディターを開いている間にPDFのページが変更されました。';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDFの $page ページを読み込めませんでした。';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return '$page ページを確定できませんでした。';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      '注釈付きPDFを保存できませんでした。元のファイルは変更されていません。';

  @override
  String get switchToNavigationMode => 'ナビゲーションモードに切り替え';

  @override
  String get switchToDrawingMode => '描画モードに切り替え';

  @override
  String get signatureLabel => '署名';

  @override
  String get checkSymbol => 'チェック';

  @override
  String get crossSymbol => 'バツ印';

  @override
  String get squareSymbol => '四角形';

  @override
  String get horizontalLine => '水平線';

  @override
  String get chooseImage => '画像を選択';

  @override
  String get noGalleryImages => 'ギャラリーに画像が見つかりませんでした。';

  @override
  String get tapToPlaceImage => '画像を配置する場所をタップしてください';

  @override
  String couldNotOpenImageGallery(String error) {
    return '画像ギャラリーを開けませんでした：$error';
  }

  @override
  String get couldNotAddImage => 'この画像を追加できませんでした。';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'このPDFを保存できませんでした。元のファイルは変更されていません。';

  @override
  String get couldNotSaveFilledPdf => '入力済みのPDFを保存できませんでした。';

  @override
  String get selectedPdfUnavailable => '選択したPDFを利用できません。';

  @override
  String get invalidAnnotatedPdf => 'PDFiumが有効なPDFを作成できませんでした。';

  @override
  String get annotatedPdfPageCountInvalid => '注釈付きPDFのページ数の検証に失敗しました。';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      '注釈を追加するためにPDFを開けませんでした。保護されているか、破損している可能性があります。';

  @override
  String get couldNotSaveAnnotatedCopy => 'PDFiumが注釈付きのコピーを保存できませんでした。';

  @override
  String mergedPdfsNotice(int count) {
    return '表示された順序で$count個のPDFを結合しました。';
  }

  @override
  String mergeCount(int count) {
    return '結合（$count）';
  }

  @override
  String get addAtLeastTwoPdfs => 'PDFを2つ以上追加してください';

  @override
  String get unreadablePdf => '読み取れないPDF';

  @override
  String get readingPdfPages => 'ページを読み込み中…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページ',
      one: '1ページ',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists => '同じ名前のファイルが既にあります。もう一度お試しください。';

  @override
  String get couldNotSaveMergedPdfDownloads => '結合したPDFをダウンロードに保存できませんでした。';

  @override
  String get couldNotReadPdfsForMerge =>
      '1つ以上のPDFを読み取れませんでした。破損しているか、パスワードで保護されている可能性があります。';

  @override
  String get selectValidPdfs => '有効なPDFを選択してください。';

  @override
  String get selectAtLeastTwoPdfsToMerge => '結合するPDFファイルを2つ以上選択してください。';

  @override
  String get pdfSelectedMoreThanOnce => '同じPDFが複数回選択されています。';

  @override
  String get invalidMergedPdf => '結合した文書は有効なPDFではありません。';

  @override
  String pdfNoReadablePages(String name) {
    return '「$name」に読み取り可能なページがありません。';
  }

  @override
  String get editText => 'テキストを編集';

  @override
  String get scanningPdfForEditableText => '編集可能なテキストをPDF内で検索中…';

  @override
  String continueWithCount(int count) {
    return '続行（$count）';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'このPDFを開けませんでした。破損しているか、パスワードで保護されている可能性があります。';

  @override
  String get outputFilenameAlreadyUsed => '別の出力でこのファイル名が既に使用されています。';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDFを$count個作成し、ダウンロードに保存しました。',
      one: 'PDFを1個作成し、ダウンロードに保存しました。',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => '同じ名前のファイルが既にあります。';

  @override
  String get couldNotSaveSplitPdfsDownloads => '分割したPDFをダウンロードに保存できませんでした。';

  @override
  String get couldNotSplitPdf => 'PDFを分割できませんでした。破損しているか、保護されている可能性があります。';

  @override
  String get invalidSelectedPageNumber => '選択したページ番号のいずれかが無効です。';

  @override
  String get invalidExtractedPdf => '抽出した文書は有効なPDFではありません。';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '出力PDF $completed個は既にダウンロードに保存されています。',
      one: '出力PDF 1個は既にダウンロードに保存されています。',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'ページ：$start–$end';
  }

  @override
  String get noOutputPdfsSelected => '出力PDFが選択されていません';

  @override
  String creatingPdfProgress(int completed, int total) {
    return '作成中 $completed/$total';
  }

  @override
  String splitCount(int count) {
    return '分割（$count）';
  }

  @override
  String get couldNotLoadPdfPages => 'このPDFのページを読み込めませんでした。';

  @override
  String get couldNotSaveExtractedPdfDownloads => '抽出したPDFをダウンロードに保存できませんでした。';

  @override
  String get couldNotExtractPdfPages => '指定されたPDFページを抽出できませんでした。';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name から選択した$countページを抽出しました。',
      one: '$name から選択した1ページを抽出しました。',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'このPDFを開けませんでした。破損しているか、保護されている可能性があります。';

  @override
  String get decreaseSplitCount => 'PDFの数を減らす';

  @override
  String get increaseSplitCount => 'PDFの数を増やす';

  @override
  String get wordDocumentLabel => 'Word 文書';

  @override
  String get imagesLabel => '画像';

  @override
  String get editOrDeleteTextBeforeSaving => '保存する前にテキストを編集または削除してください。';

  @override
  String get editedPdfPageCountInvalid => '編集したPDFのページ数の検証に失敗しました。';

  @override
  String get pdfCouldNotOpenForTextEditing => 'テキスト編集のためにこのPDFを開けませんでした。';

  @override
  String get couldNotSaveEditedPdf => '編集したPDFを保存できませんでした。';

  @override
  String get convertAction => '変換';

  @override
  String get converting => '変換中…';

  @override
  String convertSelectedCount(int count) {
    return '変換（$count）';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return '$totalページ中$currentページを変換中';
  }

  @override
  String get couldNotConvertPdf => 'このPDFを変換できませんでした。もう一度お試しください。';

  @override
  String get couldNotSaveConvertedImages => '変換した画像を保存できませんでした。';

  @override
  String get imageAlreadyExistsDownloads => '同じ名前の画像がダウンロードに既に存在します。';

  @override
  String get selectAtLeastOnePdfPage => 'PDFのページを少なくとも1つ選択してください。';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDFの$pageページをレンダリングできませんでした。';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDFの$pageページをエンコードできませんでした。';
  }

  @override
  String get presentationUnavailable => 'このプレゼンテーションは利用できません。';

  @override
  String get unableToOpenPresentation => 'このプレゼンテーションを開けませんでした。';

  @override
  String get storageAccessNeededToShowPresentations =>
      'プレゼンテーションを表示するにはストレージへのアクセスが必要です';

  @override
  String get noPowerPointFilesFound => 'PowerPointファイルが見つかりません';

  @override
  String get noMatchingPresentationsFound => '一致するプレゼンテーションが見つかりません';

  @override
  String get noCameraAvailable => '利用できるカメラがありません。';

  @override
  String get otherCameraUnavailable => 'もう一方のカメラは利用できません。';

  @override
  String get couldNotSwitchCamera => 'カメラを切り替えられませんでした。もう一度お試しください。';

  @override
  String get flashUnavailable => 'フラッシュは利用できません。';

  @override
  String get couldNotCaptureImage => '画像を撮影できませんでした。もう一度お試しください。';

  @override
  String get captureAtLeastOneImage => '先に画像を1枚以上撮影してください。';

  @override
  String get couldNotContinueWithImages => 'これらの画像で続行できませんでした。';

  @override
  String get scannedPages => 'スキャンしたページ';

  @override
  String get closeCamera => 'カメラを閉じる';

  @override
  String get turnFlashOff => 'フラッシュをオフにする';

  @override
  String get turnFlashOn => 'フラッシュをオンにする';

  @override
  String get hideGrid => 'グリッドを非表示にする';

  @override
  String get showGrid => 'グリッドを表示する';

  @override
  String get switchCamera => 'カメラを切り替える';

  @override
  String get capturePage => 'ページを撮影する';

  @override
  String get editSelectedText => '選択したテキストを編集';

  @override
  String get deleteSelectedText => '選択したテキストを削除';

  @override
  String get couldNotExportTextOverlay => 'テキストレイヤーをエクスポートできませんでした。';

  @override
  String get wordDocumentUnavailable => 'この Word 文書は利用できません。';

  @override
  String get unableToOpenWordDocument => 'この Word 文書を開けませんでした。';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Word 文書を表示するにはストレージへのアクセスが必要です';

  @override
  String get noWordDocumentsFound => 'Word 文書が見つかりません';

  @override
  String get noMatchingWordDocumentsFound => '一致する Word 文書が見つかりません';

  @override
  String permissionRequiredBody(String appName) {
    return 'デバイス上のドキュメントを読み取り・編集するには、$appName にすべてのファイルへのアクセスを許可してください。';
  }

  @override
  String get feedbackEmailSubject => 'フィードバック・ご提案 - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'ごみ箱に移動しますか？';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'ごみ箱に移動したファイルは$days日間保持されます。';
  }

  @override
  String get moveToRecycleBin => 'ごみ箱に移動';

  @override
  String get deletePermanently => '完全に削除';

  @override
  String get recycleBinEmptyTitle => 'ごみ箱は空です';

  @override
  String get recycleBinEmptyDescription => '30日以内に削除されたファイルはごみ箱から復元できます';

  @override
  String get movedToRecycleBin => 'ごみ箱に移動しました';

  @override
  String get fileDeletedPermanently => 'ファイルを完全に削除しました';

  @override
  String get couldNotMoveToRecycleBin => 'ファイルをごみ箱に移動できませんでした。';

  @override
  String get couldNotDeleteFile => 'ファイルを削除できませんでした。';

  @override
  String get deletePermanentlyConfirmMessage => 'このファイルは完全に削除され、復元できなくなります。';

  @override
  String recycleBinDaysLeft(int days) {
    return '残り$days日';
  }

  @override
  String deletedOnDate(String date) {
    return '$date に削除';
  }

  @override
  String get deleteConfirmTitle => '本当に削除しますか？';

  @override
  String get deleteConfirmMessage => '一度削除すると、ファイルは復元できません。';

  @override
  String get restore => '復元';

  @override
  String filesRestoredCount(int count) {
    return '$count 件のファイルを復元しました';
  }

  @override
  String filesDeletedCount(int count) {
    return '$count 件のファイルを完全に削除しました';
  }

  @override
  String get couldNotRestoreFile => 'ファイルを復元できませんでした。';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'ごみ箱のファイルは$days日後に完全に削除されます。';
  }
}
