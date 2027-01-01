package org.zxor.oronbox

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Process
import android.system.Os
import android.os.Looper
import android.provider.OpenableColumns
import androidx.core.content.IntentCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.oroncanopy.oronbox.PlatformChannelNames
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

internal class FileImports(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, PlatformChannelNames.FILE_OPEN)
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val pending = mutableListOf<List<String?>>()

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "takeFiles") {
                result.success(pending.toList())
                pending.clear()
            } else result.notImplemented()
        }
    }

    fun receive(intent: Intent?) {
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uris = linkedSetOf<Uri>()
        when (intent.action) {
            Intent.ACTION_VIEW -> intent.data?.takeIf { it.scheme == "content" || it.scheme == "file" }?.let(uris::add)
            Intent.ACTION_SEND, Intent.ACTION_SEND_MULTIPLE -> {
                if (intent.action == Intent.ACTION_SEND) {
                    IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)?.let(uris::add)
                } else {
                    IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)?.filterIsInstanceTo(uris)
                }
                intent.clipData?.let { clip ->
                    for (i in 0 until clip.itemCount) clip.getItemAt(i).uri?.let(uris::add)
                }
            }
            else -> return
        }
        if (uris.isEmpty()) return
        worker.execute {
            val batch = uris.map { uri -> if (worker.isShutdown) null else copy(uri) }
            main.post {
                if (worker.isShutdown) discard(batch) else {
                    pending.add(batch)
                    channel.invokeMethod("filesReady", null)
                }
            }
        }
    }

    private fun copy(uri: Uri): String? {
        val dir = File(context.cacheDir, "file_open/${UUID.randomUUID()}")
        return try {
            if (uri.authority == "${context.packageName}.apk" || uri.authority == "${context.packageName}.logs") return null
            val resolver = context.contentResolver
            val displayName = when (uri.scheme) {
                "content" -> resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst()) it.getString(0) else null
                }
                "file" -> {
                    val file = File(uri.path ?: return null)
                    if (!file.isFile || Os.stat(file.path).st_uid == Process.myUid()) return null
                    file.name
                }
                else -> return null
            }
            val name = (displayName ?: uri.lastPathSegment)?.substringAfterLast('/')?.substringAfterLast('\\')
                ?.takeIf { it.isNotBlank() && it != "." && it != ".." } ?: "opened-file"
            if (!dir.mkdirs()) throw IOException("Cannot create import directory")
            val file = File(dir, name)
            val input = resolver.openInputStream(uri) ?: throw IOException("Cannot read file")
            input.use { source -> file.outputStream().use { source.copyTo(it) } }
            file.absolutePath
        } catch (_: Exception) {
            dir.deleteRecursively()
            null
        }
    }

    private fun discard(paths: List<String?>) {
        paths.filterNotNull().forEach { File(it).parentFile?.deleteRecursively() }
    }

    fun close() {
        channel.setMethodCallHandler(null)
        worker.shutdownNow()
        pending.forEach(::discard)
        pending.clear()
    }
}
