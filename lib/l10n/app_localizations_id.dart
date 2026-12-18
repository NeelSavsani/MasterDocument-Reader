// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get cancel => 'Batal';

  @override
  String get apply => 'Terapkan';

  @override
  String get save => 'Simpan';

  @override
  String get done => 'Selesai';

  @override
  String get create => 'Buat';

  @override
  String get next => 'Berikutnya';

  @override
  String get start => 'Mulai';

  @override
  String get back => 'Kembali';

  @override
  String get close => 'Tutup';

  @override
  String get clear => 'Hapus';

  @override
  String get retry => 'Coba lagi';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get open => 'Buka';

  @override
  String get share => 'Bagikan';

  @override
  String get details => 'Detail';

  @override
  String get search => 'Cari';

  @override
  String get undo => 'Urungkan';

  @override
  String get redo => 'Ulangi';

  @override
  String get delete => 'Hapus';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get edit => 'Edit';

  @override
  String get copy => 'Salin';

  @override
  String get rotate => 'Putar';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjutkan mengedit';

  @override
  String get gotIt => 'Mengerti';

  @override
  String get allow => 'Izinkan';

  @override
  String get openSettings => 'Buka Pengaturan';

  @override
  String get moreOptions => 'Opsi lainnya';

  @override
  String get exitPrompt => 'Apakah Anda yakin ingin keluar?';

  @override
  String get permissionRequiredTitle => 'Izin Diperlukan';

  @override
  String get permissionRequiredBodyBefore =>
      'Untuk membaca dan mengedit dokumen di perangkat Anda, izinkan ';

  @override
  String get permissionRequiredBodyAfter => ' untuk mengakses semua file Anda';

  @override
  String get couldNotOpenPermissionSettings =>
      'Tidak dapat membuka pengaturan izin Android';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get searchLanguages => 'Cari bahasa';

  @override
  String get confirmLanguage => 'Konfirmasi bahasa';

  @override
  String get applyLanguage => 'Terapkan';

  @override
  String get systemDefault => 'Default';

  @override
  String get systemDefaultSubtitle => 'Gunakan bahasa sistem';

  @override
  String get currentlyApplied => 'Saat ini';

  @override
  String get noMatchingLanguages => 'Tidak ada bahasa yang cocok';

  @override
  String get translationComplete => 'Terjemahan lengkap';

  @override
  String get translationPartial => 'Terjemahan sebagian (cadangan Inggris)';

  @override
  String get translationAwaiting => 'Cadangan Inggris (terjemahan tertunda)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Terjemahan lengkap belum tersedia untuk $language. Antarmuka akan menggunakan bahasa Inggris sampai terjemahan ditambahkan.';
  }

  @override
  String get allFiles => 'Semua File';

  @override
  String get directories => 'Direktori';

  @override
  String get settings => 'Pengaturan';

  @override
  String get toolsSection => 'Alat';

  @override
  String filesCount(String count) {
    return '$count file';
  }

  @override
  String get accessNeeded => 'Akses diperlukan';

  @override
  String get waitingForStorageAccess => 'Menunggu akses penyimpanan…';

  @override
  String get allowStorageAccessToCount =>
      'Izinkan akses penyimpanan untuk menghitung file';

  @override
  String get cameraPermissionRequired => 'Izin kamera diperlukan';

  @override
  String get cameraPermissionMessage =>
      'Izinkan akses kamera di Pengaturan untuk memindai dokumen.';

  @override
  String get cameraAccessNeeded =>
      'Akses kamera diperlukan untuk memindai dokumen.';

  @override
  String get couldNotOpenCamera => 'Tidak dapat membuka kamera. Coba lagi.';

  @override
  String get categoryAll => 'Semua';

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
  String get categoryBookmark => 'Bookmark';

  @override
  String get categoryRecent => 'Terbaru';

  @override
  String get toolImageToPdf => 'Gambar ke PDF';

  @override
  String get toolScanToPdf => 'Pindai ke PDF';

  @override
  String get toolCreatePdf => 'Buat PDF';

  @override
  String get toolPdfToWord => 'PDF ke Word';

  @override
  String get toolWordToPdf => 'Word ke PDF';

  @override
  String get toolPdfToImage => 'PDF ke Gambar';

  @override
  String get toolPptToPdf => 'PPT ke PDF';

  @override
  String get toolEditText => 'Edit Teks';

  @override
  String get toolAnnotatePdf => 'Anotasi PDF';

  @override
  String get toolAddText => 'Tambah Teks';

  @override
  String get toolFillSignPdf => 'Isi & Tanda Tangani';

  @override
  String get toolMergePdf => 'Gabung PDF';

  @override
  String get toolSplitPdf => 'Pisah PDF';

  @override
  String get toolManagePages => 'Kelola Halaman';

  @override
  String get toolCompressPdf => 'Kompres PDF';

  @override
  String get sortFiles => 'Urutkan file';

  @override
  String get sortBy => 'Urutkan menurut';

  @override
  String get sortOrder => 'Urutan';

  @override
  String get sortName => 'Nama';

  @override
  String get sortDate => 'Tanggal';

  @override
  String get sortFileSize => 'Ukuran File';

  @override
  String get sortFileType => 'Jenis File';

  @override
  String get sortAscending => 'Naik';

  @override
  String get sortDescending => 'Turun';

  @override
  String get storageAccessNeededToShowFiles =>
      'Akses penyimpanan diperlukan untuk menampilkan file';

  @override
  String get waitingForAccess => 'Menunggu akses…';

  @override
  String get allowStorageAccess => 'Izinkan akses penyimpanan';

  @override
  String get noRecentFiles => 'Tidak ada file terbaru';

  @override
  String get noBookmarkedFiles => 'Tidak ada file bookmark';

  @override
  String noCategoryFilesFound(String category) {
    return 'Tidak ada file $category ditemukan';
  }

  @override
  String get searchForFiles => 'Cari file...';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get storageAccessNeededToSearch =>
      'Akses penyimpanan diperlukan untuk mencari file';

  @override
  String get noFilesFound => 'File tidak ditemukan';

  @override
  String get noMatchingFiles => 'Tidak ada file yang cocok';

  @override
  String get searchFolders => 'Cari folder';

  @override
  String get internalStorage => 'Penyimpanan Internal';

  @override
  String get storageAccessNeededDirectories =>
      'Akses penyimpanan diperlukan untuk menampilkan folder';

  @override
  String get noMatchingFoldersOrFiles =>
      'Tidak ada folder atau file yang cocok';

  @override
  String get emptyDirectory => 'Tidak ada folder atau dokumen di sini';

  @override
  String get generalSection => 'Umum';

  @override
  String get othersSection => 'Lainnya';

  @override
  String get appTheme => 'Tema Aplikasi';

  @override
  String get appLanguage => 'Bahasa Aplikasi';

  @override
  String get rateUs => 'Beri Nilai';

  @override
  String get feedbackOrSuggestions => 'Umpan Balik atau Saran';

  @override
  String get moreApps => 'Aplikasi Lainnya';

  @override
  String get privacyAndPolicy => 'Privasi dan Kebijakan';

  @override
  String get shareApp => 'Bagikan Aplikasi';

  @override
  String get searchSettings => 'Cari pengaturan...';

  @override
  String get closeSearch => 'Tutup pencarian';

  @override
  String get noMatchingSettings => 'Tidak ada pengaturan yang cocok';

  @override
  String get themeSystemDefault => 'Default Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get applyTheme => 'Terapkan tema';

  @override
  String get unableOpenFileAccessSettings =>
      'Tidak dapat membuka pengaturan akses file Android.';

  @override
  String get noEmailAppAvailable =>
      'Tidak ada aplikasi email di perangkat ini.';

  @override
  String get unableOpenEmailApp => 'Tidak dapat membuka aplikasi email.';

  @override
  String get selectAFile => 'Pilih file';

  @override
  String get searchPdfs => 'Cari PDF';

  @override
  String get searchWordDocuments => 'Cari dokumen Word';

  @override
  String get searchPowerPointFiles => 'Cari file PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Tidak dapat mengakses file perangkat.';

  @override
  String get couldNotScanEditableText =>
      'Tidak dapat memindai teks yang dapat diedit pada PDF ini.';

  @override
  String get noEditingTextFound =>
      'Teks yang dapat diedit tidak ditemukan. Pilih file lain';

  @override
  String get couldNotOpenManagePages =>
      'Tidak dapat membuka PDF ini untuk mengelola halaman.';

  @override
  String get couldNotOpenAnnotate =>
      'Tidak dapat membuka PDF ini untuk anotasi.';

  @override
  String get couldNotOpenFillSign =>
      'Tidak dapat membuka PDF ini untuk diisi & ditandatangani.';

  @override
  String get couldNotOpenAddText => 'Tidak dapat membuka PDF ini untuk diedit.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Halaman PDF diperbarui dan disimpan di Unduhan.';

  @override
  String get fileName => 'Nama File';

  @override
  String get enterFileName => 'Masukkan nama file';

  @override
  String get validPdfFilename => 'Masukkan nama file PDF yang valid.';

  @override
  String get clearFilename => 'Hapus nama file';

  @override
  String get pageSize => 'Ukuran halaman';

  @override
  String get pageColor => 'Warna Halaman';

  @override
  String get orientation => 'Orientasi';

  @override
  String get pageCount => 'Jumlah Halaman';

  @override
  String get portrait => 'Potret';

  @override
  String get landscape => 'Lanskap';

  @override
  String get addPage => 'Tambah Halaman';

  @override
  String get addText => 'Tambah Teks';

  @override
  String get addImage => 'Tambah Gambar';

  @override
  String get annotate => 'Anotasi';

  @override
  String get fillAndSign => 'Isi & Tanda Tangan';

  @override
  String get closeEditor => 'Tutup editor';

  @override
  String get help => 'Bantuan';

  @override
  String get createPdf => 'Buat PDF';

  @override
  String get addSelectedImages => 'Tambahkan gambar terpilih';

  @override
  String get useSignature => 'Gunakan tanda tangan';

  @override
  String get tapToAddSymbol => 'Ketuk di mana saja untuk menambahkan simbol';

  @override
  String get textCopied => 'Teks disalin ke papan klip';

  @override
  String get pdfEditedSuccessfully => 'PDF berhasil diedit';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF berhasil diisi & ditandatangani';

  @override
  String get enterText => 'Masukkan teks';

  @override
  String get autoFit => 'Sesuaikan otomatis';

  @override
  String get bold => 'Tebal';

  @override
  String get italic => 'Miring';

  @override
  String get underline => 'Garis bawah';

  @override
  String get strikethrough => 'Coret';

  @override
  String get chooseColor => 'Pilih warna';

  @override
  String get useColor => 'Gunakan warna';

  @override
  String get customColor => 'Warna kustom';

  @override
  String get eraser => 'Penghapus';

  @override
  String get clearAnnotationsOnPage => 'Hapus semua anotasi di halaman ini';

  @override
  String get smallSize => 'Ukuran kecil';

  @override
  String get mediumSize => 'Ukuran sedang';

  @override
  String get largeSize => 'Ukuran besar';

  @override
  String get lowQuality => 'Kualitas rendah';

  @override
  String get goodQuality => 'Kualitas baik';

  @override
  String get bestQuality => 'Kualitas terbaik';

  @override
  String get customRange => 'Rentang kustom';

  @override
  String get customRangeSubtitle => 'Pisahkan berdasarkan rentang kustom';

  @override
  String get fixedRange => 'Rentang tetap';

  @override
  String get fixedRangeSubtitle =>
      'Pisahkan berdasarkan interval halaman tetap';

  @override
  String get addPdfs => 'Tambah PDF';

  @override
  String removeItem(String name) {
    return 'Hapus $name';
  }

  @override
  String get removeOutput => 'Hapus hasil';

  @override
  String get editFilename => 'Edit nama file';

  @override
  String renameType(String fileType) {
    return 'Ubah nama $fileType';
  }

  @override
  String get backToDashboard => 'Kembali ke dasbor';

  @override
  String get viewLocally => 'Lihat secara lokal';

  @override
  String get compress => 'Kompres';

  @override
  String get compressingPdf => 'Mengompres PDF...';

  @override
  String get convertToWord => 'Konversi ke Word';

  @override
  String get convertToPdf => 'Konversi ke PDF';

  @override
  String get viewOptions => 'Opsi Tampilan';

  @override
  String get goToPage => 'Ke Halaman';

  @override
  String get printAction => 'Cetak';

  @override
  String get presentInFullscreen => 'Presentasikan layar penuh';

  @override
  String get exitPresentation => 'Keluar dari presentasi';

  @override
  String get searchInDocument => 'Cari dalam dokumen';

  @override
  String get searchInPdf => 'Cari dalam PDF';

  @override
  String get searchInPresentation => 'Cari dalam presentasi';

  @override
  String get storagePath => 'Jalur penyimpanan';

  @override
  String get lastModified => 'Terakhir Diubah';

  @override
  String get lastViewed => 'Terakhir Dilihat';

  @override
  String get unableToOpenFile => 'Tidak dapat membuka file ini.';

  @override
  String get unableToShareFile => 'Tidak dapat membagikan file ini.';

  @override
  String get unableToUpdateBookmark => 'Tidak dapat memperbarui bookmark.';

  @override
  String get sharingNotAvailable => 'Berbagi tidak tersedia di perangkat ini.';

  @override
  String get printingNotAvailablePdf => 'Pencetakan PDF tersedia di Android.';

  @override
  String get sharingNotAvailablePdf => 'Berbagi PDF tersedia di Android.';

  @override
  String get printingNotAvailableExcel =>
      'Pencetakan file Excel belum tersedia.';

  @override
  String get printingNotAvailablePpt =>
      'Pencetakan file PowerPoint belum tersedia.';

  @override
  String get printingNotAvailableTxt => 'Pencetakan file teks belum tersedia.';

  @override
  String get printingNotAvailableWord =>
      'Pencetakan dokumen Word belum tersedia.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Tidak dapat menyimpan PDF hasil konversi.';

  @override
  String get crop => 'Potong';

  @override
  String get doodle => 'Coretan';

  @override
  String get textTool => 'Teks';

  @override
  String get leftLabel => 'Kiri';

  @override
  String get rightLabel => 'Kanan';

  @override
  String get removePage => 'Hapus halaman';

  @override
  String addPagesCount(int count) {
    return 'Tambah $count halaman';
  }

  @override
  String get couldNotLoadImage => 'Tidak dapat memuat gambar ini.';

  @override
  String get couldNotCropImages => 'Tidak dapat memotong gambar yang dipilih.';

  @override
  String get couldNotExportDoodle => 'Tidak dapat mengekspor coretan.';

  @override
  String get couldNotFinishProcessingImages =>
      'Tidak dapat menyelesaikan pemrosesan gambar.';

  @override
  String get couldNotOpenDoodleEditor => 'Tidak dapat membuka editor coretan.';

  @override
  String get couldNotOpenTextEditor => 'Tidak dapat membuka editor teks.';
}
