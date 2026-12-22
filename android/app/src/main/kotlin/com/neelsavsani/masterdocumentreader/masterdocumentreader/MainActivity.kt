package com.neelsavsani.masterdocumentreader.masterdocumentreader

import android.content.Context
import android.content.ContentValues
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.database.Cursor
import android.database.ContentObserver
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import android.provider.OpenableColumns
import android.provider.MediaStore
import android.provider.DocumentsContract
import android.provider.Settings
import android.webkit.MimeTypeMap
import android.media.MediaActionSound
import androidx.core.content.FileProvider
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
import com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import android.media.MediaScannerConnection
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val sharingChannel = "master_document_reader/sharing"
    private val incomingPdfEventsChannel = "master_document_reader/incoming_pdf_events"
    private val storageChangesChannel = "master_document_reader/storage_changes"
    private var incomingPdfEvents: EventChannel.EventSink? = null
    private var storageChangesEvents: EventChannel.EventSink? = null
    private var pendingIncomingPdf: Map<String, String>? = null
    private var hasPendingStorageChange = false
    private val observerHandler = Handler(Looper.getMainLooper())
    private var mediaStoreObserver: ContentObserver? = null
    private val notifyStorageChanged = Runnable {
        val sink = storageChangesEvents
        if (sink != null) {
            sink.success(null)
        } else {
            hasPendingStorageChange = true
        }
    }
    private val documentScanExecutor = Executors.newSingleThreadExecutor()
    private val cameraShutterSound = MediaActionSound()
    private var cameraShutterSoundLoaded = false
    private var pdfOcrRecognizers: Map<String, TextRecognizer> = emptyMap()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        try {
            cameraShutterSound.load(MediaActionSound.SHUTTER_CLICK)
            cameraShutterSoundLoaded = true
        } catch (_: Exception) {
            cameraShutterSoundLoaded = false
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sharingChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "playCameraShutterSound") {
                    try {
                        if (!cameraShutterSoundLoaded) {
                            cameraShutterSound.load(MediaActionSound.SHUTTER_CLICK)
                            cameraShutterSoundLoaded = true
                        }
                        cameraShutterSound.play(MediaActionSound.SHUTTER_CLICK)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("SHUTTER_SOUND_FAILED", error.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "initializePdfOcr") {
                    val recognizers = linkedMapOf<String, TextRecognizer>()
                    try {
                        closePdfOcrRecognizers()
                        recognizers["latin"] = TextRecognition.getClient(
                            TextRecognizerOptions.DEFAULT_OPTIONS,
                        )
                        recognizers["chinese"] = TextRecognition.getClient(
                            ChineseTextRecognizerOptions.Builder().build(),
                        )
                        recognizers["devanagari"] = TextRecognition.getClient(
                            DevanagariTextRecognizerOptions.Builder().build(),
                        )
                        recognizers["japanese"] = TextRecognition.getClient(
                            JapaneseTextRecognizerOptions.Builder().build(),
                        )
                        recognizers["korean"] = TextRecognition.getClient(
                            KoreanTextRecognizerOptions.Builder().build(),
                        )
                        pdfOcrRecognizers = recognizers
                        result.success(null)
                    } catch (error: Exception) {
                        recognizers.values.forEach { recognizer ->
                            try {
                                recognizer.close()
                            } catch (_: Exception) {
                                // Ignore cleanup failure during setup rollback.
                            }
                        }
                        result.error("OCR_INIT_FAILED", error.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "recognizePdfPage") {
                    val imagePath = call.argument<String>("imagePath")
                    if (imagePath.isNullOrBlank() || !File(imagePath).isFile) {
                        result.error("OCR_IMAGE_MISSING", "Rendered page image is missing.", null)
                        return@setMethodCallHandler
                    }
                    val script = call.argument<String>("script") ?: "latin"
                    val recognizer = pdfOcrRecognizers[script]
                    if (recognizer == null) {
                        result.error("OCR_NOT_INITIALIZED", "On-device OCR is not ready.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val image = InputImage.fromFilePath(this, Uri.fromFile(File(imagePath)))
                        recognizer.process(image)
                            .addOnSuccessListener { recognized ->
                                result.success(
                                    mapOf(
                                        "lines" to recognized.textBlocks
                                            .flatMap { it.lines }
                                            .map { line ->
                                                mapOf(
                                                    "text" to line.text,
                                                    "left" to (line.boundingBox?.left ?: 0),
                                                    "top" to (line.boundingBox?.top ?: 0),
                                                    "right" to (line.boundingBox?.right ?: 0),
                                                    "bottom" to (line.boundingBox?.bottom ?: 0),
                                                    "confidence" to line.confidence.toDouble(),
                                                    "angle" to line.angle.toDouble(),
                                                )
                                            },
                                        "blocks" to recognized.textBlocks.map { block ->
                                            mapOf(
                                                "text" to block.text,
                                                "left" to (block.boundingBox?.left ?: 0),
                                                "top" to (block.boundingBox?.top ?: 0),
                                                "right" to (block.boundingBox?.right ?: 0),
                                                "bottom" to (block.boundingBox?.bottom ?: 0),
                                                "lines" to block.lines.map { line ->
                                                    mapOf(
                                                        "text" to line.text,
                                                        "left" to (line.boundingBox?.left ?: 0),
                                                        "top" to (line.boundingBox?.top ?: 0),
                                                        "right" to (line.boundingBox?.right ?: 0),
                                                        "bottom" to (line.boundingBox?.bottom ?: 0),
                                                        "confidence" to line.confidence.toDouble(),
                                                        "angle" to line.angle.toDouble(),
                                                    )
                                                },
                                            )
                                        },
                                    ),
                                )
                            }
                            .addOnFailureListener { error ->
                                result.error("OCR_PAGE_FAILED", error.message, null)
                            }
                    } catch (error: Exception) {
                        result.error("OCR_PAGE_FAILED", error.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "closePdfOcr") {
                    closePdfOcrRecognizers()
                    result.success(null)
                    return@setMethodCallHandler
                }
                if (call.method == "getInitialPdf") {
                    result.success(copyPdfFromIntent(intent).also { setIntent(Intent()) })
                    return@setMethodCallHandler
                }
                if (call.method == "scanDocuments") {
                    documentScanExecutor.execute {
                        try {
                            val documents = queryIndexedDocuments()
                            runOnUiThread { result.success(documents) }
                        } catch (error: Exception) {
                            runOnUiThread {
                                result.error("SCAN_FAILED", error.message, null)
                            }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "notifyMediaDeleted") {
                    val deletedPath = call.argument<String>("path")
                    if (deletedPath.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    documentScanExecutor.execute {
                        try {
                            val removed = notifyMediaStoreDeleted(deletedPath)
                            runOnUiThread { result.success(removed) }
                        } catch (error: Exception) {
                            runOnUiThread {
                                result.error("MEDIA_NOTIFY_FAILED", error.message, null)
                            }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "notifyMediaAdded") {
                    val addedPath = call.argument<String>("path")
                    if (addedPath.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    documentScanExecutor.execute {
                        try {
                            val added = File(addedPath).exists()
                            if (added) {
                                MediaScannerConnection.scanFile(
                                    this,
                                    arrayOf(addedPath),
                                    null,
                                    null,
                                )
                            }
                            runOnUiThread { result.success(added) }
                        } catch (error: Exception) {
                            runOnUiThread {
                                result.error("MEDIA_NOTIFY_FAILED", error.message, null)
                            }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "getImageAlbums" || call.method == "getImages") {
                    val bucketId = call.argument<String>("bucketId")
                    documentScanExecutor.execute {
                        try {
                            val data = if (call.method == "getImageAlbums") {
                                queryImageAlbums()
                            } else {
                                queryImages(bucketId)
                            }
                            runOnUiThread { result.success(data) }
                        } catch (error: Exception) {
                            runOnUiThread {
                                result.error("IMAGE_SCAN_FAILED", error.message, null)
                            }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "savePdfToDownloads" ||
                    call.method == "saveDocumentToDownloads"
                ) {
                    val sourcePath = call.argument<String>("path")
                    val fileName = call.argument<String>("fileName")
                    val mimeType = call.argument<String>("mimeType")
                        ?: "application/pdf"
                    if (sourcePath.isNullOrBlank() || fileName.isNullOrBlank()) {
                        result.error("INVALID_FILE", "Document path or name is missing.", null)
                        return@setMethodCallHandler
                    }
                    documentScanExecutor.execute {
                        try {
                            val savedPath = saveDocumentToDownloads(
                                sourcePath,
                                fileName,
                                mimeType,
                            )
                            runOnUiThread { result.success(savedPath) }
                        } catch (error: Exception) {
                            val code = if (error.message?.contains("FILE_EXISTS") == true) {
                                "FILE_EXISTS"
                            } else {
                                "SAVE_FAILED"
                            }
                            runOnUiThread {
                                result.error(code, error.message, null)
                            }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "saveImagesToDownloads") {
                    val sourcePaths = call.argument<List<String>>("paths")
                    val fileNames = call.argument<List<String>>("fileNames")
                    val mimeType = call.argument<String>("mimeType") ?: "image/png"
                    if (sourcePaths.isNullOrEmpty() ||
                        fileNames == null ||
                        sourcePaths.size != fileNames.size
                    ) {
                        result.error("INVALID_FILES", "Image files or names are missing.", null)
                        return@setMethodCallHandler
                    }
                    documentScanExecutor.execute {
                        try {
                            val savedPaths = saveImagesToDownloads(
                                sourcePaths,
                                fileNames,
                                mimeType,
                            )
                            runOnUiThread { result.success(savedPaths) }
                        } catch (error: Exception) {
                            val code = if (error.message?.contains("FILE_EXISTS") == true) {
                                "FILE_EXISTS"
                            } else {
                                "SAVE_FAILED"
                            }
                            runOnUiThread { result.error(code, error.message, null) }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "renamePdf" || call.method == "renameDocument") {
                    val path = call.argument<String>("path")
                    val fileName = call.argument<String>("fileName")
                    val mimeType = call.argument<String>("mimeType")
                        ?: "application/pdf"
                    val extension = if (call.method == "renamePdf") "pdf" else "docx"
                    if (path.isNullOrBlank() || fileName.isNullOrBlank()) {
                        result.error("INVALID_FILE", "Document path or name is missing.", null)
                        return@setMethodCallHandler
                    }
                    documentScanExecutor.execute {
                        try {
                            val renamedPath = renameDocument(
                                path,
                                fileName,
                                extension,
                                mimeType,
                            )
                            runOnUiThread { result.success(renamedPath) }
                        } catch (error: Exception) {
                            val code = if (error.message?.contains("FILE_EXISTS") == true) {
                                "FILE_EXISTS"
                            } else {
                                "RENAME_FAILED"
                            }
                            runOnUiThread { result.error(code, error.message, null) }
                        }
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "openPdfLocation" ||
                    call.method == "openDocumentLocation"
                ) {
                    val path = call.argument<String>("path")
                    val mimeType = call.argument<String>("mimeType")
                        ?: "application/pdf"
                    if (path.isNullOrBlank() || !File(path).isFile) {
                        result.error("FILE_NOT_FOUND", "The document could not be found.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = mimeType
                            if (android.os.Build.VERSION.SDK_INT >= 26) {
                                putExtra(
                                    DocumentsContract.EXTRA_INITIAL_URI,
                                    DocumentsContract.buildDocumentUri(
                                        "com.android.externalstorage.documents",
                                        "primary:Download",
                                    ),
                                )
                            }
                        }
                        startActivity(intent)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("FILE_MANAGER_UNAVAILABLE", error.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "openFileAccessSettings") {
                    try {
                        val settingsIntent = if (android.os.Build.VERSION.SDK_INT >= 30) {
                            Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION).apply {
                                data = Uri.parse("package:$packageName")
                            }
                        } else {
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                            }
                        }
                        try {
                            startActivity(settingsIntent)
                        } catch (_: Exception) {
                            if (android.os.Build.VERSION.SDK_INT < 30) throw IllegalStateException()
                            startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
                        }
                        result.success(null)
                    } catch (_: Exception) {
                        result.error(
                            "SETTINGS_UNAVAILABLE",
                            "Android file access settings could not be opened.",
                            null,
                        )
                    }
                    return@setMethodCallHandler
                }
                if (call.method == "shareFiles") {
                    val paths = call.argument<List<String>>("paths")
                    val names = call.argument<List<String>>("fileNames")
                    val mimeType = call.argument<String>("mimeType") ?: "image/png"
                    if (paths.isNullOrEmpty() || names == null || paths.size != names.size) {
                        result.error("INVALID_FILES", "Files to share are missing.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val uris = paths.map { path ->
                            val file = File(path)
                            if (!file.isFile) {
                                throw java.io.IOException("A converted image is unavailable.")
                            }
                            FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                        }
                        val sendIntent = Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                            type = mimeType
                            putParcelableArrayListExtra(
                                Intent.EXTRA_STREAM,
                                ArrayList(uris),
                            )
                            putExtra(Intent.EXTRA_TITLE, "Share images")
                            clipData = ClipData.newUri(
                                contentResolver,
                                names.first(),
                                uris.first(),
                            ).apply {
                                uris.drop(1).forEach { addItem(ClipData.Item(it)) }
                            }
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        startActivity(Intent.createChooser(sendIntent, "Share images"))
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("SHARE_FAILED", error.message, null)
                    }
                    return@setMethodCallHandler
                }
                if (call.method !in setOf("sharePdf", "shareFile", "openFile", "printPdf")) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val path = call.argument<String>("path")
                val fileName = call.argument<String>("fileName")
                if (path.isNullOrBlank() || fileName.isNullOrBlank()) {
                    result.error("INVALID_FILE", "PDF path or name is missing.", null)
                    return@setMethodCallHandler
                }

                val file = File(path)
                if (!file.isFile) {
                    result.error("FILE_NOT_FOUND", "The PDF file could not be found.", null)
                    return@setMethodCallHandler
                }

                if (call.method == "printPdf") {
                    try {
                        startPdfPrintJob(fileName, file)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("PRINT_FAILED", error.message, null)
                    }
                    return@setMethodCallHandler
                }

                try {
                    val fileUri: Uri = FileProvider.getUriForFile(
                        this,
                        "$packageName.fileprovider",
                        file,
                    )
                    val mimeType = call.argument<String>("mimeType")
                        ?: MimeTypeMap.getSingleton()
                            .getMimeTypeFromExtension(file.extension.lowercase())
                        ?: "application/octet-stream"
                    val fileIntent = if (call.method == "openFile") {
                        Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(fileUri, mimeType)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                    } else {
                        Intent(Intent.ACTION_SEND).apply {
                            type = mimeType
                            putExtra(Intent.EXTRA_STREAM, fileUri)
                            putExtra(Intent.EXTRA_TITLE, fileName)
                            clipData = ClipData.newUri(contentResolver, fileName, fileUri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                    }
                    if (call.method == "openFile") {
                        startActivity(fileIntent)
                    } else {
                        startActivity(
                            Intent.createChooser(
                                fileIntent,
                                if (mimeType == "application/pdf") "Share PDF" else "Share file",
                            ),
                        )
                    }
                    result.success(null)
                } catch (error: Exception) {
                    result.error("SHARE_FAILED", error.message, null)
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, incomingPdfEventsChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    incomingPdfEvents = events
                    pendingIncomingPdf?.let {
                        events?.success(it)
                        pendingIncomingPdf = null
                    }
                }

                override fun onCancel(arguments: Any?) {
                    incomingPdfEvents = null
                }
            })

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, storageChangesChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    storageChangesEvents = events
                    if (hasPendingStorageChange) {
                        events?.success(null)
                        hasPendingStorageChange = false
                    }
                }

                override fun onCancel(arguments: Any?) {
                    storageChangesEvents = null
                }
            })

        registerMediaStoreObserver()
    }

    private fun saveDocumentToDownloads(
        sourcePath: String,
        fileName: String,
        mimeType: String,
    ): String {
        val source = File(sourcePath)
        if (!source.isFile) throw java.io.IOException("The generated document is missing.")
        if (mimeType !in setOf(
                "application/pdf",
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            )
        ) {
            throw java.io.IOException("This document type cannot be saved here.")
        }

        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q) {
            val downloadsUri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
            val relativePath = Environment.DIRECTORY_DOWNLOADS + File.separator
            val duplicate = contentResolver.query(
                downloadsUri,
                arrayOf(MediaStore.MediaColumns._ID),
                "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                    "${MediaStore.MediaColumns.RELATIVE_PATH} = ?",
                arrayOf(fileName, relativePath),
                null,
            )?.use { it.moveToFirst() } ?: false
            if (duplicate) throw java.io.IOException("FILE_EXISTS: $fileName")

            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val uri = contentResolver.insert(downloadsUri, values)
                ?: throw java.io.IOException("Could not create a Downloads entry.")
            try {
                val outputStream = contentResolver.openOutputStream(uri, "w")
                    ?: throw java.io.IOException("Could not open Downloads output.")
                outputStream.use { output ->
                    source.inputStream().use { input -> input.copyTo(output) }
                }
                val published = ContentValues().apply {
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
                contentResolver.update(uri, published, null, null)

                val actualPath = contentResolver.query(
                    uri,
                    arrayOf(MediaStore.MediaColumns.DATA, MediaStore.MediaColumns.DISPLAY_NAME),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    if (!cursor.moveToFirst()) return@use null
                    val dataIdx = cursor.getColumnIndex(MediaStore.MediaColumns.DATA)
                    val dataPath = if (dataIdx >= 0) cursor.getString(dataIdx) else null
                    if (!dataPath.isNullOrBlank()) return@use dataPath
                    val nameIdx = cursor.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME)
                    val actualName = if (nameIdx >= 0) cursor.getString(nameIdx) else null
                    if (!actualName.isNullOrBlank()) {
                        @Suppress("DEPRECATION")
                        File(
                            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
                            actualName,
                        ).absolutePath
                    } else {
                        null
                    }
                }
                if (!actualPath.isNullOrBlank()) return actualPath

                @Suppress("DEPRECATION")
                return File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
                    fileName,
                ).absolutePath
            } catch (error: Exception) {
                contentResolver.delete(uri, null, null)
                throw error
            }
        }

        @Suppress("DEPRECATION")
        val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!downloads.exists() && !downloads.mkdirs()) {
            throw java.io.IOException("Could not access the Downloads folder.")
        }
        val destination = File(downloads, fileName)
        if (!destination.createNewFile()) throw java.io.IOException("FILE_EXISTS: $fileName")
        try {
            source.inputStream().use { input ->
                FileOutputStream(destination).use { output -> input.copyTo(output) }
            }
            MediaScannerConnection.scanFile(
                this,
                arrayOf(destination.absolutePath),
                arrayOf(mimeType),
                null,
            )
            return destination.absolutePath
        } catch (error: Exception) {
            destination.delete()
            throw error
        }
    }

    private fun saveImagesToDownloads(
        sourcePaths: List<String>,
        fileNames: List<String>,
        mimeType: String,
    ): List<String> {
        val extensionMatchesMimeType = when (mimeType) {
            "image/png" -> fileNames.all { it.endsWith(".png", true) }
            "image/jpeg" -> fileNames.all {
                it.endsWith(".jpg", true) || it.endsWith(".jpeg", true)
            }
            else -> false
        }
        if (!extensionMatchesMimeType) {
            throw java.io.IOException(
                "The image format does not match its filename extension.",
            )
        }
        if (fileNames.distinct().size != fileNames.size ||
            fileNames.any { it.isBlank() || it.contains('/') || it.contains('\\') }
        ) {
            throw java.io.IOException("The image filenames are invalid.")
        }
        val sources = sourcePaths.map { path ->
            File(path).takeIf { it.isFile }
                ?: throw java.io.IOException("A generated image is missing.")
        }
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q) {
            val downloadsUri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
            val relativePath = Environment.DIRECTORY_DOWNLOADS + File.separator
            for (name in fileNames) {
                val duplicate = contentResolver.query(
                    downloadsUri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                        "${MediaStore.MediaColumns.RELATIVE_PATH} = ?",
                    arrayOf(name, relativePath),
                    null,
                )?.use { it.moveToFirst() } ?: false
                if (duplicate) throw java.io.IOException("FILE_EXISTS: $name")
            }

            val inserted = mutableListOf<Uri>()
            try {
                val savedPaths = sources.zip(fileNames).map { (source, name) ->
                    val values = ContentValues().apply {
                        put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                        put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                        put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                        put(MediaStore.MediaColumns.IS_PENDING, 1)
                    }
                    val uri = contentResolver.insert(downloadsUri, values)
                        ?: throw java.io.IOException("Could not create a Downloads image.")
                    inserted.add(uri)
                    val output = contentResolver.openOutputStream(uri, "w")
                        ?: throw java.io.IOException("Could not open Downloads output.")
                    output.use { stream -> source.inputStream().use { it.copyTo(stream) } }
                    contentResolver.update(
                        uri,
                        ContentValues().apply {
                            put(MediaStore.MediaColumns.IS_PENDING, 0)
                        },
                        null,
                        null,
                    )
                    @Suppress("DEPRECATION")
                    val savedPath = File(
                        Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
                        name,
                    ).absolutePath
                    savedPath
                }
                return savedPaths
            } catch (error: Exception) {
                inserted.forEach { contentResolver.delete(it, null, null) }
                throw error
            }
        }

        @Suppress("DEPRECATION")
        val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!downloads.exists() && !downloads.mkdirs()) {
            throw java.io.IOException("Could not access the Downloads folder.")
        }
        val destinations = fileNames.map { File(downloads, it) }
        destinations.firstOrNull { it.exists() }?.let {
            throw java.io.IOException("FILE_EXISTS: ${it.name}")
        }
        val created = mutableListOf<File>()
        try {
            destinations.forEach { destination ->
                if (!destination.createNewFile()) {
                    throw java.io.IOException("FILE_EXISTS: ${destination.name}")
                }
                created.add(destination)
            }
            sources.zip(destinations).forEach { (source, destination) ->
                source.inputStream().use { input ->
                    FileOutputStream(destination).use { output -> input.copyTo(output) }
                }
            }
            MediaScannerConnection.scanFile(
                this,
                destinations.map { it.absolutePath }.toTypedArray(),
                List(destinations.size) { mimeType }.toTypedArray(),
                null,
            )
            return destinations.map { it.absolutePath }
        } catch (error: Exception) {
            created.forEach { it.delete() }
            throw error
        }
    }

    private fun renameDocument(
        path: String,
        requestedName: String,
        extension: String,
        mimeType: String,
    ): String {
        val source = File(path)
        if (!source.isFile || !source.name.endsWith(".$extension", ignoreCase = true)) {
            throw java.io.IOException("The generated document could not be found.")
        }
        val baseName = requestedName.trim().replace(
            Regex("(?i)(\\.$extension)+$"),
            "",
        )
        if (baseName.isBlank() || baseName.contains(Regex("[<>:\"/\\\\|?*\\u0000-\\u001F]"))) {
            throw java.io.IOException("The file name contains invalid characters.")
        }
        val targetName = "$baseName.$extension"
        if (source.name == targetName) return source.absolutePath
        val destination = File(source.parentFile, targetName)
        if (destination.exists()) throw java.io.IOException("FILE_EXISTS: $targetName")

        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q &&
            source.parentFile?.canonicalFile ==
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).canonicalFile
        ) {
            val downloadsUri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
            val relativePath = Environment.DIRECTORY_DOWNLOADS + File.separator
            val duplicate = contentResolver.query(
                downloadsUri,
                arrayOf(MediaStore.MediaColumns._ID),
                "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                    "${MediaStore.MediaColumns.RELATIVE_PATH} = ?",
                arrayOf(targetName, relativePath),
                null,
            )?.use { it.moveToFirst() } ?: false
            if (duplicate) throw java.io.IOException("FILE_EXISTS: $targetName")
            val existing = contentResolver.query(
                downloadsUri,
                arrayOf(MediaStore.MediaColumns._ID),
                "${MediaStore.MediaColumns.DISPLAY_NAME} = ? AND " +
                    "${MediaStore.MediaColumns.RELATIVE_PATH} = ?",
                arrayOf(source.name, relativePath),
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    android.content.ContentUris.withAppendedId(
                        downloadsUri,
                        cursor.getLong(cursor.getColumnIndexOrThrow(MediaStore.MediaColumns._ID)),
                    )
                } else null
            }
            if (existing != null) {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, targetName)
                    put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                }
                if (contentResolver.update(existing, values, null, null) <= 0) {
                    throw java.io.IOException("Android could not rename the document.")
                }
                return destination.absolutePath
            }
        }

        if (!source.renameTo(destination)) {
            throw java.io.IOException("Android could not rename the document.")
        }
        MediaScannerConnection.scanFile(
            this,
            arrayOf(destination.absolutePath),
            arrayOf(mimeType),
            null,
        )
        return destination.absolutePath
    }

    private fun notifyMediaStoreDeleted(path: String): Boolean {
        val file = File(path)
        if (file.exists()) return false
        val normalizedPath = path.replace('\\', '/')
        val candidatePaths = if (normalizedPath == path) {
            arrayOf(path)
        } else {
            arrayOf(path, normalizedPath)
        }
        val volumes = if (android.os.Build.VERSION.SDK_INT >= 29) {
            MediaStore.getExternalVolumeNames(this).toList()
        } else {
            listOf("external")
        }
        for (volumeName in volumes) {
            val filesUri = MediaStore.Files.getContentUri(volumeName)
            for (candidate in candidatePaths) {
                try {
                    contentResolver.delete(
                        filesUri,
                        "${MediaStore.MediaColumns.DATA} = ?",
                        arrayOf(candidate),
                    )
                } catch (_: Exception) {
                    // Best-effort cleanup; MediaScannerConnection below also refreshes the row.
                }
            }
        }
        MediaScannerConnection.scanFile(
            this,
            arrayOf(path),
            null,
            null,
        )
        return true
    }

    private fun registerMediaStoreObserver() {
        if (mediaStoreObserver != null) return
        val observer = object : ContentObserver(observerHandler) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                observerHandler.removeCallbacks(notifyStorageChanged)
                observerHandler.postDelayed(notifyStorageChanged, 450)
            }
        }
        mediaStoreObserver = observer
        val volumes = if (android.os.Build.VERSION.SDK_INT >= 29) {
            MediaStore.getExternalVolumeNames(this)
        } else {
            setOf("external")
        }
        for (volume in volumes) {
            contentResolver.registerContentObserver(
                MediaStore.Files.getContentUri(volume),
                true,
                observer,
            )
        }
    }

    override fun onDestroy() {
        closePdfOcrRecognizers()
        cameraShutterSound.release()
        cameraShutterSoundLoaded = false
        mediaStoreObserver?.let(contentResolver::unregisterContentObserver)
        mediaStoreObserver = null
    incomingPdfEvents = null
    storageChangesEvents = null
        observerHandler.removeCallbacks(notifyStorageChanged)
        super.onDestroy()
    }

    private fun closePdfOcrRecognizers() {
        pdfOcrRecognizers.values.forEach { recognizer ->
            try {
                recognizer.close()
            } catch (_: Exception) {
                // Continue closing the remaining script recognizers.
            }
        }
        pdfOcrRecognizers = emptyMap()
    }

    private fun queryIndexedDocuments(): List<Map<String, Any>> {
        val supportedExtensions = listOf(
            // PDF
            "pdf",

            // Documents
            "doc", "docx", "rtf", "odt",

            // Plain Text
            "txt", "md", "log",

            // Spreadsheets
            "xls", "xlsx", "csv", "ods",

            // Presentations
            "ppt", "pptx", "pps", "ppsx", "odp"
        )
        val selection = supportedExtensions.joinToString(" OR ") {
            "LOWER(${MediaStore.MediaColumns.DISPLAY_NAME}) LIKE ?"
        }
        val selectionArgs = supportedExtensions.map { "%.$it" }.toTypedArray()
        val projection = arrayOf(
            MediaStore.MediaColumns.DATA,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.DATE_MODIFIED,
        )
        val volumeNames = if (android.os.Build.VERSION.SDK_INT >= 29) {
            MediaStore.getExternalVolumeNames(this).toList()
        } else {
            listOf("external")
        }
        val unique = LinkedHashMap<String, Map<String, Any>>()
        for (volumeName in volumeNames) {
            val filesUri = MediaStore.Files.getContentUri(volumeName)
            contentResolver.query(
                filesUri,
                projection,
                selection,
                selectionArgs,
                "${MediaStore.MediaColumns.DATE_MODIFIED} DESC",
            )?.use { cursor ->
                val pathColumn = cursor.getColumnIndex(MediaStore.MediaColumns.DATA)
                val nameColumn = cursor.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME)
                val sizeColumn = cursor.getColumnIndex(MediaStore.MediaColumns.SIZE)
                val modifiedColumn = cursor.getColumnIndex(MediaStore.MediaColumns.DATE_MODIFIED)
                while (cursor.moveToNext()) {
                    if (pathColumn < 0 || nameColumn < 0) continue
                    val path = cursor.getString(pathColumn) ?: continue
                    val normalizedPath = path.replace('\\', '/')
                    if (normalizedPath.contains("/Android/data/") ||
                        normalizedPath.contains("/Android/obb/")) continue
                    val name = cursor.getString(nameColumn) ?: File(path).name
                    val category = documentCategory(name) ?: continue
                    val size = if (sizeColumn >= 0 && !cursor.isNull(sizeColumn)) {
                        cursor.getLong(sizeColumn)
                    } else {
                        0L
                    }
                    val modifiedMillis = if (
                        modifiedColumn >= 0 && !cursor.isNull(modifiedColumn)
                    ) {
                        cursor.getLong(modifiedColumn) * 1000L
                    } else {
                        0L
                    }
                    unique[path] = mapOf(
                        "path" to path,
                        "name" to name,
                        "category" to category,
                        "sizeBytes" to size,
                        "modifiedMillis" to modifiedMillis,
                    )
                }
            }
        }
        return unique.values.toList()
    }

    private fun queryImageRows(bucketId: String? = null): List<Map<String, Any>> {
        val rows = mutableListOf<Map<String, Any>>()
        val projection = arrayOf(
            MediaStore.Images.Media._ID,
            MediaStore.Images.Media.DATA,
            MediaStore.Images.Media.DISPLAY_NAME,
            MediaStore.Images.Media.BUCKET_ID,
            MediaStore.Images.Media.BUCKET_DISPLAY_NAME,
            MediaStore.Images.Media.DATE_ADDED,
        )
        val selection = if (bucketId.isNullOrBlank() || bucketId == "all") {
            null
        } else {
            "${MediaStore.Images.Media.BUCKET_ID} = ?"
        }
        val selectionArgs = if (selection == null) null else arrayOf(bucketId)
        val sortOrder = "${MediaStore.Images.Media.DATE_ADDED} DESC"

        val volumes = if (android.os.Build.VERSION.SDK_INT >= 29) {
            MediaStore.getExternalVolumeNames(this)
        } else {
            setOf("external")
        }
        for (volume in volumes) {
            val collection = if (android.os.Build.VERSION.SDK_INT >= 29) {
                MediaStore.Images.Media.getContentUri(volume)
            } else {
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI
            }
            contentResolver.query(
                collection,
                projection,
                selection,
                selectionArgs,
                sortOrder,
            )?.use { cursor ->
                val idIndex = cursor.getColumnIndexOrThrow(MediaStore.Images.Media._ID)
                val pathIndex = cursor.getColumnIndex(MediaStore.Images.Media.DATA)
                val nameIndex = cursor.getColumnIndex(MediaStore.Images.Media.DISPLAY_NAME)
                val bucketIdIndex = cursor.getColumnIndex(MediaStore.Images.Media.BUCKET_ID)
                val bucketNameIndex = cursor.getColumnIndex(MediaStore.Images.Media.BUCKET_DISPLAY_NAME)
                val dateIndex = cursor.getColumnIndex(MediaStore.Images.Media.DATE_ADDED)
                while (cursor.moveToNext()) {
                    val id = cursor.getLong(idIndex)
                    val uri = android.content.ContentUris.withAppendedId(collection, id)
                    val path = if (pathIndex >= 0 && !cursor.isNull(pathIndex)) {
                        cursor.getString(pathIndex)
                    } else {
                        uri.toString()
                    }
                    rows.add(
                        mapOf(
                            "id" to id.toString(),
                            "path" to path,
                            "name" to if (nameIndex >= 0 && !cursor.isNull(nameIndex)) {
                                cursor.getString(nameIndex)
                            } else {
                                "Image $id"
                            },
                            "bucketId" to if (bucketIdIndex >= 0 && !cursor.isNull(bucketIdIndex)) {
                                cursor.getString(bucketIdIndex)
                            } else {
                                "other"
                            },
                            "bucketName" to if (bucketNameIndex >= 0 && !cursor.isNull(bucketNameIndex)) {
                                cursor.getString(bucketNameIndex)
                            } else {
                                "Other"
                            },
                            "dateAdded" to if (dateIndex >= 0 && !cursor.isNull(dateIndex)) {
                                cursor.getLong(dateIndex)
                            } else {
                                0L
                            },
                        ),
                    )
                }
            }
        }
        return rows.sortedByDescending { it["dateAdded"] as Long }
    }

    private fun queryImages(bucketId: String?): List<Map<String, Any>> =
        queryImageRows(bucketId)

    private fun queryImageAlbums(): List<Map<String, Any>> {
        val rows = queryImageRows()
        val albums = rows.groupBy { it["bucketId"] as String }
            .map { (id, images) ->
                mapOf(
                    "id" to id,
                    "name" to (images.first()["bucketName"] as String),
                    "count" to images.size,
                    "coverPath" to (images.first()["path"] as String),
                )
            }
            .sortedBy { it["name"] as String }
            .toMutableList()
        albums.add(
            0,
            mapOf(
                "id" to "all",
                "name" to "All Images",
                "count" to rows.size,
                "coverPath" to (rows.firstOrNull()?.get("path") as? String ?: ""),
            ),
        )
        return albums
    }

    private fun documentCategory(fileName: String): String? {
        return when (fileName.substringAfterLast('.', "").lowercase()) {
            "pdf" -> "pdf"
            "doc", "docx", "rtf", "odt" -> "word"
            "xls", "xlsx", "xlsm", "xlsb" -> "excel"
            "ppt", "pptx", "pptm", "pps", "ppsx" -> "ppt"
            "txt", "md", "log" -> "txt"
            else -> null
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val pdf = copyPdfFromIntent(intent) ?: return
        val sink = incomingPdfEvents
        if (sink != null) sink.success(pdf) else pendingIncomingPdf = pdf
    }

    private fun copyPdfFromIntent(source: Intent): Map<String, String>? {
        if (source.action != Intent.ACTION_VIEW && source.action != Intent.ACTION_SEND) return null
        val sharedUri: Uri? = if (android.os.Build.VERSION.SDK_INT >= 33) {
            source.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            source.getParcelableExtra(Intent.EXTRA_STREAM)
        }
        val uri = source.data ?: sharedUri ?: return null

        var displayName: String? = null
        var cursor: Cursor? = null
        try {
            cursor = contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME),
                null,
                null,
                null,
            )
            if (cursor?.moveToFirst() == true) {
                displayName = cursor.getString(
                    cursor.getColumnIndexOrThrow(OpenableColumns.DISPLAY_NAME),
                )
            }
        } catch (_: Exception) {
            // Some providers do not expose display-name metadata; use the URI fallback.
        } finally {
            cursor?.close()
        }
        val name = (displayName ?: uri.lastPathSegment ?: "document.pdf").substringAfterLast('/')
        if (!name.endsWith(".pdf", ignoreCase = true) && source.type != "application/pdf") return null

        return try {
            val safeName = name.replace(Regex("[^A-Za-z0-9._-]"), "_").ifBlank { "document.pdf" }
            val destination = File(cacheDir, "incoming_${System.currentTimeMillis()}_$safeName")
            contentResolver.openInputStream(uri)?.use { input ->
                destination.outputStream().use { output -> input.copyTo(output) }
            } ?: return null
            mapOf("path" to destination.absolutePath, "name" to name)
        } catch (_: Exception) {
            null
        }
    }

    private fun startPdfPrintJob(fileName: String, file: File) {
        val printManager = getSystemService(Context.PRINT_SERVICE) as PrintManager
        val printAdapter = object : PrintDocumentAdapter() {
            override fun onLayout(
                oldAttributes: PrintAttributes?,
                newAttributes: PrintAttributes,
                cancellationSignal: CancellationSignal,
                callback: LayoutResultCallback,
                extras: Bundle?,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onLayoutCancelled()
                    return
                }

                val documentInfo = PrintDocumentInfo.Builder(fileName)
                    .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                    .setPageCount(PrintDocumentInfo.PAGE_COUNT_UNKNOWN)
                    .build()
                callback.onLayoutFinished(documentInfo, true)
            }

            override fun onWrite(
                pages: Array<out PageRange>,
                destination: ParcelFileDescriptor,
                cancellationSignal: CancellationSignal,
                callback: WriteResultCallback,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onWriteCancelled()
                    return
                }

                try {
                    FileInputStream(file).use { input ->
                        ParcelFileDescriptor.AutoCloseOutputStream(destination).use { output ->
                            input.copyTo(output)
                        }
                    }
                    callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                } catch (error: Exception) {
                    callback.onWriteFailed(error.message)
                }
            }
        }
        val attributes = PrintAttributes.Builder()
            .setMediaSize(PrintAttributes.MediaSize.ISO_A4)
            .setColorMode(PrintAttributes.COLOR_MODE_COLOR)
            .build()

        printManager.print(fileName, printAdapter, attributes)
    }
}
