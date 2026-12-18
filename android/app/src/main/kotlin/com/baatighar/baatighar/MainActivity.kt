package com.baatighar.baatighar

import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Folder import. The system folder picker grants a content:// tree URI; this channel
 * lists the PDF and EPUB files under it (sub-folders included) and copies one into the
 * app's own storage. No storage permission is needed: access comes from the user's pick.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "molat/folder").setMethodCallHandler { call, result ->
            when (call.method) {
                "list" -> work(result) { listBooks(Uri.parse(call.argument<String>("uri")!!)) }
                "copy" -> work(result) {
                    val source = Uri.parse(call.argument<String>("uri")!!)
                    val target = File(call.argument<String>("dest")!!)
                    contentResolver.openInputStream(source).use { input ->
                        requireNotNull(input) { "Cannot open ${source.lastPathSegment}" }
                        target.outputStream().use { output -> input.copyTo(output) }
                    }
                    target.length()
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Runs [block] off the main thread and answers on it. */
    private fun work(result: MethodChannel.Result, block: () -> Any?) {
        thread {
            try {
                val value = block()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("folder", e.message ?: e.toString(), null) }
            }
        }
    }

    private fun listBooks(tree: Uri): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        walk(tree, DocumentsContract.getTreeDocumentId(tree), "", 0, out)
        return out
    }

    private fun walk(tree: Uri, parentId: String, path: String, depth: Int, out: MutableList<Map<String, Any?>>) {
        if (depth > 6 || out.size >= 2000) return
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parentId)
        val columns = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
        )
        contentResolver.query(children, columns, null, null, null)?.use { c ->
            while (c.moveToNext()) {
                val id = c.getString(0) ?: continue
                val name = c.getString(1) ?: continue
                val mime = c.getString(2) ?: ""
                if (mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                    walk(tree, id, if (path.isEmpty()) name else "$path/$name", depth + 1, out)
                    continue
                }
                val lower = name.lowercase()
                if (!lower.endsWith(".pdf") && !lower.endsWith(".epub")) continue
                out.add(
                    mapOf(
                        "uri" to DocumentsContract.buildDocumentUriUsingTree(tree, id).toString(),
                        "name" to name,
                        "size" to (if (c.isNull(3)) null else c.getLong(3)),
                        "folder" to path,
                    ),
                )
            }
        }
    }
}
