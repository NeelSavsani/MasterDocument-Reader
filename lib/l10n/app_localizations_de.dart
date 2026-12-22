// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get apply => 'Anwenden';

  @override
  String get save => 'Speichern';

  @override
  String get done => 'Fertig';

  @override
  String get create => 'Erstellen';

  @override
  String get next => 'Weiter';

  @override
  String get start => 'Start';

  @override
  String get back => 'Zurück';

  @override
  String get close => 'Schließen';

  @override
  String get clear => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get open => 'Öffnen';

  @override
  String get share => 'Teilen';

  @override
  String get details => 'Details';

  @override
  String get search => 'Suchen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get redo => 'Wiederholen';

  @override
  String get delete => 'Löschen';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get copy => 'Kopieren';

  @override
  String get rotate => 'Drehen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get allow => 'Zulassen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get exitPrompt => 'Möchten Sie wirklich beenden?';

  @override
  String get permissionRequiredTitle => 'Berechtigung erforderlich';

  @override
  String get permissionRequiredBodyBefore =>
      'Um Dokumente auf Ihrem Gerät zu lesen und zu bearbeiten, erlauben Sie bitte ';

  @override
  String get permissionRequiredBodyAfter =>
      ' den Zugriff auf alle Ihre Dateien';

  @override
  String get couldNotOpenPermissionSettings =>
      'Android-Berechtigungseinstellungen konnten nicht geöffnet werden';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get searchLanguages => 'Sprachen suchen';

  @override
  String get confirmLanguage => 'Sprache bestätigen';

  @override
  String get applyLanguage => 'Anwenden';

  @override
  String get systemDefault => 'Standard';

  @override
  String get systemDefaultSubtitle => 'Systemsprache verwenden';

  @override
  String get currentlyApplied => 'Aktuell';

  @override
  String get noMatchingLanguages => 'Keine passenden Sprachen';

  @override
  String get translationComplete => 'Vollständige Übersetzung';

  @override
  String get translationPartial =>
      'Teilweise Übersetzung (Englisch als Fallback)';

  @override
  String get translationAwaiting =>
      'Englisch-Fallback (Übersetzung ausstehend)';

  @override
  String translationAwaitingNotice(String language) {
    return 'Eine vollständige Übersetzung ist für $language noch nicht verfügbar. Die App bleibt auf Englisch, bis Übersetzungen hinzugefügt werden.';
  }

  @override
  String get allFiles => 'Alle Dateien';

  @override
  String get directories => 'Ordner';

  @override
  String get settings => 'Einstellungen';

  @override
  String get converterSection => 'Konverter';

  @override
  String get toolsSection => 'Werkzeuge';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Dateien',
      one: '$countString Datei',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'Zugriff erforderlich';

  @override
  String get waitingForStorageAccess => 'Warten auf Speicherzugriff…';

  @override
  String get allowStorageAccessToCount =>
      'Speicherzugriff zum Zählen der Dateien zulassen';

  @override
  String get cameraPermissionRequired => 'Kameraberechtigung erforderlich';

  @override
  String get cameraPermissionMessage =>
      'Erlauben Sie den Kamerazugriff in den Einstellungen, um Dokumente zu scannen.';

  @override
  String get cameraAccessNeeded =>
      'Für das Scannen von Dokumenten ist Kamerazugriff erforderlich.';

  @override
  String get couldNotOpenCamera =>
      'Kamera konnte nicht geöffnet werden. Erneut versuchen.';

  @override
  String get categoryAll => 'Alle';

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
  String get categoryBookmark => 'Lesezeichen';

  @override
  String get categoryRecent => 'Zuletzt';

  @override
  String get toolImageToPdf => 'Bild in PDF';

  @override
  String get toolScanToPdf => 'In PDF scannen';

  @override
  String get toolCreatePdf => 'PDF erstellen';

  @override
  String get toolPdfToWord => 'PDF in Word';

  @override
  String get toolWordToPdf => 'Word in PDF';

  @override
  String get toolPdfToImage => 'PDF in Bild';

  @override
  String get toolPptToPdf => 'PPT in PDF';

  @override
  String get toolEditText => 'Text bearbeiten';

  @override
  String get toolAnnotatePdf => 'PDF kommentieren';

  @override
  String get toolAddText => 'Text hinzufügen';

  @override
  String get toolFillSignPdf => 'PDF ausfüllen & signieren';

  @override
  String get toolMergePdf => 'PDF zusammenführen';

  @override
  String get toolSplitPdf => 'PDF teilen';

  @override
  String get toolManagePages => 'Seiten verwalten';

  @override
  String get toolCompressPdf => 'PDF komprimieren';

  @override
  String get toolRecycleBin => 'Papierkorb';

  @override
  String get sortFiles => 'Dateien sortieren';

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String get sortOrder => 'Reihenfolge';

  @override
  String get sortName => 'Name';

  @override
  String get sortDate => 'Datum';

  @override
  String get sortFileSize => 'Dateigröße';

  @override
  String get sortFileType => 'Dateityp';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortDescending => 'Absteigend';

  @override
  String get storageAccessNeededToShowFiles =>
      'Speicherzugriff erforderlich, um Dateien anzuzeigen';

  @override
  String get waitingForAccess => 'Warten auf Zugriff…';

  @override
  String get allowStorageAccess => 'Speicherzugriff zulassen';

  @override
  String get noRecentFiles => 'Keine zuletzt verwendeten Dateien';

  @override
  String get noBookmarkedFiles => 'Keine Lesezeichen-Dateien';

  @override
  String noCategoryFilesFound(String category) {
    return 'Keine $category-Dateien gefunden';
  }

  @override
  String get searchForFiles => 'Dateien suchen...';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get storageAccessNeededToSearch =>
      'Speicherzugriff erforderlich, um Dateien zu suchen';

  @override
  String get noFilesFound => 'Keine Dateien gefunden';

  @override
  String get noMatchingFiles => 'Keine passenden Dateien';

  @override
  String get searchFolders => 'Ordner suchen';

  @override
  String get internalStorage => 'Interner Speicher';

  @override
  String get storageAccessNeededDirectories =>
      'Speicherzugriff erforderlich, um Ordner anzuzeigen';

  @override
  String get noMatchingFoldersOrFiles => 'Keine passenden Ordner oder Dateien';

  @override
  String get emptyDirectory => 'Keine Ordner oder Dokumente vorhanden';

  @override
  String get generalSection => 'Allgemein';

  @override
  String get othersSection => 'Sonstiges';

  @override
  String get appTheme => 'App-Design';

  @override
  String get appLanguage => 'App-Sprache';

  @override
  String get rateUs => 'Bewerten';

  @override
  String get feedbackOrSuggestions => 'Feedback oder Vorschläge';

  @override
  String get moreApps => 'Weitere Apps';

  @override
  String get privacyAndPolicy => 'Datenschutzrichtlinie';

  @override
  String get shareApp => 'App teilen';

  @override
  String get searchSettings => 'Einstellungen durchsuchen...';

  @override
  String get closeSearch => 'Suche schließen';

  @override
  String get noMatchingSettings => 'Keine passenden Einstellungen';

  @override
  String get themeSystemDefault => 'Systemstandard';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get applyTheme => 'Design anwenden';

  @override
  String get unableOpenFileAccessSettings =>
      'Android-Dateizugriffseinstellungen konnten nicht geöffnet werden.';

  @override
  String get noEmailAppAvailable =>
      'Auf diesem Gerät ist keine E-Mail-App verfügbar.';

  @override
  String get unableOpenEmailApp => 'E-Mail-App konnte nicht geöffnet werden.';

  @override
  String get selectAFile => 'Datei auswählen';

  @override
  String get searchPdfs => 'PDFs suchen';

  @override
  String get searchWordDocuments => 'Word-Dokumente suchen';

  @override
  String get searchPowerPointFiles => 'PowerPoint-Dateien suchen';

  @override
  String get couldNotAccessDeviceFiles =>
      'Auf Gerätedateien konnte nicht zugegriffen werden.';

  @override
  String get couldNotScanEditableText =>
      'Dieses PDF konnte nicht nach bearbeitbarem Text durchsucht werden.';

  @override
  String get noEditingTextFound =>
      'Kein bearbeitbarer Text gefunden. Bitte wählen Sie eine andere Datei';

  @override
  String get couldNotOpenManagePages =>
      'Dieses PDF konnte nicht zur Seitenverwaltung geöffnet werden.';

  @override
  String get couldNotOpenAnnotate =>
      'Dieses PDF konnte nicht zum Kommentieren geöffnet werden.';

  @override
  String get couldNotOpenFillSign =>
      'Dieses PDF konnte nicht zum Ausfüllen und Signieren geöffnet werden.';

  @override
  String get couldNotOpenAddText =>
      'Dieses PDF konnte nicht zum Bearbeiten geöffnet werden.';

  @override
  String get pdfPagesUpdatedNotice =>
      'PDF-Seiten aktualisiert und in Downloads gespeichert.';

  @override
  String get fileName => 'Dateiname';

  @override
  String get enterFileName => 'Dateinamen eingeben';

  @override
  String get validPdfFilename => 'Gültigen PDF-Dateinamen eingeben.';

  @override
  String get clearFilename => 'Dateinamen löschen';

  @override
  String get pageSize => 'Seitengröße';

  @override
  String get pageColor => 'Seitenfarbe';

  @override
  String get orientation => 'Ausrichtung';

  @override
  String get pageCount => 'Seitenzahl';

  @override
  String get portrait => 'Hochformat';

  @override
  String get landscape => 'Querformat';

  @override
  String get addPage => 'Seite hinzufügen';

  @override
  String get addText => 'Text hinzufügen';

  @override
  String get addImage => 'Bild hinzufügen';

  @override
  String get annotate => 'Kommentieren';

  @override
  String get fillAndSign => 'Ausfüllen & signieren';

  @override
  String get closeEditor => 'Editor schließen';

  @override
  String get help => 'Hilfe';

  @override
  String get createPdf => 'PDF erstellen';

  @override
  String get addSelectedImages => 'Ausgewählte Bilder hinzufügen';

  @override
  String get useSignature => 'Signatur verwenden';

  @override
  String get tapToAddSymbol =>
      'Tippen Sie irgendwo, um ein Symbol hinzuzufügen';

  @override
  String get textCopied => 'Text in die Zwischenablage kopiert';

  @override
  String get pdfEditedSuccessfully => 'PDF erfolgreich bearbeitet';

  @override
  String get pdfFilledSignedSuccessfully =>
      'PDF erfolgreich ausgefüllt und signiert';

  @override
  String get enterText => 'Text eingeben';

  @override
  String get autoFit => 'Automatisch anpassen';

  @override
  String get bold => 'Fett';

  @override
  String get italic => 'Kursiv';

  @override
  String get underline => 'Unterstrichen';

  @override
  String get strikethrough => 'Durchgestrichen';

  @override
  String get chooseColor => 'Farbe wählen';

  @override
  String get useColor => 'Farbe verwenden';

  @override
  String get customColor => 'Benutzerdefinierte Farbe';

  @override
  String get eraser => 'Radierer';

  @override
  String get clearAnnotationsOnPage =>
      'Alle Anmerkungen auf dieser Seite löschen';

  @override
  String get smallSize => 'Kleine Größe';

  @override
  String get mediumSize => 'Mittlere Größe';

  @override
  String get largeSize => 'Große Größe';

  @override
  String get lowQuality => 'Niedrige Qualität';

  @override
  String get goodQuality => 'Gute Qualität';

  @override
  String get bestQuality => 'Beste Qualität';

  @override
  String get customRange => 'Benutzerdefinierter Bereich';

  @override
  String get customRangeSubtitle => 'Nach benutzerdefiniertem Bereich teilen';

  @override
  String get fixedRange => 'Fester Bereich';

  @override
  String get fixedRangeSubtitle => 'Nach festem Seitenintervall teilen';

  @override
  String get addPdfs => 'PDFs hinzufügen';

  @override
  String removeItem(String name) {
    return '$name entfernen';
  }

  @override
  String get removeOutput => 'Ausgabe entfernen';

  @override
  String get editFilename => 'Dateinamen bearbeiten';

  @override
  String renameType(String fileType) {
    return '$fileType umbenennen';
  }

  @override
  String get backToDashboard => 'Zurück zum Dashboard';

  @override
  String get viewLocally => 'Lokal ansehen';

  @override
  String get compress => 'Komprimieren';

  @override
  String get compressingPdf => 'PDF wird komprimiert...';

  @override
  String get convertToWord => 'In Word konvertieren';

  @override
  String get convertToPdf => 'In PDF konvertieren';

  @override
  String get viewOptions => 'Ansichtsoptionen';

  @override
  String get goToPage => 'Gehe zu Seite';

  @override
  String get printAction => 'Drucken';

  @override
  String get presentInFullscreen => 'Im Vollbild präsentieren';

  @override
  String get exitPresentation => 'Präsentation beenden';

  @override
  String get searchInDocument => 'Im Dokument suchen';

  @override
  String get searchInPdf => 'Im PDF suchen';

  @override
  String get searchInPresentation => 'In Präsentation suchen';

  @override
  String get storagePath => 'Speicherpfad';

  @override
  String get lastModified => 'Zuletzt geändert';

  @override
  String get lastViewed => 'Zuletzt angesehen';

  @override
  String get unableToOpenFile => 'Diese Datei konnte nicht geöffnet werden.';

  @override
  String get unableToShareFile => 'Diese Datei konnte nicht geteilt werden.';

  @override
  String get unableToUpdateBookmark =>
      'Lesezeichen konnte nicht aktualisiert werden.';

  @override
  String get sharingNotAvailable =>
      'Teilen ist auf diesem Gerät nicht verfügbar.';

  @override
  String get printingNotAvailablePdf => 'PDF-Druck ist auf Android verfügbar.';

  @override
  String get sharingNotAvailablePdf => 'PDF-Teilen ist auf Android verfügbar.';

  @override
  String get printingNotAvailableExcel =>
      'Das Drucken von Excel-Dateien ist noch nicht verfügbar.';

  @override
  String get printingNotAvailablePpt =>
      'Das Drucken von PowerPoint-Dateien ist noch nicht verfügbar.';

  @override
  String get printingNotAvailableTxt =>
      'Das Drucken von Textdateien ist noch nicht verfügbar.';

  @override
  String get printingNotAvailableWord =>
      'Das Drucken von Word-Dokumenten ist noch nicht verfügbar.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Konvertiertes PDF konnte nicht gespeichert werden.';

  @override
  String get crop => 'Zuschneiden';

  @override
  String get doodle => 'Zeichnen';

  @override
  String get textTool => 'Text';

  @override
  String get leftLabel => 'Links';

  @override
  String get rightLabel => 'Rechts';

  @override
  String get removePage => 'Seite entfernen';

  @override
  String addPagesCount(int count) {
    return '$count Seite(n) hinzufügen';
  }

  @override
  String get couldNotLoadImage => 'Dieses Bild konnte nicht geladen werden.';

  @override
  String get couldNotCropImages =>
      'Ausgewählte Bilder konnten nicht zugeschnitten werden.';

  @override
  String get couldNotExportDoodle =>
      'Zeichnung konnte nicht exportiert werden.';

  @override
  String get couldNotFinishProcessingImages =>
      'Bildverarbeitung konnte nicht abgeschlossen werden.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Zeicheneditor konnte nicht geöffnet werden.';

  @override
  String get couldNotOpenTextEditor =>
      'Texteditor konnte nicht geöffnet werden.';

  @override
  String get brushSize => 'Pinselgröße';

  @override
  String get createSignature => 'Unterschrift erstellen';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get unsavedEditsMessage =>
      'Ihre Dokumentänderungen wurden nicht gespeichert.';

  @override
  String get splitMethod => 'Teilungsmethode';

  @override
  String get intervalSettings => 'Intervalleinstellungen';

  @override
  String get convertedSuccessfully => 'Erfolgreich konvertiert';

  @override
  String get continueAction => 'Weiter';

  @override
  String get selectPages => 'Seiten auswählen';

  @override
  String get applyToAll => 'Auf alle anwenden';

  @override
  String get tapToEnter => 'Zum Eingeben tippen';

  @override
  String get opacity => 'Deckkraft';

  @override
  String get fontSize => 'Schriftgröße';

  @override
  String get selectedImagesLabel => 'Ausgewählte Bilder:';

  @override
  String get brushTool => 'Pinsel';

  @override
  String get lineTool => 'Linie';

  @override
  String get arrowTool => 'Pfeil';

  @override
  String get rectangleTool => 'Rechteck';

  @override
  String get roundedRectangleTool => 'Abgerundetes Rechteck';

  @override
  String get circleTool => 'Kreis';

  @override
  String get starTool => 'Stern';

  @override
  String get triangleTool => 'Dreieck';

  @override
  String get sizeLabel => 'Größe';

  @override
  String get pdfNameAlreadyExists =>
      'Eine PDF-Datei mit diesem Namen ist bereits vorhanden. Wähle einen anderen Namen.';

  @override
  String get longPressToSort => 'Zum manuellen Sortieren lange drücken';

  @override
  String get keepOnePage =>
      'Behalte mindestens eine Seite, um das PDF zu speichern.';

  @override
  String get addOneImage =>
      'Füge mindestens ein Bild hinzu, um ein PDF zu erstellen.';

  @override
  String get chooseAlbum => 'Album auswählen';

  @override
  String get editorTips => 'Tipps zum Editor';

  @override
  String get editorTipsDescription =>
      'Verwende die Werkzeugleiste, um Text, Bilder, Freihandnotizen oder eine Unterschrift hinzuzufügen. Tippe auf ein Objekt, um es auszuwählen, ziehe es zum Verschieben und nutze den Eckgriff zum Ändern der Größe. Rückgängig und Wiederholen befinden sich oben. Bestätige, um dein PDF zu erstellen.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Seite $current von $total';
  }

  @override
  String get tapToEdit => 'Zum Bearbeiten tippen';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bilder erstellt',
      one: '1 Bild erstellt',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'Text und Absätze wurden auf diesem Gerät konvertiert. Bilder und komplexe Layouts können abweichen.';

  @override
  String renameFileType(String fileType) {
    return '$fileType umbenennen';
  }

  @override
  String savedBytes(String size) {
    return '$size gespart';
  }

  @override
  String get noSpaceSaved => 'Kein Speicherplatz gespart';

  @override
  String reductionPercent(String percent) {
    return '$percent% Reduzierung';
  }

  @override
  String get outputLargerThanOriginal => 'Ausgabe ist größer als das Original';

  @override
  String get outputUnchanged => 'Ausgabegröße ist unverändert';

  @override
  String get originalPdfLabel => 'Original-PDF';

  @override
  String get originalSizeLabel => 'Originalgröße';

  @override
  String get compressedSizeLabel => 'Komprimierte Größe';

  @override
  String get spaceSavedLabel => 'Gespeicherter Speicherplatz';

  @override
  String get reductionLabel => 'Reduzierung';

  @override
  String get convertedImagePreview => 'Vorschau des konvertierten Bildes';

  @override
  String get sourcePdfPreview => 'Vorschau der Quell-PDF';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType wurde erfolgreich umbenannt';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Eine Datei vom Typ $fileType mit diesem Namen ist bereits vorhanden';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'Erstellte $fileType nicht gefunden';
  }

  @override
  String get pdfHasNoPages => 'Das PDF enthält keine Seiten';

  @override
  String get pdfPreviewRenderFailed =>
      'PDF-Vorschau konnte nicht gerendert werden';

  @override
  String get pdfPreviewEncodeFailed =>
      'PDF-Vorschau konnte nicht codiert werden';

  @override
  String get invalidFileNameCharacters =>
      'Der Dateiname enthält ungültige Zeichen';

  @override
  String get renameUnavailable =>
      'Umbenennen ist auf diesem Gerät nicht verfügbar';

  @override
  String get pdfUnavailable => 'PDF-Datei ist nicht verfügbar';

  @override
  String get downloadsUnavailable => 'Downloads konnten nicht geöffnet werden';

  @override
  String get fileManagerUnavailable =>
      'Dateimanager ist auf diesem Gerät nicht verfügbar';

  @override
  String get openFileInAppFailed =>
      'Datei konnte in dieser App nicht geöffnet werden';

  @override
  String get compressionLabel => 'Komprimierung';

  @override
  String get compressedSuccessfully => 'Komprimierung erfolgreich';

  @override
  String get imagesConvertedSuccessfully => 'Bilder erfolgreich konvertiert';

  @override
  String couldNotRenameFileType(String fileType) {
    return '$fileType konnte nicht umbenannt werden';
  }

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get addPages => 'Seiten hinzufügen';

  @override
  String pageNumber(int number) {
    return 'Seite $number';
  }

  @override
  String get couldNotAccessStorage => 'Zugriff auf den Speicher nicht möglich.';

  @override
  String get pdfNoLongerAvailable =>
      'Diese PDF-Datei ist nicht mehr verfügbar.';

  @override
  String get unableToOpenThisPdf =>
      'Diese PDF-Datei konnte nicht geöffnet werden.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'Zum Anzeigen von PDFs ist Speicherzugriff erforderlich';

  @override
  String get noPdfFilesFound => 'Keine PDF-Dateien gefunden';

  @override
  String get noMatchingPdfsFound => 'Keine passenden PDF-Dateien gefunden';

  @override
  String get addedToBookmark => 'Zu den Lesezeichen hinzugefügt';

  @override
  String get removedFromBookmark => 'Aus den Lesezeichen entfernt';

  @override
  String get removeBookmark => 'Lesezeichen entfernen';

  @override
  String get pageByPageHorizontal => 'Einzelseite – horizontal';

  @override
  String get pageByPageVertical => 'Einzelseite – vertikal';

  @override
  String get continuousHorizontal => 'Fortlaufend – horizontal';

  @override
  String get continuousVerticalDefault => 'Fortlaufend – vertikal (Standard)';

  @override
  String get unableToSharePdf => 'Diese PDF-Datei konnte nicht geteilt werden.';

  @override
  String get unableToPrintPdf =>
      'Diese PDF-Datei konnte nicht gedruckt werden.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF erfolgreich komprimiert und in Downloads gespeichert.';

  @override
  String get couldNotSaveCompressedPdf =>
      'Komprimierte PDF-Datei konnte nicht gespeichert werden.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Es konnte kein freier Dateiname ausgewählt werden.';

  @override
  String get couldNotSafelyCompressPdf =>
      'Diese PDF-Datei konnte nicht sicher komprimiert werden. Die Originaldatei wurde nicht geändert.';

  @override
  String get wordFileAlreadyExists =>
      'Eine Word-Datei mit diesem Namen ist bereits vorhanden. Wähle einen anderen Namen.';

  @override
  String get couldNotSaveWordFile =>
      'Word-Datei konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'Die gespeicherte DOCX-Datei konnte nicht überprüft werden.';

  @override
  String get notEnoughStorageForWord =>
      'Nicht genügend Speicherplatz zum Erstellen des Word-Dokuments.';

  @override
  String get pdfToWordConversionFailed =>
      'PDF-zu-Word-Konvertierung fehlgeschlagen.';

  @override
  String get couldNotReadPdfForWord =>
      'Diese PDF-Datei konnte nicht gelesen werden. Sie ist möglicherweise beschädigt oder passwortgeschützt.';

  @override
  String get convertingToWord => 'Konvertierung zu Word läuft...';

  @override
  String get enterPageNumberToJump => 'Seitennummer zum Springen eingeben';

  @override
  String pageNumberRange(int count) {
    return 'Seitennummer eingeben (1 bis $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Leselayout und Darstellung';

  @override
  String get compressionNoReduction =>
      'Es wurde keine nennenswerte Dateigrößenreduzierung erzielt. Das PDF ist möglicherweise bereits optimiert oder enthält nicht unterstützte Funktionen. Die Originaldatei wurde nicht geändert.';

  @override
  String get pptSlidesExportNotice =>
      'Folien werden als gerenderte Bilder exportiert. Der Text im PDF ist nicht auswählbar.';

  @override
  String get couldNotReadPresentation =>
      'Die ausgewählte Präsentation kann nicht gelesen werden.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Passwortgeschützte Präsentationen können nicht konvertiert werden.';

  @override
  String get couldNotConvertPresentation =>
      'Diese Präsentation konnte nicht konvertiert werden. Bitte versuche es erneut.';

  @override
  String get convertingToPdf => 'Konvertierung in PDF läuft...';

  @override
  String get enterSlideNumberToJump => 'Foliennummer zum Springen eingeben';

  @override
  String slideNumberRange(int count) {
    return 'Foliennummer eingeben (1 bis $count):';
  }

  @override
  String get unableToReadTextFile =>
      'Diese Textdatei konnte nicht gelesen werden.';

  @override
  String get continuousVertical => 'Fortlaufend - vertikal';

  @override
  String get unableToReadRtfFile =>
      'Diese RTF-Datei konnte nicht gelesen werden.';

  @override
  String get wordViewerPdfExportNotice =>
      'Dieser Viewer exportiert gerenderte Seiten. Der Text im PDF ist nicht auswählbar.';

  @override
  String get couldNotReadWordDocument =>
      'Das ausgewählte Word-Dokument kann nicht gelesen werden.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'Passwortgeschützte Word-Dokumente können nicht konvertiert werden.';

  @override
  String get couldNotConvertWordDocument =>
      'Dieses Word-Dokument konnte nicht konvertiert werden. Bitte versuche es erneut.';

  @override
  String galleryImageCount(int count) {
    return 'Bilder: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Ausgewählt: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Unterschrift $number';
  }

  @override
  String get createNewSignature => 'Neue Unterschrift erstellen';

  @override
  String get templateBlank => 'Leer';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Notizen';

  @override
  String get paperLetter => 'US-Letter';

  @override
  String get paperLegal => 'US-Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Seitenzahl verringern';

  @override
  String get increasePageCount => 'Seitenzahl erhöhen';

  @override
  String imageOfTotal(int current, int total) {
    return 'Bild $current von $total';
  }

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterAuto => 'Automatisch';

  @override
  String get filterDocs => 'Dokumente';

  @override
  String get filterColor => 'Farbe';

  @override
  String get filterImage => 'Bild';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Verbessern';

  @override
  String get filterEnhance2 => 'Verbessern 2';

  @override
  String get filterBlackWhite => 'Schwarzweiß';

  @override
  String get filterBlackWhite2 => 'Schwarzweiß 2';

  @override
  String get filterGray => 'Grau';

  @override
  String get filterInvert => 'Invertieren';

  @override
  String get couldNotProcessImage =>
      'Dieses Bild konnte nicht verarbeitet werden.';

  @override
  String get couldNotLoadGalleryImages =>
      'Bilder konnten nicht geladen werden. Prüfe den Fotozugriff und versuche es erneut.';

  @override
  String get closeAlbums => 'Alben schließen';

  @override
  String get allImages => 'Alle Bilder';

  @override
  String get deselectAll => 'Auswahl aufheben';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get noImagesInAlbum => 'Keine Bilder in diesem Album';

  @override
  String get deselectImage => 'Bild abwählen';

  @override
  String get selectImage => 'Bild auswählen';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder =>
      'Die ausgewählte Seitenreihenfolge ist ungültig.';

  @override
  String get couldNotSafelyReorderPdf =>
      'Die PDF konnte nicht sicher neu geordnet werden. Das Original wurde nicht geändert.';

  @override
  String get couldNotSavePdf =>
      'Die PDF konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String brushSizeValue(String size) {
    return 'Pinsel $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Radierer $size';
  }

  @override
  String get eraserActive => 'Radierer aktiv';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF erfolgreich annotiert.';

  @override
  String get addAnnotationBeforeSaving =>
      'Füge vor dem Speichern eine Anmerkung hinzu.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'Die PDF-Seiten haben sich geändert, während der Anmerkungseditor geöffnet war.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'PDF-Seite $page konnte nicht geladen werden.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Seite $page konnte nicht abgeschlossen werden.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'Die kommentierte PDF konnte nicht gespeichert werden. Das Original wurde nicht geändert.';

  @override
  String get switchToNavigationMode => 'Zum Navigationsmodus wechseln';

  @override
  String get switchToDrawingMode => 'Zum Zeichenmodus wechseln';

  @override
  String get signatureLabel => 'Unterschrift';

  @override
  String get checkSymbol => 'Häkchen';

  @override
  String get crossSymbol => 'Kreuz';

  @override
  String get squareSymbol => 'Quadrat';

  @override
  String get horizontalLine => 'Horizontale Linie';

  @override
  String get chooseImage => 'Bild auswählen';

  @override
  String get noGalleryImages => 'In der Galerie wurden keine Bilder gefunden.';

  @override
  String get tapToPlaceImage =>
      'Tippe an eine beliebige Stelle, um das Bild zu platzieren';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Die Bildergalerie konnte nicht geöffnet werden: $error';
  }

  @override
  String get couldNotAddImage => 'Dieses Bild konnte nicht hinzugefügt werden.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'Die PDF konnte nicht gespeichert werden. Das Original wurde nicht geändert.';

  @override
  String get couldNotSaveFilledPdf =>
      'Das ausgefüllte PDF konnte nicht gespeichert werden.';

  @override
  String get selectedPdfUnavailable =>
      'Das ausgewählte PDF ist nicht verfügbar.';

  @override
  String get invalidAnnotatedPdf => 'PDFium hat kein gültiges PDF erstellt.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'Die Seitenzahl des kommentierten PDFs konnte nicht bestätigt werden.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'Dieses PDF konnte nicht zum Kommentieren geöffnet werden. Es ist möglicherweise geschützt oder beschädigt.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium konnte die kommentierte Kopie nicht speichern.';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDFs wurden in der angezeigten Reihenfolge zusammengeführt.';
  }

  @override
  String mergeCount(int count) {
    return 'Zusammenführen ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Mindestens zwei PDFs hinzufügen';

  @override
  String get unreadablePdf => 'PDF nicht lesbar';

  @override
  String get readingPdfPages => 'Seiten werden gelesen…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten',
      one: '1 Seite',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'Eine Datei mit diesem Namen ist bereits vorhanden. Versuchen Sie es erneut.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'Das zusammengeführte PDF konnte nicht in Downloads gespeichert werden.';

  @override
  String get couldNotReadPdfsForMerge =>
      'Mindestens ein PDF konnte nicht gelesen werden. Es ist möglicherweise beschädigt oder passwortgeschützt.';

  @override
  String get selectValidPdfs => 'Wählen Sie gültige PDFs aus.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Wählen Sie mindestens zwei PDF-Dateien zum Zusammenführen aus.';

  @override
  String get pdfSelectedMoreThanOnce => 'Ein PDF wurde mehrfach ausgewählt.';

  @override
  String get invalidMergedPdf =>
      'Das zusammengeführte Dokument ist kein gültiges PDF.';

  @override
  String pdfNoReadablePages(String name) {
    return '„$name“ enthält keine lesbaren Seiten.';
  }

  @override
  String get editText => 'Text bearbeiten';

  @override
  String get scanningPdfForEditableText =>
      'PDF wird nach bearbeitbarem Text durchsucht…';

  @override
  String continueWithCount(int count) {
    return 'Weiter ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'Dieses PDF konnte nicht geöffnet werden. Es ist möglicherweise beschädigt oder passwortgeschützt.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Ein anderes Ausgabedokument verwendet bereits diesen Dateinamen.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count PDFs aufgeteilt und in Downloads gespeichert.',
      one: 'In 1 PDF aufgeteilt und in Downloads gespeichert.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists =>
      'Eine Datei mit diesem Namen ist bereits vorhanden.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'Die aufgeteilten PDFs konnten nicht in Downloads gespeichert werden.';

  @override
  String get couldNotSplitPdf =>
      'Das PDF konnte nicht aufgeteilt werden. Es ist möglicherweise beschädigt oder geschützt.';

  @override
  String get invalidSelectedPageNumber =>
      'Eine ausgewählte Seitennummer ist ungültig.';

  @override
  String get invalidExtractedPdf =>
      'Das extrahierte Dokument ist kein gültiges PDF.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed Ausgabe-PDFs wurden bereits in Downloads gespeichert.',
      one: '1 Ausgabe-PDF wurde bereits in Downloads gespeichert.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Seiten: $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'Keine Ausgabe-PDFs ausgewählt';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Wird erstellt: $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Aufteilen ($count)';
  }

  @override
  String get couldNotLoadPdfPages =>
      'Die Seiten dieses PDFs konnten nicht geladen werden.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'Das extrahierte PDF konnte nicht in Downloads gespeichert werden.';

  @override
  String get couldNotExtractPdfPages =>
      'Die ausgewählten PDF-Seiten konnten nicht extrahiert werden.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählte Seiten aus $name extrahiert.',
      one: '1 ausgewählte Seite aus $name extrahiert.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'Dieses PDF konnte nicht geöffnet werden. Es ist möglicherweise beschädigt oder geschützt.';

  @override
  String get decreaseSplitCount => 'Anzahl der PDFs verringern';

  @override
  String get increaseSplitCount => 'Anzahl der PDFs erhöhen';

  @override
  String get wordDocumentLabel => 'Word-Dokument';

  @override
  String get imagesLabel => 'Bilder';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Bearbeiten oder löschen Sie vor dem Speichern Text.';

  @override
  String get editedPdfPageCountInvalid =>
      'Die Seitenzahl des bearbeiteten PDFs konnte nicht bestätigt werden.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'Dieses PDF konnte nicht zur Textbearbeitung geöffnet werden.';

  @override
  String get couldNotSaveEditedPdf =>
      'Das bearbeitete PDF konnte nicht gespeichert werden.';

  @override
  String get convertAction => 'Konvertieren';

  @override
  String get converting => 'Wird konvertiert…';

  @override
  String convertSelectedCount(int count) {
    return 'Konvertieren ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Seite $current von $total wird konvertiert';
  }

  @override
  String get couldNotConvertPdf =>
      'Dieses PDF konnte nicht konvertiert werden. Bitte versuchen Sie es erneut.';

  @override
  String get couldNotSaveConvertedImages =>
      'Die konvertierten Bilder konnten nicht gespeichert werden.';

  @override
  String get imageAlreadyExistsDownloads =>
      'Ein Bild mit diesem Namen ist bereits in Downloads vorhanden.';

  @override
  String get selectAtLeastOnePdfPage =>
      'Wählen Sie mindestens eine PDF-Seite aus.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'PDF-Seite $page konnte nicht gerendert werden.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'PDF-Seite $page konnte nicht kodiert werden.';
  }

  @override
  String get presentationUnavailable =>
      'Diese Präsentation ist nicht verfügbar.';

  @override
  String get unableToOpenPresentation =>
      'Diese Präsentation konnte nicht geöffnet werden.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'Zum Anzeigen von Präsentationen ist Speicherzugriff erforderlich';

  @override
  String get noPowerPointFilesFound => 'Keine PowerPoint-Dateien gefunden';

  @override
  String get noMatchingPresentationsFound =>
      'Keine passenden Präsentationen gefunden';

  @override
  String get noCameraAvailable => 'Keine Kamera verfügbar.';

  @override
  String get otherCameraUnavailable => 'Die andere Kamera ist nicht verfügbar.';

  @override
  String get couldNotSwitchCamera =>
      'Kamerawechsel fehlgeschlagen. Versuchen Sie es erneut.';

  @override
  String get flashUnavailable => 'Blitz nicht verfügbar.';

  @override
  String get couldNotCaptureImage =>
      'Das Bild konnte nicht aufgenommen werden. Versuchen Sie es erneut.';

  @override
  String get captureAtLeastOneImage =>
      'Nehmen Sie zuerst mindestens ein Bild auf.';

  @override
  String get couldNotContinueWithImages =>
      'Mit diesen Bildern konnte nicht fortgefahren werden.';

  @override
  String get scannedPages => 'Gescannte Seiten';

  @override
  String get closeCamera => 'Kamera schließen';

  @override
  String get turnFlashOff => 'Blitz ausschalten';

  @override
  String get turnFlashOn => 'Blitz einschalten';

  @override
  String get hideGrid => 'Raster ausblenden';

  @override
  String get showGrid => 'Raster einblenden';

  @override
  String get switchCamera => 'Kamera wechseln';

  @override
  String get capturePage => 'Seite aufnehmen';

  @override
  String get editSelectedText => 'Ausgewählten Text bearbeiten';

  @override
  String get deleteSelectedText => 'Ausgewählten Text löschen';

  @override
  String get couldNotExportTextOverlay =>
      'Die Textebene konnte nicht exportiert werden.';

  @override
  String get wordDocumentUnavailable =>
      'Dieses Word-Dokument ist nicht verfügbar.';

  @override
  String get unableToOpenWordDocument =>
      'Dieses Word-Dokument konnte nicht geöffnet werden.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'Für die Anzeige von Word-Dokumenten ist Speicherzugriff erforderlich';

  @override
  String get noWordDocumentsFound => 'Keine Word-Dokumente gefunden';

  @override
  String get noMatchingWordDocumentsFound =>
      'Keine passenden Word-Dokumente gefunden';

  @override
  String permissionRequiredBody(String appName) {
    return 'Um Dokumente auf Ihrem Gerät zu lesen und zu bearbeiten, erlauben Sie $appName bitte den Zugriff auf alle Ihre Dateien.';
  }

  @override
  String get feedbackEmailSubject =>
      'Feedback oder Vorschläge - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'In den Papierkorb verschieben?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'Dateien im Papierkorb bleiben $days Tage lang erhalten.';
  }

  @override
  String get moveToRecycleBin => 'In den Papierkorb verschieben';

  @override
  String get deletePermanently => 'Endgültig löschen';

  @override
  String get recycleBinEmptyTitle => 'Der Papierkorb ist leer';

  @override
  String get recycleBinEmptyDescription =>
      'Dateien, die innerhalb von 30 Tagen gelöscht wurden, können aus dem Papierkorb wiederhergestellt werden';

  @override
  String get movedToRecycleBin => 'In den Papierkorb verschoben';

  @override
  String get fileDeletedPermanently => 'Datei endgültig gelöscht';

  @override
  String get couldNotMoveToRecycleBin =>
      'Datei konnte nicht in den Papierkorb verschoben werden.';

  @override
  String get couldNotDeleteFile => 'Datei konnte nicht gelöscht werden.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'Diese Datei wird endgültig gelöscht und kann nicht wiederhergestellt werden.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return 'Gelöscht am $date';
  }

  @override
  String get deleteConfirmTitle => 'Möchten Sie wirklich löschen?';

  @override
  String get deleteConfirmMessage =>
      'Nach dem Löschen können die Datei(en) nicht wiederhergestellt werden.';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien wiederhergestellt',
      one: '1 Datei wiederhergestellt',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien endgültig gelöscht',
      one: '1 Datei endgültig gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile =>
      'Datei konnte nicht wiederhergestellt werden.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'Dateien im Papierkorb werden nach $days Tagen endgültig gelöscht.';
  }
}
