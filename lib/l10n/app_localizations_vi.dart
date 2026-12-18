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
  String get toolsSection => 'Công cụ';

  @override
  String filesCount(String count) {
    return '$count tệp';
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
}
