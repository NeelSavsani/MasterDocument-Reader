// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get cancel => 'Hủy';

  @override
  String get apply => 'Áp dụng';

  @override
  String get save => 'Lưu';

  @override
  String get done => 'Xong';

  @override
  String get create => 'Tạo';

  @override
  String get next => 'Tiếp';

  @override
  String get start => 'Bắt đầu';

  @override
  String get back => 'Quay lại';

  @override
  String get close => 'Đóng';

  @override
  String get clear => 'Xóa';

  @override
  String get retry => 'Thử lại';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get open => 'Mở';

  @override
  String get share => 'Chia sẻ';

  @override
  String get details => 'Chi tiết';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get redo => 'Làm lại';

  @override
  String get delete => 'Xóa';

  @override
  String get duplicate => 'Nhân đôi';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get copy => 'Sao chép';

  @override
  String get rotate => 'Xoay';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get discard => 'Bỏ qua';

  @override
  String get keepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get gotIt => 'Đã hiểu';

  @override
  String get allow => 'Cho phép';

  @override
  String get openSettings => 'Mở Cài đặt';

  @override
  String get moreOptions => 'Tùy chọn khác';

  @override
  String get exitPrompt => 'Bạn có chắc chắn muốn thoát không?';

  @override
  String get permissionRequiredTitle => 'Cần cấp quyền';

  @override
  String get permissionRequiredBodyBefore =>
      'Để đọc và chỉnh sửa tài liệu trên thiết bị của bạn, vui lòng cho phép ';

  @override
  String get permissionRequiredBodyAfter => ' truy cập tất cả tệp của bạn';

  @override
  String get couldNotOpenPermissionSettings =>
      'Không thể mở cài đặt quyền của Android';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get searchLanguages => 'Tìm ngôn ngữ';

  @override
  String get confirmLanguage => 'Xác nhận ngôn ngữ';

  @override
  String get applyLanguage => 'Áp dụng';

  @override
  String get systemDefault => 'Mặc định';

  @override
  String get systemDefaultSubtitle => 'Dùng ngôn ngữ hệ thống';

  @override
  String get currentlyApplied => 'Hiện tại';

  @override
  String get noMatchingLanguages => 'Không tìm thấy ngôn ngữ phù hợp';

  @override
  String get translationComplete => 'Dịch đầy đủ';

  @override
  String get translationPartial => 'Dịch một phần (dự phòng tiếng Anh)';

  @override
  String get translationAwaiting => 'Tiếng Anh dự phòng (chờ dịch)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Chưa có bản dịch đầy đủ cho $language. Giao diện ứng dụng sẽ dùng tiếng Anh cho đến khi bản dịch được thêm.';
  }

  @override
  String get allFiles => 'Tất cả tệp';

  @override
  String get directories => 'Thư mục';

  @override
  String get settings => 'Cài đặt';

  @override
  String get converterSection => 'Trình chuyển đổi';

  @override
  String get toolsSection => 'Công cụ';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString tệp';
  }

  @override
  String get accessNeeded => 'Cần quyền truy cập';

  @override
  String get waitingForStorageAccess => 'Đang chờ quyền truy cập bộ nhớ…';

  @override
  String get allowStorageAccessToCount => 'Cho phép truy cập bộ nhớ để đếm tệp';

  @override
  String get cameraPermissionRequired => 'Cần quyền máy ảnh';

  @override
  String get cameraPermissionMessage =>
      'Cho phép quyền máy ảnh trong Cài đặt để quét tài liệu.';

  @override
  String get cameraAccessNeeded =>
      'Cần quyền truy cập máy ảnh để quét tài liệu.';

  @override
  String get couldNotOpenCamera => 'Không thể mở máy ảnh. Vui lòng thử lại.';

  @override
  String get categoryAll => 'Tất cả';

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
  String get categoryBookmark => 'Dấu trang';

  @override
  String get categoryRecent => 'Gần đây';

  @override
  String get toolImageToPdf => 'Ảnh sang PDF';

  @override
  String get toolScanToPdf => 'Quét sang PDF';

  @override
  String get toolCreatePdf => 'Tạo PDF';

  @override
  String get toolPdfToWord => 'PDF sang Word';

  @override
  String get toolWordToPdf => 'Word sang PDF';

  @override
  String get toolPdfToImage => 'PDF sang Ảnh';

  @override
  String get toolPptToPdf => 'PPT sang PDF';

  @override
  String get toolEditText => 'Sửa văn bản';

  @override
  String get toolAnnotatePdf => 'Chú thích PDF';

  @override
  String get toolAddText => 'Thêm văn bản';

  @override
  String get toolFillSignPdf => 'Điền & Ký PDF';

  @override
  String get toolMergePdf => 'Gộp PDF';

  @override
  String get toolSplitPdf => 'Tách PDF';

  @override
  String get toolManagePages => 'Quản lý trang';

  @override
  String get toolCompressPdf => 'Nén PDF';

  @override
  String get toolRecycleBin => 'Thùng rác';

  @override
  String get sortFiles => 'Sắp xếp tệp';

  @override
  String get sortBy => 'Sắp xếp theo';

  @override
  String get sortOrder => 'Thứ tự';

  @override
  String get sortName => 'Tên';

  @override
  String get sortDate => 'Ngày';

  @override
  String get sortFileSize => 'Kích thước tệp';

  @override
  String get sortFileType => 'Loại tệp';

  @override
  String get sortAscending => 'Tăng dần';

  @override
  String get sortDescending => 'Giảm dần';

  @override
  String get storageAccessNeededToShowFiles =>
      'Cần quyền truy cập bộ nhớ để hiển thị tệp';

  @override
  String get waitingForAccess => 'Đang chờ quyền truy cập…';

  @override
  String get allowStorageAccess => 'Cho phép truy cập bộ nhớ';

  @override
  String get noRecentFiles => 'Không có tệp gần đây';

  @override
  String get noBookmarkedFiles => 'Không có tệp dấu trang';

  @override
  String noCategoryFilesFound(String category) {
    return 'Không tìm thấy tệp $category';
  }

  @override
  String get searchForFiles => 'Tìm kiếm tệp...';

  @override
  String get clearSearch => 'Xóa tìm kiếm';

  @override
  String get storageAccessNeededToSearch =>
      'Cần quyền truy cập bộ nhớ để tìm kiếm tệp';

  @override
  String get noFilesFound => 'Không tìm thấy tệp nào';

  @override
  String get noMatchingFiles => 'Không có tệp phù hợp';

  @override
  String get searchFolders => 'Tìm thư mục';

  @override
  String get internalStorage => 'Bộ nhớ trong';

  @override
  String get storageAccessNeededDirectories =>
      'Cần quyền truy cập bộ nhớ để hiển thị thư mục';

  @override
  String get noMatchingFoldersOrFiles => 'Không có thư mục hoặc tệp phù hợp';

  @override
  String get emptyDirectory => 'Không có thư mục hoặc tài liệu nào ở đây';

  @override
  String get generalSection => 'Chung';

  @override
  String get othersSection => 'Khác';

  @override
  String get appTheme => 'Giao diện ứng dụng';

  @override
  String get appLanguage => 'Ngôn ngữ ứng dụng';

  @override
  String get rateUs => 'Đánh giá chúng tôi';

  @override
  String get feedbackOrSuggestions => 'Phản hồi hoặc Đề xuất';

  @override
  String get moreApps => 'Thêm ứng dụng';

  @override
  String get privacyAndPolicy => 'Quyền riêng tư & Chính sách';

  @override
  String get shareApp => 'Chia sẻ ứng dụng';

  @override
  String get searchSettings => 'Tìm cài đặt...';

  @override
  String get closeSearch => 'Đóng tìm kiếm';

  @override
  String get noMatchingSettings => 'Không có cài đặt phù hợp';

  @override
  String get themeSystemDefault => 'Mặc định hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get applyTheme => 'Áp dụng giao diện';

  @override
  String get unableOpenFileAccessSettings =>
      'Không thể mở cài đặt quyền truy cập tệp Android.';

  @override
  String get noEmailAppAvailable =>
      'Không có ứng dụng email khả dụng trên thiết bị này.';

  @override
  String get unableOpenEmailApp => 'Không thể mở ứng dụng email.';

  @override
  String get selectAFile => 'Chọn tệp';

  @override
  String get searchPdfs => 'Tìm PDF';

  @override
  String get searchWordDocuments => 'Tìm tài liệu Word';

  @override
  String get searchPowerPointFiles => 'Tìm tệp PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Không thể truy cập tệp trên thiết bị.';

  @override
  String get couldNotScanEditableText =>
      'Không thể quét PDF này để tìm văn bản chỉnh sửa được.';

  @override
  String get noEditingTextFound =>
      'Không tìm thấy văn bản để chỉnh sửa. Vui lòng chọn tệp khác';

  @override
  String get couldNotOpenManagePages =>
      'Không thể mở PDF này để quản lý trang.';

  @override
  String get couldNotOpenAnnotate => 'Không thể mở PDF này để chú thích.';

  @override
  String get couldNotOpenFillSign => 'Không thể mở PDF này để điền và ký.';

  @override
  String get couldNotOpenAddText => 'Không thể mở PDF này để chỉnh sửa.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Các trang PDF đã được cập nhật và lưu vào Tải xuống.';

  @override
  String get fileName => 'Tên tệp';

  @override
  String get enterFileName => 'Nhập tên tệp';

  @override
  String get validPdfFilename => 'Nhập tên tệp PDF hợp lệ.';

  @override
  String get clearFilename => 'Xóa tên tệp';

  @override
  String get pageSize => 'Khổ trang';

  @override
  String get pageColor => 'Màu trang';

  @override
  String get orientation => 'Hướng trang';

  @override
  String get pageCount => 'Số trang';

  @override
  String get portrait => 'Dọc';

  @override
  String get landscape => 'Ngang';

  @override
  String get addPage => 'Thêm trang';

  @override
  String get addText => 'Thêm chữ';

  @override
  String get addImage => 'Thêm ảnh';

  @override
  String get annotate => 'Chú thích';

  @override
  String get fillAndSign => 'Điền & Ký';

  @override
  String get closeEditor => 'Đóng trình chỉnh sửa';

  @override
  String get help => 'Trợ giúp';

  @override
  String get createPdf => 'Tạo PDF';

  @override
  String get addSelectedImages => 'Thêm ảnh đã chọn';

  @override
  String get useSignature => 'Dùng chữ ký';

  @override
  String get tapToAddSymbol => 'Chạm vào bất kỳ đâu để thêm ký hiệu';

  @override
  String get textCopied => 'Đã sao chép văn bản vào khay nhớ tạm';

  @override
  String get pdfEditedSuccessfully => 'Đã chỉnh sửa PDF thành công';

  @override
  String get pdfFilledSignedSuccessfully => 'Đã điền và ký PDF thành công';

  @override
  String get enterText => 'Nhập văn bản';

  @override
  String get autoFit => 'Tự động vừa';

  @override
  String get bold => 'Đậm';

  @override
  String get italic => 'Nghiêng';

  @override
  String get underline => 'Gạch chân';

  @override
  String get strikethrough => 'Gạch ngang';

  @override
  String get chooseColor => 'Chọn màu';

  @override
  String get useColor => 'Dùng màu';

  @override
  String get customColor => 'Màu tùy chỉnh';

  @override
  String get eraser => 'Tẩy';

  @override
  String get clearAnnotationsOnPage => 'Xóa tất cả chú thích trên trang này';

  @override
  String get smallSize => 'Kích thước nhỏ';

  @override
  String get mediumSize => 'Kích thước vừa';

  @override
  String get largeSize => 'Kích thước lớn';

  @override
  String get lowQuality => 'Chất lượng thấp';

  @override
  String get goodQuality => 'Chất lượng tốt';

  @override
  String get bestQuality => 'Chất lượng cao nhất';

  @override
  String get customRange => 'Phạm vi tùy chỉnh';

  @override
  String get customRangeSubtitle => 'Tách theo phạm vi trang tùy chỉnh';

  @override
  String get fixedRange => 'Phạm vi cố định';

  @override
  String get fixedRangeSubtitle => 'Tách theo khoảng trang cố định';

  @override
  String get addPdfs => 'Thêm PDF';

  @override
  String removeItem(String name) {
    return 'Xóa $name';
  }

  @override
  String get removeOutput => 'Xóa kết quả';

  @override
  String get editFilename => 'Sửa tên tệp';

  @override
  String renameType(String fileType) {
    return 'Đổi tên $fileType';
  }

  @override
  String get backToDashboard => 'Quay lại bảng điều khiển';

  @override
  String get viewLocally => 'Xem cục bộ';

  @override
  String get compress => 'Nén';

  @override
  String get compressingPdf => 'Đang nén PDF...';

  @override
  String get convertToWord => 'Chuyển sang Word';

  @override
  String get convertToPdf => 'Chuyển sang PDF';

  @override
  String get viewOptions => 'Tùy chọn xem';

  @override
  String get goToPage => 'Đi tới trang';

  @override
  String get printAction => 'In';

  @override
  String get presentInFullscreen => 'Trình chiếu toàn màn hình';

  @override
  String get exitPresentation => 'Thoát trình chiếu';

  @override
  String get searchInDocument => 'Tìm trong tài liệu';

  @override
  String get searchInPdf => 'Tìm trong PDF';

  @override
  String get searchInPresentation => 'Tìm trong bản trình chiếu';

  @override
  String get storagePath => 'Đường dẫn lưu trữ';

  @override
  String get lastModified => 'Sửa đổi lần cuối';

  @override
  String get lastViewed => 'Xem lần cuối';

  @override
  String get unableToOpenFile => 'Không thể mở tệp này.';

  @override
  String get unableToShareFile => 'Không thể chia sẻ tệp này.';

  @override
  String get unableToUpdateBookmark => 'Không thể cập nhật dấu trang.';

  @override
  String get sharingNotAvailable =>
      'Tính năng chia sẻ không khả dụng trên thiết bị này.';

  @override
  String get printingNotAvailablePdf => 'In PDF khả dụng trên Android.';

  @override
  String get sharingNotAvailablePdf => 'Chia sẻ PDF khả dụng trên Android.';

  @override
  String get printingNotAvailableExcel => 'Chưa hỗ trợ in tệp Excel.';

  @override
  String get printingNotAvailablePpt => 'Chưa hỗ trợ in tệp PowerPoint.';

  @override
  String get printingNotAvailableTxt => 'Chưa hỗ trợ in tệp văn bản.';

  @override
  String get printingNotAvailableWord => 'Chưa hỗ trợ in tài liệu Word.';

  @override
  String get couldNotSaveConvertedPdf => 'Không thể lưu PDF đã chuyển đổi.';

  @override
  String get crop => 'Cắt';

  @override
  String get doodle => 'Vẽ tự do';

  @override
  String get textTool => 'Văn bản';

  @override
  String get leftLabel => 'Trái';

  @override
  String get rightLabel => 'Phải';

  @override
  String get removePage => 'Xóa trang';

  @override
  String addPagesCount(int count) {
    return 'Thêm $count trang';
  }

  @override
  String get couldNotLoadImage => 'Không thể tải ảnh này.';

  @override
  String get couldNotCropImages => 'Không thể cắt các ảnh đã chọn.';

  @override
  String get couldNotExportDoodle => 'Không thể xuất hình vẽ.';

  @override
  String get couldNotFinishProcessingImages => 'Không thể hoàn tất xử lý ảnh.';

  @override
  String get couldNotOpenDoodleEditor => 'Không thể mở trình vẽ.';

  @override
  String get couldNotOpenTextEditor => 'Không thể mở trình chỉnh sửa văn bản.';

  @override
  String get brushSize => 'Kích thước cọ';

  @override
  String get createSignature => 'Tạo chữ ký';

  @override
  String get discardChangesTitle => 'Hủy thay đổi?';

  @override
  String get unsavedEditsMessage => 'Các chỉnh sửa tài liệu chưa được lưu.';

  @override
  String get splitMethod => 'Phương thức tách';

  @override
  String get intervalSettings => 'Cài đặt khoảng';

  @override
  String get convertedSuccessfully => 'Đã chuyển đổi thành công';

  @override
  String get continueAction => 'Tiếp tục';

  @override
  String get selectPages => 'Chọn trang';

  @override
  String get applyToAll => 'Áp dụng cho tất cả';

  @override
  String get tapToEnter => 'Chạm để nhập';

  @override
  String get opacity => 'Độ mờ';

  @override
  String get fontSize => 'Cỡ chữ';

  @override
  String get selectedImagesLabel => 'Ảnh đã chọn:';

  @override
  String get brushTool => 'Cọ vẽ';

  @override
  String get lineTool => 'Đường thẳng';

  @override
  String get arrowTool => 'Mũi tên';

  @override
  String get rectangleTool => 'Hình chữ nhật';

  @override
  String get roundedRectangleTool => 'Hình chữ nhật bo góc';

  @override
  String get circleTool => 'Hình tròn';

  @override
  String get starTool => 'Ngôi sao';

  @override
  String get triangleTool => 'Hình tam giác';

  @override
  String get sizeLabel => 'Kích thước';

  @override
  String get pdfNameAlreadyExists =>
      'Đã có PDF với tên này. Hãy chọn tên khác.';

  @override
  String get longPressToSort => 'Nhấn giữ để sắp xếp thủ công';

  @override
  String get keepOnePage => 'Giữ lại ít nhất một trang để lưu PDF.';

  @override
  String get addOneImage => 'Thêm ít nhất một ảnh để tạo PDF.';

  @override
  String get chooseAlbum => 'Chọn album';

  @override
  String get editorTips => 'Mẹo sử dụng trình chỉnh sửa';

  @override
  String get editorTipsDescription =>
      'Dùng thanh công cụ để thêm văn bản, hình ảnh, chú thích tự do hoặc chữ ký. Chạm vào đối tượng để chọn, kéo để di chuyển và dùng tay nắm ở góc để đổi kích thước. Hoàn tác và làm lại nằm trên thanh trên cùng. Xác nhận để tạo PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Trang $current/$total';
  }

  @override
  String get tapToEdit => 'Chạm để chỉnh sửa';

  @override
  String imagesGenerated(int count) {
    return 'Đã tạo $count ảnh';
  }

  @override
  String get wordConversionDisclaimer =>
      'Văn bản và đoạn văn đã được chuyển đổi trên thiết bị này. Hình ảnh và bố cục phức tạp có thể khác.';

  @override
  String renameFileType(String fileType) {
    return 'Đổi tên $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'Đã tiết kiệm $size';
  }

  @override
  String get noSpaceSaved => 'Không tiết kiệm dung lượng';

  @override
  String reductionPercent(String percent) {
    return 'Giảm $percent%';
  }

  @override
  String get outputLargerThanOriginal => 'Tệp đầu ra lớn hơn bản gốc';

  @override
  String get outputUnchanged => 'Kích thước đầu ra không đổi';

  @override
  String get originalPdfLabel => 'PDF gốc';

  @override
  String get originalSizeLabel => 'Kích thước gốc';

  @override
  String get compressedSizeLabel => 'Kích thước đã nén';

  @override
  String get spaceSavedLabel => 'Dung lượng đã tiết kiệm';

  @override
  String get reductionLabel => 'Mức giảm';

  @override
  String get convertedImagePreview => 'Xem trước ảnh đã chuyển đổi';

  @override
  String get sourcePdfPreview => 'Xem trước PDF nguồn';

  @override
  String fileTypeRenamed(String fileType) {
    return 'Đã đổi tên $fileType thành công';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Đã có $fileType với tên này';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'Không tìm thấy $fileType đã tạo';
  }

  @override
  String get pdfHasNoPages => 'PDF không có trang nào';

  @override
  String get pdfPreviewRenderFailed => 'Không thể hiển thị bản xem trước PDF';

  @override
  String get pdfPreviewEncodeFailed => 'Không thể mã hóa bản xem trước PDF';

  @override
  String get invalidFileNameCharacters => 'Tên tệp chứa ký tự không hợp lệ';

  @override
  String get renameUnavailable => 'Không thể đổi tên trên thiết bị này';

  @override
  String get pdfUnavailable => 'Không có tệp PDF';

  @override
  String get downloadsUnavailable => 'Không thể mở Tải xuống';

  @override
  String get fileManagerUnavailable =>
      'Trình quản lý tệp không khả dụng trên thiết bị này';

  @override
  String get openFileInAppFailed => 'Không thể mở tệp trong ứng dụng này';

  @override
  String get compressionLabel => 'Nén';

  @override
  String get compressedSuccessfully => 'Đã nén thành công';

  @override
  String get imagesConvertedSuccessfully => 'Đã chuyển đổi ảnh thành công';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Không thể đổi tên $fileType';
  }

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get addPages => 'Thêm trang';

  @override
  String pageNumber(int number) {
    return 'Trang $number';
  }

  @override
  String get couldNotAccessStorage => 'Không thể truy cập bộ nhớ.';

  @override
  String get pdfNoLongerAvailable => 'PDF này không còn khả dụng.';

  @override
  String get unableToOpenThisPdf => 'Không thể mở PDF này.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'Cần quyền truy cập bộ nhớ để hiển thị PDF';

  @override
  String get noPdfFilesFound => 'Không tìm thấy tệp PDF nào';

  @override
  String get noMatchingPdfsFound => 'Không tìm thấy tệp PDF phù hợp';

  @override
  String get addedToBookmark => 'Đã thêm vào dấu trang';

  @override
  String get removedFromBookmark => 'Đã xóa khỏi dấu trang';

  @override
  String get removeBookmark => 'Xóa dấu trang';

  @override
  String get pageByPageHorizontal => 'Từng trang - ngang';

  @override
  String get pageByPageVertical => 'Từng trang - dọc';

  @override
  String get continuousHorizontal => 'Liên tục - ngang';

  @override
  String get continuousVerticalDefault => 'Liên tục - dọc (mặc định)';

  @override
  String get unableToSharePdf => 'Không thể chia sẻ PDF này.';

  @override
  String get unableToPrintPdf => 'Không thể in PDF này.';

  @override
  String get pdfCompressedSavedDownloads => 'Đã nén PDF và lưu vào Tải xuống.';

  @override
  String get couldNotSaveCompressedPdf => 'Không thể lưu PDF đã nén.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Không thể chọn tên tệp đầu ra chưa được sử dụng.';

  @override
  String get couldNotSafelyCompressPdf =>
      'Không thể nén PDF này một cách an toàn. Tệp gốc không bị thay đổi.';

  @override
  String get wordFileAlreadyExists =>
      'Đã có tệp Word với tên này. Hãy chọn tên khác.';

  @override
  String get couldNotSaveWordFile =>
      'Không thể lưu tệp Word. Vui lòng thử lại.';

  @override
  String get savedDocxCouldNotBeVerified => 'Không thể xác minh DOCX đã lưu.';

  @override
  String get notEnoughStorageForWord =>
      'Không đủ dung lượng để tạo tài liệu Word.';

  @override
  String get pdfToWordConversionFailed => 'Không thể chuyển đổi PDF sang Word.';

  @override
  String get couldNotReadPdfForWord =>
      'Không thể đọc PDF này. Tệp có thể bị hỏng hoặc được bảo vệ bằng mật khẩu.';

  @override
  String get convertingToWord => 'Đang chuyển đổi sang Word...';

  @override
  String get enterPageNumberToJump => 'Nhập số trang cần chuyển đến';

  @override
  String pageNumberRange(int count) {
    return 'Nhập số trang (từ 1 đến $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Bố cục đọc và giao diện';

  @override
  String get compressionNoReduction =>
      'Không đạt được mức giảm kích thước đáng kể. PDF có thể đã được tối ưu hóa hoặc chứa tính năng không được hỗ trợ. Tệp gốc không bị thay đổi.';

  @override
  String get pptSlidesExportNotice =>
      'Các trang chiếu được xuất thành hình ảnh đã kết xuất. Không thể chọn văn bản trong PDF.';

  @override
  String get couldNotReadPresentation => 'Không thể đọc bản trình bày đã chọn.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Không thể chuyển đổi bản trình bày được bảo vệ bằng mật khẩu.';

  @override
  String get couldNotConvertPresentation =>
      'Không thể chuyển đổi bản trình bày này. Vui lòng thử lại.';

  @override
  String get convertingToPdf => 'Đang chuyển đổi sang PDF...';

  @override
  String get enterSlideNumberToJump => 'Nhập số trang chiếu cần chuyển đến';

  @override
  String slideNumberRange(int count) {
    return 'Nhập số trang chiếu (từ 1 đến $count):';
  }

  @override
  String get unableToReadTextFile => 'Không thể đọc tệp văn bản này.';

  @override
  String get continuousVertical => 'Liên tục - dọc';

  @override
  String get unableToReadRtfFile => 'Không thể đọc tệp RTF này.';

  @override
  String get wordViewerPdfExportNotice =>
      'Trình xem này xuất các trang dưới dạng hình ảnh đã kết xuất. Không thể chọn văn bản trong PDF.';

  @override
  String get couldNotReadWordDocument => 'Không thể đọc tài liệu Word đã chọn.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'Không thể chuyển đổi tài liệu Word được bảo vệ bằng mật khẩu.';

  @override
  String get couldNotConvertWordDocument =>
      'Không thể chuyển đổi tài liệu Word này. Vui lòng thử lại.';

  @override
  String galleryImageCount(int count) {
    return 'Hình ảnh: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Đã chọn: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Chữ ký $number';
  }

  @override
  String get createNewSignature => 'Tạo chữ ký mới';

  @override
  String get templateBlank => 'Trống';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Ghi chú';

  @override
  String get paperLetter => 'Thư';

  @override
  String get paperLegal => 'Pháp lý';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Giảm số trang';

  @override
  String get increasePageCount => 'Tăng số trang';

  @override
  String imageOfTotal(int current, int total) {
    return 'Ảnh $current trên $total';
  }

  @override
  String get filterOriginal => 'Gốc';

  @override
  String get filterAuto => 'Tự động';

  @override
  String get filterDocs => 'Tài liệu';

  @override
  String get filterColor => 'Màu';

  @override
  String get filterImage => 'Ảnh';

  @override
  String get filterSuper => 'Siêu';

  @override
  String get filterEnhance => 'Nâng cao';

  @override
  String get filterEnhance2 => 'Nâng cao 2';

  @override
  String get filterBlackWhite => 'Đen trắng';

  @override
  String get filterBlackWhite2 => 'Đen trắng 2';

  @override
  String get filterGray => 'Xám';

  @override
  String get filterInvert => 'Đảo màu';

  @override
  String get couldNotProcessImage => 'Không thể xử lý ảnh này.';

  @override
  String get couldNotLoadGalleryImages =>
      'Không thể tải ảnh. Hãy kiểm tra quyền truy cập ảnh rồi thử lại.';

  @override
  String get closeAlbums => 'Đóng các album';

  @override
  String get allImages => 'Tất cả ảnh';

  @override
  String get deselectAll => 'Bỏ chọn tất cả';

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get noImagesInAlbum => 'Không có ảnh trong album này';

  @override
  String get deselectImage => 'Bỏ chọn ảnh';

  @override
  String get selectImage => 'Chọn ảnh';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'Thứ tự trang đã chọn không hợp lệ.';

  @override
  String get couldNotSafelyReorderPdf =>
      'Không thể sắp xếp lại PDF này một cách an toàn. Tệp gốc không bị thay đổi.';

  @override
  String get couldNotSavePdf => 'Không thể lưu PDF. Vui lòng thử lại.';

  @override
  String brushSizeValue(String size) {
    return 'Cọ $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Tẩy $size';
  }

  @override
  String get eraserActive => 'Đang dùng công cụ tẩy';

  @override
  String get pdfAnnotatedSuccessfully => 'Đã lưu chú thích PDF thành công.';

  @override
  String get addAnnotationBeforeSaving => 'Hãy thêm chú thích trước khi lưu.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'Các trang PDF đã thay đổi khi trình chỉnh sửa chú thích đang mở.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Không thể tải trang $page của PDF.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Không thể hoàn tất trang $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'Không thể lưu PDF đã chú thích. Tệp gốc không bị thay đổi.';

  @override
  String get switchToNavigationMode => 'Chuyển sang chế độ điều hướng';

  @override
  String get switchToDrawingMode => 'Chuyển sang chế độ vẽ';

  @override
  String get signatureLabel => 'Chữ ký';

  @override
  String get checkSymbol => 'Dấu kiểm';

  @override
  String get crossSymbol => 'Dấu chéo';

  @override
  String get squareSymbol => 'Hình vuông';

  @override
  String get horizontalLine => 'Đường ngang';

  @override
  String get chooseImage => 'Chọn một ảnh';

  @override
  String get noGalleryImages => 'Không tìm thấy ảnh nào trong thư viện.';

  @override
  String get tapToPlaceImage => 'Chạm vào vị trí bất kỳ để đặt ảnh';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Không thể mở thư viện ảnh: $error';
  }

  @override
  String get couldNotAddImage => 'Không thể thêm ảnh này.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'Không thể lưu PDF này. Tệp gốc không bị thay đổi.';

  @override
  String get couldNotSaveFilledPdf => 'Không thể lưu PDF đã điền.';

  @override
  String get selectedPdfUnavailable => 'Không thể truy cập PDF đã chọn.';

  @override
  String get invalidAnnotatedPdf => 'PDFium không tạo được PDF hợp lệ.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'Không xác thực được số trang của PDF có chú thích.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'Không thể mở PDF này để chú thích. Tệp có thể được bảo vệ hoặc bị hỏng.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium không thể lưu bản sao có chú thích.';

  @override
  String mergedPdfsNotice(int count) {
    return 'Đã hợp nhất $count tệp PDF theo thứ tự hiển thị.';
  }

  @override
  String mergeCount(int count) {
    return 'Hợp nhất ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Thêm ít nhất hai tệp PDF';

  @override
  String get unreadablePdf => 'Không đọc được PDF';

  @override
  String get readingPdfPages => 'Đang đọc các trang…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trang',
      one: '1 trang',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists => 'Đã có tệp cùng tên. Hãy thử lại.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'Không thể lưu PDF đã hợp nhất vào Tải xuống.';

  @override
  String get couldNotReadPdfsForMerge =>
      'Không thể đọc một hoặc nhiều tệp PDF. Các tệp có thể bị hỏng hoặc được bảo vệ bằng mật khẩu.';

  @override
  String get selectValidPdfs => 'Chọn các tệp PDF hợp lệ.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Chọn ít nhất hai tệp PDF để hợp nhất.';

  @override
  String get pdfSelectedMoreThanOnce => 'Một tệp PDF đã được chọn nhiều lần.';

  @override
  String get invalidMergedPdf =>
      'Tài liệu đã hợp nhất không phải là PDF hợp lệ.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” không có trang nào đọc được.';
  }

  @override
  String get editText => 'Chỉnh sửa văn bản';

  @override
  String get scanningPdfForEditableText =>
      'Đang quét PDF để tìm văn bản có thể chỉnh sửa…';

  @override
  String continueWithCount(int count) {
    return 'Tiếp tục ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'Không thể mở PDF này. Tệp có thể bị hỏng hoặc được bảo vệ bằng mật khẩu.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Một tệp đầu ra khác đã dùng tên này.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã tạo $count PDF và lưu vào Tải xuống.',
      one: 'Đã tạo 1 PDF và lưu vào Tải xuống.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'Đã có tệp cùng tên.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'Không thể lưu các PDF đã tách vào Tải xuống.';

  @override
  String get couldNotSplitPdf =>
      'Không thể tách PDF. Tệp có thể bị hỏng hoặc được bảo vệ.';

  @override
  String get invalidSelectedPageNumber => 'Một số trang đã chọn không hợp lệ.';

  @override
  String get invalidExtractedPdf =>
      'Tài liệu được trích xuất không phải là PDF hợp lệ.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed PDF đầu ra đã được lưu vào Tải xuống.',
      one: '1 PDF đầu ra đã được lưu vào Tải xuống.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Trang: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'Chưa chọn PDF đầu ra';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Đang tạo $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Tách ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'Không thể tải các trang từ PDF này.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'Không thể lưu PDF đã trích xuất vào Tải xuống.';

  @override
  String get couldNotExtractPdfPages =>
      'Không thể trích xuất các trang PDF đó.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã trích xuất $count trang đã chọn từ $name.',
      one: 'Đã trích xuất 1 trang đã chọn từ $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'Không thể mở PDF này. Tệp có thể bị hỏng hoặc được bảo vệ.';

  @override
  String get decreaseSplitCount => 'Giảm số lượng PDF';

  @override
  String get increaseSplitCount => 'Tăng số lượng PDF';

  @override
  String get wordDocumentLabel => 'tài liệu Word';

  @override
  String get imagesLabel => 'hình ảnh';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Hãy sửa hoặc xóa văn bản trước khi lưu.';

  @override
  String get editedPdfPageCountInvalid =>
      'Không thể xác thực số trang của PDF đã chỉnh sửa.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'Không thể mở PDF này để chỉnh sửa văn bản.';

  @override
  String get couldNotSaveEditedPdf => 'Không thể lưu PDF đã chỉnh sửa.';

  @override
  String get convertAction => 'Chuyển đổi';

  @override
  String get converting => 'Đang chuyển đổi…';

  @override
  String convertSelectedCount(int count) {
    return 'Chuyển đổi ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Đang chuyển đổi trang $current trên $total';
  }

  @override
  String get couldNotConvertPdf =>
      'Không thể chuyển đổi PDF này. Vui lòng thử lại.';

  @override
  String get couldNotSaveConvertedImages =>
      'Không thể lưu các ảnh đã chuyển đổi.';

  @override
  String get imageAlreadyExistsDownloads =>
      'Đã có ảnh mang tên này trong mục Tải xuống.';

  @override
  String get selectAtLeastOnePdfPage => 'Hãy chọn ít nhất một trang PDF.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'Không thể kết xuất trang $page của PDF.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'Không thể mã hóa trang $page của PDF.';
  }

  @override
  String get presentationUnavailable => 'Bản trình chiếu này không khả dụng.';

  @override
  String get unableToOpenPresentation => 'Không thể mở bản trình chiếu này.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'Cần quyền truy cập bộ nhớ để hiển thị các bản trình chiếu';

  @override
  String get noPowerPointFilesFound => 'Không tìm thấy tệp PowerPoint';

  @override
  String get noMatchingPresentationsFound =>
      'Không tìm thấy bản trình chiếu phù hợp';

  @override
  String get noCameraAvailable => 'Không có máy ảnh khả dụng.';

  @override
  String get otherCameraUnavailable => 'Máy ảnh còn lại không khả dụng.';

  @override
  String get couldNotSwitchCamera =>
      'Không thể chuyển máy ảnh. Vui lòng thử lại.';

  @override
  String get flashUnavailable => 'Đèn flash không khả dụng.';

  @override
  String get couldNotCaptureImage => 'Không thể chụp ảnh. Vui lòng thử lại.';

  @override
  String get captureAtLeastOneImage => 'Hãy chụp ít nhất một ảnh trước.';

  @override
  String get couldNotContinueWithImages =>
      'Không thể tiếp tục với các ảnh này.';

  @override
  String get scannedPages => 'Trang đã quét';

  @override
  String get closeCamera => 'Đóng máy ảnh';

  @override
  String get turnFlashOff => 'Tắt đèn flash';

  @override
  String get turnFlashOn => 'Bật đèn flash';

  @override
  String get hideGrid => 'Ẩn lưới';

  @override
  String get showGrid => 'Hiện lưới';

  @override
  String get switchCamera => 'Chuyển máy ảnh';

  @override
  String get capturePage => 'Chụp trang';

  @override
  String get editSelectedText => 'Sửa văn bản đã chọn';

  @override
  String get deleteSelectedText => 'Xóa văn bản đã chọn';

  @override
  String get couldNotExportTextOverlay => 'Không thể xuất lớp văn bản.';

  @override
  String get wordDocumentUnavailable => 'Tài liệu Word này không khả dụng.';

  @override
  String get unableToOpenWordDocument => 'Không thể mở tài liệu Word này.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Cần quyền truy cập bộ nhớ để hiển thị tài liệu Word';

  @override
  String get noWordDocumentsFound => 'Không tìm thấy tài liệu Word';

  @override
  String get noMatchingWordDocumentsFound =>
      'Không tìm thấy tài liệu Word phù hợp';

  @override
  String permissionRequiredBody(String appName) {
    return 'Để đọc và chỉnh sửa tài liệu trên thiết bị, vui lòng cho phép $appName truy cập tất cả tệp của bạn.';
  }

  @override
  String get feedbackEmailSubject =>
      'Phản hồi hoặc đề xuất - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'Chuyển vào Thùng rác?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'Các tệp được chuyển vào Thùng rác sẽ được giữ trong $days ngày.';
  }

  @override
  String get moveToRecycleBin => 'Chuyển vào Thùng rác';

  @override
  String get deletePermanently => 'Xóa vĩnh viễn';

  @override
  String get recycleBinEmptyTitle => 'Thùng rác trống';

  @override
  String get recycleBinEmptyDescription =>
      'Các tệp đã xóa trong vòng 30 ngày có thể được khôi phục từ thùng rác';

  @override
  String get movedToRecycleBin => 'Đã chuyển vào Thùng rác';

  @override
  String get fileDeletedPermanently => 'Đã xóa vĩnh viễn tệp';

  @override
  String get couldNotMoveToRecycleBin => 'Không thể chuyển tệp vào Thùng rác.';

  @override
  String get couldNotDeleteFile => 'Không thể xóa tệp.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'Tệp này sẽ bị xóa vĩnh viễn và không thể khôi phục.';

  @override
  String recycleBinDaysLeft(int days) {
    return 'Còn $days ngày';
  }

  @override
  String deletedOnDate(String date) {
    return 'Đã xóa ngày $date';
  }

  @override
  String get deleteConfirmTitle => 'Bạn có chắc chắn muốn xóa không?';

  @override
  String get deleteConfirmMessage =>
      'Sau khi xóa, tệp sẽ không thể khôi phục được.';

  @override
  String get restore => 'Khôi phục';

  @override
  String filesRestoredCount(int count) {
    return 'Đã khôi phục $count tệp';
  }

  @override
  String filesDeletedCount(int count) {
    return 'Đã xóa vĩnh viễn $count tệp';
  }

  @override
  String get couldNotRestoreFile => 'Không thể khôi phục tệp.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'Các tệp trong thùng rác sẽ bị xóa vĩnh viễn sau $days ngày.';
  }
}
