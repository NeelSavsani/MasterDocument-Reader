// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get cancel => 'Annuler';

  @override
  String get apply => 'Appliquer';

  @override
  String get save => 'Enregistrer';

  @override
  String get done => 'Terminé';

  @override
  String get create => 'Créer';

  @override
  String get next => 'Suivant';

  @override
  String get start => 'Commencer';

  @override
  String get back => 'Retour';

  @override
  String get close => 'Fermer';

  @override
  String get clear => 'Effacer';

  @override
  String get retry => 'Réessayer';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get open => 'Ouvrir';

  @override
  String get share => 'Partager';

  @override
  String get details => 'Détails';

  @override
  String get search => 'Rechercher';

  @override
  String get undo => 'Annuler';

  @override
  String get redo => 'Rétablir';

  @override
  String get delete => 'Supprimer';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get edit => 'Modifier';

  @override
  String get copy => 'Copier';

  @override
  String get rotate => 'Pivoter';

  @override
  String get confirm => 'Confirmer';

  @override
  String get discard => 'Ignorer';

  @override
  String get keepEditing => 'Continuer l\'édition';

  @override
  String get gotIt => 'Compris';

  @override
  String get allow => 'Autoriser';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get exitPrompt => 'Voulez-vous vraiment quitter ?';

  @override
  String get permissionRequiredTitle => 'Autorisation requise';

  @override
  String get permissionRequiredBodyBefore =>
      'Pour lire et modifier des documents sur votre appareil, veuillez autoriser ';

  @override
  String get permissionRequiredBodyAfter => ' à accéder à tous vos fichiers';

  @override
  String get couldNotOpenPermissionSettings =>
      'Impossible d\'ouvrir les paramètres d\'autorisation Android';

  @override
  String get languageTitle => 'Langue';

  @override
  String get searchLanguages => 'Rechercher des langues';

  @override
  String get confirmLanguage => 'Confirmer la langue';

  @override
  String get applyLanguage => 'Appliquer';

  @override
  String get systemDefault => 'Par défaut';

  @override
  String get systemDefaultSubtitle => 'Utiliser la langue du système';

  @override
  String get currentlyApplied => 'Actuelle';

  @override
  String get noMatchingLanguages => 'Aucune langue correspondante';

  @override
  String get translationComplete => 'Traduction complète';

  @override
  String get translationPartial => 'Traduction partielle (repli en anglais)';

  @override
  String get translationAwaiting => 'Repli en anglais (traduction en attente)';

  @override
  String translationAwaitingNotice(String language) {
    return 'La traduction complète n\'est pas encore disponible pour $language. L\'interface restera en anglais jusqu\'à l\'ajout des traductions.';
  }

  @override
  String get allFiles => 'Tous les fichiers';

  @override
  String get directories => 'Dossiers';

  @override
  String get settings => 'Paramètres';

  @override
  String get converterSection => 'Convertisseur';

  @override
  String get toolsSection => 'Outils';

  @override
  String filesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fichiers',
      one: '$countString fichier',
    );
    return '$_temp0';
  }

  @override
  String get accessNeeded => 'Accès requis';

  @override
  String get waitingForStorageAccess => 'En attente d\'accès au stockage…';

  @override
  String get allowStorageAccessToCount =>
      'Autorisez l\'accès au stockage pour compter les fichiers';

  @override
  String get cameraPermissionRequired => 'Autorisation de la caméra requise';

  @override
  String get cameraPermissionMessage =>
      'Autorisez l\'accès à la caméra dans les paramètres pour numériser des documents.';

  @override
  String get cameraAccessNeeded =>
      'L\'accès à la caméra est requis pour numériser des documents.';

  @override
  String get couldNotOpenCamera => 'Impossible d\'ouvrir la caméra. Réessayez.';

  @override
  String get categoryAll => 'Tout';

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
  String get categoryBookmark => 'Favoris';

  @override
  String get categoryRecent => 'Récents';

  @override
  String get toolImageToPdf => 'Image en PDF';

  @override
  String get toolScanToPdf => 'Numériser en PDF';

  @override
  String get toolCreatePdf => 'Créer un PDF';

  @override
  String get toolPdfToWord => 'PDF en Word';

  @override
  String get toolWordToPdf => 'Word en PDF';

  @override
  String get toolPdfToImage => 'PDF en Image';

  @override
  String get toolPptToPdf => 'PPT en PDF';

  @override
  String get toolEditText => 'Modifier le texte';

  @override
  String get toolAnnotatePdf => 'Annoter PDF';

  @override
  String get toolAddText => 'Ajouter du texte';

  @override
  String get toolFillSignPdf => 'Remplir et signer PDF';

  @override
  String get toolMergePdf => 'Fusionner PDF';

  @override
  String get toolSplitPdf => 'Diviser PDF';

  @override
  String get toolManagePages => 'Gérer les pages';

  @override
  String get toolCompressPdf => 'Compresser PDF';

  @override
  String get toolRecycleBin => 'Corbeille';

  @override
  String get sortFiles => 'Trier les fichiers';

  @override
  String get sortBy => 'Trier par';

  @override
  String get sortOrder => 'Ordre';

  @override
  String get sortName => 'Nom';

  @override
  String get sortDate => 'Date';

  @override
  String get sortFileSize => 'Taille';

  @override
  String get sortFileType => 'Type de fichier';

  @override
  String get sortAscending => 'Croissant';

  @override
  String get sortDescending => 'Décroissant';

  @override
  String get storageAccessNeededToShowFiles =>
      'L\'accès au stockage est requis pour afficher les fichiers';

  @override
  String get waitingForAccess => 'En attente d\'accès…';

  @override
  String get allowStorageAccess => 'Autoriser l\'accès au stockage';

  @override
  String get noRecentFiles => 'Aucun fichier récent';

  @override
  String get noBookmarkedFiles => 'Aucun fichier favori';

  @override
  String noCategoryFilesFound(String category) {
    return 'Aucun fichier $category trouvé';
  }

  @override
  String get searchForFiles => 'Rechercher des fichiers...';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get storageAccessNeededToSearch =>
      'L\'accès au stockage est requis pour rechercher des fichiers';

  @override
  String get noFilesFound => 'Aucun fichier trouvé';

  @override
  String get noMatchingFiles => 'Aucun fichier correspondant';

  @override
  String get searchFolders => 'Rechercher des dossiers';

  @override
  String get internalStorage => 'Stockage interne';

  @override
  String get storageAccessNeededDirectories =>
      'L\'accès au stockage est requis pour afficher les dossiers';

  @override
  String get noMatchingFoldersOrFiles =>
      'Aucun dossier ou fichier correspondant';

  @override
  String get emptyDirectory => 'Aucun dossier ni document ici';

  @override
  String get generalSection => 'Général';

  @override
  String get othersSection => 'Autres';

  @override
  String get appTheme => 'Thème de l\'application';

  @override
  String get appLanguage => 'Langue de l\'application';

  @override
  String get rateUs => 'Nous évaluer';

  @override
  String get feedbackOrSuggestions => 'Commentaires ou suggestions';

  @override
  String get moreApps => 'Plus d\'applications';

  @override
  String get privacyAndPolicy => 'Confidentialité et politique';

  @override
  String get shareApp => 'Partager l\'application';

  @override
  String get searchSettings => 'Rechercher dans les paramètres...';

  @override
  String get closeSearch => 'Fermer la recherche';

  @override
  String get noMatchingSettings => 'Aucun paramètre correspondant';

  @override
  String get themeSystemDefault => 'Système par défaut';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get applyTheme => 'Appliquer le thème';

  @override
  String get unableOpenFileAccessSettings =>
      'Impossible d\'ouvrir les paramètres d\'accès aux fichiers Android.';

  @override
  String get noEmailAppAvailable =>
      'Aucune application de messagerie disponible sur cet appareil.';

  @override
  String get unableOpenEmailApp =>
      'Impossible d\'ouvrir l\'application de messagerie.';

  @override
  String get selectAFile => 'Sélectionner un fichier';

  @override
  String get searchPdfs => 'Rechercher des PDF';

  @override
  String get searchWordDocuments => 'Rechercher des documents Word';

  @override
  String get searchPowerPointFiles => 'Rechercher des fichiers PowerPoint';

  @override
  String get couldNotAccessDeviceFiles =>
      'Impossible d\'accéder aux fichiers de l\'appareil.';

  @override
  String get couldNotScanEditableText =>
      'Impossible d\'analyser ce PDF pour du texte modifiable.';

  @override
  String get noEditingTextFound =>
      'Aucun texte modifiable trouvé. Veuillez sélectionner un autre fichier';

  @override
  String get couldNotOpenManagePages =>
      'Impossible d\'ouvrir ce PDF pour gérer les pages.';

  @override
  String get couldNotOpenAnnotate =>
      'Impossible d\'ouvrir ce PDF pour l\'annotation.';

  @override
  String get couldNotOpenFillSign =>
      'Impossible d\'ouvrir ce PDF pour remplir et signer.';

  @override
  String get couldNotOpenAddText =>
      'Impossible d\'ouvrir ce PDF pour l\'édition.';

  @override
  String get pdfPagesUpdatedNotice =>
      'Pages PDF mises à jour et enregistrées dans Téléchargements.';

  @override
  String get fileName => 'Nom du fichier';

  @override
  String get enterFileName => 'Saisir le nom du fichier';

  @override
  String get validPdfFilename => 'Saisissez un nom de fichier PDF valide.';

  @override
  String get clearFilename => 'Effacer le nom';

  @override
  String get pageSize => 'Format de page';

  @override
  String get pageColor => 'Couleur de page';

  @override
  String get orientation => 'Orientation';

  @override
  String get pageCount => 'Nombre de pages';

  @override
  String get portrait => 'Portrait';

  @override
  String get landscape => 'Paysage';

  @override
  String get addPage => 'Ajouter une page';

  @override
  String get addText => 'Ajouter du texte';

  @override
  String get addImage => 'Ajouter une image';

  @override
  String get annotate => 'Annoter';

  @override
  String get fillAndSign => 'Remplir et signer';

  @override
  String get closeEditor => 'Fermer l\'éditeur';

  @override
  String get help => 'Aide';

  @override
  String get createPdf => 'Créer PDF';

  @override
  String get addSelectedImages => 'Ajouter les images sélectionnées';

  @override
  String get useSignature => 'Utiliser la signature';

  @override
  String get tapToAddSymbol => 'Touchez n\'importe où pour ajouter un symbole';

  @override
  String get textCopied => 'Texte copié dans le presse-papiers';

  @override
  String get pdfEditedSuccessfully => 'PDF modifié avec succès';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF rempli et signé avec succès';

  @override
  String get enterText => 'Saisir du texte';

  @override
  String get autoFit => 'Ajustement auto';

  @override
  String get bold => 'Gras';

  @override
  String get italic => 'Italique';

  @override
  String get underline => 'Souligné';

  @override
  String get strikethrough => 'Barré';

  @override
  String get chooseColor => 'Choisir une couleur';

  @override
  String get useColor => 'Utiliser la couleur';

  @override
  String get customColor => 'Couleur personnalisée';

  @override
  String get eraser => 'Gomme';

  @override
  String get clearAnnotationsOnPage => 'Effacer les annotations sur cette page';

  @override
  String get smallSize => 'Petite taille';

  @override
  String get mediumSize => 'Taille moyenne';

  @override
  String get largeSize => 'Grande taille';

  @override
  String get lowQuality => 'Qualité faible';

  @override
  String get goodQuality => 'Bonne qualité';

  @override
  String get bestQuality => 'Meilleure qualité';

  @override
  String get customRange => 'Plage personnalisée';

  @override
  String get customRangeSubtitle => 'Diviser selon une plage personnalisée';

  @override
  String get fixedRange => 'Plage fixe';

  @override
  String get fixedRangeSubtitle => 'Diviser selon un intervalle fixe de pages';

  @override
  String get addPdfs => 'Ajouter des PDF';

  @override
  String removeItem(String name) {
    return 'Supprimer $name';
  }

  @override
  String get removeOutput => 'Supprimer la sortie';

  @override
  String get editFilename => 'Modifier le nom du fichier';

  @override
  String renameType(String fileType) {
    return 'Renommer $fileType';
  }

  @override
  String get backToDashboard => 'Retour au tableau de bord';

  @override
  String get viewLocally => 'Voir localement';

  @override
  String get compress => 'Compresser';

  @override
  String get compressingPdf => 'Compression du PDF...';

  @override
  String get convertToWord => 'Convertir en Word';

  @override
  String get convertToPdf => 'Convertir en PDF';

  @override
  String get viewOptions => 'Options d\'affichage';

  @override
  String get goToPage => 'Aller à la page';

  @override
  String get printAction => 'Imprimer';

  @override
  String get presentInFullscreen => 'Présenter en plein écran';

  @override
  String get exitPresentation => 'Quitter la présentation';

  @override
  String get searchInDocument => 'Rechercher dans le document';

  @override
  String get searchInPdf => 'Rechercher dans le PDF';

  @override
  String get searchInPresentation => 'Rechercher dans la présentation';

  @override
  String get storagePath => 'Chemin de stockage';

  @override
  String get lastModified => 'Dernière modification';

  @override
  String get lastViewed => 'Dernière consultation';

  @override
  String get unableToOpenFile => 'Impossible d\'ouvrir ce fichier.';

  @override
  String get unableToShareFile => 'Impossible de partager ce fichier.';

  @override
  String get unableToUpdateBookmark => 'Impossible de mettre à jour le favori.';

  @override
  String get sharingNotAvailable =>
      'Le partage n\'est pas disponible sur cet appareil.';

  @override
  String get printingNotAvailablePdf =>
      'L\'impression PDF est disponible sur Android.';

  @override
  String get sharingNotAvailablePdf =>
      'Le partage PDF est disponible sur Android.';

  @override
  String get printingNotAvailableExcel =>
      'L\'impression de fichiers Excel n\'est pas encore disponible.';

  @override
  String get printingNotAvailablePpt =>
      'L\'impression de fichiers PowerPoint n\'est pas encore disponible.';

  @override
  String get printingNotAvailableTxt =>
      'L\'impression de fichiers texte n\'est pas encore disponible.';

  @override
  String get printingNotAvailableWord =>
      'L\'impression de documents Word n\'est pas encore disponible.';

  @override
  String get couldNotSaveConvertedPdf =>
      'Impossible d\'enregistrer le PDF converti.';

  @override
  String get crop => 'Rogner';

  @override
  String get doodle => 'Dessiner';

  @override
  String get textTool => 'Texte';

  @override
  String get leftLabel => 'Gauche';

  @override
  String get rightLabel => 'Droite';

  @override
  String get removePage => 'Supprimer la page';

  @override
  String addPagesCount(int count) {
    return 'Ajouter $count page(s)';
  }

  @override
  String get couldNotLoadImage => 'Impossible de charger cette image.';

  @override
  String get couldNotCropImages =>
      'Impossible de rogner les images sélectionnées.';

  @override
  String get couldNotExportDoodle => 'Impossible d\'exporter le dessin.';

  @override
  String get couldNotFinishProcessingImages =>
      'Impossible de terminer le traitement des images.';

  @override
  String get couldNotOpenDoodleEditor =>
      'Impossible d\'ouvrir l\'éditeur de dessin.';

  @override
  String get couldNotOpenTextEditor =>
      'Impossible d\'ouvrir l\'éditeur de texte.';

  @override
  String get brushSize => 'Taille du pinceau';

  @override
  String get createSignature => 'Créer une signature';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get unsavedEditsMessage =>
      'Les modifications du document ne sont pas enregistrées.';

  @override
  String get splitMethod => 'Méthode de division';

  @override
  String get intervalSettings => 'Paramètres d’intervalle';

  @override
  String get convertedSuccessfully => 'Conversion réussie';

  @override
  String get continueAction => 'Continuer';

  @override
  String get selectPages => 'Sélectionner les pages';

  @override
  String get applyToAll => 'Appliquer à tout';

  @override
  String get tapToEnter => 'Appuyer pour saisir';

  @override
  String get opacity => 'Opacité';

  @override
  String get fontSize => 'Taille de police';

  @override
  String get selectedImagesLabel => 'Images sélectionnées :';

  @override
  String get brushTool => 'Pinceau';

  @override
  String get lineTool => 'Ligne';

  @override
  String get arrowTool => 'Flèche';

  @override
  String get rectangleTool => 'Rectangle';

  @override
  String get roundedRectangleTool => 'Rectangle arrondi';

  @override
  String get circleTool => 'Cercle';

  @override
  String get starTool => 'Étoile';

  @override
  String get triangleTool => 'Triangle';

  @override
  String get sizeLabel => 'Taille';

  @override
  String get pdfNameAlreadyExists =>
      'Un PDF portant ce nom existe déjà. Choisissez un autre nom.';

  @override
  String get longPressToSort => 'Appuyez longuement pour trier manuellement';

  @override
  String get keepOnePage =>
      'Conservez au moins une page pour enregistrer le PDF.';

  @override
  String get addOneImage => 'Ajoutez au moins une image pour créer un PDF.';

  @override
  String get chooseAlbum => 'Choisir un album';

  @override
  String get editorTips => 'Conseils de l’éditeur';

  @override
  String get editorTipsDescription =>
      'Utilisez la barre d’outils pour ajouter du texte, des images, des annotations à main levée ou une signature. Touchez un objet pour le sélectionner, faites-le glisser pour le déplacer et utilisez sa poignée d’angle pour le redimensionner. Annuler et Rétablir se trouvent dans la barre supérieure. Confirmez pour créer votre PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get tapToEdit => 'Appuyer pour modifier';

  @override
  String imagesGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images générées',
      one: '1 image générée',
    );
    return '$_temp0';
  }

  @override
  String get wordConversionDisclaimer =>
      'Le texte et les paragraphes ont été convertis sur cet appareil. Les images et les mises en page complexes peuvent différer.';

  @override
  String renameFileType(String fileType) {
    return 'Renommer $fileType';
  }

  @override
  String savedBytes(String size) {
    return '$size économisés';
  }

  @override
  String get noSpaceSaved => 'Aucun espace économisé';

  @override
  String reductionPercent(String percent) {
    return 'Réduction de $percent%';
  }

  @override
  String get outputLargerThanOriginal =>
      'Le résultat est plus volumineux que l’original';

  @override
  String get outputUnchanged => 'La taille du résultat est inchangée';

  @override
  String get originalPdfLabel => 'PDF d’origine';

  @override
  String get originalSizeLabel => 'Taille d’origine';

  @override
  String get compressedSizeLabel => 'Taille compressée';

  @override
  String get spaceSavedLabel => 'Espace économisé';

  @override
  String get reductionLabel => 'Réduction';

  @override
  String get convertedImagePreview => 'Aperçu de l’image convertie';

  @override
  String get sourcePdfPreview => 'Aperçu du PDF source';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType renommé avec succès';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Un $fileType portant ce nom existe déjà';
  }

  @override
  String generatedFileMissing(String fileType) {
    return '$fileType généré introuvable';
  }

  @override
  String get pdfHasNoPages => 'Le PDF ne contient aucune page';

  @override
  String get pdfPreviewRenderFailed => 'Impossible de générer l’aperçu du PDF';

  @override
  String get pdfPreviewEncodeFailed => 'Impossible d’encoder l’aperçu du PDF';

  @override
  String get invalidFileNameCharacters =>
      'Le nom du fichier contient des caractères non valides';

  @override
  String get renameUnavailable =>
      'Le renommage n’est pas disponible sur cet appareil';

  @override
  String get pdfUnavailable => 'Le fichier PDF est indisponible';

  @override
  String get downloadsUnavailable => 'Impossible d’ouvrir les téléchargements';

  @override
  String get fileManagerUnavailable =>
      'Le gestionnaire de fichiers n’est pas disponible sur cet appareil';

  @override
  String get openFileInAppFailed =>
      'Impossible d’ouvrir le fichier dans cette application';

  @override
  String get compressionLabel => 'Compression';

  @override
  String get compressedSuccessfully => 'Compression réussie';

  @override
  String get imagesConvertedSuccessfully => 'Images converties avec succès';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'Impossible de renommer $fileType';
  }

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get addPages => 'Ajouter des pages';

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get couldNotAccessStorage => 'Impossible d’accéder au stockage.';

  @override
  String get pdfNoLongerAvailable => 'Ce PDF n’est plus disponible.';

  @override
  String get unableToOpenThisPdf => 'Impossible d’ouvrir ce PDF.';

  @override
  String get storageAccessNeededToShowPdfs =>
      'L’accès au stockage est nécessaire pour afficher les PDF';

  @override
  String get noPdfFilesFound => 'Aucun fichier PDF trouvé';

  @override
  String get noMatchingPdfsFound => 'Aucun fichier PDF correspondant trouvé';

  @override
  String get addedToBookmark => 'Ajouté aux favoris';

  @override
  String get removedFromBookmark => 'Retiré des favoris';

  @override
  String get removeBookmark => 'Retirer des favoris';

  @override
  String get pageByPageHorizontal => 'Page par page - horizontal';

  @override
  String get pageByPageVertical => 'Page par page - vertical';

  @override
  String get continuousHorizontal => 'Continu - horizontal';

  @override
  String get continuousVerticalDefault => 'Continu - vertical (par défaut)';

  @override
  String get unableToSharePdf => 'Impossible de partager ce PDF.';

  @override
  String get unableToPrintPdf => 'Impossible d’imprimer ce PDF.';

  @override
  String get pdfCompressedSavedDownloads =>
      'PDF compressé et enregistré dans Téléchargements.';

  @override
  String get couldNotSaveCompressedPdf =>
      'Impossible d’enregistrer le PDF compressé.';

  @override
  String get couldNotChooseUnusedFilename =>
      'Impossible de choisir un nom de fichier disponible.';

  @override
  String get couldNotSafelyCompressPdf =>
      'Impossible de compresser ce PDF en toute sécurité. Le fichier d’origine n’a pas été modifié.';

  @override
  String get wordFileAlreadyExists =>
      'Un fichier Word portant ce nom existe déjà. Choisissez un autre nom.';

  @override
  String get couldNotSaveWordFile =>
      'Impossible d’enregistrer le fichier Word. Réessayez.';

  @override
  String get savedDocxCouldNotBeVerified =>
      'Le fichier DOCX enregistré n’a pas pu être vérifié.';

  @override
  String get notEnoughStorageForWord =>
      'Espace de stockage insuffisant pour créer le document Word.';

  @override
  String get pdfToWordConversionFailed =>
      'Échec de la conversion du PDF en Word.';

  @override
  String get couldNotReadPdfForWord =>
      'Impossible de lire ce PDF. Il est peut-être endommagé ou protégé par un mot de passe.';

  @override
  String get convertingToWord => 'Conversion en Word...';

  @override
  String get enterPageNumberToJump => 'Saisir le numéro de page à atteindre';

  @override
  String pageNumberRange(int count) {
    return 'Saisissez le numéro de page (de 1 à $count) :';
  }

  @override
  String get readingLayoutAndAppearance =>
      'Mise en page de lecture et apparence';

  @override
  String get compressionNoReduction =>
      'La taille du fichier n’a pas été réduite de manière significative. Le PDF est peut-être déjà optimisé ou contient des fonctionnalités non prises en charge. Le fichier d’origine n’a pas été modifié.';

  @override
  String get pptSlidesExportNotice =>
      'Les diapositives sont exportées sous forme d’images rendues. Le texte du PDF ne peut pas être sélectionné.';

  @override
  String get couldNotReadPresentation =>
      'La présentation sélectionnée ne peut pas être lue.';

  @override
  String get passwordProtectedPresentationCannotConvert =>
      'Les présentations protégées par mot de passe ne peuvent pas être converties.';

  @override
  String get couldNotConvertPresentation =>
      'Impossible de convertir cette présentation. Réessayez.';

  @override
  String get convertingToPdf => 'Conversion en PDF...';

  @override
  String get enterSlideNumberToJump =>
      'Saisir le numéro de diapositive à atteindre';

  @override
  String slideNumberRange(int count) {
    return 'Saisissez le numéro de diapositive (de 1 à $count) :';
  }

  @override
  String get unableToReadTextFile => 'Impossible de lire ce fichier texte.';

  @override
  String get continuousVertical => 'Continu - vertical';

  @override
  String get unableToReadRtfFile => 'Impossible de lire ce fichier RTF.';

  @override
  String get wordViewerPdfExportNotice =>
      'Cette visionneuse exporte des pages rendues. Le texte du PDF ne peut pas être sélectionné.';

  @override
  String get couldNotReadWordDocument =>
      'Impossible de lire le document Word sélectionné.';

  @override
  String get passwordProtectedWordCannotConvert =>
      'Les documents Word protégés par mot de passe ne peuvent pas être convertis.';

  @override
  String get couldNotConvertWordDocument =>
      'Impossible de convertir ce document Word. Réessayez.';

  @override
  String galleryImageCount(int count) {
    return 'Images : $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Sélection : $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Signature $number';
  }

  @override
  String get createNewSignature => 'Créer une nouvelle signature';

  @override
  String get templateBlank => 'Vierge';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Notes';

  @override
  String get paperLetter => 'Lettre';

  @override
  String get paperLegal => 'Légal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Réduire le nombre de pages';

  @override
  String get increasePageCount => 'Augmenter le nombre de pages';

  @override
  String imageOfTotal(int current, int total) {
    return 'Image $current sur $total';
  }

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocs => 'Documents';

  @override
  String get filterColor => 'Couleur';

  @override
  String get filterImage => 'Image';

  @override
  String get filterSuper => 'Super';

  @override
  String get filterEnhance => 'Améliorer';

  @override
  String get filterEnhance2 => 'Améliorer 2';

  @override
  String get filterBlackWhite => 'Noir et blanc';

  @override
  String get filterBlackWhite2 => 'Noir et blanc 2';

  @override
  String get filterGray => 'Gris';

  @override
  String get filterInvert => 'Inverser';

  @override
  String get couldNotProcessImage => 'Impossible de traiter cette image.';

  @override
  String get couldNotLoadGalleryImages =>
      'Impossible de charger les images. Vérifiez l’accès aux photos et réessayez.';

  @override
  String get closeAlbums => 'Fermer les albums';

  @override
  String get allImages => 'Toutes les images';

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get noImagesInAlbum => 'Aucune image dans cet album';

  @override
  String get deselectImage => 'Désélectionner l’image';

  @override
  String get selectImage => 'Sélectionner l’image';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'L’ordre des pages sélectionné est invalide.';

  @override
  String get couldNotSafelyReorderPdf =>
      'Impossible de réorganiser ce PDF en toute sécurité. L’original n’a pas été modifié.';

  @override
  String get couldNotSavePdf =>
      'Impossible d’enregistrer le PDF. Veuillez réessayer.';

  @override
  String brushSizeValue(String size) {
    return 'Pinceau $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Gomme $size';
  }

  @override
  String get eraserActive => 'Gomme active';

  @override
  String get pdfAnnotatedSuccessfully => 'Annotations du PDF enregistrées.';

  @override
  String get addAnnotationBeforeSaving =>
      'Ajoutez une annotation avant d’enregistrer.';

  @override
  String get pdfPagesChangedDuringAnnotation =>
      'Les pages du PDF ont changé pendant que l’éditeur d’annotations était ouvert.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'Impossible de charger la page $page du PDF.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'Impossible de finaliser la page $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf =>
      'Impossible d’enregistrer le PDF annoté. L’original n’a pas été modifié.';

  @override
  String get switchToNavigationMode => 'Passer en mode navigation';

  @override
  String get switchToDrawingMode => 'Passer en mode dessin';

  @override
  String get signatureLabel => 'Signature';

  @override
  String get checkSymbol => 'Coche';

  @override
  String get crossSymbol => 'Croix';

  @override
  String get squareSymbol => 'Carré';

  @override
  String get horizontalLine => 'Ligne horizontale';

  @override
  String get chooseImage => 'Choisir une image';

  @override
  String get noGalleryImages => 'Aucune image trouvée dans la galerie.';

  @override
  String get tapToPlaceImage => 'Touchez un endroit pour placer l’image';

  @override
  String couldNotOpenImageGallery(String error) {
    return 'Impossible d’ouvrir la galerie d’images : $error';
  }

  @override
  String get couldNotAddImage => 'Impossible d’ajouter cette image.';

  @override
  String get couldNotSavePdfOriginalUnchanged =>
      'Impossible d’enregistrer ce PDF. L’original n’a pas été modifié.';

  @override
  String get couldNotSaveFilledPdf => 'Impossible d’enregistrer le PDF rempli.';

  @override
  String get selectedPdfUnavailable => 'Le PDF sélectionné est indisponible.';

  @override
  String get invalidAnnotatedPdf => 'PDFium n’a pas créé de PDF valide.';

  @override
  String get annotatedPdfPageCountInvalid =>
      'La vérification du nombre de pages du PDF annoté a échoué.';

  @override
  String get pdfCouldNotOpenForAnnotation =>
      'Impossible d’ouvrir ce PDF pour l’annoter. Il est peut-être protégé ou endommagé.';

  @override
  String get couldNotSaveAnnotatedCopy =>
      'PDFium n’a pas pu enregistrer la copie annotée.';

  @override
  String mergedPdfsNotice(int count) {
    return '$count PDF ont été fusionnés dans l’ordre affiché.';
  }

  @override
  String mergeCount(int count) {
    return 'Fusionner ($count)';
  }

  @override
  String get addAtLeastTwoPdfs => 'Ajouter au moins deux PDF';

  @override
  String get unreadablePdf => 'PDF illisible';

  @override
  String get readingPdfPages => 'Lecture des pages…';

  @override
  String pdfPageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get mergeFileAlreadyExists =>
      'Un fichier porte déjà ce nom. Réessayez.';

  @override
  String get couldNotSaveMergedPdfDownloads =>
      'Impossible d’enregistrer le PDF fusionné dans Téléchargements.';

  @override
  String get couldNotReadPdfsForMerge =>
      'Impossible de lire un ou plusieurs PDF. Ils sont peut-être endommagés ou protégés par mot de passe.';

  @override
  String get selectValidPdfs => 'Sélectionnez des PDF valides.';

  @override
  String get selectAtLeastTwoPdfsToMerge =>
      'Sélectionnez au moins deux fichiers PDF à fusionner.';

  @override
  String get pdfSelectedMoreThanOnce =>
      'Un PDF a été sélectionné plusieurs fois.';

  @override
  String get invalidMergedPdf =>
      'Le document fusionné n’est pas un PDF valide.';

  @override
  String pdfNoReadablePages(String name) {
    return '« $name » ne contient aucune page lisible.';
  }

  @override
  String get editText => 'Modifier le texte';

  @override
  String get scanningPdfForEditableText =>
      'Recherche de texte modifiable dans le PDF…';

  @override
  String continueWithCount(int count) {
    return 'Continuer ($count)';
  }

  @override
  String get pdfCouldNotOpenForTextDetection =>
      'Impossible d’ouvrir ce PDF. Il est peut-être endommagé ou protégé par un mot de passe.';

  @override
  String get outputFilenameAlreadyUsed =>
      'Un autre fichier de sortie utilise déjà ce nom.';

  @override
  String splitPdfsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF ont été créés et enregistrés dans Téléchargements.',
      one: 'Le PDF créé a été enregistré dans Téléchargements.',
    );
    return '$_temp0';
  }

  @override
  String get splitFileAlreadyExists => 'Un fichier porte déjà ce nom.';

  @override
  String get couldNotSaveSplitPdfsDownloads =>
      'Impossible d’enregistrer les PDF séparés dans Téléchargements.';

  @override
  String get couldNotSplitPdf =>
      'Impossible de diviser le PDF. Il est peut-être endommagé ou protégé.';

  @override
  String get invalidSelectedPageNumber =>
      'Un numéro de page sélectionné est invalide.';

  @override
  String get invalidExtractedPdf =>
      'Le document extrait n’est pas un PDF valide.';

  @override
  String splitPartialFailure(String message, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other:
          '$completed PDF de sortie ont déjà été enregistrés dans Téléchargements.',
      one: '1 PDF de sortie a déjà été enregistré dans Téléchargements.',
    );
    return '$message $_temp0';
  }

  @override
  String pageRangeLabel(int start, int end) {
    return 'Pages : $start–$end';
  }

  @override
  String get noOutputPdfsSelected => 'Aucun PDF de sortie sélectionné';

  @override
  String creatingPdfProgress(int completed, int total) {
    return 'Création $completed/$total';
  }

  @override
  String splitCount(int count) {
    return 'Diviser ($count)';
  }

  @override
  String get couldNotLoadPdfPages =>
      'Impossible de charger les pages de ce PDF.';

  @override
  String get couldNotSaveExtractedPdfDownloads =>
      'Impossible d’enregistrer le PDF extrait dans Téléchargements.';

  @override
  String get couldNotExtractPdfPages =>
      'Impossible d’extraire ces pages du PDF.';

  @override
  String extractedSelectedPagesNotice(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages sélectionnées ont été extraites de $name.',
      one: '1 page sélectionnée a été extraite de $name.',
    );
    return '$_temp0';
  }

  @override
  String get couldNotOpenPdfDamagedOrProtected =>
      'Impossible d’ouvrir ce PDF. Il est peut-être endommagé ou protégé.';

  @override
  String get decreaseSplitCount => 'Réduire le nombre de PDF';

  @override
  String get increaseSplitCount => 'Augmenter le nombre de PDF';

  @override
  String get wordDocumentLabel => 'document Word';

  @override
  String get imagesLabel => 'images';

  @override
  String get editOrDeleteTextBeforeSaving =>
      'Modifiez ou supprimez du texte avant d’enregistrer.';

  @override
  String get editedPdfPageCountInvalid =>
      'La vérification du nombre de pages du PDF modifié a échoué.';

  @override
  String get pdfCouldNotOpenForTextEditing =>
      'Impossible d’ouvrir ce PDF pour modifier le texte.';

  @override
  String get couldNotSaveEditedPdf =>
      'Impossible d’enregistrer le PDF modifié.';

  @override
  String get convertAction => 'Convertir';

  @override
  String get converting => 'Conversion…';

  @override
  String convertSelectedCount(int count) {
    return 'Convertir ($count)';
  }

  @override
  String convertingPageOfTotal(int current, int total) {
    return 'Conversion de la page $current sur $total';
  }

  @override
  String get couldNotConvertPdf =>
      'Impossible de convertir ce PDF. Veuillez réessayer.';

  @override
  String get couldNotSaveConvertedImages =>
      'Impossible d’enregistrer les images converties.';

  @override
  String get imageAlreadyExistsDownloads =>
      'Une image portant ce nom existe déjà dans Téléchargements.';

  @override
  String get selectAtLeastOnePdfPage =>
      'Sélectionnez au moins une page du PDF.';

  @override
  String couldNotRenderPdfPage(int page) {
    return 'Impossible de rendre la page $page du PDF.';
  }

  @override
  String couldNotEncodePdfPage(int page) {
    return 'Impossible d’encoder la page $page du PDF.';
  }

  @override
  String get presentationUnavailable => 'Cette présentation est indisponible.';

  @override
  String get unableToOpenPresentation =>
      'Impossible d’ouvrir cette présentation.';

  @override
  String get storageAccessNeededToShowPresentations =>
      'L’accès au stockage est nécessaire pour afficher les présentations';

  @override
  String get noPowerPointFilesFound => 'Aucun fichier PowerPoint trouvé';

  @override
  String get noMatchingPresentationsFound =>
      'Aucune présentation correspondante trouvée';

  @override
  String get noCameraAvailable => 'Aucune caméra n’est disponible.';

  @override
  String get otherCameraUnavailable => 'L’autre caméra est indisponible.';

  @override
  String get couldNotSwitchCamera =>
      'Impossible de changer de caméra. Réessayez.';

  @override
  String get flashUnavailable => 'Le flash est indisponible.';

  @override
  String get couldNotCaptureImage =>
      'Impossible de capturer l’image. Réessayez.';

  @override
  String get captureAtLeastOneImage => 'Capturez d’abord au moins une image.';

  @override
  String get couldNotContinueWithImages =>
      'Impossible de continuer avec ces images.';

  @override
  String get scannedPages => 'Pages numérisées';

  @override
  String get closeCamera => 'Fermer la caméra';

  @override
  String get turnFlashOff => 'Désactiver le flash';

  @override
  String get turnFlashOn => 'Activer le flash';

  @override
  String get hideGrid => 'Masquer la grille';

  @override
  String get showGrid => 'Afficher la grille';

  @override
  String get switchCamera => 'Changer de caméra';

  @override
  String get capturePage => 'Capturer la page';

  @override
  String get editSelectedText => 'Modifier le texte sélectionné';

  @override
  String get deleteSelectedText => 'Supprimer le texte sélectionné';

  @override
  String get couldNotExportTextOverlay =>
      'Impossible d’exporter le calque de texte.';

  @override
  String get wordDocumentUnavailable => 'Ce document Word est indisponible.';

  @override
  String get unableToOpenWordDocument =>
      'Impossible d’ouvrir ce document Word.';

  @override
  String get storageAccessNeededToShowWordDocuments =>
      'L’accès au stockage est nécessaire pour afficher les documents Word';

  @override
  String get noWordDocumentsFound => 'Aucun document Word trouvé';

  @override
  String get noMatchingWordDocumentsFound =>
      'Aucun document Word correspondant trouvé';

  @override
  String permissionRequiredBody(String appName) {
    return 'Pour lire et modifier des documents sur votre appareil, veuillez autoriser $appName à accéder à tous vos fichiers.';
  }

  @override
  String get feedbackEmailSubject =>
      'Commentaires ou suggestions - Master Document Reader';

  @override
  String get moveToRecycleBinTitle => 'Déplacer vers la corbeille ?';

  @override
  String recycleBinRetentionMessage(int days) {
    return 'Les fichiers placés dans la corbeille seront conservés pendant $days jours.';
  }

  @override
  String get moveToRecycleBin => 'Déplacer vers la corbeille';

  @override
  String get deletePermanently => 'Supprimer définitivement';

  @override
  String get recycleBinEmptyTitle => 'La corbeille est vide';

  @override
  String get recycleBinEmptyDescription =>
      'Les fichiers supprimés au cours des 30 derniers jours peuvent être restaurés depuis la corbeille';

  @override
  String get movedToRecycleBin => 'Déplacé vers la corbeille';

  @override
  String get fileDeletedPermanently => 'Fichier supprimé définitivement';

  @override
  String get couldNotMoveToRecycleBin =>
      'Impossible de déplacer le fichier vers la corbeille.';

  @override
  String get couldNotDeleteFile => 'Impossible de supprimer le fichier.';

  @override
  String get deletePermanentlyConfirmMessage =>
      'Ce fichier sera supprimé définitivement et ne pourra pas être récupéré.';

  @override
  String recycleBinDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String deletedOnDate(String date) {
    return 'Supprimé le $date';
  }

  @override
  String get deleteConfirmTitle => 'Voulez-vous vraiment supprimer ?';

  @override
  String get deleteConfirmMessage =>
      'Une fois supprimés, le ou les fichiers ne peuvent pas être restaurés.';

  @override
  String get restore => 'Restaurer';

  @override
  String filesRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers restaurés',
      one: '1 fichier restauré',
    );
    return '$_temp0';
  }

  @override
  String filesDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers supprimés définitivement',
      one: '1 fichier supprimé définitivement',
    );
    return '$_temp0';
  }

  @override
  String get couldNotRestoreFile => 'Impossible de restaurer le fichier.';

  @override
  String recycleBinAutoDeleteNotice(int days) {
    return 'Les fichiers dans la corbeille seront supprimés définitivement après $days jours.';
  }
}
