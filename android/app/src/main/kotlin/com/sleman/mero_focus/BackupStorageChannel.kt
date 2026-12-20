package com.sleman.mero_focus

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Storage Access Framework bridge used by the JSON backup feature.
 *
 * Dart owns the backup format and database restore; this class only performs
 * the document operations Android cannot expose to Flutter directly: picking a
 * folder with a persistable permission, writing a temp file and swapping it
 * into place, listing backup files for rotation, and reading a picked backup.
 */
class BackupStorageChannel(
    private val activity: Activity,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val ioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private enum class PickKind { FOLDER, FILE }
    private class PendingPick(val result: MethodChannel.Result, val kind: PickKind)

    private var pendingPick: PendingPick? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickFolder" -> launchFolderPicker(result)
            "pickBackupFile" -> launchFilePicker(result)
            "hasFolderAccess" -> {
                val uri = call.argument<String>("uri")
                if (uri.isNullOrEmpty()) {
                    result.error("invalid_argument", "Missing uri", null)
                    return
                }
                try {
                    result.success(hasPersistedAccess(Uri.parse(uri)))
                } catch (e: SecurityException) {
                    result.error("permission_lost", e.message, null)
                } catch (e: Exception) {
                    result.error("io_error", e.message, null)
                }
            }
            "listFiles" -> {
                val folderUri = call.argument<String>("folderUri")
                if (folderUri.isNullOrEmpty()) {
                    result.error("invalid_argument", "Missing folderUri", null)
                    return
                }
                runIo(result) { listFiles(Uri.parse(folderUri)) }
            }
            "writeFile" -> {
                val folderUri = call.argument<String>("folderUri")
                val fileName = call.argument<String>("fileName")
                val bytes = call.argument<ByteArray>("bytes")
                if (folderUri.isNullOrEmpty() || fileName.isNullOrEmpty() || bytes == null) {
                    result.error("invalid_argument", "Missing write arguments", null)
                    return
                }
                runIo(result) { writeFile(Uri.parse(folderUri), fileName, bytes) }
            }
            "deleteFile" -> {
                val documentUri = call.argument<String>("documentUri")
                if (documentUri.isNullOrEmpty()) {
                    result.error("invalid_argument", "Missing documentUri", null)
                    return
                }
                runIo(result) { deleteDocument(Uri.parse(documentUri)) }
            }
            else -> result.notImplemented()
        }
    }

    /** Forwards Activity results for the two pickers owned by this channel. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_PICK_FOLDER && requestCode != REQUEST_PICK_FILE) {
            return false
        }
        val pending = pendingPick
        pendingPick = null
        if (pending == null) return true
        if (resultCode != Activity.RESULT_OK) {
            pending.result.success(null)
            return true
        }
        val uri = data?.data
        if (uri == null) {
            pending.result.error("invalid_argument", "No document selected", null)
            return true
        }
        if (requestCode == REQUEST_PICK_FOLDER) {
            handlePickedFolder(uri, pending.result)
        } else {
            handlePickedFile(uri, pending.result)
        }
        return true
    }

    fun dispose() {
        pendingPick?.let {
            it.result.error("cancelled", "Activity closed", null)
        }
        pendingPick = null
        channel.setMethodCallHandler(null)
        ioExecutor.shutdown()
    }

    private fun launchFolderPicker(result: MethodChannel.Result) {
        if (!reservePicker(PendingPick(result, PickKind.FOLDER))) return
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
            )
        }
        launchPicker(intent, REQUEST_PICK_FOLDER, result)
    }

    private fun launchFilePicker(result: MethodChannel.Result) {
        if (!reservePicker(PendingPick(result, PickKind.FILE))) return
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        launchPicker(intent, REQUEST_PICK_FILE, result)
    }

    private fun reservePicker(pending: PendingPick): Boolean {
        if (pendingPick != null) {
            pending.result.error("busy", "Another picker is already open", null)
            return false
        }
        pendingPick = pending
        return true
    }

    @Suppress("DEPRECATION")
    private fun launchPicker(intent: Intent, requestCode: Int, result: MethodChannel.Result) {
        try {
            activity.startActivityForResult(intent, requestCode)
        } catch (e: ActivityNotFoundException) {
            pendingPick = null
            result.error("unavailable", "No document picker available", null)
        } catch (e: SecurityException) {
            pendingPick = null
            result.error("permission_lost", e.message, null)
        }
    }

    private fun handlePickedFolder(treeUri: Uri, result: MethodChannel.Result) {
        val resolver = activity.contentResolver
        try {
            resolver.takePersistableUriPermission(
                treeUri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
            )
        } catch (e: SecurityException) {
            result.error("permission_lost", e.message, null)
            return
        }
        if (!hasPersistedAccess(treeUri)) {
            result.error("permission_lost", "Folder permission could not be kept", null)
            return
        }
        val name = try {
            queryDocumentName(treeDocumentUri(treeUri))
        } catch (_: Exception) {
            null
        } ?: fallbackFolderName(treeUri)
        result.success(mapOf("uri" to treeUri.toString(), "name" to name))
    }

    private fun fallbackFolderName(treeUri: Uri): String {
        val docId = try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (_: Exception) {
            ""
        }
        val tail = docId.substringAfterLast(':').substringAfterLast('/')
        if (tail.isNotBlank()) return tail
        return treeUri.lastPathSegment?.substringAfterLast('/')?.ifBlank { null }
            ?: "Backup folder"
    }

    private fun hasPersistedAccess(uri: Uri): Boolean {
        return activity.contentResolver.persistedUriPermissions.any {
            it.uri == uri && it.isReadPermission && it.isWritePermission
        }
    }

    private fun handlePickedFile(uri: Uri, result: MethodChannel.Result) {
        runIo(result) {
            val name = queryDocumentName(uri) ?: uri.lastPathSegment ?: "backup.json"
            val input = activity.contentResolver.openInputStream(uri)
                ?: throw IOException("Could not open the selected file")
            val bytes = input.use { readLimited(it) }
            mapOf("name" to name, "bytes" to bytes)
        }
    }

    private fun readLimited(input: InputStream): ByteArray {
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(16 * 1024)
        var total = 0
        while (true) {
            val read = input.read(buffer)
            if (read < 0) break
            total += read
            if (total > MAX_BACKUP_BYTES) {
                throw StorageException("file_too_large", "Backup file is too large")
            }
            output.write(buffer, 0, read)
        }
        return output.toByteArray()
    }

    private fun treeDocumentUri(treeUri: Uri): Uri {
        return DocumentsContract.buildDocumentUriUsingTree(
            treeUri,
            DocumentsContract.getTreeDocumentId(treeUri)
        )
    }

    private fun queryDocumentName(uri: Uri): String? {
        val projection = arrayOf(Document.COLUMN_DISPLAY_NAME)
        activity.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
            if (cursor.moveToFirst()) {
                val index = cursor.getColumnIndex(Document.COLUMN_DISPLAY_NAME)
                if (index >= 0 && !cursor.isNull(index)) return cursor.getString(index)
            }
        }
        return null
    }

    private fun findChild(treeUri: Uri, displayName: String): Uri? {
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
            treeUri,
            DocumentsContract.getTreeDocumentId(treeUri)
        )
        val projection = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME
        )
        activity.contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            val idIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_DOCUMENT_ID)
            val nameIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_DISPLAY_NAME)
            while (cursor.moveToNext()) {
                if (cursor.getString(nameIndex) == displayName) {
                    val docId = cursor.getString(idIndex)
                    return DocumentsContract.buildDocumentUriUsingTree(treeUri, docId)
                }
            }
        }
        return null
    }

    private fun listFiles(treeUri: Uri): List<Map<String, Any?>> {
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
            treeUri,
            DocumentsContract.getTreeDocumentId(treeUri)
        )
        val projection = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_SIZE,
            Document.COLUMN_LAST_MODIFIED,
            Document.COLUMN_MIME_TYPE
        )
        val files = mutableListOf<Map<String, Any?>>()
        activity.contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            val idIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_DOCUMENT_ID)
            val nameIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_DISPLAY_NAME)
            val sizeIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_SIZE)
            val modifiedIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_LAST_MODIFIED)
            val mimeIndex = cursor.getColumnIndexOrThrow(Document.COLUMN_MIME_TYPE)
            while (cursor.moveToNext()) {
                if (cursor.getString(mimeIndex) == Document.MIME_TYPE_DIR) continue
                val name = cursor.getString(nameIndex) ?: continue
                // Rotation only cares about backup files; skip unrelated files
                // in a folder the user picked for another purpose.
                if (!name.startsWith(BACKUP_FILE_PREFIX) || !name.endsWith(BACKUP_FILE_SUFFIX)) {
                    continue
                }
                val docId = cursor.getString(idIndex)
                files.add(
                    mapOf(
                        "name" to name,
                        "documentUri" to DocumentsContract
                            .buildDocumentUriUsingTree(treeUri, docId)
                            .toString(),
                        "size" to if (cursor.isNull(sizeIndex)) 0L else cursor.getLong(sizeIndex),
                        "lastModified" to if (cursor.isNull(modifiedIndex)) {
                            0L
                        } else {
                            cursor.getLong(modifiedIndex)
                        }
                    )
                )
            }
        }
        return files
    }

    private fun writeFile(treeUri: Uri, fileName: String, bytes: ByteArray) {
        val resolver = activity.contentResolver
        val parentUri = treeDocumentUri(treeUri)
        val tempName = ".$fileName.${System.currentTimeMillis()}.tmp"
        val tempUri = DocumentsContract.createDocument(
            resolver,
            parentUri,
            BACKUP_MIME_TYPE,
            tempName
        ) ?: throw IOException("Could not create backup file")
        try {
            val output = resolver.openOutputStream(tempUri, "w")
                ?: throw IOException("Could not open backup file for writing")
            output.use {
                it.write(bytes)
                it.flush()
            }
            // Swap only after the temp file is fully written: replace the
            // previous file of the same name, then rename into place.
            findChild(treeUri, fileName)?.let { existing ->
                if (!DocumentsContract.deleteDocument(resolver, existing)) {
                    throw IOException("Could not replace the existing backup file")
                }
            }
            val renamed = DocumentsContract.renameDocument(resolver, tempUri, fileName)
            if (renamed == null) {
                // Some providers do not support rename; write the final copy
                // directly and drop the temp file.
                val finalUri = DocumentsContract.createDocument(
                    resolver,
                    parentUri,
                    BACKUP_MIME_TYPE,
                    fileName
                ) ?: throw IOException("Could not create backup file")
                val fallbackOutput = resolver.openOutputStream(finalUri, "w")
                    ?: throw IOException("Could not open backup file for writing")
                fallbackOutput.use {
                    it.write(bytes)
                    it.flush()
                }
                try {
                    DocumentsContract.deleteDocument(resolver, tempUri)
                } catch (_: Exception) {
                    // Best-effort cleanup of the temp file.
                }
            }
        } catch (e: Exception) {
            try {
                DocumentsContract.deleteDocument(resolver, tempUri)
            } catch (_: Exception) {
                // Best-effort cleanup of the temp file.
            }
            throw e
        }
    }

    private fun deleteDocument(documentUri: Uri) {
        val deleted = DocumentsContract.deleteDocument(
            activity.contentResolver,
            documentUri
        )
        if (!deleted) {
            throw IOException("Could not delete the backup file")
        }
    }

    private fun runIo(result: MethodChannel.Result, block: () -> Any?) {
        ioExecutor.execute {
            try {
                val value = block()
                // Methods that return Kotlin Unit (writeFile, deleteFile) must
                // report null: the engine cannot encode kotlin.Unit and throws
                // inside the reply callback, crashing the app after the work
                // has already succeeded.
                val payload = if (value is Unit) null else value
                mainHandler.post { result.success(payload) }
            } catch (e: StorageException) {
                mainHandler.post { result.error(e.code, e.message, null) }
            } catch (e: SecurityException) {
                mainHandler.post { result.error("permission_lost", e.message, null) }
            } catch (e: Exception) {
                mainHandler.post { result.error("io_error", e.message, null) }
            }
        }
    }

    private class StorageException(code: String, message: String) : Exception(message) {
        val code: String = code
    }

    companion object {
        private const val CHANNEL = "mero_focus/backup_storage"
        private const val REQUEST_PICK_FOLDER = 7411
        private const val REQUEST_PICK_FILE = 7412
        private const val BACKUP_MIME_TYPE = "application/octet-stream"
        private const val BACKUP_FILE_PREFIX = "mero_focus_"
        private const val BACKUP_FILE_SUFFIX = ".json.gz"
        private const val MAX_BACKUP_BYTES = 32 * 1024 * 1024
    }
}
