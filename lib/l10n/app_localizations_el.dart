// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ναι';

  @override
  String get no => 'Όχι';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get apply => 'Εφαρμογή';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get done => 'Τέλος';

  @override
  String get create => 'Δημιουργία';

  @override
  String get next => 'Επόμενο';

  @override
  String get start => 'Έναρξη';

  @override
  String get back => 'Πίσω';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get clear => 'Εκκαθάριση';

  @override
  String get retry => 'Επανάληψη';

  @override
  String get tryAgain => 'Δοκιμάστε ξανά';

  @override
  String get open => 'Άνοιγμα';

  @override
  String get share => 'Κοινή χρήση';

  @override
  String get details => 'Λεπτομέρειες';

  @override
  String get search => 'Αναζήτηση';

  @override
  String get undo => 'Αναίρεση';

  @override
  String get redo => 'Επανάληψη';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get duplicate => 'Δημιουργία αντιγράφου';

  @override
  String get edit => 'Επεξεργασία';

  @override
  String get copy => 'Αντιγραφή';

  @override
  String get rotate => 'Περιστροφή';

  @override
  String get confirm => 'Επιβεβαίωση';

  @override
  String get discard => 'Απόρριψη';

  @override
  String get keepEditing => 'Συνέχεια επεξεργασίας';

  @override
  String get gotIt => 'Εντάξει';

  @override
  String get allow => 'Να επιτρέπεται';

  @override
  String get openSettings => 'Άνοιγμα ρυθμίσεων';

  @override
  String get moreOptions => 'Περισσότερες επιλογές';

  @override
  String get exitPrompt => 'Θέλετε σίγουρα να κλείσετε την εφαρμογή;';

  @override
  String get permissionRequiredTitle => 'Απαιτείται άδεια';

  @override
  String get permissionRequiredBodyBefore =>
      'Για να διαβάσετε και να επεξεργαστείτε έγγραφα στη συσκευή σας, επιτρέψτε στο ';

  @override
  String get permissionRequiredBodyAfter =>
      ' να έχει πρόσβαση σε όλα τα αρχεία σας';

  @override
  String get couldNotOpenPermissionSettings =>
      'Δεν ήταν δυνατό το άνοιγμα των ρυθμίσεων αδειών Android';

  @override
  String get languageTitle => 'Γλώσσα';

  @override
  String get searchLanguages => 'Αναζήτηση γλωσσών';

  @override
  String get confirmLanguage => 'Επιβεβαίωση γλώσσας';

  @override
  String get applyLanguage => 'Εφαρμογή';

  @override
  String get systemDefault => 'Προεπιλογή';

  @override
  String get systemDefaultSubtitle => 'Χρήση της γλώσσας συστήματος';

  @override
  String get currentlyApplied => 'Τρέχουσα';

  @override
  String get noMatchingLanguages => 'Δεν βρέθηκαν αντίστοιχες γλώσσες';

  @override
  String get translationComplete => 'Πλήρης μετάφραση';

  @override
  String get translationPartial => 'Μερική μετάφραση (εφεδρικά αγγλικά)';

  @override
  String get translationAwaiting => 'Αγγλικά ως εφεδρεία (εκκρεμεί μετάφραση)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Η πλήρης μετάφραση για τη γλώσσα $language δεν είναι ακόμη διαθέσιμη. Η διεπαφή της εφαρμογής θα χρησιμοποιεί αγγλικά μέχρι να προστεθούν μεταφρασμένοι πόροι.';
  }

  @override
  String get allFiles => 'Όλα τα αρχεία';

  @override
  String get directories => 'Κατάλογοι';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get toolsSection => 'Εργαλεία';

  @override
  String filesCount(String count) {
    return '$count αρχεία';
  }

  @override
  String get accessNeeded => 'Απαιτείται πρόσβαση';

  @override
  String get waitingForStorageAccess =>
      'Αναμονή για πρόσβαση στον χώρο αποθήκευσης…';

  @override
  String get allowStorageAccessToCount =>
      'Επιτρέψτε την πρόσβαση στον χώρο αποθήκευσης για καταμέτρηση αρχείων';

  @override
  String get cameraPermissionRequired => 'Απαιτείται άδεια κάμερας';

  @override
  String get cameraPermissionMessage =>
      'Επιτρέψτε την πρόσβαση στην κάμερα από τις Ρυθμίσεις για σάρωση εγγράφων.';

  @override
  String get cameraAccessNeeded =>
      'Απαιτείται πρόσβαση στην κάμερα για τη σάρωση εγγράφων.';

  @override
  String get couldNotOpenCamera =>
      'Δεν ήταν δυνατό το άνοιγμα της κάμερας. Δοκιμάστε ξανά.';

  @override
  String get categoryAll => 'Όλα';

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
  String get categoryBookmark => 'Σελιδοδείκτης';

  @override
  String get categoryRecent => 'Πρόσφατα';

  @override
  String get toolImageToPdf => 'Εικόνα σε PDF';

  @override
  String get toolScanToPdf => 'Σάρωση σε PDF';

  @override
  String get toolCreatePdf => 'Δημιουργία PDF';

  @override
  String get toolPdfToWord => 'PDF σε Word';

  @override
  String get toolWordToPdf => 'Word σε PDF';

  @override
  String get toolPdfToImage => 'PDF σε εικόνα';

  @override
  String get toolPptToPdf => 'PPT σε PDF';

  @override
  String get toolEditText => 'Επεξεργασία κειμένου';

  @override
  String get toolAnnotatePdf => 'Σχολιασμός PDF';

  @override
  String get toolAddText => 'Προσθήκη κειμένου';

  @override
  String get toolFillSignPdf => 'Συμπλήρωση και υπογραφή PDF';

  @override
  String get toolMergePdf => 'Συγχώνευση PDF';

  @override
  String get toolSplitPdf => 'Διαίρεση PDF';

  @override
  String get toolManagePages => 'Διαχείριση σελίδων';

  @override
  String get toolCompressPdf => 'Συμπίεση PDF';

  @override
  String get sortFiles => 'Ταξινόμηση αρχείων';

  @override
  String get sortBy => 'Ταξινόμηση κατά';

  @override
  String get sortOrder => 'Σειρά';

  @override
  String get sortName => 'Όνομα';

  @override
  String get sortDate => 'Ημερομηνία';

  @override
  String get sortFileSize => 'Μέγεθος αρχείου';

  @override
  String get sortFileType => 'Τύπος αρχείου';

  @override
  String get sortAscending => 'Αύξουσα';

  @override
  String get sortDescending => 'Φθίνουσα';

  @override
  String get storageAccessNeededToShowFiles =>
      'Απαιτείται πρόσβαση στον χώρο αποθήκευσης για εμφάνιση αρχείων';

  @override
  String get waitingForAccess => 'Αναμονή για πρόσβαση…';

  @override
  String get allowStorageAccess =>
      'Να επιτρέπεται η πρόσβαση στον χώρο αποθήκευσης';

  @override
  String get noRecentFiles => 'Δεν υπάρχουν πρόσφατα αρχεία';

  @override
  String get noBookmarkedFiles => 'Δεν υπάρχουν αρχεία με σελιδοδείκτη';

  @override
  String noCategoryFilesFound(String category) {
    return 'Δεν βρέθηκαν αρχεία $category';
  }

  @override
  String get searchForFiles => 'Αναζήτηση αρχείων...';

  @override
  String get clearSearch => 'Εκκαθάριση αναζήτησης';

  @override
  String get storageAccessNeededToSearch =>
      'Απαιτείται πρόσβαση στον χώρο αποθήκευσης για αναζήτηση αρχείων';

  @override
  String get noFilesFound => 'Δεν βρέθηκαν αρχεία';

  @override
  String get noMatchingFiles => 'Δεν βρέθηκαν αντίστοιχα αρχεία';

  @override
  String get searchFolders => 'Αναζήτηση φακέλων';

  @override
  String get internalStorage => 'Εσωτερικός χώρος αποθήκευσης';

  @override
  String get storageAccessNeededDirectories =>
      'Απαιτείται πρόσβαση στον χώρο αποθήκευσης για εμφάνιση καταλόγων';

  @override
  String get noMatchingFoldersOrFiles =>
      'Δεν βρέθηκαν αντίστοιχοι φάκελοι ή αρχεία';

  @override
  String get emptyDirectory => 'Δεν υπάρχουν φάκελοι ή έγγραφα εδώ';

  @override
  String get generalSection => 'Γενικά';

  @override
  String get othersSection => 'Άλλα';

  @override
  String get appTheme => 'Θέμα εφαρμογής';

  @override
  String get appLanguage => 'Γλώσσα εφαρμογής';

  @override
  String get rateUs => 'Αξιολογήστε μας';

  @override
  String get feedbackOrSuggestions => 'Σχόλια ή προτάσεις';

  @override
  String get moreApps => 'Περισσότερες εφαρμογές';

  @override
  String get privacyAndPolicy => 'Απόρρητο και πολιτική';

  @override
  String get shareApp => 'Κοινή χρήση εφαρμογής';

  @override
  String get searchSettings => 'Αναζήτηση στις ρυθμίσεις...';

  @override
  String get closeSearch => 'Κλείσιμο αναζήτησης';

  @override
  String get noMatchingSettings => 'Δεν βρέθηκαν αντίστοιχες ρυθμίσεις';

  @override
  String get themeSystemDefault => 'Προεπιλογή συστήματος';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get themeDark => 'Σκούρο';

  @override
  String get applyTheme => 'Εφαρμογή θέματος';

  @override
  String get unableOpenFileAccessSettings =>
      'Δεν ήταν δυνατό το άνοιγμα των ρυθμίσεων πρόσβασης αρχείων Android.';

  @override
  String get noEmailAppAvailable =>
      'Δεν υπάρχει διαθέσιμη εφαρμογή ηλεκτρονικού ταχυδρομείου σε αυτήν τη συσκευή.';

  @override
  String get unableOpenEmailApp =>
      'Δεν ήταν δυνατό το άνοιγμα της εφαρμογής ηλεκτρονικού ταχυδρομείου.';

  @override
  String get selectAFile => 'Επιλέξτε αρχείο';

  @override
  String get searchPdfs => 'Αναζήτηση PDF';

  @override
  String get searchWordDocuments => 'Αναζήτηση εγγράφων Word';

  @override
  String get searchPowerPointFiles => 'Αναζήτηση αρχείων PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Δεν ήταν δυνατή η πρόσβαση στα αρχεία της συσκευής.';

  @override
  String get couldNotScanEditableText =>
      'Δεν ήταν δυνατή η σάρωση αυτού του PDF για επεξεργάσιμο κείμενο.';

  @override
  String get noEditingTextFound =>
      'Δεν βρέθηκε κείμενο προς επεξεργασία. Επιλέξτε άλλο αρχείο.';

  @override
  String get couldNotOpenManagePages =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του PDF για διαχείριση σελίδων.';

  @override
  String get couldNotOpenAnnotate =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του PDF για σχολιασμό.';

  @override
  String get couldNotOpenFillSign =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του PDF για συμπλήρωση και υπογραφή.';

  @override
  String get couldNotOpenAddText =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του PDF για επεξεργασία.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Οι σελίδες PDF ενημερώθηκαν και αποθηκεύτηκαν στις Λήψεις.';

  @override
  String get fileName => 'Όνομα αρχείου';

  @override
  String get enterFileName => 'Εισαγάγετε όνομα αρχείου';

  @override
  String get validPdfFilename => 'Εισαγάγετε έγκυρο όνομα αρχείου PDF.';

  @override
  String get clearFilename => 'Εκκαθάριση ονόματος αρχείου';

  @override
  String get pageSize => 'Μέγεθος σελίδας';

  @override
  String get pageColor => 'Χρώμα σελίδας';

  @override
  String get orientation => 'Προσανατολισμός';

  @override
  String get pageCount => 'Αριθμός σελίδων';

  @override
  String get portrait => 'Κατακόρυφος';

  @override
  String get landscape => 'Οριζόντιος';

  @override
  String get addPage => 'Προσθήκη σελίδας';

  @override
  String get addText => 'Προσθήκη κειμένου';

  @override
  String get addImage => 'Προσθήκη εικόνας';

  @override
  String get annotate => 'Σχολιασμός';

  @override
  String get fillAndSign => 'Συμπλήρωση και υπογραφή';

  @override
  String get closeEditor => 'Κλείσιμο επεξεργαστή';

  @override
  String get help => 'Βοήθεια';

  @override
  String get createPdf => 'Δημιουργία PDF';

  @override
  String get addSelectedImages => 'Προσθήκη επιλεγμένων εικόνων';

  @override
  String get useSignature => 'Χρήση υπογραφής';

  @override
  String get tapToAddSymbol => 'Πατήστε οπουδήποτε για να προσθέσετε σύμβολο';

  @override
  String get textCopied => 'Το κείμενο αντιγράφηκε στο πρόχειρο';

  @override
  String get pdfEditedSuccessfully => 'Το PDF επεξεργάστηκε με επιτυχία';

  @override
  String get pdfFilledSignedSuccessfully =>
      'Το PDF συμπληρώθηκε και υπογράφηκε με επιτυχία';

  @override
  String get enterText => 'Εισαγάγετε κείμενο';

  @override
  String get autoFit => 'Αυτόματη προσαρμογή';

  @override
  String get bold => 'Έντονα';

  @override
  String get italic => 'Πλάγια';

  @override
  String get underline => 'Υπογράμμιση';

  @override
  String get strikethrough => 'Διακριτή διαγραφή';

  @override
  String get chooseColor => 'Επιλογή χρώματος';

  @override
  String get useColor => 'Χρήση χρώματος';

  @override
  String get customColor => 'Προσαρμοσμένο χρώμα';

  @override
  String get eraser => 'Γόμα';

  @override
  String get clearAnnotationsOnPage => 'Εκκαθάριση σχολίων σε αυτήν τη σελίδα';

  @override
  String get smallSize => 'Μικρό μέγεθος';

  @override
  String get mediumSize => 'Μεσαίο μέγεθος';

  @override
  String get largeSize => 'Μεγάλο μέγεθος';

  @override
  String get lowQuality => 'Χαμηλή ποιότητα';

  @override
  String get goodQuality => 'Καλή ποιότητα';

  @override
  String get bestQuality => 'Άριστη ποιότητα';

  @override
  String get customRange => 'Προσαρμοσμένο εύρος';

  @override
  String get customRangeSubtitle => 'Διαίρεση με προσαρμοσμένο εύρος';

  @override
  String get fixedRange => 'Σταθερό εύρος';

  @override
  String get fixedRangeSubtitle => 'Διαίρεση ανά σταθερό διάστημα σελίδων';

  @override
  String get addPdfs => 'Προσθήκη PDF';

  @override
  String removeItem(String name) {
    return 'Αφαίρεση $name';
  }

  @override
  String get removeOutput => 'Αφαίρεση αποτελέσματος';

  @override
  String get editFilename => 'Επεξεργασία ονόματος αρχείου';

  @override
  String renameType(String fileType) {
    return 'Μετονομασία $fileType';
  }

  @override
  String get backToDashboard => 'Επιστροφή στον πίνακα ελέγχου';

  @override
  String get viewLocally => 'Προβολή τοπικά';

  @override
  String get compress => 'Συμπίεση';

  @override
  String get compressingPdf => 'Γίνεται συμπίεση του PDF...';

  @override
  String get convertToWord => 'Μετατροπή σε Word';

  @override
  String get convertToPdf => 'Μετατροπή σε PDF';

  @override
  String get viewOptions => 'Επιλογές προβολής';

  @override
  String get goToPage => 'Μετάβαση στη σελίδα';

  @override
  String get printAction => 'Εκτύπωση';

  @override
  String get presentInFullscreen => 'Παρουσίαση σε πλήρη οθόνη';

  @override
  String get exitPresentation => 'Έξοδος από την παρουσίαση';

  @override
  String get searchInDocument => 'Αναζήτηση στο έγγραφο';

  @override
  String get searchInPdf => 'Αναζήτηση στο PDF';

  @override
  String get searchInPresentation => 'Αναζήτηση στην παρουσίαση';

  @override
  String get storagePath => 'Διαδρομή αποθήκευσης';

  @override
  String get lastModified => 'Τελευταία τροποποίηση';

  @override
  String get lastViewed => 'Τελευταία προβολή';

  @override
  String get unableToOpenFile =>
      'Δεν ήταν δυνατό το άνοιγμα αυτού του αρχείου.';

  @override
  String get unableToShareFile =>
      'Δεν ήταν δυνατή η κοινή χρήση αυτού του αρχείου.';

  @override
  String get unableToUpdateBookmark =>
      'Δεν ήταν δυνατή η ενημέρωση του σελιδοδείκτη.';

  @override
  String get sharingNotAvailable =>
      'Η κοινή χρήση δεν είναι διαθέσιμη σε αυτήν τη συσκευή.';

  @override
  String get printingNotAvailablePdf =>
      'Η εκτύπωση PDF είναι διαθέσιμη στο Android.';

  @override
  String get sharingNotAvailablePdf =>
      'Η κοινή χρήση PDF είναι διαθέσιμη στο Android.';

  @override
  String get printingNotAvailableExcel =>
      'Η εκτύπωση αρχείων Excel δεν είναι ακόμη διαθέσιμη.';

  @override
  String get printingNotAvailablePpt =>
      'Η εκτύπωση αρχείων PowerPoint δεν είναι ακόμη διαθέσιμη.';

  @override
  String get printingNotAvailableTxt =>
      'Η εκτύπωση αρχείων κειμένου δεν είναι ακόμη διαθέσιμη.';

  @override
  String get printingNotAvailableWord =>
      'Η εκτύπωση εγγράφων Word δεν είναι ακόμη διαθέσιμη.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Δεν ήταν δυνατή η αποθήκευση του PDF που μετατράπηκε.';

  @override
  String get crop => 'Περικοπή';

  @override
  String get doodle => 'Σχέδιο';

  @override
  String get textTool => 'Κείμενο';

  @override
  String get leftLabel => 'Αριστερά';

  @override
  String get rightLabel => 'Δεξιά';

  @override
  String get removePage => 'Αφαίρεση σελίδας';

  @override
  String addPagesCount(int count) {
    return 'Προσθήκη $count σελίδων';
  }

  @override
  String get couldNotLoadImage =>
      'Δεν ήταν δυνατή η φόρτωση αυτής της εικόνας.';

  @override
  String get couldNotCropImages =>
      'Δεν ήταν δυνατή η περικοπή των επιλεγμένων εικόνων.';

  @override
  String get couldNotExportDoodle => 'Δεν ήταν δυνατή η εξαγωγή του σχεδίου.';

  @override
  String get couldNotFinishProcessingImages =>
      'Δεν ήταν δυνατή η ολοκλήρωση της επεξεργασίας εικόνων.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Δεν ήταν δυνατό το άνοιγμα του επεξεργαστή σχεδίων.';

  @override
  String get couldNotOpenTextEditor =>
      'Δεν ήταν δυνατό το άνοιγμα του επεξεργαστή κειμένου.';
}
