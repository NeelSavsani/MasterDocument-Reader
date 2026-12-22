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
  String get converterSection => 'Konverter';

  @override
  String get toolsSection => 'Alat';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString file';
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
  String get toolRecycleBin => 'Tempat Sampah';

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

  @override
  String get brushSize => 'Ukuran kuas';

  @override
  String get createSignature => 'Buat tanda tangan';

  @override
  String get discardChangesTitle => 'Buang perubahan?';

  @override
  String get unsavedEditsMessage => 'Perubahan dokumen Anda belum disimpan.';

  @override
  String get splitMethod => 'Metode pemisahan';

  @override
  String get intervalSettings => 'Pengaturan interval';

  @override
  String get convertedSuccessfully => 'Berhasil dikonversi';

  @override
  String get continueAction => 'Lanjutkan';

  @override
  String get selectPages => 'Pilih halaman';

  @override
  String get applyToAll => 'Terapkan ke semua';

  @override
  String get tapToEnter => 'Ketuk untuk mengetik';

  @override
  String get opacity => 'Opasitas';

  @override
  String get fontSize => 'Ukuran font';

  @override
  String get selectedImagesLabel => 'Gambar dipilih:';

  @override
  String get brushTool => 'Kuas';

  @override
  String get lineTool => 'Garis';

  @override
  String get arrowTool => 'Panah';

  @override
  String get rectangleTool => 'Persegi panjang';

  @override
  String get roundedRectangleTool => 'Persegi panjang bersudut bulat';

  @override
  String get circleTool => 'Lingkaran';

  @override
  String get starTool => 'Bintang';

  @override
  String get triangleTool => 'Segitiga';

  @override
  String get sizeLabel => 'Ukuran';

  @override
  String get pdfNameAlreadyExists =>
      'PDF dengan nama ini sudah ada. Pilih nama lain.';

  @override
  String get longPressToSort => 'Tekan lama untuk mengurutkan secara manual';

  @override
  String get keepOnePage =>
      'Sisakan setidaknya satu halaman untuk menyimpan PDF.';

  @override
  String get addOneImage =>
      'Tambahkan setidaknya satu gambar untuk membuat PDF.';

  @override
  String get chooseAlbum => 'Pilih album';

  @override
  String get editorTips => 'Tips editor';

  @override
  String get editorTipsDescription =>
      'Gunakan bilah alat untuk menambahkan teks, gambar, anotasi bebas, atau tanda tangan. Ketuk objek untuk memilihnya, seret untuk memindahkan, dan gunakan pegangan sudut untuk mengubah ukurannya. Urungkan dan ulangi ada di bilah atas. Konfirmasi untuk membuat PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Halaman $current dari $total';
  }

  @override
  String get tapToEdit => 'Ketuk untuk mengedit';

  @override
  String imagesGenerated(int count) {
    return '$count gambar dibuat';
  }

  @override
  String get wordConversionDisclaimer =>
      'Teks dan paragraf dikonversi di perangkat ini. Gambar dan tata letak kompleks mungkin berbeda.';

  @override
  String renameFileType(String fileType) {
    return 'Ganti nama $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'Menghemat $size';
  }

  @override
  String get noSpaceSaved => 'Tidak ada ruang yang dihemat';

  @override
  String reductionPercent(String percent) {
    return 'Pengurangan $percent%';
  }

  @override
  String get outputLargerThanOriginal =>
      'Ukuran hasil lebih besar dari aslinya';

  @override
  String get outputUnchanged => 'Ukuran hasil tidak berubah';

  @override
  String get originalPdfLabel => 'PDF asli';

  @override
  String get originalSizeLabel => 'Ukuran asli';

  @override
  String get compressedSizeLabel => 'Ukuran terkompresi';

  @override
  String get spaceSavedLabel => 'Ruang yang dihemat';

  @override
  String get reductionLabel => 'Pengurangan';

  @override
  String get convertedImagePreview => 'Pratinjau gambar yang dikonversi';

  @override
  String get sourcePdfPreview => 'Pratinjau PDF sumber';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType berhasil diganti namanya';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return '$fileType dengan nama itu sudah ada';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '$fileType yang dibuat tidak ditemukan';
  }

  @override
  String get pdfHasNoPages => 'PDF tidak memiliki halaman';

  @override
  String get pdfPreviewRenderFailed => 'Pratinjau PDF tidak dapat dirender';

  @override
  String get pdfPreviewEncodeFailed => 'Pratinjau PDF tidak dapat dikodekan';

  @override
  String get invalidFileNameCharacters =>
      'Nama file berisi karakter yang tidak valid';

  @override
  String get renameUnavailable =>
      'Penggantian nama tidak tersedia di perangkat ini';

  @override
  String get pdfUnavailable => 'File PDF tidak tersedia';

  @override
  String get downloadsUnavailable => 'Tidak dapat membuka Unduhan';

  @override
  String get fileManagerUnavailable =>
      'Pengelola file tidak tersedia di perangkat ini';

  @override
  String get openFileInAppFailed => 'Tidak dapat membuka file di aplikasi ini';

  @override
  String get compressionLabel => 'Kompresi';

  @override
  String get compressedSuccessfully => 'Berhasil dikompresi';

  @override
  String get imagesConvertedSuccessfully => 'Gambar berhasil dikonversi';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Tidak dapat mengganti nama $fileType';
  }

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get addPages => 'Tambahkan Halaman';

  @override
  String pageNumber(int number) {
    return 'Halaman $number';
  }

  @override
  String get couldNotAccessStorage => 'Tidak dapat mengakses penyimpanan.';

  @override
  String get pdfNoLongerAvailable => 'PDF ini sudah tidak tersedia.';

  @override
  String get unableToOpenThisPdf => 'Tidak dapat membuka PDF ini.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'Akses penyimpanan diperlukan untuk menampilkan PDF';

  @override
  String get noPdfFilesFound => 'File PDF tidak ditemukan';

  @override
  String get noMatchingPdfsFound => 'File PDF yang cocok tidak ditemukan';

  @override
  String get addedToBookmark => 'Ditambahkan ke bookmark';

  @override
  String get removedFromBookmark => 'Dihapus dari bookmark';

  @override
  String get removeBookmark => 'Hapus bookmark';

  @override
  String get pageByPageHorizontal => 'Halaman demi halaman - horizontal';

  @override
  String get pageByPageVertical => 'Halaman demi halaman - vertikal';

  @override
  String get continuousHorizontal => 'Berkelanjutan - horizontal';

  @override
  String get continuousVerticalDefault => 'Berkelanjutan - vertikal (default)';

  @override
  String get unableToSharePdf => 'Tidak dapat membagikan PDF ini.';

  @override
  String get unableToPrintPdf => 'Tidak dapat mencetak PDF ini.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF berhasil dikompresi dan disimpan di Downloads.';

  @override
  String get couldNotSaveCompressedPdf =>
      'Tidak dapat menyimpan PDF yang dikompresi.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Tidak dapat memilih nama file yang belum digunakan.';

  @override
  String get couldNotSafelyCompressPdf =>
      'PDF ini tidak dapat dikompresi dengan aman. File asli tidak diubah.';

  @override
  String get wordFileAlreadyExists =>
      'File Word dengan nama ini sudah ada. Pilih nama lain.';

  @override
  String get couldNotSaveWordFile =>
      'Tidak dapat menyimpan file Word. Coba lagi.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'DOCX yang disimpan tidak dapat diverifikasi.';

  @override
  String get notEnoughStorageForWord =>
      'Ruang penyimpanan tidak cukup untuk membuat dokumen Word.';

  @override
  String get pdfToWordConversionFailed => 'Konversi PDF ke Word gagal.';

  @override
  String get couldNotReadPdfForWord =>
      'PDF ini tidak dapat dibaca. Mungkin rusak atau dilindungi kata sandi.';

  @override
  String get convertingToWord => 'Mengonversi ke Word...';

  @override
  String get enterPageNumberToJump => 'Masukkan nomor halaman tujuan';

  @override
  String pageNumberRange(int count) {
    return 'Masukkan nomor halaman (1 sampai $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Tata letak baca dan tampilan';

  @override
  String get compressionNoReduction =>
      'Ukuran file tidak berkurang secara berarti. PDF mungkin sudah dioptimalkan atau berisi fitur yang tidak didukung. File asli tidak diubah.';

  @override
  String get pptSlidesExportNotice =>
      'Slide diekspor sebagai gambar hasil render. Teks dalam PDF tidak dapat dipilih.';

  @override
  String get couldNotReadPresentation =>
      'Presentasi yang dipilih tidak dapat dibaca.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Presentasi yang dilindungi kata sandi tidak dapat dikonversi.';

  @override
  String get couldNotConvertPresentation =>
      'Presentasi ini tidak dapat dikonversi. Coba lagi.';

  @override
  String get convertingToPdf => 'Mengonversi ke PDF...';

  @override
  String get enterSlideNumberToJump => 'Masukkan nomor slide tujuan';

  @override
  String slideNumberRange(int count) {
    return 'Masukkan nomor slide (1 sampai $count):';
  }

  @override
  String get unableToReadTextFile => 'Tidak dapat membaca file teks ini.';

  @override
  String get continuousVertical => 'Berkelanjutan - vertikal';

  @override
  String get unableToReadRtfFile => 'Tidak dapat membaca file RTF ini.';

  @override
  String get wordViewerPdfExportNotice =>
      'Penampil ini mengekspor halaman sebagai gambar hasil render. Teks dalam PDF tidak dapat dipilih.';

  @override
  String get couldNotReadWordDocument =>
      'Dokumen Word yang dipilih tidak dapat dibaca.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'Dokumen Word yang dilindungi kata sandi tidak dapat dikonversi.';

  @override
  String get couldNotConvertWordDocument =>
      'Dokumen Word ini tidak dapat dikonversi. Coba lagi.';

  @override
  String galleryImageCount(int count) {
    return 'Gambar: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Dipilih: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Tanda tangan $number';
  }

  @override
  String get createNewSignature => 'Buat tanda tangan baru';

  @override
  String get templateBlank => 'Kosong';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Catatan';

  @override
  String get paperLetter => 'Letter';

  @override
  String get paperLegal => 'Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Kurangi jumlah halaman';

  @override
  String get increasePageCount => 'Tambah jumlah halaman';

  @override
  String imageOfTotal(int current, int total) {
    return 'Gambar $current dari $total';
  }

  @override
  String get filterOriginal => 'Asli';

  @override
  String get filterAuto => 'Otomatis';

  @override
  String get filterDocs => 'Dokumen';

  @override
  String get filterColor => 'Warna';

  @override
  String get filterImage => 'Gambar';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Tingkatkan';

  @override
  String get filterEnhance2 => 'Tingkatkan 2';

  @override
  String get filterBlackWhite => 'Hitam putih';

  @override
  String get filterBlackWhite2 => 'Hitam putih 2';

  @override
  String get filterGray => 'Abu-abu';

  @override
  String get filterInvert => 'Balikkan';

  @override
  String get couldNotProcessImage => 'Gambar ini tidak dapat diproses.';

  @override
  String get couldNotLoadGalleryImages =>
      'Gagal memuat gambar. Periksa izin akses foto lalu coba lagi.';

  @override
  String get closeAlbums => 'Tutup album';

  @override
  String get allImages => 'Semua Gambar';

  @override
  String get deselectAll => 'Batalkan semua pilihan';

  @override
  String get selectAll => 'Pilih semua';

  @override
  String get noImagesInAlbum => 'Tidak ada gambar dalam album ini';

  @override
  String get deselectImage => 'Batalkan pilihan gambar';

  @override
  String get selectImage => 'Pilih gambar';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'Urutan halaman yang dipilih tidak valid.';

  @override
  String get couldNotSafelyReorderPdf =>
      'PDF ini tidak dapat diurutkan ulang dengan aman. File asli tidak diubah.';

  @override
  String get couldNotSavePdf => 'PDF tidak dapat disimpan. Silakan coba lagi.';

  @override
  String brushSizeValue(String size) {
    return 'Kuas $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Penghapus $size';
  }

  @override
  String get eraserActive => 'Penghapus aktif';

  @override
  String get pdfAnnotatedSuccessfully => 'Anotasi PDF berhasil disimpan.';

  @override
  String get addAnnotationBeforeSaving =>
      'Tambahkan anotasi sebelum menyimpan.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'Halaman PDF berubah saat editor anotasi terbuka.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Halaman PDF $page tidak dapat dimuat.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Halaman $page tidak dapat diselesaikan.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'PDF beranotasi tidak dapat disimpan. File asli tidak diubah.';

  @override
  String get switchToNavigationMode => 'Beralih ke mode navigasi';

  @override
  String get switchToDrawingMode => 'Beralih ke mode menggambar';

  @override
  String get signatureLabel => 'Tanda tangan';

  @override
  String get checkSymbol => 'Centang';

  @override
  String get crossSymbol => 'Silang';

  @override
  String get squareSymbol => 'Persegi';

  @override
  String get horizontalLine => 'Garis horizontal';

  @override
  String get chooseImage => 'Pilih gambar';

  @override
  String get noGalleryImages => 'Tidak ada gambar yang ditemukan di galeri.';

  @override
  String get tapToPlaceImage => 'Ketuk di mana saja untuk menempatkan gambar';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Galeri gambar tidak dapat dibuka: $error';
  }

  @override
  String get couldNotAddImage => 'Gambar ini tidak dapat ditambahkan.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'PDF ini tidak dapat disimpan. File asli tidak diubah.';

  @override
  String get couldNotSaveFilledPdf =>
      'PDF yang telah diisi tidak dapat disimpan.';

  @override
  String get selectedPdfUnavailable => 'PDF yang dipilih tidak tersedia.';

  @override
  String get invalidAnnotatedPdf => 'PDFium tidak membuat PDF yang valid.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'Validasi jumlah halaman PDF beranotasi gagal.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'PDF ini tidak dapat dibuka untuk anotasi. PDF mungkin dilindungi atau rusak.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium tidak dapat menyimpan salinan beranotasi.';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF digabungkan sesuai urutan yang ditampilkan.';
  }

  @override
  String mergeCount(int count) {
    return 'Gabungkan ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Tambahkan setidaknya dua PDF';

  @override
  String get unreadablePdf => 'PDF tidak terbaca';

  @override
  String get readingPdfPages => 'Membaca halaman…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman',
      one: '1 halaman',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'File dengan nama itu sudah ada. Coba lagi.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'PDF gabungan tidak dapat disimpan ke Unduhan.';

  @override
  String get couldNotReadPdfsForMerge =>
      'Satu atau beberapa PDF tidak dapat dibaca. File mungkin rusak atau dilindungi kata sandi.';

  @override
  String get selectValidPdfs => 'Pilih PDF yang valid.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Pilih setidaknya dua file PDF untuk digabungkan.';

  @override
  String get pdfSelectedMoreThanOnce => 'Satu PDF dipilih lebih dari sekali.';

  @override
  String get invalidMergedPdf => 'Dokumen gabungan bukan PDF yang valid.';

  @override
  String pdfNoReadablePages(String name) {
    return '“$name” tidak memiliki halaman yang dapat dibaca.';
  }

  @override
  String get editText => 'Edit Teks';

  @override
  String get scanningPdfForEditableText =>
      'Memindai PDF untuk mencari teks yang dapat diedit…';

  @override
  String continueWithCount(int count) {
    return 'Lanjutkan ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'PDF ini tidak dapat dibuka. File mungkin rusak atau dilindungi kata sandi.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Output lain sudah menggunakan nama file ini.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF dibuat dan disimpan di Unduhan.',
      one: '1 PDF dibuat dan disimpan di Unduhan.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'File dengan nama itu sudah ada.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'PDF hasil pemisahan tidak dapat disimpan ke Unduhan.';

  @override
  String get couldNotSplitPdf =>
      'PDF tidak dapat dipisahkan. File mungkin rusak atau dilindungi.';

  @override
  String get invalidSelectedPageNumber =>
      'Salah satu nomor halaman yang dipilih tidak valid.';

  @override
  String get invalidExtractedPdf =>
      'Dokumen hasil ekstraksi bukan PDF yang valid.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed PDF hasil sudah disimpan di Unduhan.',
      one: '1 PDF hasil sudah disimpan di Unduhan.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Halaman: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'Tidak ada PDF output yang dipilih';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Membuat $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Pisahkan ($count)';
  }

  @override
  String get couldNotLoadPdfPages => 'Halaman PDF ini tidak dapat dimuat.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'PDF hasil ekstraksi tidak dapat disimpan ke Unduhan.';

  @override
  String get couldNotExtractPdfPages =>
      'Halaman PDF tersebut tidak dapat diekstrak.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman terpilih diekstrak dari $name.',
      one: '1 halaman terpilih diekstrak dari $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'PDF ini tidak dapat dibuka. File mungkin rusak atau dilindungi.';

  @override
  String get decreaseSplitCount => 'Kurangi jumlah PDF';

  @override
  String get increaseSplitCount => 'Tambah jumlah PDF';

  @override
  String get wordDocumentLabel => 'dokumen Word';

  @override
  String get imagesLabel => 'gambar';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Edit atau hapus teks sebelum menyimpan.';

  @override
  String get editedPdfPageCountInvalid =>
      'Validasi jumlah halaman PDF yang diedit gagal.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'PDF ini tidak dapat dibuka untuk mengedit teks.';

  @override
  String get couldNotSaveEditedPdf => 'PDF yang diedit tidak dapat disimpan.';

  @override
  String get convertAction => 'Konversi';

  @override
  String get converting => 'Mengonversi…';

  @override
  String convertSelectedCount(int count) {
    return 'Konversi ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Mengonversi halaman $current dari $total';
  }

  @override
  String get couldNotConvertPdf => 'PDF ini tidak dapat dikonversi. Coba lagi.';

  @override
  String get couldNotSaveConvertedImages =>
      'Gambar hasil konversi tidak dapat disimpan.';

  @override
  String get imageAlreadyExistsDownloads =>
      'Gambar dengan nama ini sudah ada di Unduhan.';

  @override
  String get selectAtLeastOnePdfPage => 'Pilih setidaknya satu halaman PDF.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'Halaman $page PDF tidak dapat dirender.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'Halaman $page PDF tidak dapat dienkode.';
  }

  @override
  String get presentationUnavailable => 'Presentasi ini tidak tersedia.';

  @override
  String get unableToOpenPresentation => 'Presentasi ini tidak dapat dibuka.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'Akses penyimpanan diperlukan untuk menampilkan presentasi';

  @override
  String get noPowerPointFilesFound =>
      'Tidak ada file PowerPoint yang ditemukan';

  @override
  String get noMatchingPresentationsFound => 'Tidak ada presentasi yang cocok';

  @override
  String get noCameraAvailable => 'Tidak ada kamera yang tersedia.';

  @override
  String get otherCameraUnavailable => 'Kamera lainnya tidak tersedia.';

  @override
  String get couldNotSwitchCamera => 'Tidak dapat mengganti kamera. Coba lagi.';

  @override
  String get flashUnavailable => 'Flash tidak tersedia.';

  @override
  String get couldNotCaptureImage => 'Tidak dapat mengambil gambar. Coba lagi.';

  @override
  String get captureAtLeastOneImage =>
      'Ambil setidaknya satu gambar terlebih dahulu.';

  @override
  String get couldNotContinueWithImages =>
      'Tidak dapat melanjutkan dengan gambar ini.';

  @override
  String get scannedPages => 'Halaman yang dipindai';

  @override
  String get closeCamera => 'Tutup kamera';

  @override
  String get turnFlashOff => 'Matikan flash';

  @override
  String get turnFlashOn => 'Nyalakan flash';

  @override
  String get hideGrid => 'Sembunyikan kisi';

  @override
  String get showGrid => 'Tampilkan kisi';

  @override
  String get switchCamera => 'Ganti kamera';

  @override
  String get capturePage => 'Tangkap halaman';

  @override
  String get editSelectedText => 'Edit teks yang dipilih';

  @override
  String get deleteSelectedText => 'Hapus teks yang dipilih';

  @override
  String get couldNotExportTextOverlay => 'Lapisan teks tidak dapat diekspor.';

  @override
  String get wordDocumentUnavailable => 'Dokumen Word ini tidak tersedia.';

  @override
  String get unableToOpenWordDocument => 'Dokumen Word ini tidak dapat dibuka.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Akses penyimpanan diperlukan untuk menampilkan dokumen Word';

  @override
  String get noWordDocumentsFound => 'Tidak ada dokumen Word ditemukan';

  @override
  String get noMatchingWordDocumentsFound =>
      'Tidak ada dokumen Word yang cocok';

  @override
  String permissionRequiredBody(String appName) {
    return 'Untuk membaca dan mengedit dokumen di perangkat Anda, izinkan $appName mengakses semua file Anda.';
  }

  @override
  String get feedbackEmailSubject =>
      'Umpan balik atau saran - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'Pindahkan ke Tempat Sampah?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'File yang dipindahkan ke Tempat Sampah akan disimpan selama $days hari.';
  }

  @override
  String get moveToRecycleBin => 'Pindahkan ke Tempat Sampah';

  @override
  String get deletePermanently => 'Hapus Permanen';

  @override
  String get recycleBinEmptyTitle => 'Tempat sampah kosong';

  @override
  String get recycleBinEmptyDescription =>
      'File yang dihapus dalam 30 hari dapat dipulihkan dari tempat sampah';

  @override
  String get movedToRecycleBin => 'Dipindahkan ke Tempat Sampah';

  @override
  String get fileDeletedPermanently => 'File dihapus permanen';

  @override
  String get couldNotMoveToRecycleBin =>
      'Tidak dapat memindahkan file ke Tempat Sampah.';

  @override
  String get couldNotDeleteFile => 'Tidak dapat menghapus file.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'File ini akan dihapus secara permanen dan tidak dapat dipulihkan.';

  @override
  String recycleBinDaysLeft(int days) {
    return '$days hari tersisa';
  }

  @override
  String deletedOnDate(String date) {
    return 'Dihapus pada $date';
  }

  @override
  String get deleteConfirmTitle => 'Apakah Anda yakin ingin menghapus?';

  @override
  String get deleteConfirmMessage =>
      'Setelah dihapus, file tidak dapat dipulihkan.';

  @override
  String get restore => 'Pulihkan';

  @override
  String filesRestoredCount(int count) {
    return '$count file dipulihkan';
  }

  @override
  String filesDeletedCount(int count) {
    return '$count file dihapus permanen';
  }

  @override
  String get couldNotRestoreFile => 'Tidak dapat memulihkan file.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'File di tempat sampah akan dihapus permanen setelah $days hari.';
  }
}
