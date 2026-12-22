// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => '확인';

  @override
  String get yes => '예';

  @override
  String get no => '아니요';

  @override
  String get cancel => '취소';

  @override
  String get apply => '적용';

  @override
  String get save => '저장';

  @override
  String get done => '완료';

  @override
  String get create => '만들기';

  @override
  String get next => '다음';

  @override
  String get start => '시작';

  @override
  String get back => '뒤로';

  @override
  String get close => '닫기';

  @override
  String get clear => '지우기';

  @override
  String get retry => '다시 시도';

  @override
  String get tryAgain => '다시 시도';

  @override
  String get open => '열기';

  @override
  String get share => '공유';

  @override
  String get details => '세부 정보';

  @override
  String get search => '검색';

  @override
  String get undo => '실행 취소';

  @override
  String get redo => '다시 실행';

  @override
  String get delete => '삭제';

  @override
  String get duplicate => '복제';

  @override
  String get edit => '편집';

  @override
  String get copy => '복사';

  @override
  String get rotate => '회전';

  @override
  String get confirm => '확인';

  @override
  String get discard => '버리기';

  @override
  String get keepEditing => '계속 편집';

  @override
  String get gotIt => '알겠습니다';

  @override
  String get allow => '허용';

  @override
  String get openSettings => '설정 열기';

  @override
  String get moreOptions => '더보기';

  @override
  String get exitPrompt => '정말 종료하시겠습니까?';

  @override
  String get permissionRequiredTitle => '권한 필요';

  @override
  String get permissionRequiredBodyBefore => '기기에서 문서를 읽고 편집하려면 ';

  @override
  String get permissionRequiredBodyAfter => '의 모든 파일 액세스를 허용하세요';

  @override
  String get couldNotOpenPermissionSettings => 'Android 권한 설정을 열 수 없습니다';

  @override
  String get languageTitle => '언어';

  @override
  String get searchLanguages => '언어 검색';

  @override
  String get confirmLanguage => '언어 확인';

  @override
  String get applyLanguage => '적용';

  @override
  String get systemDefault => '기본값';

  @override
  String get systemDefaultSubtitle => '시스템 언어 사용';

  @override
  String get currentlyApplied => '현재';

  @override
  String get noMatchingLanguages => '일치하는 언어가 없습니다';

  @override
  String get translationComplete => '전체 번역';

  @override
  String get translationPartial => '부분 번역(영어 대체)';

  @override
  String get translationAwaiting => '영어 대체(번역 대기 중)';

  @override
  String translationAwaitingNotice(String language) {
    return '$language에 대한 전체 번역이 아직 제공되지 않습니다. 번역이 추가될 때까지 영어로 표시됩니다.';
  }

  @override
  String get allFiles => '모든 파일';

  @override
  String get directories => '폴더';

  @override
  String get settings => '설정';

  @override
  String get converterSection => '변환기';

  @override
  String get toolsSection => '도구';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '파일 $countString개';
  }

  @override
  String get accessNeeded => '권한 필요';

  @override
  String get waitingForStorageAccess => '저장소 액세스 대기 중…';

  @override
  String get allowStorageAccessToCount => '파일 수를 계산하려면 저장소 액세스를 허용하세요';

  @override
  String get cameraPermissionRequired => '카메라 권한 필요';

  @override
  String get cameraPermissionMessage => '문서를 스캔하려면 설정에서 카메라 액세스를 허용하세요.';

  @override
  String get cameraAccessNeeded => '문서를 스캔하려면 카메라 액세스가 필요합니다.';

  @override
  String get couldNotOpenCamera => '카메라를 열 수 없습니다. 다시 시도하세요.';

  @override
  String get categoryAll => '전체';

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
  String get categoryBookmark => '북마크';

  @override
  String get categoryRecent => '최근';

  @override
  String get toolImageToPdf => '이미지를 PDF로';

  @override
  String get toolScanToPdf => '스캔하여 PDF로';

  @override
  String get toolCreatePdf => 'PDF 만들기';

  @override
  String get toolPdfToWord => 'PDF를 Word로';

  @override
  String get toolWordToPdf => 'Word를 PDF로';

  @override
  String get toolPdfToImage => 'PDF를 이미지로';

  @override
  String get toolPptToPdf => 'PPT를 PDF로';

  @override
  String get toolEditText => '텍스트 편집';

  @override
  String get toolAnnotatePdf => 'PDF 주석';

  @override
  String get toolAddText => '텍스트 추가';

  @override
  String get toolFillSignPdf => 'PDF 채우기 및 서명';

  @override
  String get toolMergePdf => 'PDF 병합';

  @override
  String get toolSplitPdf => 'PDF 분할';

  @override
  String get toolManagePages => '페이지 관리';

  @override
  String get toolCompressPdf => 'PDF 압축';

  @override
  String get toolRecycleBin => '휴지통';

  @override
  String get sortFiles => '파일 정렬';

  @override
  String get sortBy => '정렬 기준';

  @override
  String get sortOrder => '정렬 순서';

  @override
  String get sortName => '이름';

  @override
  String get sortDate => '날짜';

  @override
  String get sortFileSize => '파일 크기';

  @override
  String get sortFileType => '파일 유형';

  @override
  String get sortAscending => '오름차순';

  @override
  String get sortDescending => '내림차순';

  @override
  String get storageAccessNeededToShowFiles => '파일을 표시하려면 저장소 액세스가 필요합니다';

  @override
  String get waitingForAccess => '권한 대기 중…';

  @override
  String get allowStorageAccess => '저장소 액세스 허용';

  @override
  String get noRecentFiles => '최근 파일이 없습니다';

  @override
  String get noBookmarkedFiles => '북마크된 파일이 없습니다';

  @override
  String noCategoryFilesFound(String category) {
    return '$category 파일이 없습니다';
  }

  @override
  String get searchForFiles => '파일 검색...';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String get storageAccessNeededToSearch => '파일을 검색하려면 저장소 액세스가 필요합니다';

  @override
  String get noFilesFound => '파일을 찾을 수 없습니다';

  @override
  String get noMatchingFiles => '일치하는 파일이 없습니다';

  @override
  String get searchFolders => '폴더 검색';

  @override
  String get internalStorage => '내부 저장소';

  @override
  String get storageAccessNeededDirectories => '폴더를 표시하려면 저장소 액세스가 필요합니다';

  @override
  String get noMatchingFoldersOrFiles => '일치하는 폴더 또는 파일이 없습니다';

  @override
  String get emptyDirectory => '폴더나 문서가 없습니다';

  @override
  String get generalSection => '일반';

  @override
  String get othersSection => '기타';

  @override
  String get appTheme => '앱 테마';

  @override
  String get appLanguage => '앱 언어';

  @override
  String get rateUs => '평가하기';

  @override
  String get feedbackOrSuggestions => '피드백 또는 제안';

  @override
  String get moreApps => '더 많은 앱';

  @override
  String get privacyAndPolicy => '개인정보 처리방침';

  @override
  String get shareApp => '앱 공유';

  @override
  String get searchSettings => '설정 검색...';

  @override
  String get closeSearch => '검색 닫기';

  @override
  String get noMatchingSettings => '일치하는 설정이 없습니다';

  @override
  String get themeSystemDefault => '시스템 기본값';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get applyTheme => '테마 적용';

  @override
  String get unableOpenFileAccessSettings => 'Android 파일 액세스 설정을 열 수 없습니다.';

  @override
  String get noEmailAppAvailable => '이 기기에서 사용할 수 있는 이메일 앱이 없습니다.';

  @override
  String get unableOpenEmailApp => '이메일 앱을 열 수 없습니다.';

  @override
  String get selectAFile => '파일 선택';

  @override
  String get searchPdfs => 'PDF 검색';

  @override
  String get searchWordDocuments => 'Word 문서 검색';

  @override
  String get searchPowerPointFiles => 'PowerPoint 파일 검색';

  @override
  String get couldNotAccessDeviceFiles => '기기 파일에 액세스할 수 없습니다.';

  @override
  String get couldNotScanEditableText => '이 PDF에서 편집 가능한 텍스트를 스캔할 수 없습니다.';

  @override
  String get noEditingTextFound => '편집할 텍스트를 찾을 수 없습니다. 다른 파일을 선택하세요';

  @override
  String get couldNotOpenManagePages => '페이지 관리를 위해 이 PDF를 열 수 없습니다.';

  @override
  String get couldNotOpenAnnotate => '주석 달기를 위해 이 PDF를 열 수 없습니다.';

  @override
  String get couldNotOpenFillSign => '채우기 및 서명을 위해 이 PDF를 열 수 없습니다.';

  @override
  String get couldNotOpenAddText => '편집을 위해 이 PDF를 열 수 없습니다.';

  @override
  String get pdfPagesUpdatedNotice => 'PDF 페이지가 업데이트되어 다운로드 폴더에 저장되었습니다.';

  @override
  String get fileName => '파일 이름';

  @override
  String get enterFileName => '파일 이름 입력';

  @override
  String get validPdfFilename => '유효한 PDF 파일 이름을 입력하세요.';

  @override
  String get clearFilename => '파일 이름 지우기';

  @override
  String get pageSize => '페이지 크기';

  @override
  String get pageColor => '페이지 색상';

  @override
  String get orientation => '방향';

  @override
  String get pageCount => '페이지 수';

  @override
  String get portrait => '세로';

  @override
  String get landscape => '가로';

  @override
  String get addPage => '페이지 추가';

  @override
  String get addText => '텍스트 추가';

  @override
  String get addImage => '이미지 추가';

  @override
  String get annotate => '주석';

  @override
  String get fillAndSign => '채우기 및 서명';

  @override
  String get closeEditor => '편집기 닫기';

  @override
  String get help => '도움말';

  @override
  String get createPdf => 'PDF 만들기';

  @override
  String get addSelectedImages => '선택한 이미지 추가';

  @override
  String get useSignature => '서명 사용';

  @override
  String get tapToAddSymbol => '기호를 추가하려면 아무 곳이나 탭하세요';

  @override
  String get textCopied => '텍스트가 클립보드에 복사되었습니다';

  @override
  String get pdfEditedSuccessfully => 'PDF가 성공적으로 편집되었습니다';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF 채우기 및 서명이 완료되었습니다';

  @override
  String get enterText => '텍스트 입력';

  @override
  String get autoFit => '자동 맞춤';

  @override
  String get bold => '굵게';

  @override
  String get italic => '기울임꼴';

  @override
  String get underline => '밑줄';

  @override
  String get strikethrough => '취소선';

  @override
  String get chooseColor => '색상 선택';

  @override
  String get useColor => '색상 사용';

  @override
  String get customColor => '사용자 지정 색상';

  @override
  String get eraser => '지우개';

  @override
  String get clearAnnotationsOnPage => '이 페이지의 주석 모두 지우기';

  @override
  String get smallSize => '작은 크기';

  @override
  String get mediumSize => '중간 크기';

  @override
  String get largeSize => '큰 크기';

  @override
  String get lowQuality => '낮은 품질';

  @override
  String get goodQuality => '좋은 품질';

  @override
  String get bestQuality => '최고 품질';

  @override
  String get customRange => '사용자 지정 범위';

  @override
  String get customRangeSubtitle => '사용자 지정 범위로 분할';

  @override
  String get fixedRange => '고정 범위';

  @override
  String get fixedRangeSubtitle => '고정 페이지 간격으로 분할';

  @override
  String get addPdfs => 'PDF 추가';

  @override
  String removeItem(String name) {
    return '$name 제거';
  }

  @override
  String get removeOutput => '출력 제거';

  @override
  String get editFilename => '파일 이름 편집';

  @override
  String renameType(String fileType) {
    return '$fileType 이름 바꾸기';
  }

  @override
  String get backToDashboard => '대시보드로 돌아가기';

  @override
  String get viewLocally => '로컬에서 보기';

  @override
  String get compress => '압축';

  @override
  String get compressingPdf => 'PDF 압축 중...';

  @override
  String get convertToWord => 'Word로 변환';

  @override
  String get convertToPdf => 'PDF로 변환';

  @override
  String get viewOptions => '보기 옵션';

  @override
  String get goToPage => '페이지로 이동';

  @override
  String get printAction => '인쇄';

  @override
  String get presentInFullscreen => '전체 화면 발표';

  @override
  String get exitPresentation => '발표 종료';

  @override
  String get searchInDocument => '문서에서 검색';

  @override
  String get searchInPdf => 'PDF에서 검색';

  @override
  String get searchInPresentation => '프레젠테이션에서 검색';

  @override
  String get storagePath => '저장 경로';

  @override
  String get lastModified => '마지막 수정';

  @override
  String get lastViewed => '마지막 열람';

  @override
  String get unableToOpenFile => '이 파일을 열 수 없습니다.';

  @override
  String get unableToShareFile => '이 파일을 공유할 수 없습니다.';

  @override
  String get unableToUpdateBookmark => '북마크를 업데이트할 수 없습니다.';

  @override
  String get sharingNotAvailable => '이 기기에서는 공유 기능을 사용할 수 없습니다.';

  @override
  String get printingNotAvailablePdf => 'PDF 인쇄는 Android에서 지원됩니다.';

  @override
  String get sharingNotAvailablePdf => 'PDF 공유는 Android에서 지원됩니다.';

  @override
  String get printingNotAvailableExcel => 'Excel 파일 인쇄는 아직 지원되지 않습니다.';

  @override
  String get printingNotAvailablePpt => 'PowerPoint 파일 인쇄는 아직 지원되지 않습니다.';

  @override
  String get printingNotAvailableTxt => '텍스트 파일 인쇄는 아직 지원되지 않습니다.';

  @override
  String get printingNotAvailableWord => 'Word 문서 인쇄는 아직 지원되지 않습니다.';

  @override
  String get couldNotSaveConvertedPdf => '변환된 PDF를 저장할 수 없습니다.';

  @override
  String get crop => '자르기';

  @override
  String get doodle => '그리기';

  @override
  String get textTool => '텍스트';

  @override
  String get leftLabel => '왼쪽';

  @override
  String get rightLabel => '오른쪽';

  @override
  String get removePage => '페이지 제거';

  @override
  String addPagesCount(int count) {
    return '$count페이지 추가';
  }

  @override
  String get couldNotLoadImage => '이 이미지를 불러올 수 없습니다.';

  @override
  String get couldNotCropImages => '선택한 이미지를 자를 수 없습니다.';

  @override
  String get couldNotExportDoodle => '그림을 내보낼 수 없습니다.';

  @override
  String get couldNotFinishProcessingImages => '이미지 처리를 완료할 수 없습니다.';

  @override
  String get couldNotOpenDoodleEditor => '그리기 편집기를 열 수 없습니다.';

  @override
  String get couldNotOpenTextEditor => '텍스트 편집기를 열 수 없습니다.';

  @override
  String get brushSize => '브러시 크기';

  @override
  String get createSignature => '서명 만들기';

  @override
  String get discardChangesTitle => '변경사항을 취소할까요?';

  @override
  String get unsavedEditsMessage => '문서 변경사항이 저장되지 않았습니다.';

  @override
  String get splitMethod => '분할 방법';

  @override
  String get intervalSettings => '간격 설정';

  @override
  String get convertedSuccessfully => '변환 완료';

  @override
  String get continueAction => '계속';

  @override
  String get selectPages => '페이지 선택';

  @override
  String get applyToAll => '모두 적용';

  @override
  String get tapToEnter => '탭하여 입력';

  @override
  String get opacity => '불투명도';

  @override
  String get fontSize => '글꼴 크기';

  @override
  String get selectedImagesLabel => '선택한 이미지:';

  @override
  String get brushTool => '브러시';

  @override
  String get lineTool => '선';

  @override
  String get arrowTool => '화살표';

  @override
  String get rectangleTool => '직사각형';

  @override
  String get roundedRectangleTool => '둥근 직사각형';

  @override
  String get circleTool => '원';

  @override
  String get starTool => '별';

  @override
  String get triangleTool => '삼각형';

  @override
  String get sizeLabel => '크기';

  @override
  String get pdfNameAlreadyExists => '이 이름의 PDF가 이미 있습니다. 다른 이름을 선택하세요.';

  @override
  String get longPressToSort => '길게 눌러 수동으로 정렬';

  @override
  String get keepOnePage => 'PDF를 저장하려면 페이지를 하나 이상 남기세요.';

  @override
  String get addOneImage => 'PDF를 만들려면 이미지를 하나 이상 추가하세요.';

  @override
  String get chooseAlbum => '앨범 선택';

  @override
  String get editorTips => '편집기 팁';

  @override
  String get editorTipsDescription =>
      '도구 모음에서 텍스트, 이미지, 자유형 주석 또는 서명을 추가하세요. 개체를 탭해 선택하고 드래그해 이동한 다음 모서리 핸들로 크기를 조정하세요. 실행 취소와 다시 실행은 상단 바에 있습니다. 확인하면 PDF가 생성됩니다.';

  @override
  String pageOfTotal(int current, int total) {
    return '$total페이지 중 $current페이지';
  }

  @override
  String get tapToEdit => '탭하여 편집';

  @override
  String imagesGenerated(int count) {
    return '이미지 $count개 생성됨';
  }

  @override
  String get wordConversionDisclaimer =>
      '텍스트와 문단은 이 기기에서 변환되었습니다. 이미지와 복잡한 레이아웃은 다를 수 있습니다.';

  @override
  String renameFileType(String fileType) {
    return '$fileType 이름 변경';
  }

  @override
  String savedBytes(String size) {
    return '$size 절약';
  }

  @override
  String get noSpaceSaved => '절약된 공간 없음';

  @override
  String reductionPercent(String percent) {
    return '$percent% 감소';
  }

  @override
  String get outputLargerThanOriginal => '결과 파일이 원본보다 큽니다';

  @override
  String get outputUnchanged => '결과 크기가 변경되지 않았습니다';

  @override
  String get originalPdfLabel => '원본 PDF';

  @override
  String get originalSizeLabel => '원본 크기';

  @override
  String get compressedSizeLabel => '압축된 크기';

  @override
  String get spaceSavedLabel => '절약된 공간';

  @override
  String get reductionLabel => '감소율';

  @override
  String get convertedImagePreview => '변환된 이미지 미리보기';

  @override
  String get sourcePdfPreview => '원본 PDF 미리보기';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType 이름이 변경되었습니다';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return '같은 이름의 $fileType가 이미 있습니다';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '생성된 $fileType을(를) 찾을 수 없습니다';
  }

  @override
  String get pdfHasNoPages => 'PDF에 페이지가 없습니다';

  @override
  String get pdfPreviewRenderFailed => 'PDF 미리보기를 렌더링할 수 없습니다';

  @override
  String get pdfPreviewEncodeFailed => 'PDF 미리보기를 인코딩할 수 없습니다';

  @override
  String get invalidFileNameCharacters => '파일 이름에 사용할 수 없는 문자가 있습니다';

  @override
  String get renameUnavailable => '이 기기에서는 이름 변경을 사용할 수 없습니다';

  @override
  String get pdfUnavailable => 'PDF 파일을 사용할 수 없습니다';

  @override
  String get downloadsUnavailable => '다운로드를 열 수 없습니다';

  @override
  String get fileManagerUnavailable => '이 기기에서 파일 관리자를 사용할 수 없습니다';

  @override
  String get openFileInAppFailed => '이 앱에서 파일을 열 수 없습니다';

  @override
  String get compressionLabel => '압축';

  @override
  String get compressedSuccessfully => '압축 완료';

  @override
  String get imagesConvertedSuccessfully => '이미지 변환 완료';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileType 이름을 변경할 수 없습니다';
  }

  @override
  String get saveChanges => '변경 사항 저장';

  @override
  String get addPages => '페이지 추가';

  @override
  String pageNumber(int number) {
    return '$number페이지';
  }

  @override
  String get couldNotAccessStorage => '저장소에 액세스할 수 없습니다.';

  @override
  String get pdfNoLongerAvailable => '이 PDF는 더 이상 사용할 수 없습니다.';

  @override
  String get unableToOpenThisPdf => '이 PDF를 열 수 없습니다.';

  @override
  String get storageAccessNeededToShowPdfs => 'PDF를 표시하려면 저장소 액세스 권한이 필요합니다';

  @override
  String get noPdfFilesFound => 'PDF 파일을 찾을 수 없습니다';

  @override
  String get noMatchingPdfsFound => '일치하는 PDF 파일을 찾을 수 없습니다';

  @override
  String get addedToBookmark => '북마크에 추가됨';

  @override
  String get removedFromBookmark => '북마크에서 삭제됨';

  @override
  String get removeBookmark => '북마크 삭제';

  @override
  String get pageByPageHorizontal => '페이지별 - 가로';

  @override
  String get pageByPageVertical => '페이지별 - 세로';

  @override
  String get continuousHorizontal => '연속 - 가로';

  @override
  String get continuousVerticalDefault => '연속 - 세로(기본값)';

  @override
  String get unableToSharePdf => '이 PDF를 공유할 수 없습니다.';

  @override
  String get unableToPrintPdf => '이 PDF를 인쇄할 수 없습니다.';

  @override
  String get pdfCompressedSavedDownloads => 'PDF가 압축되어 Downloads에 저장되었습니다.';

  @override
  String get couldNotSaveCompressedPdf => '압축된 PDF를 저장할 수 없습니다.';

  @override
  String get couldNotChooseUnusedFilename => '사용되지 않은 출력 파일 이름을 선택할 수 없습니다.';

  @override
  String get couldNotSafelyCompressPdf =>
      '이 PDF를 안전하게 압축할 수 없습니다. 원본 파일은 변경되지 않았습니다.';

  @override
  String get wordFileAlreadyExists => '같은 이름의 Word 파일이 이미 있습니다. 다른 이름을 선택하세요.';

  @override
  String get couldNotSaveWordFile => 'Word 파일을 저장할 수 없습니다. 다시 시도하세요.';

  @override
  String get savedDocxCouldNotBeVerified => '저장된 DOCX를 확인할 수 없습니다.';

  @override
  String get notEnoughStorageForWord => 'Word 문서를 만들 저장 공간이 부족합니다.';

  @override
  String get pdfToWordConversionFailed => 'PDF를 Word로 변환하지 못했습니다.';

  @override
  String get couldNotReadPdfForWord =>
      '이 PDF를 읽을 수 없습니다. 파일이 손상되었거나 암호로 보호되어 있을 수 있습니다.';

  @override
  String get convertingToWord => 'Word로 변환 중...';

  @override
  String get enterPageNumberToJump => '이동할 페이지 번호 입력';

  @override
  String pageNumberRange(int count) {
    return '페이지 번호 입력(1~$count):';
  }

  @override
  String get readingLayoutAndAppearance => '읽기 레이아웃 및 모양';

  @override
  String get compressionNoReduction =>
      '파일 크기가 충분히 줄어들지 않았습니다. PDF가 이미 최적화되었거나 지원되지 않는 기능을 포함할 수 있습니다. 원본 파일은 변경되지 않았습니다.';

  @override
  String get pptSlidesExportNotice =>
      '슬라이드는 렌더링된 이미지로 내보내집니다. PDF의 텍스트는 선택할 수 없습니다.';

  @override
  String get couldNotReadPresentation => '선택한 프레젠테이션을 읽을 수 없습니다.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      '암호로 보호된 프레젠테이션은 변환할 수 없습니다.';

  @override
  String get couldNotConvertPresentation => '이 프레젠테이션을 변환할 수 없습니다. 다시 시도하세요.';

  @override
  String get convertingToPdf => 'PDF로 변환 중...';

  @override
  String get enterSlideNumberToJump => '이동할 슬라이드 번호 입력';

  @override
  String slideNumberRange(int count) {
    return '슬라이드 번호 입력(1~$count):';
  }

  @override
  String get unableToReadTextFile => '이 텍스트 파일을 읽을 수 없습니다.';

  @override
  String get continuousVertical => '연속 - 세로';

  @override
  String get unableToReadRtfFile => '이 RTF 파일을 읽을 수 없습니다.';

  @override
  String get wordViewerPdfExportNotice =>
      '이 뷰어는 렌더링된 페이지를 내보냅니다. PDF의 텍스트는 선택할 수 없습니다.';

  @override
  String get couldNotReadWordDocument => '선택한 Word 문서를 읽을 수 없습니다.';

  @override
  String get passwordProtectedWordCannotConvert =>
      '암호로 보호된 Word 문서는 변환할 수 없습니다.';

  @override
  String get couldNotConvertWordDocument => '이 Word 문서를 변환할 수 없습니다. 다시 시도하세요.';

  @override
  String galleryImageCount(int count) {
    return '이미지 수: $count';
  }

  @override
  String selectedItemCount(int count) {
    return '선택됨: $count';
  }

  @override
  String numberedSignature(int number) {
    return '서명 $number';
  }

  @override
  String get createNewSignature => '새 서명 만들기';

  @override
  String get templateBlank => '빈 페이지';

  @override
  String get templateCornell => '코넬';

  @override
  String get templateNotes => '노트';

  @override
  String get paperLetter => '레터';

  @override
  String get paperLegal => '리걸';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => '페이지 수 줄이기';

  @override
  String get increasePageCount => '페이지 수 늘리기';

  @override
  String imageOfTotal(int current, int total) {
    return '이미지 $current / $total';
  }

  @override
  String get filterOriginal => '원본';

  @override
  String get filterAuto => '자동';

  @override
  String get filterDocs => '문서';

  @override
  String get filterColor => '색상';

  @override
  String get filterImage => '이미지';

  @override
  String get filterSuper => '슈퍼';

  @override
  String get filterEnhance => '향상';

  @override
  String get filterEnhance2 => '향상 2';

  @override
  String get filterBlackWhite => '흑백';

  @override
  String get filterBlackWhite2 => '흑백 2';

  @override
  String get filterGray => '회색';

  @override
  String get filterInvert => '반전';

  @override
  String get couldNotProcessImage => '이 이미지를 처리할 수 없습니다.';

  @override
  String get couldNotLoadGalleryImages =>
      '이미지를 불러올 수 없습니다. 사진 접근 권한을 확인하고 다시 시도하세요.';

  @override
  String get closeAlbums => '앨범 닫기';

  @override
  String get allImages => '모든 이미지';

  @override
  String get deselectAll => '모두 선택 해제';

  @override
  String get selectAll => '모두 선택';

  @override
  String get noImagesInAlbum => '이 앨범에 이미지가 없습니다';

  @override
  String get deselectImage => '이미지 선택 해제';

  @override
  String get selectImage => '이미지 선택';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => '선택한 페이지 순서가 올바르지 않습니다.';

  @override
  String get couldNotSafelyReorderPdf =>
      '이 PDF의 페이지를 안전하게 재정렬할 수 없습니다. 원본은 변경되지 않았습니다.';

  @override
  String get couldNotSavePdf => 'PDF를 저장할 수 없습니다. 다시 시도하세요.';

  @override
  String brushSizeValue(String size) {
    return '브러시 $size';
  }

  @override
  String eraserSizeValue(String size) {
    return '지우개 $size';
  }

  @override
  String get eraserActive => '지우개 활성화됨';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF 주석을 성공적으로 저장했습니다.';

  @override
  String get addAnnotationBeforeSaving => '저장하기 전에 주석을 추가하세요.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      '주석 편집기가 열려 있는 동안 PDF 페이지가 변경되었습니다.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDF $page페이지를 불러올 수 없습니다.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return '$page페이지를 마무리할 수 없습니다.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      '주석이 있는 PDF를 저장할 수 없습니다. 원본은 변경되지 않았습니다.';

  @override
  String get switchToNavigationMode => '탐색 모드로 전환';

  @override
  String get switchToDrawingMode => '그리기 모드로 전환';

  @override
  String get signatureLabel => '서명';

  @override
  String get checkSymbol => '체크';

  @override
  String get crossSymbol => '엑스 표시';

  @override
  String get squareSymbol => '사각형';

  @override
  String get horizontalLine => '가로선';

  @override
  String get chooseImage => '이미지 선택';

  @override
  String get noGalleryImages => '갤러리에서 이미지를 찾을 수 없습니다.';

  @override
  String get tapToPlaceImage => '이미지를 배치할 위치를 탭하세요';

  @override
  String couldNotOpenImageGallery(String error) {
    return '이미지 갤러리를 열 수 없습니다. $error';
  }

  @override
  String get couldNotAddImage => '이 이미지를 추가할 수 없습니다.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      '이 PDF를 저장할 수 없습니다. 원본은 변경되지 않았습니다.';

  @override
  String get couldNotSaveFilledPdf => '작성한 PDF를 저장할 수 없습니다.';

  @override
  String get selectedPdfUnavailable => '선택한 PDF를 사용할 수 없습니다.';

  @override
  String get invalidAnnotatedPdf => 'PDFium이 유효한 PDF를 만들지 못했습니다.';

  @override
  String get annotatedPdfPageCountInvalid => '주석이 달린 PDF의 페이지 수 검증에 실패했습니다.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      '주석을 추가하기 위해 PDF를 열 수 없습니다. 보호되었거나 손상되었을 수 있습니다.';

  @override
  String get couldNotSaveAnnotatedCopy => 'PDFium이 주석이 달린 사본을 저장하지 못했습니다.';

  @override
  String mergedPdfsNotice(int count) {
    return '표시된 순서대로 PDF $count개를 병합했습니다.';
  }

  @override
  String mergeCount(int count) {
    return '병합 ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'PDF를 두 개 이상 추가하세요';

  @override
  String get unreadablePdf => '읽을 수 없는 PDF';

  @override
  String get readingPdfPages => '페이지 읽는 중…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count페이지',
      one: '1페이지',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists => '같은 이름의 파일이 이미 있습니다. 다시 시도하세요.';

  @override
  String get couldNotSaveMergedPdfDownloads => '병합한 PDF를 다운로드에 저장할 수 없습니다.';

  @override
  String get couldNotReadPdfsForMerge =>
      '하나 이상의 PDF를 읽을 수 없습니다. 손상되었거나 암호로 보호되어 있을 수 있습니다.';

  @override
  String get selectValidPdfs => '유효한 PDF를 선택하세요.';

  @override
  String get selectAtLeastTwoPdfsToMerge => '병합할 PDF 파일을 두 개 이상 선택하세요.';

  @override
  String get pdfSelectedMoreThanOnce => '같은 PDF가 여러 번 선택되었습니다.';

  @override
  String get invalidMergedPdf => '병합한 문서가 유효한 PDF가 아닙니다.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name”에 읽을 수 있는 페이지가 없습니다.';
  }

  @override
  String get editText => '텍스트 편집';

  @override
  String get scanningPdfForEditableText => 'PDF에서 편집 가능한 텍스트 검색 중…';

  @override
  String continueWithCount(int count) {
    return '계속 ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      '이 PDF를 열 수 없습니다. 손상되었거나 암호로 보호되어 있을 수 있습니다.';

  @override
  String get outputFilenameAlreadyUsed => '다른 출력에서 이 파일 이름을 이미 사용하고 있습니다.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PDF $count개를 만들고 다운로드에 저장했습니다.',
      one: 'PDF 1개를 만들고 다운로드에 저장했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => '같은 이름의 파일이 이미 있습니다.';

  @override
  String get couldNotSaveSplitPdfsDownloads => '분할한 PDF를 다운로드에 저장할 수 없습니다.';

  @override
  String get couldNotSplitPdf => 'PDF를 분할할 수 없습니다. 손상되었거나 보호된 파일일 수 있습니다.';

  @override
  String get invalidSelectedPageNumber => '선택한 페이지 번호 중 하나가 잘못되었습니다.';

  @override
  String get invalidExtractedPdf => '추출한 문서가 유효한 PDF가 아닙니다.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '출력 PDF $completed개가 이미 다운로드에 저장되었습니다.',
      one: '출력 PDF 1개가 이미 다운로드에 저장되었습니다.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return '페이지: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => '선택한 출력 PDF가 없습니다';

  @override
  String creatingPdfProgress(int completed, int total) {
    return '생성 중 $completed/$total';
  }

  @override
  String splitCount(int count) {
    return '분할 ($count)';
  }

  @override
  String get couldNotLoadPdfPages => '이 PDF의 페이지를 불러올 수 없습니다.';

  @override
  String get couldNotSaveExtractedPdfDownloads => '추출한 PDF를 다운로드에 저장할 수 없습니다.';

  @override
  String get couldNotExtractPdfPages => '해당 PDF 페이지를 추출할 수 없습니다.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name에서 선택한 페이지 $count개를 추출했습니다.',
      one: '$name에서 선택한 페이지 1개를 추출했습니다.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      '이 PDF를 열 수 없습니다. 손상되었거나 보호된 파일일 수 있습니다.';

  @override
  String get decreaseSplitCount => 'PDF 수 줄이기';

  @override
  String get increaseSplitCount => 'PDF 수 늘리기';

  @override
  String get wordDocumentLabel => 'Word 문서';

  @override
  String get imagesLabel => '이미지';

  @override
  String get editOrDeleteTextBeforeSaving => '저장하기 전에 텍스트를 편집하거나 삭제하세요.';

  @override
  String get editedPdfPageCountInvalid => '편집한 PDF의 페이지 수 검증에 실패했습니다.';

  @override
  String get pdfCouldNotOpenForTextEditing => '텍스트 편집을 위해 이 PDF를 열 수 없습니다.';

  @override
  String get couldNotSaveEditedPdf => '편집한 PDF를 저장할 수 없습니다.';

  @override
  String get convertAction => '변환';

  @override
  String get converting => '변환 중…';

  @override
  String convertSelectedCount(int count) {
    return '변환 ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return '$total페이지 중 $current페이지 변환 중';
  }

  @override
  String get couldNotConvertPdf => '이 PDF를 변환할 수 없습니다. 다시 시도하세요.';

  @override
  String get couldNotSaveConvertedImages => '변환한 이미지를 저장할 수 없습니다.';

  @override
  String get imageAlreadyExistsDownloads => '다운로드에 같은 이름의 이미지가 이미 있습니다.';

  @override
  String get selectAtLeastOnePdfPage => 'PDF 페이지를 하나 이상 선택하세요.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDF의 $page페이지를 렌더링할 수 없습니다.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDF의 $page페이지를 인코딩할 수 없습니다.';
  }

  @override
  String get presentationUnavailable => '이 프레젠테이션을 사용할 수 없습니다.';

  @override
  String get unableToOpenPresentation => '이 프레젠테이션을 열 수 없습니다.';

  @override
  String get storageAccessNeededToShowPresentations =>
      '프레젠테이션을 표시하려면 저장소 접근 권한이 필요합니다';

  @override
  String get noPowerPointFilesFound => 'PowerPoint 파일을 찾을 수 없습니다';

  @override
  String get noMatchingPresentationsFound => '일치하는 프레젠테이션이 없습니다';

  @override
  String get noCameraAvailable => '사용할 수 있는 카메라가 없습니다.';

  @override
  String get otherCameraUnavailable => '다른 카메라를 사용할 수 없습니다.';

  @override
  String get couldNotSwitchCamera => '카메라를 전환할 수 없습니다. 다시 시도하세요.';

  @override
  String get flashUnavailable => '플래시를 사용할 수 없습니다.';

  @override
  String get couldNotCaptureImage => '이미지를 촬영할 수 없습니다. 다시 시도하세요.';

  @override
  String get captureAtLeastOneImage => '먼저 이미지를 하나 이상 촬영하세요.';

  @override
  String get couldNotContinueWithImages => '이 이미지로 계속할 수 없습니다.';

  @override
  String get scannedPages => '스캔한 페이지';

  @override
  String get closeCamera => '카메라 닫기';

  @override
  String get turnFlashOff => '플래시 끄기';

  @override
  String get turnFlashOn => '플래시 켜기';

  @override
  String get hideGrid => '격자 숨기기';

  @override
  String get showGrid => '격자 표시';

  @override
  String get switchCamera => '카메라 전환';

  @override
  String get capturePage => '페이지 촬영';

  @override
  String get editSelectedText => '선택한 텍스트 편집';

  @override
  String get deleteSelectedText => '선택한 텍스트 삭제';

  @override
  String get couldNotExportTextOverlay => '텍스트 레이어를 내보낼 수 없습니다.';

  @override
  String get wordDocumentUnavailable => '이 Word 문서를 사용할 수 없습니다.';

  @override
  String get unableToOpenWordDocument => '이 Word 문서를 열 수 없습니다.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Word 문서를 표시하려면 저장소 접근 권한이 필요합니다';

  @override
  String get noWordDocumentsFound => 'Word 문서를 찾을 수 없습니다';

  @override
  String get noMatchingWordDocumentsFound => '일치하는 Word 문서를 찾을 수 없습니다';

  @override
  String permissionRequiredBody(String appName) {
    return '기기에서 문서를 읽고 편집하려면 $appName에 모든 파일에 대한 액세스를 허용하세요.';
  }

  @override
  String get feedbackEmailSubject => '피드백 또는 제안 - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => '휴지통으로 이동할까요?';

  @override
  String recycleBinRetentionMessage(int days) {
    return '휴지통으로 이동한 파일은 $days일 동안 보관됩니다.';
  }

  @override
  String get moveToRecycleBin => '휴지통으로 이동';

  @override
  String get deletePermanently => '영구 삭제';

  @override
  String get recycleBinEmptyTitle => '휴지통이 비어 있습니다';

  @override
  String get recycleBinEmptyDescription => '30일 이내에 삭제된 파일은 휴지통에서 복원할 수 있습니다';

  @override
  String get movedToRecycleBin => '휴지통으로 이동했습니다';

  @override
  String get fileDeletedPermanently => '파일이 영구 삭제되었습니다';

  @override
  String get couldNotMoveToRecycleBin => '파일을 휴지통으로 이동하지 못했습니다.';

  @override
  String get couldNotDeleteFile => '파일을 삭제하지 못했습니다.';

  @override
  String get deletePermanentlyConfirmMessage => '이 파일은 영구적으로 삭제되며 복구할 수 없습니다.';

  @override
  String recycleBinDaysLeft(int days) {
    return '$days일 남음';
  }

  @override
  String deletedOnDate(String date) {
    return '$date에 삭제됨';
  }

  @override
  String get deleteConfirmTitle => '정말 삭제하시겠습니까?';

  @override
  String get deleteConfirmMessage => '한 번 삭제하면 파일을 복원할 수 없습니다.';

  @override
  String get restore => '복원';

  @override
  String filesRestoredCount(int count) {
    return '파일 $count개 복원됨';
  }

  @override
  String filesDeletedCount(int count) {
    return '파일 $count개 영구 삭제됨';
  }

  @override
  String get couldNotRestoreFile => '파일을 복원하지 못했습니다.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return '휴지통의 파일은 $days일 후 영구적으로 삭제됩니다.';
  }
}
