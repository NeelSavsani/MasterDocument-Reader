// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'ตกลง';

  @override
  String get yes => 'ใช่';

  @override
  String get no => 'ไม่ใช่';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get apply => 'ใช้งาน';

  @override
  String get save => 'บันทึก';

  @override
  String get done => 'เสร็จสิ้น';

  @override
  String get create => 'สร้าง';

  @override
  String get next => 'ถัดไป';

  @override
  String get start => 'เริ่มต้น';

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get close => 'ปิด';

  @override
  String get clear => 'ล้าง';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get tryAgain => 'ลองใหม่';

  @override
  String get open => 'เปิด';

  @override
  String get share => 'แชร์';

  @override
  String get details => 'รายละเอียด';

  @override
  String get search => 'ค้นหา';

  @override
  String get undo => 'เลิกทำ';

  @override
  String get redo => 'ทำซ้ำ';

  @override
  String get delete => 'ลบ';

  @override
  String get duplicate => 'ทำสำเนา';

  @override
  String get edit => 'แก้ไข';

  @override
  String get copy => 'คัดลอก';

  @override
  String get rotate => 'หมุน';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get discard => 'ละทิ้ง';

  @override
  String get keepEditing => 'แก้ไขต่อ';

  @override
  String get gotIt => 'เข้าใจแล้ว';

  @override
  String get allow => 'อนุญาต';

  @override
  String get openSettings => 'เปิดการตั้งค่า';

  @override
  String get moreOptions => 'ตัวเลือกเพิ่มเติม';

  @override
  String get exitPrompt => 'คุณแน่ใจหรือไม่ว่าต้องการออกจากแอป?';

  @override
  String get permissionRequiredTitle => 'ต้องการสิทธิ์';

  @override
  String get permissionRequiredBodyBefore =>
      'หากต้องการอ่านและแก้ไขเอกสารบนอุปกรณ์ของคุณ โปรดอนุญาตให้ ';

  @override
  String get permissionRequiredBodyAfter => ' เข้าถึงไฟล์ทั้งหมดของคุณ';

  @override
  String get couldNotOpenPermissionSettings =>
      'ไม่สามารถเปิดการตั้งค่าสิทธิ์ Android ได้';

  @override
  String get languageTitle => 'ภาษา';

  @override
  String get searchLanguages => 'ค้นหาภาษา';

  @override
  String get confirmLanguage => 'ยืนยันภาษา';

  @override
  String get applyLanguage => 'ใช้งาน';

  @override
  String get systemDefault => 'ค่าเริ่มต้น';

  @override
  String get systemDefaultSubtitle => 'ใช้ภาษาของระบบ';

  @override
  String get currentlyApplied => 'ปัจจุบัน';

  @override
  String get noMatchingLanguages => 'ไม่พบภาษาที่ตรงกัน';

  @override
  String get translationComplete => 'แปลครบสมบูรณ์';

  @override
  String get translationPartial => 'แปลบางส่วน (สำรองภาษาอังกฤษ)';

  @override
  String get translationAwaiting => 'สำรองภาษาอังกฤษ (รอคำแปล)';

  @override
  String translationAwaitingNotice(String language) {
    return 'ยังไม่มีคำแปลฉบับสมบูรณ์สำหรับ $language หน้าจอแอปจะแสดงเป็นภาษาอังกฤษจนกว่าจะเพิ่มคำแปล';
  }

  @override
  String get allFiles => 'ไฟล์ทั้งหมด';

  @override
  String get directories => 'โฟลเดอร์';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get toolsSection => 'เครื่องมือ';

  @override
  String filesCount(String count) {
    return '$count ไฟล์';
  }

  @override
  String get accessNeeded => 'ต้องการสิทธิ์';

  @override
  String get waitingForStorageAccess =>
      'กำลังรอสิทธิ์เข้าถึงพื้นที่เก็บข้อมูล…';

  @override
  String get allowStorageAccessToCount =>
      'อนุญาตการเข้าถึงพื้นที่เก็บข้อมูลเพื่อนับไฟล์';

  @override
  String get cameraPermissionRequired => 'ต้องการสิทธิ์กล้อง';

  @override
  String get cameraPermissionMessage =>
      'อนุญาตให้เข้าถึงกล้องในการตั้งค่าเพื่อสแกนเอกสาร';

  @override
  String get cameraAccessNeeded => 'จำเป็นต้องเข้าถึงกล้องเพื่อสแกนเอกสาร';

  @override
  String get couldNotOpenCamera => 'ไม่สามารถเปิดกล้องได้ โปรดลองอีกครั้ง';

  @override
  String get categoryAll => 'ทั้งหมด';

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
  String get categoryBookmark => 'บุ๊กมาร์ก';

  @override
  String get categoryRecent => 'ล่าสุด';

  @override
  String get toolImageToPdf => 'รูปภาพเป็น PDF';

  @override
  String get toolScanToPdf => 'สแกนเป็น PDF';

  @override
  String get toolCreatePdf => 'สร้าง PDF';

  @override
  String get toolPdfToWord => 'PDF เป็น Word';

  @override
  String get toolWordToPdf => 'Word เป็น PDF';

  @override
  String get toolPdfToImage => 'PDF เป็นรูปภาพ';

  @override
  String get toolPptToPdf => 'PPT เป็น PDF';

  @override
  String get toolEditText => 'แก้ไขข้อความ';

  @override
  String get toolAnnotatePdf => 'ใส่หมายเหตุ PDF';

  @override
  String get toolAddText => 'เพิ่มข้อความ';

  @override
  String get toolFillSignPdf => 'กรอกและเซ็น PDF';

  @override
  String get toolMergePdf => 'รวม PDF';

  @override
  String get toolSplitPdf => 'แยก PDF';

  @override
  String get toolManagePages => 'จัดการหน้า';

  @override
  String get toolCompressPdf => 'บีบอัด PDF';

  @override
  String get sortFiles => 'เรียงลำดับไฟล์';

  @override
  String get sortBy => 'เรียงตาม';

  @override
  String get sortOrder => 'ลำดับ';

  @override
  String get sortName => 'ชื่อ';

  @override
  String get sortDate => 'วันที่';

  @override
  String get sortFileSize => 'ขนาดไฟล์';

  @override
  String get sortFileType => 'ประเภทไฟล์';

  @override
  String get sortAscending => 'น้อยไปมาก';

  @override
  String get sortDescending => 'มากไปน้อย';

  @override
  String get storageAccessNeededToShowFiles =>
      'ต้องเข้าถึงพื้นที่เก็บข้อมูลเพื่อแสดงไฟล์';

  @override
  String get waitingForAccess => 'กำลังรอการเข้าถึง…';

  @override
  String get allowStorageAccess => 'อนุญาตเข้าถึงพื้นที่เก็บข้อมูล';

  @override
  String get noRecentFiles => 'ไม่มีไฟล์ล่าสุด';

  @override
  String get noBookmarkedFiles => 'ไม่มีไฟล์ที่บุ๊กมาร์กไว้';

  @override
  String noCategoryFilesFound(String category) {
    return 'ไม่พบไฟล์ $category';
  }

  @override
  String get searchForFiles => 'ค้นหาไฟล์...';

  @override
  String get clearSearch => 'ล้างการค้นหา';

  @override
  String get storageAccessNeededToSearch =>
      'ต้องเข้าถึงพื้นที่เก็บข้อมูลเพื่อค้นหาไฟล์';

  @override
  String get noFilesFound => 'ไม่พบไฟล์';

  @override
  String get noMatchingFiles => 'ไม่มีไฟล์ที่ตรงกัน';

  @override
  String get searchFolders => 'ค้นหาโฟลเดอร์';

  @override
  String get internalStorage => 'ที่เก็บข้อมูลภายใน';

  @override
  String get storageAccessNeededDirectories =>
      'ต้องเข้าถึงพื้นที่เก็บข้อมูลเพื่อแสดงโฟลเดอร์';

  @override
  String get noMatchingFoldersOrFiles => 'ไม่พบโฟลเดอร์หรือไฟล์ที่ตรงกัน';

  @override
  String get emptyDirectory => 'ไม่มีโฟลเดอร์หรือเอกสารที่นี่';

  @override
  String get generalSection => 'ทั่วไป';

  @override
  String get othersSection => 'อื่นๆ';

  @override
  String get appTheme => 'ธีมแอป';

  @override
  String get appLanguage => 'ภาษาของแอป';

  @override
  String get rateUs => 'ให้คะแนนเรา';

  @override
  String get feedbackOrSuggestions => 'ข้อเสนอแนะหรือคำติชม';

  @override
  String get moreApps => 'แอปเพิ่มเติม';

  @override
  String get privacyAndPolicy => 'ความเป็นส่วนตัวและนโยบาย';

  @override
  String get shareApp => 'แชร์แอป';

  @override
  String get searchSettings => 'ค้นหาการตั้งค่า...';

  @override
  String get closeSearch => 'ปิดการค้นหา';

  @override
  String get noMatchingSettings => 'ไม่มีการตั้งค่าที่ตรงกัน';

  @override
  String get themeSystemDefault => 'ค่าเริ่มต้นระบบ';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themeDark => 'มืด';

  @override
  String get applyTheme => 'ใช้ธีม';

  @override
  String get unableOpenFileAccessSettings =>
      'ไม่สามารถเปิดการตั้งค่าสิทธิ์ไฟล์ Android ได้';

  @override
  String get noEmailAppAvailable => 'ไม่มีแอปอีเมลในอุปกรณ์นี้';

  @override
  String get unableOpenEmailApp => 'ไม่สามารถเปิดแอปอีเมลได้';

  @override
  String get selectAFile => 'เลือกไฟล์';

  @override
  String get searchPdfs => 'ค้นหา PDF';

  @override
  String get searchWordDocuments => 'ค้นหาเอกสาร Word';

  @override
  String get searchPowerPointFiles => 'ค้นหาไฟล์ PowerPoint';

  @override
  String get couldNotAccessDeviceFiles => 'ไม่สามารถเข้าถึงไฟล์บนอุปกรณ์ได้';

  @override
  String get couldNotScanEditableText =>
      'ไม่สามารถสแกนข้อความที่แก้ไขได้จาก PDF นี้';

  @override
  String get noEditingTextFound => 'ไม่พบข้อความที่แก้ไขได้ โปรดเลือกไฟล์อื่น';

  @override
  String get couldNotOpenManagePages =>
      'ไม่สามารถเปิด PDF นี้เพื่อจัดการหน้าได้';

  @override
  String get couldNotOpenAnnotate => 'ไม่สามารถเปิด PDF นี้เพื่อใส่หมายเหตุได้';

  @override
  String get couldNotOpenFillSign => 'ไม่สามารถเปิด PDF นี้เพื่อกรอกและเซ็นได้';

  @override
  String get couldNotOpenAddText => 'ไม่สามารถเปิด PDF นี้เพื่อแก้ไขได้';

  @override
  String get pdfPagesUpdatedNotice => 'อัปเดตหน้า PDF และบันทึกในดาวน์โหลดแล้ว';

  @override
  String get fileName => 'ชื่อไฟล์';

  @override
  String get enterFileName => 'ป้อนชื่อไฟล์';

  @override
  String get validPdfFilename => 'ป้อนชื่อไฟล์ PDF ที่ถูกต้อง';

  @override
  String get clearFilename => 'ล้างชื่อไฟล์';

  @override
  String get pageSize => 'ขนาดหน้า';

  @override
  String get pageColor => 'สีหน้ากระดาษ';

  @override
  String get orientation => 'การวางแนว';

  @override
  String get pageCount => 'จำนวนหน้า';

  @override
  String get portrait => 'แนวตั้ง';

  @override
  String get landscape => 'แนวนอน';

  @override
  String get addPage => 'เพิ่มหน้า';

  @override
  String get addText => 'เพิ่มข้อความ';

  @override
  String get addImage => 'เพิ่มรูปภาพ';

  @override
  String get annotate => 'หมายเหตุ';

  @override
  String get fillAndSign => 'กรอกและเซ็น';

  @override
  String get closeEditor => 'ปิดตัวแก้ไข';

  @override
  String get help => 'ช่วยเหลือ';

  @override
  String get createPdf => 'สร้าง PDF';

  @override
  String get addSelectedImages => 'เพิ่มรูปภาพที่เลือก';

  @override
  String get useSignature => 'ใช้ลายเซ็น';

  @override
  String get tapToAddSymbol => 'แตะที่ใดก็ได้เพื่อเพิ่มสัญลักษณ์';

  @override
  String get textCopied => 'คัดลอกข้อความไปยังคลิปบอร์ดแล้ว';

  @override
  String get pdfEditedSuccessfully => 'แก้ไข PDF สำเร็จแล้ว';

  @override
  String get pdfFilledSignedSuccessfully => 'กรอกและเซ็น PDF สำเร็จแล้ว';

  @override
  String get enterText => 'ป้อนข้อความ';

  @override
  String get autoFit => 'ปรับพอดีอัตโนมัติ';

  @override
  String get bold => 'ตัวหนา';

  @override
  String get italic => 'ตัวเอียง';

  @override
  String get underline => 'ขีดเส้นใต้';

  @override
  String get strikethrough => 'ขีดทับ';

  @override
  String get chooseColor => 'เลือกสี';

  @override
  String get useColor => 'ใช้สี';

  @override
  String get customColor => 'สีกำหนดเอง';

  @override
  String get eraser => 'ยางลบ';

  @override
  String get clearAnnotationsOnPage => 'ล้างคำอธิบายประกอบทั้งหมดในหน้านี้';

  @override
  String get smallSize => 'ขนาดเล็ก';

  @override
  String get mediumSize => 'ขนาดกลาง';

  @override
  String get largeSize => 'ขนาดใหญ่';

  @override
  String get lowQuality => 'คุณภาพต่ำ';

  @override
  String get goodQuality => 'คุณภาพดี';

  @override
  String get bestQuality => 'คุณภาพดีที่สุด';

  @override
  String get customRange => 'ช่วงกำหนดเอง';

  @override
  String get customRangeSubtitle => 'แยกตามช่วงหน้าที่กำหนดเอง';

  @override
  String get fixedRange => 'ช่วงคงที่';

  @override
  String get fixedRangeSubtitle => 'แยกตามช่วงจำนวนหน้าคงที่';

  @override
  String get addPdfs => 'เพิ่ม PDF';

  @override
  String removeItem(String name) {
    return 'ลบ $name';
  }

  @override
  String get removeOutput => 'ลบไฟล์ผลลัพธ์';

  @override
  String get editFilename => 'แก้ไขชื่อไฟล์';

  @override
  String renameType(String fileType) {
    return 'เปลี่ยนชื่อ $fileType';
  }

  @override
  String get backToDashboard => 'กลับไปยังแดชบอร์ด';

  @override
  String get viewLocally => 'ดูในเครื่อง';

  @override
  String get compress => 'บีบอัด';

  @override
  String get compressingPdf => 'กำลังบีบอัด PDF...';

  @override
  String get convertToWord => 'แปลงเป็น Word';

  @override
  String get convertToPdf => 'แปลงเป็น PDF';

  @override
  String get viewOptions => 'ตัวเลือกมุมมอง';

  @override
  String get goToPage => 'ไปยังหน้า';

  @override
  String get printAction => 'พิมพ์';

  @override
  String get presentInFullscreen => 'นำเสนอเต็มหน้าจอ';

  @override
  String get exitPresentation => 'ออกจากการนำเสนอ';

  @override
  String get searchInDocument => 'ค้นหาในเอกสาร';

  @override
  String get searchInPdf => 'ค้นหาใน PDF';

  @override
  String get searchInPresentation => 'ค้นหาในงานนำเสนอ';

  @override
  String get storagePath => 'เส้นทางจัดเก็บ';

  @override
  String get lastModified => 'แก้ไขล่าสุด';

  @override
  String get lastViewed => 'เปิดดูล่าสุด';

  @override
  String get unableToOpenFile => 'ไม่สามารถเปิดไฟล์นี้ได้';

  @override
  String get unableToShareFile => 'ไม่สามารถแชร์ไฟล์นี้ได้';

  @override
  String get unableToUpdateBookmark => 'ไม่สามารถอัปเดตบุ๊กมาร์กได้';

  @override
  String get sharingNotAvailable => 'ไม่สามารถแชร์บนอุปกรณ์นี้ได้';

  @override
  String get printingNotAvailablePdf => 'การพิมพ์ PDF รองรับบน Android';

  @override
  String get sharingNotAvailablePdf => 'การแชร์ PDF รองรับบน Android';

  @override
  String get printingNotAvailableExcel => 'ยังไม่รองรับการพิมพ์ไฟล์ Excel';

  @override
  String get printingNotAvailablePpt => 'ยังไม่รองรับการพิมพ์ไฟล์ PowerPoint';

  @override
  String get printingNotAvailableTxt => 'ยังไม่รองรับการพิมพ์ไฟล์ข้อความ';

  @override
  String get printingNotAvailableWord => 'ยังไม่รองรับการพิมพ์เอกสาร Word';

  @override
  String get couldNotSaveConvertedPdf => 'ไม่สามารถบันทึก PDF ที่แปลงแล้วได้';

  @override
  String get crop => 'ครอบตัด';

  @override
  String get doodle => 'วาดรูป';

  @override
  String get textTool => 'ข้อความ';

  @override
  String get leftLabel => 'ซ้าย';

  @override
  String get rightLabel => 'ขวา';

  @override
  String get removePage => 'ลบหน้า';

  @override
  String addPagesCount(int count) {
    return 'เพิ่ม $count หน้า';
  }

  @override
  String get couldNotLoadImage => 'ไม่สามารถโหลดรูปภาพนี้ได้';

  @override
  String get couldNotCropImages => 'ไม่สามารถครอบตัดรูปภาพที่เลือกได้';

  @override
  String get couldNotExportDoodle => 'ไม่สามารถส่งออกภาพวาดได้';

  @override
  String get couldNotFinishProcessingImages =>
      'ไม่สามารถประมวลผลรูปภาพให้เสร็จสมบูรณ์ได้';

  @override
  String get couldNotOpenDoodleEditor => 'ไม่สามารถเปิดเครื่องมือวาดรูปได้';

  @override
  String get couldNotOpenTextEditor => 'ไม่สามารถเปิดเครื่องมือแก้ไขข้อความได้';
}
