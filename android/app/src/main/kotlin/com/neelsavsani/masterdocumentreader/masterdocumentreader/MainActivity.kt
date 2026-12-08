package com.neelsavsani.masterdocumentreader.masterdocumentreader

import android.content.Context
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.database.Cursor
import android.os.Bundle
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
    private val sharingChannel = "master_document_reader/sharing"
    private val incomingPdfEventsChannel = "master_document_reader/incoming_pdf_events"
    private var incomingPdfEvents: EventChannel.EventSink? = null
    private var pendingIncomingPdf: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sharingChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInitialPdf") {
                    result.success(copyPdfFromIntent(intent).also { setIntent(Intent()) })
                    return@setMethodCallHandler
                }
                if (call.method != "sharePdf" && call.method != "printPdf") {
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
                    val shareIntent = Intent(Intent.ACTION_SEND).apply {
                        type = "application/pdf"
                        putExtra(Intent.EXTRA_STREAM, fileUri)
                        putExtra(Intent.EXTRA_TITLE, fileName)
                        clipData = ClipData.newUri(contentResolver, fileName, fileUri)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    startActivity(Intent.createChooser(shareIntent, "Share PDF"))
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
