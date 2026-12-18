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
  String get toolsSection => 'ツール';

  @override
  String filesCount(String count) {
    return '$count 件のファイル';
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
}
