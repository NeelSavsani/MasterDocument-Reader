// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Master Document Reader';

  @override
  String get ok => 'Aceptar';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancelar';

  @override
  String get apply => 'Aplicar';

  @override
  String get save => 'Guardar';

  @override
  String get done => 'Listo';

  @override
  String get create => 'Crear';

  @override
  String get next => 'Siguiente';

  @override
  String get start => 'Comenzar';

  @override
  String get back => 'Atrás';

  @override
  String get close => 'Cerrar';

  @override
  String get clear => 'Limpiar';

  @override
  String get retry => 'Reintentar';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get open => 'Abrir';

  @override
  String get share => 'Compartir';

  @override
  String get details => 'Detalles';

  @override
  String get search => 'Buscar';

  @override
  String get undo => 'Deshacer';

  @override
  String get redo => 'Rehacer';

  @override
  String get delete => 'Eliminar';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get rotate => 'Rotar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get gotIt => 'Entendido';

  @override
  String get allow => 'Permitir';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get exitPrompt => '¿Seguro que deseas salir?';

  @override
  String get permissionRequiredTitle => 'Permiso requerido';

  @override
  String get permissionRequiredBodyBefore => 'Para leer y editar documentos en tu dispositivo, permite que ';

  @override
  String get permissionRequiredBodyAfter => ' acceda a todos tus archivos';

  @override
  String get couldNotOpenPermissionSettings => 'No se pudieron abrir los ajustes de permisos de Android';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get searchLanguages => 'Buscar idiomas';

  @override
  String get confirmLanguage => 'Confirmar idioma';

  @override
  String get applyLanguage => 'Aplicar';

  @override
  String get systemDefault => 'Predeterminado';

  @override
  String get systemDefaultSubtitle => 'Usar el idioma del sistema';

  @override
  String get currentlyApplied => 'Actual';

  @override
  String get noMatchingLanguages => 'No se encontraron idiomas';

  @override
  String get translationComplete => 'Traducción completa';

  @override
  String get translationPartial => 'Traducción parcial (respaldo en inglés)';

  @override
  String get translationAwaiting => 'Respaldo en inglés (traducción pendiente)';

  @override
  String translationAwaitingNotice(String language) {
    return 'La traducción completa aún no está disponible para $language. La interfaz de la aplicación usará inglés hasta que se agreguen las traducciones.';
  }

  @override
  String get allFiles => 'Todos los archivos';

  @override
  String get directories => 'Carpetas';

  @override
  String get settings => 'Ajustes';

  @override
  String get toolsSection => 'Herramientas';

  @override
  String filesCount(String count) {
    return '$count archivos';
  }

  @override
  String get accessNeeded => 'Acceso requerido';

  @override
  String get waitingForStorageAccess => 'Esperando acceso al almacenamiento…';

  @override
  String get allowStorageAccessToCount => 'Permite el acceso al almacenamiento para contar archivos';

  @override
  String get cameraPermissionRequired => 'Se requiere permiso de cámara';

  @override
  String get cameraPermissionMessage => 'Permite el acceso a la cámara en Ajustes para escanear documentos.';

  @override
  String get cameraAccessNeeded => 'Se necesita acceso a la cámara para escanear documentos.';

  @override
  String get couldNotOpenCamera => 'No se pudo abrir la cámara. Inténtalo de nuevo.';

  @override
  String get categoryAll => 'Todo';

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
  String get categoryBookmark => 'Marcadores';

  @override
  String get categoryRecent => 'Recientes';

  @override
  String get toolImageToPdf => 'Imagen a PDF';

  @override
  String get toolScanToPdf => 'Escanear a PDF';

  @override
  String get toolCreatePdf => 'Crear PDF';

  @override
  String get toolPdfToWord => 'PDF a Word';

  @override
  String get toolWordToPdf => 'Word a PDF';

  @override
  String get toolPdfToImage => 'PDF a Imagen';

  @override
  String get toolPptToPdf => 'PPT a PDF';

  @override
  String get toolEditText => 'Editar texto';

  @override
  String get toolAnnotatePdf => 'Anotar PDF';

  @override
  String get toolAddText => 'Agregar texto';

  @override
  String get toolFillSignPdf => 'Rellenar y firmar PDF';

  @override
  String get toolMergePdf => 'Unir PDF';

  @override
  String get toolSplitPdf => 'Dividir PDF';

  @override
  String get toolManagePages => 'Gestionar páginas';

  @override
  String get toolCompressPdf => 'Comprimir PDF';

  @override
  String get sortFiles => 'Ordenar archivos';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortOrder => 'Orden';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortDate => 'Fecha';

  @override
  String get sortFileSize => 'Tamaño';

  @override
  String get sortFileType => 'Tipo de archivo';

  @override
  String get sortAscending => 'Ascendente';

  @override
  String get sortDescending => 'Descendente';

  @override
  String get storageAccessNeededToShowFiles => 'Se requiere acceso al almacenamiento para mostrar archivos';

  @override
  String get waitingForAccess => 'Esperando acceso…';

  @override
  String get allowStorageAccess => 'Permitir acceso al almacenamiento';

  @override
  String get noRecentFiles => 'No hay archivos recientes';

  @override
  String get noBookmarkedFiles => 'No hay archivos marcados';

  @override
  String noCategoryFilesFound(String category) {
    return 'No se encontraron archivos $category';
  }

  @override
  String get searchForFiles => 'Buscar archivos...';

  @override
  String get clearSearch => 'Limpiar búsqueda';

  @override
  String get storageAccessNeededToSearch => 'Se requiere acceso al almacenamiento para buscar archivos';

  @override
  String get noFilesFound => 'No se encontraron archivos';

  @override
  String get noMatchingFiles => 'No hay archivos coincidentes';

  @override
  String get searchFolders => 'Buscar carpetas';

  @override
  String get internalStorage => 'Almacenamiento interno';

  @override
  String get storageAccessNeededDirectories => 'Se requiere acceso al almacenamiento para mostrar carpetas';

  @override
  String get noMatchingFoldersOrFiles => 'No hay carpetas o archivos coincidentes';

  @override
  String get emptyDirectory => 'No hay carpetas ni documentos aquí';

  @override
  String get generalSection => 'General';

  @override
  String get othersSection => 'Otros';

  @override
  String get appTheme => 'Tema de la app';

  @override
  String get appLanguage => 'Idioma de la app';

  @override
  String get rateUs => 'Califícanos';

  @override
  String get feedbackOrSuggestions => 'Comentarios o sugerencias';

  @override
  String get moreApps => 'Más aplicaciones';

  @override
  String get privacyAndPolicy => 'Privacidad y política';

  @override
  String get shareApp => 'Compartir app';

  @override
  String get searchSettings => 'Buscar ajustes...';

  @override
  String get closeSearch => 'Cerrar búsqueda';

  @override
  String get noMatchingSettings => 'No hay ajustes coincidentes';

  @override
  String get themeSystemDefault => 'Predeterminado del sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get applyTheme => 'Aplicar tema';

  @override
  String get unableOpenFileAccessSettings => 'No se pudieron abrir los ajustes de acceso a archivos de Android.';

  @override
  String get noEmailAppAvailable => 'No hay ninguna aplicación de correo disponible en este dispositivo.';

  @override
  String get unableOpenEmailApp => 'No se pudo abrir la aplicación de correo.';

  @override
  String get selectAFile => 'Seleccionar un archivo';

  @override
  String get searchPdfs => 'Buscar PDF';

  @override
  String get searchWordDocuments => 'Buscar documentos Word';

  @override
  String get searchPowerPointFiles => 'Buscar archivos PowerPoint';

  @override
  String get couldNotAccessDeviceFiles => 'No se pudo acceder a los archivos del dispositivo.';

  @override
  String get couldNotScanEditableText => 'No se pudo analizar este PDF en busca de texto editable.';

  @override
  String get noEditingTextFound => 'No se encontró texto editable. Selecciona otro archivo';

  @override
  String get couldNotOpenManagePages => 'No se pudo abrir este PDF para gestionar páginas.';

  @override
  String get couldNotOpenAnnotate => 'No se pudo abrir este PDF para anotar.';

  @override
  String get couldNotOpenFillSign => 'No se pudo abrir este PDF para rellenar y firmar.';

  @override
  String get couldNotOpenAddText => 'No se pudo abrir este PDF para editar.';

  @override
  String get pdfPagesUpdatedNotice => 'Páginas del PDF actualizadas y guardadas en Descargas.';

  @override
  String get fileName => 'Nombre del archivo';

  @override
  String get enterFileName => 'Ingresa el nombre del archivo';

  @override
  String get validPdfFilename => 'Ingresa un nombre de archivo PDF válido.';

  @override
  String get clearFilename => 'Limpiar nombre';

  @override
  String get pageSize => 'Tamaño de página';

  @override
  String get pageColor => 'Color de página';

  @override
  String get orientation => 'Orientación';

  @override
  String get pageCount => 'Cantidad de páginas';

  @override
  String get portrait => 'Vertical';

  @override
  String get landscape => 'Horizontal';

  @override
  String get addPage => 'Agregar página';

  @override
  String get addText => 'Agregar texto';

  @override
  String get addImage => 'Agregar imagen';

  @override
  String get annotate => 'Anotar';

  @override
  String get fillAndSign => 'Rellenar y firmar';

  @override
  String get closeEditor => 'Cerrar editor';

  @override
  String get help => 'Ayuda';

  @override
  String get createPdf => 'Crear PDF';

  @override
  String get addSelectedImages => 'Agregar imágenes seleccionadas';

  @override
  String get useSignature => 'Usar firma';

  @override
  String get tapToAddSymbol => 'Toca en cualquier lugar para agregar un símbolo';

  @override
  String get textCopied => 'Texto copiado al portapapeles';

  @override
  String get pdfEditedSuccessfully => 'PDF editado correctamente';

  @override
  String get pdfFilledSignedSuccessfully => 'PDF rellenado y firmado correctamente';

  @override
  String get enterText => 'Ingresa texto';

  @override
  String get autoFit => 'Ajuste automático';

  @override
  String get bold => 'Negrita';

  @override
  String get italic => 'Cursiva';

  @override
  String get underline => 'Subrayado';

  @override
  String get strikethrough => 'Tachado';

  @override
  String get chooseColor => 'Elegir color';

  @override
  String get useColor => 'Usar color';

  @override
  String get customColor => 'Color personalizado';

  @override
  String get eraser => 'Borrador';

  @override
  String get clearAnnotationsOnPage => 'Borrar anotaciones de esta página';

  @override
  String get smallSize => 'Tamaño pequeño';

  @override
  String get mediumSize => 'Tamaño mediano';

  @override
  String get largeSize => 'Tamaño grande';

  @override
  String get lowQuality => 'Calidad baja';

  @override
  String get goodQuality => 'Buena calidad';

  @override
  String get bestQuality => 'Mejor calidad';

  @override
  String get customRange => 'Rango personalizado';

  @override
  String get customRangeSubtitle => 'Dividir por rango personalizado';

  @override
  String get fixedRange => 'Rango fijo';

  @override
  String get fixedRangeSubtitle => 'Dividir por intervalo fijo de páginas';

  @override
  String get addPdfs => 'Agregar PDF';

  @override
  String removeItem(String name) {
    return 'Eliminar $name';
  }

  @override
  String get removeOutput => 'Eliminar resultado';

  @override
  String get editFilename => 'Editar nombre';

  @override
  String renameType(String fileType) {
    return 'Renombrar $fileType';
  }

  @override
  String get backToDashboard => 'Volver al panel';

  @override
  String get viewLocally => 'Ver localmente';

  @override
  String get compress => 'Comprimir';

  @override
  String get compressingPdf => 'Comprimiendo PDF...';

  @override
  String get convertToWord => 'Convertir a Word';

  @override
  String get convertToPdf => 'Convertir a PDF';

  @override
  String get viewOptions => 'Opciones de vista';

  @override
  String get goToPage => 'Ir a página';

  @override
  String get printAction => 'Imprimir';

  @override
  String get presentInFullscreen => 'Presentar en pantalla completa';

  @override
  String get exitPresentation => 'Salir de presentación';

  @override
  String get searchInDocument => 'Buscar en documento';

  @override
  String get searchInPdf => 'Buscar en PDF';

  @override
  String get searchInPresentation => 'Buscar en presentación';

  @override
  String get storagePath => 'Ruta de almacenamiento';

  @override
  String get lastModified => 'Última modificación';

  @override
  String get lastViewed => 'Última vista';

  @override
  String get unableToOpenFile => 'No se pudo abrir este archivo.';

  @override
  String get unableToShareFile => 'No se pudo compartir este archivo.';

  @override
  String get unableToUpdateBookmark => 'No se pudo actualizar el marcador.';

  @override
  String get sharingNotAvailable => 'Compartir no está disponible en este dispositivo.';

  @override
  String get printingNotAvailablePdf => 'La impresión de PDF está disponible en Android.';

  @override
  String get sharingNotAvailablePdf => 'Compartir PDF está disponible en Android.';

  @override
  String get printingNotAvailableExcel => 'La impresión de archivos Excel aún no está disponible.';

  @override
  String get printingNotAvailablePpt => 'La impresión de archivos PowerPoint aún no está disponible.';

  @override
  String get printingNotAvailableTxt => 'La impresión de archivos de texto aún no está disponible.';

  @override
  String get printingNotAvailableWord => 'La impresión de documentos Word aún no está disponible.';

  @override
  String get couldNotSaveConvertedPdf => 'No se pudo guardar el PDF convertido.';

  @override
  String get crop => 'Recortar';

  @override
  String get doodle => 'Dibujar';

  @override
  String get textTool => 'Texto';

  @override
  String get leftLabel => 'Izquierda';

  @override
  String get rightLabel => 'Derecha';

  @override
  String get removePage => 'Quitar página';

  @override
  String addPagesCount(int count) {
    return 'Agregar $count página(s)';
  }

  @override
  String get couldNotLoadImage => 'No se pudo cargar esta imagen.';

  @override
  String get couldNotCropImages => 'No se pudieron recortar las imágenes seleccionadas.';

  @override
  String get couldNotExportDoodle => 'No se pudo exportar el dibujo.';

  @override
  String get couldNotFinishProcessingImages => 'No se pudo finalizar el procesamiento de imágenes.';

  @override
  String get couldNotOpenDoodleEditor => 'No se pudo abrir el editor de dibujo.';

  @override
  String get couldNotOpenTextEditor => 'No se pudo abrir el editor de texto.';

  @override
  String get brushSize => 'Tamaño del pincel';

  @override
  String get createSignature => 'Crear firma';

  @override
  String get discardChangesTitle => '¿Descartar los cambios?';

  @override
  String get unsavedEditsMessage => 'Los cambios del documento no se han guardado.';

  @override
  String get splitMethod => 'Método de división';

  @override
  String get intervalSettings => 'Configuración del intervalo';

  @override
  String get convertedSuccessfully => 'Conversión realizada correctamente';

  @override
  String get continueAction => 'Continuar';

  @override
  String get selectPages => 'Seleccionar páginas';

  @override
  String get applyToAll => 'Aplicar a todo';

  @override
  String get tapToEnter => 'Toca para escribir';

  @override
  String get opacity => 'Opacidad';

  @override
  String get fontSize => 'Tamaño de fuente';

  @override
  String get selectedImagesLabel => 'Imágenes seleccionadas:';

  @override
  String get brushTool => 'Pincel';

  @override
  String get lineTool => 'Línea';

  @override
  String get arrowTool => 'Flecha';

  @override
  String get rectangleTool => 'Rectángulo';

  @override
  String get roundedRectangleTool => 'Rectángulo redondeado';

  @override
  String get circleTool => 'Círculo';

  @override
  String get starTool => 'Estrella';

  @override
  String get triangleTool => 'Triángulo';

  @override
  String get sizeLabel => 'Tamaño';

  @override
  String get pdfNameAlreadyExists => 'Ya existe un PDF con este nombre. Elige otro nombre.';

  @override
  String get longPressToSort => 'Mantén pulsado para ordenar manualmente';

  @override
  String get keepOnePage => 'Conserva al menos una página para guardar el PDF.';

  @override
  String get addOneImage => 'Añade al menos una imagen para crear un PDF.';

  @override
  String get chooseAlbum => 'Elegir un álbum';

  @override
  String get editorTips => 'Consejos del editor';

  @override
  String get editorTipsDescription => 'Usa la barra de herramientas para añadir texto, imágenes, anotaciones a mano alzada o una firma. Toca un objeto para seleccionarlo, arrástralo para moverlo y usa el control de la esquina para cambiar su tamaño. Deshacer y rehacer están en la barra superior. Confirma para crear el PDF.';

  @override
  String pageOfTotal(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get tapToEdit => 'Toca para editar';

  @override
  String imagesGenerated(int count) {
    return '$count imágenes generadas';
  }

  @override
  String get wordConversionDisclaimer => 'El texto y los párrafos se convirtieron en este dispositivo. Las imágenes y los diseños complejos pueden variar.';

  @override
  String renameFileType(String fileType) {
    return 'Renombrar $fileType';
  }

  @override
  String savedBytes(String size) {
    return 'Ahorrados $size';
  }

  @override
  String get noSpaceSaved => 'No se ahorró espacio';

  @override
  String reductionPercent(String percent) {
    return 'Reducción del $percent%';
  }

  @override
  String get outputLargerThanOriginal => 'El resultado es mayor que el original';

  @override
  String get outputUnchanged => 'El tamaño del resultado no cambió';

  @override
  String get originalPdfLabel => 'PDF original';

  @override
  String get originalSizeLabel => 'Tamaño original';

  @override
  String get compressedSizeLabel => 'Tamaño comprimido';

  @override
  String get spaceSavedLabel => 'Espacio ahorrado';

  @override
  String get reductionLabel => 'Reducción';

  @override
  String get convertedImagePreview => 'Vista previa de la imagen convertida';

  @override
  String get sourcePdfPreview => 'Vista previa del PDF de origen';

  @override
  String fileTypeRenamed(String fileType) {
    return '$fileType se ha renombrado correctamente';
  }

  @override
  String fileTypeAlreadyExists(String fileType) {
    return 'Ya existe un $fileType con ese nombre';
  }

  @override
  String generatedFileMissing(String fileType) {
    return 'No se encontró el $fileType generado';
  }

  @override
  String get pdfHasNoPages => 'El PDF no tiene páginas';

  @override
  String get pdfPreviewRenderFailed => 'No se pudo generar la vista previa del PDF';

  @override
  String get pdfPreviewEncodeFailed => 'No se pudo codificar la vista previa del PDF';

  @override
  String get invalidFileNameCharacters => 'El nombre contiene caracteres no válidos';

  @override
  String get renameUnavailable => 'No se puede cambiar el nombre en este dispositivo';

  @override
  String get pdfUnavailable => 'El archivo PDF no está disponible';

  @override
  String get downloadsUnavailable => 'No se pudo abrir Descargas';

  @override
  String get fileManagerUnavailable => 'El administrador de archivos no está disponible en este dispositivo';

  @override
  String get openFileInAppFailed => 'No se pudo abrir el archivo en esta aplicación';

  @override
  String get compressionLabel => 'Compresión';

  @override
  String get compressedSuccessfully => 'Compresión completada correctamente';

  @override
  String get imagesConvertedSuccessfully => 'Imágenes convertidas correctamente';

  @override
  String couldNotRenameFileType(String fileType) {
    return 'No se pudo cambiar el nombre de $fileType';
  }

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get addPages => 'Añadir páginas';

  @override
  String pageNumber(int number) {
    return 'Página $number';
  }

  @override
  String get couldNotAccessStorage => 'No se pudo acceder al almacenamiento.';

  @override
  String get pdfNoLongerAvailable => 'Este PDF ya no está disponible.';

  @override
  String get unableToOpenThisPdf => 'No se pudo abrir este PDF.';

  @override
  String get storageAccessNeededToShowPdfs => 'Se necesita acceso al almacenamiento para mostrar archivos PDF';

  @override
  String get noPdfFilesFound => 'No se encontraron archivos PDF';

  @override
  String get noMatchingPdfsFound => 'No se encontraron archivos PDF coincidentes';

  @override
  String get addedToBookmark => 'Añadido a marcadores';

  @override
  String get removedFromBookmark => 'Eliminado de marcadores';

  @override
  String get removeBookmark => 'Quitar de marcadores';

  @override
  String get pageByPageHorizontal => 'Página por página - horizontal';

  @override
  String get pageByPageVertical => 'Página por página - vertical';

  @override
  String get continuousHorizontal => 'Continuo - horizontal';

  @override
  String get continuousVerticalDefault => 'Continuo - vertical (predeterminado)';

  @override
  String get unableToSharePdf => 'No se pudo compartir este PDF.';

  @override
  String get unableToPrintPdf => 'No se pudo imprimir este PDF.';

  @override
  String get pdfCompressedSavedDownloads => 'PDF comprimido y guardado en Descargas correctamente.';

  @override
  String get couldNotSaveCompressedPdf => 'No se pudo guardar el PDF comprimido.';

  @override
  String get couldNotChooseUnusedFilename => 'No se pudo elegir un nombre de archivo disponible.';

  @override
  String get couldNotSafelyCompressPdf => 'No se pudo comprimir este PDF de forma segura. El archivo original no se modificó.';

  @override
  String get wordFileAlreadyExists => 'Ya existe un archivo Word con este nombre. Elige otro nombre.';

  @override
  String get couldNotSaveWordFile => 'No se pudo guardar el archivo Word. Inténtalo de nuevo.';

  @override
  String get savedDocxCouldNotBeVerified => 'No se pudo verificar el DOCX guardado.';

  @override
  String get notEnoughStorageForWord => 'No hay suficiente espacio para crear el documento Word.';

  @override
  String get pdfToWordConversionFailed => 'Error al convertir PDF a Word.';

  @override
  String get couldNotReadPdfForWord => 'No se pudo leer este PDF. Puede estar dañado o protegido con contraseña.';

  @override
  String get convertingToWord => 'Convirtiendo a Word...';

  @override
  String get enterPageNumberToJump => 'Introduce el número de página al que quieres ir';

  @override
  String pageNumberRange(int count) {
    return 'Introduce el número de página (del 1 al $count):';
  }

  @override
  String get readingLayoutAndAppearance => 'Diseño de lectura y apariencia';

  @override
  String get compressionNoReduction => 'No se logró reducir significativamente el tamaño del archivo. Es posible que el PDF ya esté optimizado o contenga funciones no compatibles. El archivo original no se modificó.';

  @override
  String get pptSlidesExportNotice => 'Las diapositivas se exportan como imágenes renderizadas. El texto del PDF no se puede seleccionar.';

  @override
  String get couldNotReadPresentation => 'No se puede leer la presentación seleccionada.';

  @override
  String get passwordProtectedPresentationCannotConvert => 'No se pueden convertir presentaciones protegidas con contraseña.';

  @override
  String get couldNotConvertPresentation => 'No se pudo convertir esta presentación. Inténtalo de nuevo.';

  @override
  String get convertingToPdf => 'Convirtiendo a PDF...';

  @override
  String get enterSlideNumberToJump => 'Introduce el número de diapositiva al que quieres ir';

  @override
  String slideNumberRange(int count) {
    return 'Introduce el número de diapositiva (del 1 al $count):';
  }

  @override
  String get unableToReadTextFile => 'No se pudo leer este archivo de texto.';

  @override
  String get continuousVertical => 'Continuo - vertical';

  @override
  String get unableToReadRtfFile => 'No se pudo leer este archivo RTF.';

  @override
  String get wordViewerPdfExportNotice => 'Este visor exporta páginas renderizadas. El texto del PDF no se puede seleccionar.';

  @override
  String get couldNotReadWordDocument => 'No se puede leer el documento Word seleccionado.';

  @override
  String get passwordProtectedWordCannotConvert => 'No se pueden convertir documentos Word protegidos con contraseña.';

  @override
  String get couldNotConvertWordDocument => 'No se pudo convertir este documento Word. Inténtalo de nuevo.';

  @override
  String galleryImageCount(int count) {
    return 'Imágenes: $count';
  }

  @override
  String selectedItemCount(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String numberedSignature(int number) {
    return 'Firma $number';
  }

  @override
  String get createNewSignature => 'Crear nueva firma';

  @override
  String get templateBlank => 'En blanco';

  @override
  String get templateCornell => 'Cornell';

  @override
  String get templateNotes => 'Notas';

  @override
  String get paperLetter => 'Carta';

  @override
  String get paperLegal => 'Legal';

  @override
  String pageDimensions(String width, String height) {
    return '$width × $height mm';
  }

  @override
  String get decreasePageCount => 'Reducir número de páginas';

  @override
  String get increasePageCount => 'Aumentar número de páginas';

  @override
  String imageOfTotal(int current, int total) {
    return 'Imagen $current de $total';
  }

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterAuto => 'Auto';

  @override
  String get filterDocs => 'Documentos';

  @override
  String get filterColor => 'Color';

  @override
  String get filterImage => 'Imagen';

  @override
  String get filterSuper => 'Súper';

  @override
  String get filterEnhance => 'Mejorar';

  @override
  String get filterEnhance2 => 'Mejorar 2';

  @override
  String get filterBlackWhite => 'Blanco y negro';

  @override
  String get filterBlackWhite2 => 'Blanco y negro 2';

  @override
  String get filterGray => 'Gris';

  @override
  String get filterInvert => 'Invertir';

  @override
  String get couldNotProcessImage => 'No se pudo procesar esta imagen.';

  @override
  String get couldNotLoadGalleryImages => 'No se pudieron cargar las imágenes. Comprueba el acceso a las fotos e inténtalo de nuevo.';

  @override
  String get closeAlbums => 'Cerrar álbumes';

  @override
  String get allImages => 'Todas las imágenes';

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get noImagesInAlbum => 'No hay imágenes en este álbum';

  @override
  String get deselectImage => 'Deseleccionar imagen';

  @override
  String get selectImage => 'Seleccionar imagen';

  @override
  String albumImagePosition(String album, int position, int total) {
    return '$album ($position/$total)';
  }

  @override
  String get invalidPageOrder => 'El orden de páginas seleccionado no es válido.';

  @override
  String get couldNotSafelyReorderPdf => 'No se pudo reordenar este PDF de forma segura. El original no se modificó.';

  @override
  String get couldNotSavePdf => 'No se pudo guardar el PDF. Inténtalo de nuevo.';

  @override
  String brushSizeValue(String size) {
    return 'Pincel $size';
  }

  @override
  String eraserSizeValue(String size) {
    return 'Borrador $size';
  }

  @override
  String get eraserActive => 'Borrador activo';

  @override
  String get pdfAnnotatedSuccessfully => 'PDF anotado correctamente.';

  @override
  String get addAnnotationBeforeSaving => 'Añade una anotación antes de guardar.';

  @override
  String get pdfPagesChangedDuringAnnotation => 'Las páginas del PDF cambiaron mientras el editor de anotaciones estaba abierto.';

  @override
  String couldNotLoadPdfPage(int page) {
    return 'No se pudo cargar la página $page del PDF.';
  }

  @override
  String couldNotFinalizePdfPage(int page) {
    return 'No se pudo finalizar la página $page.';
  }

  @override
  String get couldNotSafelySaveAnnotatedPdf => 'No se pudo guardar el PDF anotado. El original no se modificó.';

  @override
  String get switchToNavigationMode => 'Cambiar al modo de navegación';

  @override
  String get switchToDrawingMode => 'Cambiar al modo de dibujo';
}
