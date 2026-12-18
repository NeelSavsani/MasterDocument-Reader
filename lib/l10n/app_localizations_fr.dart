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
  String get toolsSection => 'Outils';

  @override
  String filesCount(String count) {
    return '$count fichiers';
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
}
