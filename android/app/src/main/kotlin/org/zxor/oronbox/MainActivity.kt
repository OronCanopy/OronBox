package org.zxor.oronbox

import org.oroncanopy.oronbox.AppStorage
import org.oroncanopy.oronbox.PlatformChannelNames
import org.oroncanopy.oronbox.QueueActivityNotification
import org.oroncanopy.oronbox.NotificationChannels
import org.oroncanopy.oronbox.StatusWidgetDataStore
import org.oroncanopy.oronbox.XmsWearableBridge

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import android.app.Dialog
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.media.MediaScannerConnection
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.os.Build
import android.os.Handler
import android.os.SystemClock
import android.os.Looper
import android.os.Process
import android.os.VibrationEffect
import android.os.Vibrator
import android.util.Log
import android.view.Window
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.io.PrintWriter
import java.io.StringWriter
import java.util.UUID
import java.util.concurrent.CountDownLatch
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong
import java.util.concurrent.atomic.AtomicReference
import kotlin.system.exitProcess

class MainActivity : FlutterActivity() {
    private class BondRemovalException(message: String) : IOException(message)

    private var scanEventSink: EventChannel.EventSink? = null
    private val scanResults = linkedMapOf<String, Map<String, Any?>>()
    private var scanReceiver: BroadcastReceiver? = null
    private var scanStopRunnable: Runnable? = null
    private var scanGeneration: Long = 0
    private val mainHandler = Handler(Looper.getMainLooper())
    private val sppTransports = listOf(SppTransport(), SppTransport())
    private val backgroundTaskIds = mutableSetOf<Int>()
    private val pluginBackgroundTaskIds = mutableSetOf<Int>()
    private var nextBackgroundTaskId = 0
    private var connectionLabel: String? = null
    private var connectionBattery: Int? = null
    private var lastTaskLabel: String? = null
    private var xmsWearableChannel: MethodChannel? = null
    private var notificationChannels: NotificationChannels? = null
    private var fileOpenChannel: MethodChannel? = null
    private var pendingOpenFilePath: String? = null
    private var pendingWearableLogResult: MethodChannel.Result? = null
    private var pendingWearableLogPermissionResult: MethodChannel.Result? = null
    private var pendingScreenshotSave: PendingScreenshotSave? = null
    private var pendingBluetoothPermissionResult: MethodChannel.Result? = null
    private var pendingBluetoothPermissionContinuation: (() -> Unit)? = null
    @Volatile
    private var phoneFinderPlayer: MediaPlayer? = null
    @Volatile
    private var phoneFinderVibrator: Vibrator? = null
    private val wearableLogExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private var sessionMarker: File? = null

    private data class PendingScreenshotSave(
        val bytes: ByteArray,
        val fileName: String,
        val result: MethodChannel.Result,
    )

    companion object {
        private const val LOG_TAG = "OronBoxBluetooth"
        private const val NOTIFICATION_PERMISSION_REQUEST = 0x5A12
        private const val SCREENSHOT_STORAGE_PERMISSION_REQUEST = 0x5A13
        private const val WEARABLE_LOG_STORAGE_PERMISSION_REQUEST = 0x5A14
        private const val BLUETOOTH_PERMISSION_REQUEST = 0x5A10
        private const val WEARABLE_LOG_DIRECTORY_REQUEST = 0x5A11
        private const val WEARABLE_LOG_DIRECTORY_PREF = "wearable_log_directory"
        private const val MAX_WEARABLE_LOG_BYTES = 64 * 1024 * 1024
        @Volatile
        private var nativeCrashHandlerInstalled = false
        private var previousUncaughtExceptionHandler: Thread.UncaughtExceptionHandler? = null
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        installNativeCrashLogging()
        super.onCreate(savedInstanceState)
    }

    private fun installNativeCrashLogging() {
        val logDirectory = File(filesDir, "logs")
        recoverUnexpectedSessions(logDirectory)
        val marker = File(
            logDirectory,
            "oronbox-session-${Process.myPid()}-${UUID.randomUUID()}.running",
        )
        writeNativeLog(
            marker,
            "OronBox process ${Process.myPid()} started at ${System.currentTimeMillis()}\n",
        )
        sessionMarker = marker

        synchronized(MainActivity::class.java) {
            if (nativeCrashHandlerInstalled) return
            previousUncaughtExceptionHandler =
                Thread.getDefaultUncaughtExceptionHandler()
            Thread.setDefaultUncaughtExceptionHandler { thread, error ->
                val stack = StringWriter().also { writer ->
                    error.printStackTrace(PrintWriter(writer))
                }
                val report = File(
                    logDirectory,
                    "oronbox-native-crash-${System.currentTimeMillis()}-${Process.myPid()}.log",
                )
                writeNativeLog(
                    report,
                    buildString {
                        appendLine("OronBox native uncaught exception")
                        appendLine("time: ${System.currentTimeMillis()}")
                        appendLine("process: ${Process.myPid()}")
                        appendLine("thread: ${thread.name}")
                        appendLine()
                        append(stack.toString())
                    },
                )
                val previous = previousUncaughtExceptionHandler
                if (previous != null) {
                    previous.uncaughtException(thread, error)
                } else {
                    Process.killProcess(Process.myPid())
                    Runtime.getRuntime().exit(10)
                }
            }
            nativeCrashHandlerInstalled = true
        }
    }

    private fun recoverUnexpectedSessions(logDirectory: File) {
        try {
            if (!logDirectory.exists()) logDirectory.mkdirs()
            val currentProcessMarker = "oronbox-session-${Process.myPid()}"
            logDirectory.listFiles()
                ?.filter {
                    it.isFile && it.name.startsWith("oronbox-session-") &&
                        it.name.endsWith(".running") &&
                        it.name != "$currentProcessMarker.running" &&
                        !it.name.startsWith("$currentProcessMarker-")
                }
                ?.forEach { marker ->
                    val report = File(
                        logDirectory,
                        "oronbox-unexpected-exit-${marker.nameWithoutExtension}-" +
                            "${System.currentTimeMillis()}.log",
                    )
                    writeNativeLog(
                        report,
                        buildString {
                            appendLine("OronBox previous process ended unexpectedly")
                            appendLine("detected: ${System.currentTimeMillis()}")
                            appendLine("session marker: ${marker.name}")
                            appendLine(
                                "possible causes: native crash, ANR, force-stop, or system kill",
                            )
                        },
                    )
                    marker.delete()
                }
        } catch (_: Exception) {
            // Crash reporting must never prevent the application from starting.
        }
    }

    private fun writeNativeLog(file: File, content: String) {
        try {
            file.parentFile?.mkdirs()
            FileOutputStream(file, false).use { output ->
                output.write(content.toByteArray(Charsets.UTF_8))
                output.fd.sync()
            }
        } catch (_: Exception) {
            // The process may be in a failing state; do not throw from logging.
        }
    }

    private fun emitSppDiagnostic(
        level: String,
        message: String,
        fields: Map<String, Any?> = emptyMap(),
        error: Throwable? = null,
    ) {
        when (level) {
            "FINE" -> Log.d(LOG_TAG, message)
            "WARNING" -> if (error == null) {
                Log.w(LOG_TAG, message)
            } else {
                Log.w(LOG_TAG, message, error)
            }
            "SEVERE" -> if (error == null) {
                Log.e(LOG_TAG, message)
            } else {
                Log.e(LOG_TAG, message, error)
            }
            else -> Log.i(LOG_TAG, message)
        }
        mainHandler.post {
            val event = mutableMapOf<String, Any?>(
                "event" to "diagnostic",
                "level" to level,
                "message" to message,
            )
            if (fields.isNotEmpty()) event["fields"] = fields
            if (error != null) event["error"] = error.toString()
            sppTransports.first().eventSink?.success(event)
        }
    }

    private fun startBackgroundService(label: String, mode: String, battery: Int? = null): Boolean {
        val intent = Intent(this, BackgroundTaskService::class.java).apply {
            putExtra(BackgroundTaskService.EXTRA_LABEL, label)
            putExtra(BackgroundTaskService.EXTRA_MODE, mode)
            battery?.let { putExtra(BackgroundTaskService.EXTRA_BATTERY, it) }
        }
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            true
        } catch (error: IllegalStateException) {
            // Android 12+ rejects background foreground-service starts. The
            // caller can keep its work in-process and retry when visible.
            Log.w(LOG_TAG, "background service start rejected: $mode", error)
            false
        } catch (error: SecurityException) {
            Log.w(LOG_TAG, "background service permission denied: $mode", error)
            false
        }
    }

    private fun backgroundServiceMode(): String =
        if (connectionLabel != null && backgroundTaskIds.all { it in pluginBackgroundTaskIds }) {
            BackgroundTaskService.MODE_CONNECTION
        } else {
            BackgroundTaskService.MODE_TASK
        }

    private fun stopBackgroundServiceIfIdle() {
        if (backgroundTaskIds.isEmpty() && connectionLabel == null) {
            stopService(Intent(this, BackgroundTaskService::class.java))
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                NOTIFICATION_PERMISSION_REQUEST,
            )
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AppStorage.register(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        notificationChannels = NotificationChannels(
            this, flutterEngine.dartExecutor.binaryMessenger,
        )
        fileOpenChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.FILE_OPEN,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialFile" -> {
                        val path = pendingOpenFilePath
                        pendingOpenFilePath = null
                        result.success(path)
                    }
                    else -> result.notImplemented()
                }
            }
            resolveOpenIntent(intent)?.let { path ->
                pendingOpenFilePath = path
                channel.invokeMethod("openFile", path)
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.WEARABLE_LOG,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "scanLatest" -> scanLatestWearableLog(result)
                else -> result.notImplemented()
            }
        }
        val finderChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.FIND_PHONE,
        )
        finderChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    try {
                        startPhoneFinder(call.argument<Boolean>("oneShot") == true) {
                            finderChannel.invokeMethod("completed", null)
                        }
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("PHONE_FINDER_START_FAILED", error.message, null)
                    }
                }
                "stop" -> {
                    stopPhoneFinder()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.XIAOMI_SCREENSHOT,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> saveXiaomiScreenshot(call, result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.DEVICE_RECORDINGS,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName")
                    if (bytes == null || bytes.isEmpty() || fileName.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENT", "bytes and fileName are required", null)
                    } else {
                        saveDeviceRecording(bytes, fileName, result)
                    }
                }
                "list" -> listDeviceRecordings(result)
                "open" -> openDeviceRecordingsDirectory(result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.PUBLIC_BACKUPS,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName")
                    if (bytes == null || bytes.isEmpty() || fileName.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENT", "bytes and fileName are required", null)
                    } else {
                        savePublicBackup(bytes, fileName, result)
                    }
                }
                "list" -> listPublicBackups(result)
                "read" -> {
                    val fileName = call.argument<String>("fileName")
                    if (fileName.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENT", "fileName is required", null)
                    } else {
                        readPublicBackup(fileName, result)
                    }
                }
                "delete" -> {
                    val fileName = call.argument<String>("fileName")
                    if (fileName.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENT", "fileName is required", null)
                    } else {
                        deletePublicBackup(fileName, result)
                    }
                }
                "open" -> openPublicBackupsDirectory(result)
                "getPath" -> getPublicBackupsPath(result)
                else -> result.notImplemented()
            }
        }
        xmsWearableChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.XMS_WEARABLE,
        ).also(XmsWearableBridge::attach)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.BACKGROUND_TASKS,
        ).also { channel ->
            BackgroundTaskService.onTaskTimeout = {
                val expired = backgroundTaskIds.toList()
                backgroundTaskIds.clear()
                pluginBackgroundTaskIds.clear()
                lastTaskLabel = null
                channel.invokeMethod("expired", mapOf("ids" to expired))
            }
        }.setMethodCallHandler { call, result ->
            when (call.method) {
                "beginPlugin" -> {
                    val id = ++nextBackgroundTaskId
                    val label = call.argument<String>("label") ?: "OronBox"
                    val started = startBackgroundService(
                        connectionLabel ?: label,
                        backgroundServiceMode(),
                        connectionBattery,
                    )
                    if (started) {
                        backgroundTaskIds.add(id)
                        pluginBackgroundTaskIds.add(id)
                        lastTaskLabel = label
                        result.success(id)
                    } else {
                        result.error("BACKGROUND_UNAVAILABLE", "Background execution could not be started", null)
                    }
                }
                "begin" -> {
                    val id = ++nextBackgroundTaskId
                    backgroundTaskIds.add(id)
                    lastTaskLabel = call.argument<String>("label") ?: "Installing resources"
                    startBackgroundService(
                        lastTaskLabel!!,
                        BackgroundTaskService.MODE_TASK,
                    )
                    result.success(id)
                }
                "end" -> {
                    call.argument<Int>("id")?.let {
                        backgroundTaskIds.remove(it)
                        pluginBackgroundTaskIds.remove(it)
                    }
                    if (backgroundTaskIds.isEmpty()) lastTaskLabel = null
                    val label = if (backgroundServiceMode() == BackgroundTaskService.MODE_CONNECTION) {
                        connectionLabel
                    } else {
                        lastTaskLabel
                    }
                    label?.let { startBackgroundService(it, backgroundServiceMode(), connectionBattery) }
                    stopBackgroundServiceIfIdle()
                    result.success(null)
                }
                // Keeps the process (and the BLE link) alive while a device
                // is connected; task labels take precedence while both run.
                "beginConnection" -> {
                    connectionLabel = call.argument<String>("label") ?: "Device connected"
                    connectionBattery = call.argument<Int>("battery")
                    startBackgroundService(
                        if (backgroundServiceMode() == BackgroundTaskService.MODE_CONNECTION) connectionLabel!! else lastTaskLabel!!,
                        backgroundServiceMode(),
                        call.argument<Int>("battery"),
                    )
                    result.success(null)
                }
                "updateConnection" -> {
                    connectionLabel = call.argument<String>("label") ?: "Device connected"
                    connectionBattery = call.argument<Int>("battery")
                    if (backgroundServiceMode() == BackgroundTaskService.MODE_CONNECTION) {
                        startBackgroundService(
                            connectionLabel!!,
                            BackgroundTaskService.MODE_CONNECTION,
                            call.argument<Int>("battery"),
                        )
                    }
                    result.success(null)
                }
                "endConnection" -> {
                    connectionLabel = null
                    connectionBattery = null
                    lastTaskLabel?.let {
                        startBackgroundService(it, BackgroundTaskService.MODE_TASK)
                    }
                    stopBackgroundServiceIfIdle()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.STATUS_SURFACES,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "updateDeviceStatus" -> {
                    val values = call.arguments as? Map<*, *>
                    if (values == null) {
                        result.error("INVALID_ARGUMENT", "Device status is required", null)
                    } else {
                        StatusWidgetDataStore.saveDevice(this, values)
                        StatusWidgetUpdater.updateDevice(this)
                        result.success(null)
                    }
                }
                "updateHealthStatus" -> {
                    val values = call.arguments as? Map<*, *>
                    if (values == null) {
                        result.error("INVALID_ARGUMENT", "Health status is required", null)
                    } else {
                        StatusWidgetDataStore.saveHealth(this, values)
                        StatusWidgetUpdater.updateHealth(this)
                        result.success(null)
                    }
                }
                "updateQueueActivity" -> {
                    val values = call.arguments as? Map<*, *>
                    if (values == null) {
                        result.error("INVALID_ARGUMENT", "Queue status is required", null)
                    } else {
                        requestNotificationPermissionIfNeeded()
                        QueueActivityNotification.update(this, values)
                        result.success(null)
                    }
                }
                "clearQueueActivity" -> {
                    QueueActivityNotification.clear(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.LOGS,
        ).setMethodCallHandler { call, result ->
            val authority = "${applicationContext.packageName}.logs"
            when (call.method) {
                "open" -> {
                    val rootUri = android.provider.DocumentsContract.buildRootUri(authority, "logs")
                    val browse = Intent("android.provider.action.BROWSE").apply {
                        setDataAndType(rootUri, android.provider.DocumentsContract.Root.MIME_TYPE_ITEM)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    try {
                        startActivity(browse)
                        result.success(true)
                    } catch (_: Exception) {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, rootUri))
                            result.success(true)
                        } catch (error: Exception) {
                            result.error("OPEN_LOGS_FAILED", error.message, null)
                        }
                    }
                }
                "share" -> {
                    val name = call.argument<String>("name")
                    val file = name?.takeIf {
                        !it.contains('/') && !it.contains('\\') &&
                            (it.endsWith(".log") || it.endsWith(".zip"))
                    }?.let { java.io.File(filesDir, "logs/$it") }
                    if (file == null || !file.isFile) {
                        result.error("LOG_NOT_FOUND", name, null)
                    } else {
                        val uri = android.provider.DocumentsContract.buildDocumentUri(authority, file.name)
                        val share = Intent(Intent.ACTION_SEND).apply {
                            type = if (file.extension == "zip") "application/zip" else "text/plain"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            clipData = ClipData.newRawUri(file.name, uri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        try {
                            startActivity(Intent.createChooser(share, file.name))
                            result.success(true)
                        } catch (error: Exception) {
                            result.error("SHARE_LOG_FAILED", error.message, null)
                        }
                    }
                }
                "shareExport", "openExport" -> {
                    val path = call.argument<String>("path").orEmpty()
                    val suppliedUri = call.argument<String>("uri").orEmpty()
                    val transientRoot = File(filesDir, "apk/log-share").canonicalFile
                    val target = File(path).canonicalFile
                    val uri = if (suppliedUri.isEmpty() && call.method == "shareExport" &&
                        target.path.startsWith(transientRoot.path + File.separator) && target.isFile) {
                        FileProvider.getUriForFile(this, "$packageName.apk", target)
                    } else Uri.parse(suppliedUri)
                    if (uri.scheme != "content" || uri.authority !in setOf(MediaStore.AUTHORITY, "$packageName.apk")) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val mime = if (path.endsWith(".zip")) "application/zip" else "application/gzip"
                    val intent = if (call.method == "shareExport") {
                        Intent(Intent.ACTION_SEND).apply {
                            type = mime
                            putExtra(Intent.EXTRA_STREAM, uri)
                        }
                    } else {
                        Intent(Intent.ACTION_VIEW).setDataAndType(uri, mime)
                    }
                    intent.clipData = ClipData.newRawUri(File(path).name, uri)
                    intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    try {
                        startActivity(if (call.method == "shareExport") Intent.createChooser(intent, File(path).name) else intent)
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "export" -> {
                    val name = call.argument<String>("name")
                    val source = name?.takeIf {
                        !it.contains('/') && !it.contains('\\') &&
                            (it.endsWith(".zip") || it.endsWith(".tar.gz") || it.endsWith(".tgz") || it.endsWith(".log"))
                    }?.let { java.io.File(filesDir, "logs/$it") }
                    if (source == null || !source.isFile) {
                        result.error("LOG_EXPORT_NOT_FOUND", name, null)
                    } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                        @Suppress("DEPRECATION")
                        val dir = java.io.File(
                            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                            "OronBox/Logs",
                        )
                        if (!dir.exists() && !dir.mkdirs()) {
                            result.error("LOG_EXPORT_FAILED", "Unable to create logs directory", null)
                        } else {
                            val target = java.io.File(dir, source.name)
                            source.copyTo(target, overwrite = true)
                            MediaScannerConnection.scanFile(this, arrayOf(target.absolutePath), null, null)
                            val uri = FileProvider.getUriForFile(this, "$packageName.apk", target)
                            result.success(mapOf("path" to target.absolutePath, "uri" to uri.toString()))
                        }
                    } else {
                        val mimeType = when {
                            source.name.endsWith(".tar.gz") || source.name.endsWith(".tgz") -> "application/gzip"
                            source.extension == "zip" -> "application/zip"
                            else -> "text/plain"
                        }
                        val values = ContentValues().apply {
                            put(MediaStore.MediaColumns.DISPLAY_NAME, source.name)
                            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                            put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Logs")
                            put(MediaStore.MediaColumns.IS_PENDING, 1)
                        }
                        var uri: android.net.Uri? = null
                        try {
                            uri = contentResolver.insert(
                                MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY),
                                values,
                            ) ?: throw java.io.IOException("Unable to create exported log file")
                            contentResolver.openOutputStream(uri, "w").use { output ->
                                if (output == null) throw java.io.IOException("Unable to open exported log file")
                                source.inputStream().use { input -> input.copyTo(output) }
                            }
                            values.clear()
                            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                            contentResolver.update(uri, values, null, null)
                            val displayName = contentResolver.query(
                                uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null,
                            )?.use { if (it.moveToFirst()) it.getString(0) else null } ?: source.name
                            val path = "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Logs/$displayName"
                            result.success(mapOf("path" to path, "uri" to uri.toString()))
                        } catch (error: Exception) {
                            if (uri != null) contentResolver.delete(uri, null, null)
                            result.error("LOG_EXPORT_FAILED", error.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.INSTALLER,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getSupportedAbi" -> {
                    result.success(Build.SUPPORTED_ABIS.firstOrNull())
                }
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("INVALID_ARGUMENT", "path is required", null)
                        return@setMethodCallHandler
                    }
                    val file = File(path)
                    if (!file.isFile) {
                        result.error("APK_NOT_FOUND", path, null)
                        return@setMethodCallHandler
                    }
                    val uri = FileProvider.getUriForFile(
                        this,
                        "${packageName}.apk",
                        file,
                    )
                    val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "application/vnd.android.package-archive")
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("INSTALL_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.SYSTEM_INFO,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "deviceIdentity" -> result.success(
                    mapOf("model" to Build.MODEL, "manufacturer" to Build.MANUFACTURER),
                )
                "elapsedRealtime" -> result.success(SystemClock.elapsedRealtime())
                "getAndroidKernelInfo" -> {
                    try {
                        result.success(
                            mapOf(
                                "sdkInt" to Build.VERSION.SDK_INT,
                                "kernelRelease" to android.system.Os.uname().release,
                            ),
                        )
                    } catch (e: Throwable) {
                        result.error("SYSTEM_INFO_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        sppTransports.forEachIndexed { index, transport ->
            val suffix = if (index == 0) "" else "/secondary"
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.CLASSIC_SPP + suffix,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermissions" -> {
                    requestBluetoothPermissions(result)
                }
                "startScan" -> startSppScan(call, result)
                "stopScan" -> {
                    val results = stopSppScan()
                    result.success(results)
                }
                "connect" -> transport.connect(call, result)
                "send" -> transport.send(call, result)
                "disconnect" -> {
                    transport.disconnect(reason = "method_disconnect")
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.CLASSIC_SPP_EVENTS + suffix,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                transport.eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                transport.eventSink = null
            }
        })

        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlatformChannelNames.CLASSIC_SPP_SCAN_EVENTS,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                scanEventSink = events
            }

            override fun onCancel(arguments: Any?) {
                scanEventSink = null
            }
        })

    }

    private fun saveXiaomiScreenshot(call: MethodCall, result: MethodChannel.Result) {
        val bytes = call.argument<ByteArray>("bytes")
        val requestedName = call.argument<String>("fileName")
        if (bytes == null || bytes.isEmpty() || requestedName.isNullOrBlank()) {
            result.error("INVALID_ARGUMENT", "screenshot bytes and fileName are required", null)
            return
        }
        val fileName = requestedName
            .substringAfterLast('/')
            .substringAfterLast('\\')
            .let {
                if (it.endsWith(".png", ignoreCase = true) ||
                    it.endsWith(".jpg", ignoreCase = true) ||
                    it.endsWith(".jpeg", ignoreCase = true)
                ) {
                    it
                } else {
                    "$it.png"
                }
            }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            if (pendingScreenshotSave != null) {
                result.error(
                    "PERMISSION_REQUEST_PENDING",
                    "A screenshot permission request is already pending",
                    null,
                )
                return
            }
            pendingScreenshotSave = PendingScreenshotSave(bytes, fileName, result)
            requestPermissions(
                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                SCREENSHOT_STORAGE_PERMISSION_REQUEST,
            )
            return
        }

        writeXiaomiScreenshot(bytes, fileName, result)
    }

    private fun writeXiaomiScreenshot(
        bytes: ByteArray,
        fileName: String,
        result: MethodChannel.Result,
    ) {

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                    put(
                        MediaStore.Images.Media.MIME_TYPE,
                        if (fileName.endsWith(".jpeg", ignoreCase = true) ||
                            fileName.endsWith(".jpg", ignoreCase = true)) {
                            "image/jpeg"
                        } else {
                            "image/png"
                        },
                    )
                    put(
                        MediaStore.Images.Media.RELATIVE_PATH,
                        Environment.DIRECTORY_PICTURES + "/WatchScreenshots",
                    )
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(
                    MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY),
                    values,
                ) ?: throw IOException("Unable to create screenshot media entry")
                try {
                    contentResolver.openOutputStream(uri, "w").use { output ->
                        if (output == null) throw IOException("Unable to open screenshot media entry")
                        output.write(bytes)
                    }
                    values.clear()
                    values.put(MediaStore.Images.Media.IS_PENDING, 0)
                    contentResolver.update(uri, values, null, null)
                    result.success(
                        Environment.getExternalStorageDirectory().path +
                            "/Pictures/WatchScreenshots/$fileName",
                    )
                } catch (error: Exception) {
                    contentResolver.delete(uri, null, null)
                    throw error
                }
            } else {
                @Suppress("DEPRECATION")
                val directory = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                    "WatchScreenshots",
                )
                if (!directory.exists() && !directory.mkdirs()) {
                    throw IOException("Unable to create screenshot directory")
                }
                val file = File(directory, fileName)
                file.writeBytes(bytes)
                MediaScannerConnection.scanFile(
                    this,
                    arrayOf(file.absolutePath),
                    arrayOf(
                        if (fileName.endsWith(".jpeg", ignoreCase = true) ||
                            fileName.endsWith(".jpg", ignoreCase = true)) {
                            "image/jpeg"
                        } else {
                            "image/png"
                        },
                    ),
                    null,
                )
                result.success(file.absolutePath)
            }
        } catch (error: Exception) {
            result.error("SCREENSHOT_SAVE_FAILED", error.message, null)
        }
    }

    private fun saveDeviceRecording(
        bytes: ByteArray,
        requestedName: String,
        result: MethodChannel.Result,
    ) {
        val fileName = requestedName
            .substringAfterLast('/')
            .substringAfterLast('\\')
            .trim()
        val extension = fileName.substringAfterLast('.', "opus").lowercase()
        val mimeType = when (extension) {
            "opus" -> "audio/opus"
            "pcm" -> "audio/x-raw"
            "wav" -> "audio/wav"
            "sbc" -> "audio/sbc"
            "aac" -> "audio/aac"
            "mp3" -> "audio/mpeg"
            else -> "audio/*"
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Recordings"
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} = ?"
                contentResolver.query(
                    collectionUri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    selection,
                    arrayOf("$relativePath%", fileName),
                    null,
                )?.use { cursor ->
                    while (cursor.moveToNext()) {
                        val id = cursor.getLong(0)
                        val deleteUri = ContentUris.withAppendedId(collectionUri, id)
                        contentResolver.delete(deleteUri, null, null)
                    }
                }

                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                    put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(collectionUri, values)
                    ?: throw java.io.IOException("Unable to create recording media entry")
                try {
                    contentResolver.openOutputStream(uri, "w").use { output ->
                        if (output == null) throw java.io.IOException("Unable to open recording file output stream")
                        output.write(bytes)
                    }
                    values.clear()
                    values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                    contentResolver.update(uri, values, null, null)
                    result.success(
                        "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Recordings/$fileName",
                    )
                } catch (error: Exception) {
                    contentResolver.delete(uri, null, null)
                    throw error
                }
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Recordings",
                )
                if (!dir.exists() && !dir.mkdirs()) {
                    throw java.io.IOException("Unable to create recordings directory")
                }
                val file = File(dir, fileName)
                file.writeBytes(bytes)
                MediaScannerConnection.scanFile(this, arrayOf(file.absolutePath), arrayOf(mimeType), null)
                result.success(file.absolutePath)
            }
        } catch (error: Exception) {
            result.error("SAVE_RECORDING_FAILED", error.message, null)
        }
    }

    private fun listDeviceRecordings(result: MethodChannel.Result) {
        try {
            val names = mutableListOf<String>()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Recordings"
                val projection = arrayOf(MediaStore.MediaColumns.DISPLAY_NAME)
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?"
                val selectionArgs = arrayOf("$relativePath%")
                contentResolver.query(collectionUri, projection, selection, selectionArgs, null)?.use { cursor ->
                    val nameIdx = cursor.getColumnIndexOrThrow(MediaStore.MediaColumns.DISPLAY_NAME)
                    while (cursor.moveToNext()) {
                        val name = cursor.getString(nameIdx)
                        if (!name.isNullOrBlank()) {
                            names.add(name)
                        }
                    }
                }
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Recordings",
                )
                if (dir.exists() && dir.isDirectory) {
                    dir.listFiles()?.filter { it.isFile }?.forEach { names.add(it.name) }
                }
            }
            result.success(names)
        } catch (error: Exception) {
            result.error("LIST_RECORDINGS_FAILED", error.message, null)
        }
    }

    private fun openDeviceRecordingsDirectory(result: MethodChannel.Result) {
        try {
            val path = "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Recordings"
            val uri = Uri.parse(path)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "resource/folder")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success(true)
        } catch (_: Exception) {
            try {
                val fallbackUri = Uri.parse("${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}")
                val fallbackIntent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(fallbackUri, "resource/folder")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(fallbackIntent)
                result.success(true)
            } catch (fallbackError: Exception) {
                result.error("OPEN_RECORDINGS_FAILED", fallbackError.message, null)
            }
        }
    }

    private fun savePublicBackup(
        bytes: ByteArray,
        requestedName: String,
        result: MethodChannel.Result,
    ) {
        val fileName = requestedName
            .substringAfterLast('/')
            .substringAfterLast('\\')
            .trim()
        val mimeType = "application/zip"
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} = ?"
                contentResolver.query(
                    collectionUri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    selection,
                    arrayOf("$relativePath%", fileName),
                    null,
                )?.use { cursor ->
                    while (cursor.moveToNext()) {
                        val id = cursor.getLong(0)
                        val deleteUri = ContentUris.withAppendedId(collectionUri, id)
                        contentResolver.delete(deleteUri, null, null)
                    }
                }

                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                    put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(collectionUri, values)
                    ?: throw java.io.IOException("Unable to create backup media entry")
                try {
                    contentResolver.openOutputStream(uri, "w").use { output ->
                        if (output == null) throw java.io.IOException("Unable to open backup output stream")
                        output.write(bytes)
                    }
                    values.clear()
                    values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                    contentResolver.update(uri, values, null, null)
                    result.success(
                        "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups/$fileName",
                    )
                } catch (error: Exception) {
                    contentResolver.delete(uri, null, null)
                    throw error
                }
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Backups",
                )
                if (!dir.exists() && !dir.mkdirs()) {
                    throw java.io.IOException("Unable to create backups directory")
                }
                val file = File(dir, fileName)
                file.writeBytes(bytes)
                MediaScannerConnection.scanFile(this, arrayOf(file.absolutePath), arrayOf(mimeType), null)
                result.success(file.absolutePath)
            }
        } catch (error: Exception) {
            result.error("SAVE_BACKUP_FAILED", error.message, null)
        }
    }

    private fun listPublicBackups(result: MethodChannel.Result) {
        try {
            val names = mutableListOf<String>()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
                val projection = arrayOf(MediaStore.MediaColumns.DISPLAY_NAME)
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?"
                val selectionArgs = arrayOf("$relativePath%")
                contentResolver.query(collectionUri, projection, selection, selectionArgs, null)?.use { cursor ->
                    val nameIdx = cursor.getColumnIndexOrThrow(MediaStore.MediaColumns.DISPLAY_NAME)
                    while (cursor.moveToNext()) {
                        val name = cursor.getString(nameIdx)
                        if (!name.isNullOrBlank()) {
                            names.add(name)
                        }
                    }
                }
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Backups",
                )
                if (dir.exists() && dir.isDirectory) {
                    dir.listFiles()?.filter { it.isFile }?.forEach { names.add(it.name) }
                }
            }
            result.success(names)
        } catch (error: Exception) {
            result.error("LIST_BACKUPS_FAILED", error.message, null)
        }
    }

    private fun readPublicBackup(fileName: String, result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
                val projection = arrayOf(MediaStore.MediaColumns._ID)
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} = ?"
                val selectionArgs = arrayOf("$relativePath%", fileName)
                contentResolver.query(collectionUri, projection, selection, selectionArgs, null)?.use { cursor ->
                    if (cursor.moveToNext()) {
                        val id = cursor.getLong(0)
                        val uri = ContentUris.withAppendedId(collectionUri, id)
                        contentResolver.openInputStream(uri)?.use { stream ->
                            val bytes = stream.readBytes()
                            result.success(bytes)
                            return
                        }
                    }
                }
                result.error("BACKUP_NOT_FOUND", "Backup file not found", null)
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Backups",
                )
                val file = File(dir, fileName)
                if (file.exists() && file.isFile) {
                    result.success(file.readBytes())
                } else {
                    result.error("BACKUP_NOT_FOUND", "Backup file not found", null)
                }
            }
        } catch (error: Exception) {
            result.error("READ_BACKUP_FAILED", error.message, null)
        }
    }

    private fun deletePublicBackup(fileName: String, result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val collectionUri = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
                val relativePath = "${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
                val selection = "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} = ?"
                contentResolver.query(
                    collectionUri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    selection,
                    arrayOf("$relativePath%", fileName),
                    null,
                )?.use { cursor ->
                    while (cursor.moveToNext()) {
                        val id = cursor.getLong(0)
                        val deleteUri = ContentUris.withAppendedId(collectionUri, id)
                        contentResolver.delete(deleteUri, null, null)
                    }
                }
                result.success(true)
            } else {
                @Suppress("DEPRECATION")
                val dir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS),
                    "OronBox/Backups",
                )
                val file = File(dir, fileName)
                if (file.exists()) {
                    file.delete()
                }
                result.success(true)
            }
        } catch (error: Exception) {
            result.error("DELETE_BACKUP_FAILED", error.message, null)
        }
    }

    private fun openPublicBackupsDirectory(result: MethodChannel.Result) {
        try {
            val path = "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
            val uri = Uri.parse(path)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "resource/folder")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success(true)
        } catch (_: Exception) {
            try {
                val fallbackUri = Uri.parse("${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}")
                val fallbackIntent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(fallbackUri, "resource/folder")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(fallbackIntent)
                result.success(true)
            } catch (fallbackError: Exception) {
                result.error("OPEN_BACKUPS_FAILED", fallbackError.message, null)
            }
        }
    }

    private fun getPublicBackupsPath(result: MethodChannel.Result) {
        val path = "${Environment.getExternalStorageDirectory().path}/${Environment.DIRECTORY_DOCUMENTS}/OronBox/Backups"
        result.success(path)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == BLUETOOTH_PERMISSION_REQUEST) {
            val pending = pendingBluetoothPermissionResult ?: return
            val continuation = pendingBluetoothPermissionContinuation
            pendingBluetoothPermissionResult = null
            pendingBluetoothPermissionContinuation = null
            val granted = grantResults.isNotEmpty() && grantResults.all {
                it == PackageManager.PERMISSION_GRANTED
            }
            if (granted) {
                continuation?.invoke()
            } else {
                pending.error(
                    "BLUETOOTH_PERMISSION_DENIED",
                    "Bluetooth permission is required",
                    null,
                )
            }
            return
        }
        if (requestCode == WEARABLE_LOG_STORAGE_PERMISSION_REQUEST) {
            val pending = pendingWearableLogPermissionResult ?: return
            pendingWearableLogPermissionResult = null
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
                readLatestWearableLogFromLegacyStorage(pending)
            } else {
                pending.error(
                    "WEARABLE_LOG_PERMISSION_DENIED",
                    "Storage permission is required to read Xiaomi Fitness logs",
                    null,
                )
            }
            return
        }
        if (requestCode != SCREENSHOT_STORAGE_PERMISSION_REQUEST) return

        val pending = pendingScreenshotSave ?: return
        pendingScreenshotSave = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            writeXiaomiScreenshot(pending.bytes, pending.fileName, pending.result)
        } else {
            pending.result.error(
                "SCREENSHOT_PERMISSION_DENIED",
                "Storage permission is required to save screenshots",
                null,
            )
        }
    }

    private fun scanLatestWearableLog(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.Q) {
            if (checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                if (pendingWearableLogPermissionResult != null) {
                    result.error(
                        "BUSY",
                        "A wearable log scan is already running",
                        null,
                    )
                    return
                }
                pendingWearableLogPermissionResult = result
                requestPermissions(
                    arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE),
                    WEARABLE_LOG_STORAGE_PERMISSION_REQUEST,
                )
            } else {
                readLatestWearableLogFromLegacyStorage(result)
            }
            return
        }
        val saved = getPreferences(Context.MODE_PRIVATE)
            .getString(WEARABLE_LOG_DIRECTORY_PREF, null)
        if (saved == null) {
            requestWearableLogDirectory(result)
            return
        }
        readLatestWearableLog(Uri.parse(saved), result, retryPermission = true)
    }

    private fun requestWearableLogDirectory(result: MethodChannel.Result) {
        if (pendingWearableLogResult != null) {
            result.error("BUSY", "A wearable log scan is already running", null)
            return
        }
        pendingWearableLogResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putExtra(
                    DocumentsContract.EXTRA_INITIAL_URI,
                    Uri.parse(
                        "content://com.android.externalstorage.documents/document/" +
                            "primary%3ADownload%2Fwearablelog",
                    ),
                )
            }
        }
        startActivityForResult(intent, WEARABLE_LOG_DIRECTORY_REQUEST)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != WEARABLE_LOG_DIRECTORY_REQUEST) return
        val result = pendingWearableLogResult ?: return
        pendingWearableLogResult = null
        val treeUri = data?.data
        if (resultCode != RESULT_OK || treeUri == null) {
            result.error("CANCELLED", "Wearable log directory selection cancelled", null)
            return
        }
        try {
            val takeFlags = (data?.flags ?: 0) and
                (Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            if (takeFlags and Intent.FLAG_GRANT_READ_URI_PERMISSION == 0) {
                result.error("READ_FAILED", "Read permission was not granted", null)
                return
            }
            contentResolver.takePersistableUriPermission(treeUri, takeFlags)
            getPreferences(Context.MODE_PRIVATE)
                .edit()
                .putString(WEARABLE_LOG_DIRECTORY_PREF, treeUri.toString())
                .apply()
            readLatestWearableLog(treeUri, result, retryPermission = false)
        } catch (error: Exception) {
            result.error("READ_FAILED", error.message, null)
        }
    }

    private fun readLatestWearableLog(
        treeUri: Uri,
        result: MethodChannel.Result,
        retryPermission: Boolean,
    ) {
        wearableLogExecutor.execute {
            try {
                val documentId = DocumentsContract.getTreeDocumentId(treeUri)
                val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
                    treeUri,
                    documentId,
                )
                var latestId: String? = null
                var latestName: String? = null
                var latestModified = Long.MIN_VALUE
                val projection = arrayOf(
                    DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                    DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                    DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                    DocumentsContract.Document.COLUMN_SIZE,
                )
                contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
                    val idColumn = cursor.getColumnIndex(
                        DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                    )
                    val nameColumn = cursor.getColumnIndex(
                        DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                    )
                    val modifiedColumn = cursor.getColumnIndex(
                        DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                    )
                    val sizeColumn = cursor.getColumnIndex(
                        DocumentsContract.Document.COLUMN_SIZE,
                    )
                    if (idColumn < 0 || nameColumn < 0) {
                        throw IOException("Wearable log provider returned incomplete metadata")
                    }
                    while (cursor.moveToNext()) {
                        val name = cursor.getString(nameColumn) ?: continue
                        if (!name.lowercase().endsWith("log.zip")) continue
                        val size = if (sizeColumn < 0 || cursor.isNull(sizeColumn)) {
                            0
                        } else {
                            cursor.getLong(sizeColumn)
                        }
                        if (size > MAX_WEARABLE_LOG_BYTES) continue
                        val modified = if (modifiedColumn < 0 || cursor.isNull(modifiedColumn)) {
                            0
                        } else {
                            cursor.getLong(modifiedColumn)
                        }
                        if (
                            latestId == null ||
                            modified > latestModified ||
                            modified == latestModified && name > (latestName ?: "")
                        ) {
                            latestId = cursor.getString(idColumn)
                            latestName = name
                            latestModified = modified
                        }
                    }
                }
                val id = latestId
                    ?: throw IOException("No wearable log ZIP was found")
                val fileUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, id)
                val bytes = contentResolver.openInputStream(fileUri)?.use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(64 * 1024)
                    var total = 0
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        total += count
                        if (total > MAX_WEARABLE_LOG_BYTES) {
                            throw IOException("Wearable log ZIP is too large")
                        }
                        output.write(buffer, 0, count)
                    }
                    output.toByteArray()
                } ?: throw IOException("Unable to open wearable log ZIP")
                mainHandler.post {
                    result.success(mapOf("name" to latestName, "bytes" to bytes))
                }
            } catch (error: SecurityException) {
                mainHandler.post {
                    if (retryPermission) {
                        getPreferences(Context.MODE_PRIVATE)
                            .edit()
                            .remove(WEARABLE_LOG_DIRECTORY_PREF)
                            .apply()
                        requestWearableLogDirectory(result)
                    } else {
                        result.error("READ_FAILED", error.message, null)
                    }
                }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error("READ_FAILED", error.message, null)
                }
            }
        }
    }

    /**
     * Android 10 and older OEM document providers often cannot grant a usable
     * tree URI for the shared Download directory. Xiaomi Fitness writes its
     * export archives to this stable path, so use the legacy storage API after
     * requesting the platform read permission on those releases.
     */
    private fun readLatestWearableLogFromLegacyStorage(result: MethodChannel.Result) {
        wearableLogExecutor.execute {
            try {
                @Suppress("DEPRECATION")
                val directory = File(
                    Environment.getExternalStoragePublicDirectory(
                        Environment.DIRECTORY_DOWNLOADS,
                    ),
                    "wearablelog",
                )
                val latest = directory.listFiles { file ->
                    file.isFile &&
                        file.name.lowercase().endsWith("log.zip") &&
                        file.length() <= MAX_WEARABLE_LOG_BYTES
                }?.maxWithOrNull(
                    compareBy<File> { it.lastModified() }.thenBy { it.name },
                ) ?: throw IOException("No wearable log ZIP was found")
                val bytes = latest.readBytes()
                mainHandler.post {
                    result.success(mapOf("name" to latest.name, "bytes" to bytes))
                }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error("READ_FAILED", error.message, null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        notificationChannels?.dispose()
        notificationChannels = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        notificationChannels?.onNewIntent(intent)
        val path = resolveOpenIntent(intent) ?: return
        pendingOpenFilePath = path
        // Warm start: the Dart handler is already listening; push directly.
        fileOpenChannel?.invokeMethod("openFile", path)
    }

    /** Copies an "open with" content/file URI into the cache and returns the
     *  local path, or null when the intent carries no openable file. */
    private fun resolveOpenIntent(intent: Intent?): String? {
        val uri = intent?.data ?: return null
        val scheme = uri.scheme
        if (scheme != "content" && scheme != "file") return null
        var directory: java.io.File? = null
        return try {
            val displayName = if (scheme == "content") {
                contentResolver.query(uri, arrayOf(android.provider.OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else null
                }
            } else uri.lastPathSegment
            val name = displayName?.substringAfterLast('/')?.substringAfterLast('\\')
                ?.takeIf { it.isNotBlank() && it != "." && it != ".." } ?: "opened-file"
            val dir = java.io.File(cacheDir, "file_open/${java.util.UUID.randomUUID()}").apply { mkdirs() }
            directory = dir
            val target = java.io.File(dir, name)
            val input = contentResolver.openInputStream(uri) ?: throw java.io.IOException("Unable to open file")
            input.use { source -> target.outputStream().use { output -> source.copyTo(output) } }
            target.absolutePath
        } catch (_: Exception) {
            directory?.deleteRecursively()
            null
        }
    }

    @SuppressLint("MissingPermission")
    private fun startSppScan(call: MethodCall, result: MethodChannel.Result) {
        if (!hasBluetoothScanPermission() || !hasBluetoothConnectPermission()) {
            withBluetoothPermissions(result) { startSppScan(call, result) }
            return
        }
        val adapter = BluetoothAdapter.getDefaultAdapter()
        if (adapter == null) {
            result.error("ADAPTER_UNAVAILABLE", "BluetoothAdapter is unavailable", null)
            return
        }

        stopSppScan()
        val generation = ++scanGeneration
        scanResults.clear()

        adapter.bondedDevices?.forEach { device ->
            emitSppScanDevice(device)
        }

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    BluetoothDevice.ACTION_FOUND -> {
                        val device = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            intent.getParcelableExtra(
                                BluetoothDevice.EXTRA_DEVICE,
                                BluetoothDevice::class.java,
                            )
                        } else {
                            @Suppress("DEPRECATION")
                            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                        }
                        if (device != null) emitSppScanDevice(device)
                    }
                    BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                        mainHandler.postDelayed({
                            if (scanReceiver != null) {
                                runCatching { adapter.startDiscovery() }
                            }
                        }, 800)
                    }
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, RECEIVER_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(receiver, filter)
        }
        scanReceiver = receiver
        if (adapter.isDiscovering) adapter.cancelDiscovery()
        if (!adapter.startDiscovery()) {
            stopSppScan()
            result.error("SCAN_FAILED", "startDiscovery() failed", null)
            return
        }

        val timeoutMs = call.argument<Int>("timeoutMs") ?: 15_000
        val stopRunnable = Runnable {
            if (scanGeneration == generation) {
                stopSppScan()
            }
        }
        scanStopRunnable = stopRunnable
        mainHandler.postDelayed(stopRunnable, timeoutMs.toLong())
        result.success(null)
    }

    @SuppressLint("MissingPermission")
    private fun emitSppScanDevice(device: BluetoothDevice) {
        val addr = device.address ?: return
        val item = mapOf(
            "name" to (device.name ?: "Unknown device"),
            "addr" to addr,
            "connectType" to "spp",
        )
        if (scanResults.containsKey(addr)) return
        scanResults[addr] = item
        mainHandler.post { scanEventSink?.success(item) }
    }

    @SuppressLint("MissingPermission")
    private fun stopSppScan(): List<Map<String, Any?>> {
        scanStopRunnable?.let { mainHandler.removeCallbacks(it) }
        scanStopRunnable = null
        val adapter = BluetoothAdapter.getDefaultAdapter()
        if (adapter?.isDiscovering == true) {
            adapter.cancelDiscovery()
        }
        scanReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        scanReceiver = null
        return scanResults.values.toList()
    }


    private inner class SppTransport {
        @Volatile
        private var sppSocket: BluetoothSocket? = null
        @Volatile
        private var readThread: Thread? = null
        private val sppUuid: UUID = UUID.fromString("00001101-0000-1000-8000-00805f9b34fb")
        private val sendLock = Object()
        private val sppStateLock = Any()
        private val activeConnectingSockets = mutableSetOf<BluetoothSocket>()
        private val sendExecutor: ExecutorService = Executors.newSingleThreadExecutor()
        private val connectGeneration = AtomicLong(0)
        private var sppSocketGeneration: Long = 0
        private var sppConnectedAt: Long = 0
        var eventSink: EventChannel.EventSink? = null
        private fun diagnostic(level: String, message: String, fields: Map<String, Any?> = emptyMap(), error: Throwable? = null) {
            emitSppDiagnostic(level, message, fields, error)
        }
        fun close() {
            disconnect(reason = "activity_destroyed")
            sendExecutor.shutdownNow()
        }
        @SuppressLint("MissingPermission")
        fun connect(call: MethodCall, result: MethodChannel.Result) {
            val addr = call.argument<String>("addr")
            if (addr.isNullOrBlank()) {
                result.error("INVALID_ARGUMENT", "addr is required", null)
                return
            }
            val serviceUuid = call.argument<String>("serviceUuid")
                ?.takeIf { it.isNotBlank() }
                ?.let { runCatching { UUID.fromString(it) }.getOrNull() }
            val fallbackChannels = call.argument<List<Int>>("fallbackChannels")
                ?.mapNotNull { it.takeIf { channel -> channel in 1..30 } }
                ?.distinct()
                ?: listOf(5, 1)
            val removeBond = call.argument<Boolean>("removeBond") ?: false
            if (!hasBluetoothConnectPermission()) {
                withBluetoothPermissions(result) { connect(call, result) }
                return
            }

            val generation = connectGeneration.incrementAndGet()
            closeSppTransport("replace_connection")
            Thread {
                // Set when bond removal was requested but the unbond could not be
                // confirmed. The connect may still succeed (stale bond that the
                // remote accepts), so this only upgrades the reported error if
                // every socket attempt subsequently failed.
                var bondRemovalUnconfirmed = false
                try {
                    val adapter = BluetoothAdapter.getDefaultAdapter()
                        ?: throw IOException("BluetoothAdapter is unavailable")
                    val device = adapter.getRemoteDevice(addr)

                    if (generation != connectGeneration.get()) {
                        throw IOException("SPP connect was cancelled")
                    }
                    if (adapter.isDiscovering) adapter.cancelDiscovery()
                    // `resetBond` verifies the real bond state and never throws;
                    // an unconfirmed removal must not block a working connection.
                    if (removeBond && !resetBond(device, generation)) {
                        bondRemovalUnconfirmed = true
                    }
                    ensureBonded(device, generation)
                    if (generation != connectGeneration.get()) {
                        throw IOException("SPP connect was cancelled")
                    }

                    val failures = mutableListOf<String>()
                    val connected = serviceUuid?.let {
                        tryUuid(device, it, generation, failures, "configured UUID")
                    }
                        ?: fallbackChannels.firstNotNullOfOrNull { channel ->
                            tryChannel(device, channel, generation, failures)
                        }
                        ?: if (serviceUuid == null) {
                            tryUuid(
                                device,
                                sppUuid,
                                generation,
                                failures,
                                "standard SPP UUID",
                            )
                        } else {
                            null
                        }
                        ?: trySdpUuid(device, serviceUuid, generation, failures)
                        ?: throw IOException(
                            buildString {
                                append("No SPP channel/UUID available")
                                if (failures.isNotEmpty()) {
                                    append(": ")
                                    append(failures.joinToString("; "))
                                }
                            },
                        )

                    if (generation != connectGeneration.get()) {
                        connected.socket.close()
                        throw IOException("SPP connect was cancelled")
                    }
                    synchronized(sppStateLock) {
                        if (generation != connectGeneration.get()) {
                            connected.socket.close()
                            throw IOException("SPP connect was cancelled")
                        }
                        sppSocket = connected.socket
                        sppSocketGeneration = generation
                        sppConnectedAt = SystemClock.elapsedRealtime()
                    }
                    if (!startReadThread(connected.socket, generation)) {
                        throw IOException("SPP connect was cancelled")
                    }
                    mainHandler.post {
                        result.success(mapOf("channel" to connected.channel, "generation" to generation))
                    }
                } catch (e: Exception) {
                    // A stale attempt must never tear down the socket established
                    // by a newer attempt.
                    if (generation == connectGeneration.get()) {
                        closeSppTransport("connect_failed", expectedGeneration = generation)
                    }
                    mainHandler.post {
                        result.error(
                            when {
                                generation != connectGeneration.get() -> "CONNECT_CANCELLED"
                                // An unconfirmed bond removal plus a failed
                                // connect is exactly the case the UI can act on
                                // (manual unpair in system settings).
                                e is BondRemovalException || bondRemovalUnconfirmed ->
                                    "BOND_REMOVAL_FAILED"
                                else -> "CONNECT_FAILED"
                            },
                            e.message ?: e.toString(),
                            null,
                        )
                    }
                }
            }.start()
        }

        fun send(call: MethodCall, result: MethodChannel.Result) {
            val data = call.argument<ByteArray>("data")
            if (data == null) {
                result.error("INVALID_ARGUMENT", "data is required", null)
                return
            }
            val socket = sppSocket
            val expectedGeneration = call.argument<Number>("generation")?.toLong()
            if (socket == null || !socket.isConnected ||
                (expectedGeneration != null && expectedGeneration != sppSocketGeneration)) {
                result.error("NOT_CONNECTED", "SPP socket is not connected", null)
                return
            }

            sendExecutor.execute {
                try {
                    if (sppSocket !== socket || !socket.isConnected ||
                        (expectedGeneration != null && expectedGeneration != sppSocketGeneration)) {
                        throw IOException("SPP socket is no longer connected")
                    }
                    val out = socket.outputStream
                    synchronized(sendLock) {
                        var offset = 0
                        while (offset < data.size) {
                            val length = minOf(512, data.size - offset)
                            out.write(data, offset, length)
                            offset += length
                        }
                        out.flush()
                    }
                    mainHandler.post { result.success(null) }
                } catch (e: Exception) {
                    mainHandler.post {
                        result.error("SEND_FAILED", e.message ?: e.toString(), null)
                    }
                }
            }
        }

        /**
         * Clears an existing bond before the SPP handshake.
         *
         * The hidden `removeBond()` API is unreliable across Android versions:
         * Android 12+ frequently returns `false` even though the bond is removed
         * asynchronously, and the `ACTION_BOND_STATE_CHANGED` broadcast can be
         * delivered before the receiver is registered or not at all. Trusting the
         * return value used to abort an otherwise healthy connection.
         *
         * This now verifies the *actual* bond state (broadcast plus polling) and
         * never throws: an unconfirmed removal is reported as a warning and the
         * connect flow continues so it can still try SPP. Returns true when the
         * device is confirmed unbonded.
         */
        @SuppressLint("MissingPermission")
        private fun resetBond(device: BluetoothDevice, generation: Long): Boolean {
            if (device.bondState == BluetoothDevice.BOND_NONE) return true

            val latch = CountDownLatch(1)
            val receiver = object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (intent?.action != BluetoothDevice.ACTION_BOND_STATE_CHANGED) return
                    val changed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        intent.getParcelableExtra(
                            BluetoothDevice.EXTRA_DEVICE,
                            BluetoothDevice::class.java,
                        )
                    } else {
                        @Suppress("DEPRECATION")
                        intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                    }
                    if (changed?.address == device.address &&
                        changed.bondState == BluetoothDevice.BOND_NONE
                    ) {
                        diagnostic(
                            level = "FINE",
                            message = "bond state changed to NONE while removing bond",
                            fields = mapOf("address" to device.address),
                        )
                        latch.countDown()
                    }
                }
            }

            val filter = IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
            try {
                // Register before invoking removeBond so a fast broadcast is not
                // missed. A registration failure is not fatal: polling still
                // observes the resulting bond state.
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        registerReceiver(receiver, filter, RECEIVER_EXPORTED)
                    } else {
                        @Suppress("DEPRECATION")
                        registerReceiver(receiver, filter)
                    }
                } catch (e: Exception) {
                    diagnostic(
                        level = "WARNING",
                        message = "failed to register bond state receiver: " +
                            "${e.javaClass.simpleName}: ${e.message}",
                        fields = mapOf("address" to device.address),
                        error = e,
                    )
                }

                val accepted = try {
                    val method = device.javaClass.getMethod("removeBond")
                    method.invoke(device) as? Boolean ?: false
                } catch (e: Exception) {
                    val cause = e.cause ?: e
                    diagnostic(
                        level = "WARNING",
                        message = "removeBond() invocation failed: " +
                            "${cause.javaClass.simpleName}: ${cause.message}",
                        fields = mapOf("address" to device.address),
                        error = cause,
                    )
                    false
                }
                diagnostic(
                    level = "INFO",
                    message = "removeBond() returned $accepted; " +
                        "verifying bond state, currentState=${device.bondState}",
                    fields = mapOf(
                        "address" to device.address,
                        "bondState" to device.bondState,
                    ),
                )

                if (device.bondState == BluetoothDevice.BOND_NONE) {
                    latch.countDown()
                }

                // The return value is only a hint. Poll the real bond state for up
                // to 3 seconds because some Android builds remove the bond without
                // ever delivering a broadcast to a background receiver. The broadcast
                // receiver above is the primary path; the poll only bounds the wait
                // and must bail out immediately when a newer connect supersedes.
                val deadline = System.currentTimeMillis() + 3_000
                while (latch.count > 0 && System.currentTimeMillis() < deadline) {
                    if (generation != connectGeneration.get()) {
                        throw IOException("SPP connect was cancelled")
                    }
                    if (device.bondState == BluetoothDevice.BOND_NONE) {
                        latch.countDown()
                        break
                    }
                    latch.await(150, TimeUnit.MILLISECONDS)
                }

                val removed = device.bondState == BluetoothDevice.BOND_NONE
                diagnostic(
                    level = if (removed) "INFO" else "WARNING",
                    message = if (removed) {
                        "bond removal confirmed"
                    } else {
                        "bond removal could not be confirmed; continuing with " +
                            "bondState=${device.bondState}"
                    },
                    fields = mapOf(
                        "address" to device.address,
                        "bondState" to device.bondState,
                    ),
                )
                return removed
            } finally {
                try {
                    unregisterReceiver(receiver)
                } catch (_: IllegalArgumentException) {
                }
            }
        }

        @SuppressLint("MissingPermission")
        private fun ensureBonded(device: BluetoothDevice, generation: Long) {
            if (device.bondState == BluetoothDevice.BOND_BONDED) return
            val latch = CountDownLatch(1)
            val error = AtomicReference<Exception?>()
            val receiver = object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (intent?.action != BluetoothDevice.ACTION_BOND_STATE_CHANGED) return
                    val changed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        intent.getParcelableExtra(
                            BluetoothDevice.EXTRA_DEVICE,
                            BluetoothDevice::class.java,
                        )
                    } else {
                        @Suppress("DEPRECATION")
                        intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                    }
                    if (changed?.address != device.address) return
                    when (changed.bondState) {
                        BluetoothDevice.BOND_BONDED -> latch.countDown()
                        // A BOND_NONE broadcast is handled by the polling loop,
                        // which knows whether bonding was actually observed.
                    }
                }
            }

            val filter = IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
            try {
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        registerReceiver(receiver, filter, RECEIVER_EXPORTED)
                    } else {
                        @Suppress("DEPRECATION")
                        registerReceiver(receiver, filter)
                    }
                } catch (e: Exception) {
                    diagnostic(
                        level = "WARNING",
                        message = "failed to register bond state receiver: " +
                            "${e.javaClass.simpleName}: ${e.message}",
                        fields = mapOf("address" to device.address),
                        error = e,
                    )
                }

                // `createBond()` returning false is not authoritative: on several
                // Android builds the bond still proceeds. Kick it off when needed
                // and then verify the real state by broadcast and polling.
                if (device.bondState != BluetoothDevice.BOND_BONDING &&
                    device.bondState != BluetoothDevice.BOND_BONDED
                ) {
                    val started = try {
                        device.createBond()
                    } catch (e: Exception) {
                        diagnostic(
                            level = "WARNING",
                            message = "createBond() invocation failed: " +
                                "${e.javaClass.simpleName}: ${e.message}",
                            fields = mapOf("address" to device.address),
                            error = e,
                        )
                        false
                    }
                    diagnostic(
                        level = "INFO",
                        message = "createBond() returned $started; " +
                            "verifying bond state, currentState=${device.bondState}",
                        fields = mapOf(
                            "address" to device.address,
                            "bondState" to device.bondState,
                        ),
                    )
                }

                // The pairing dialog is user-driven, but the loop above bails via
                // the generation check, so the deadline only bounds the silent
                // case where the bond never progresses at all.
                val deadline = System.currentTimeMillis() + 10_000
                var sawBonding = false
                while (latch.count > 0 && System.currentTimeMillis() < deadline) {
                    if (generation != connectGeneration.get()) {
                        throw IOException("SPP connect was cancelled")
                    }
                    when (device.bondState) {
                        BluetoothDevice.BOND_BONDED -> latch.countDown()
                        BluetoothDevice.BOND_BONDING -> sawBonding = true
                        BluetoothDevice.BOND_NONE -> {
                            // Right after createBond() the state can still read NONE
                            // before it flips to BONDING; only fail once bonding was
                            // observed to have ended without a bond.
                            if (sawBonding) {
                                error.compareAndSet(null, IOException("Bonding failed"))
                                latch.countDown()
                            }
                        }
                    }
                    if (latch.count > 0) latch.await(150, TimeUnit.MILLISECONDS)
                }
                error.get()?.let { throw it }
                if (device.bondState != BluetoothDevice.BOND_BONDED) {
                    throw IOException("Bonding timed out")
                }
            } finally {
                try {
                    unregisterReceiver(receiver)
                } catch (_: IllegalArgumentException) {
                }
            }
        }

        @SuppressLint("MissingPermission")
        private fun tryUuid(
            device: BluetoothDevice,
            uuid: UUID,
            generation: Long,
            failures: MutableList<String>,
            label: String,
        ): ConnectedSocket? {
            try {
                val socket = device.createInsecureRfcommSocketToServiceRecord(uuid)
                if (connectSocket(socket, 6_000, generation)) {
                    return ConnectedSocket(socket, -1)
                }
            } catch (error: Exception) {
                failures += "$label insecure: ${describeBluetoothError(error)}"
            }
            try {
                val socket = device.createRfcommSocketToServiceRecord(uuid)
                if (connectSocket(socket, 6_000, generation)) {
                    return ConnectedSocket(socket, -1)
                }
            } catch (error: Exception) {
                failures += "$label secure: ${describeBluetoothError(error)}"
            }
            return null
        }

        @SuppressLint("MissingPermission")
        private fun tryChannel(
            device: BluetoothDevice,
            channel: Int,
            generation: Long,
            failures: MutableList<String>,
        ): ConnectedSocket? {
            val methods = listOf("createInsecureRfcommSocket", "createRfcommSocket")
            for (name in methods) {
                val socket = try {
                    val method = device.javaClass.getMethod(name, Int::class.javaPrimitiveType)
                    method.invoke(device, channel) as BluetoothSocket
                } catch (error: Exception) {
                    failures += "channel $channel $name: ${describeBluetoothError(error)}"
                    continue
                }
                try {
                    if (connectSocket(socket, 3_000, generation)) {
                        return ConnectedSocket(socket, channel)
                    }
                } catch (error: Exception) {
                    failures += "channel $channel $name: ${describeBluetoothError(error)}"
                }
            }
            return null
        }

        @SuppressLint("MissingPermission")
        private fun trySdpUuid(
            device: BluetoothDevice,
            preferredUuid: UUID?,
            generation: Long,
            failures: MutableList<String>,
        ): ConnectedSocket? {
            val latch = CountDownLatch(1)
            val receiver = object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (intent?.action != BluetoothDevice.ACTION_UUID) return
                    val changed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        intent.getParcelableExtra(
                            BluetoothDevice.EXTRA_DEVICE,
                            BluetoothDevice::class.java,
                        )
                    } else {
                        @Suppress("DEPRECATION")
                        intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
                    }
                    if (changed?.address == device.address) latch.countDown()
                }
            }
            val filter = IntentFilter(BluetoothDevice.ACTION_UUID)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(receiver, filter, RECEIVER_EXPORTED)
            } else {
                @Suppress("DEPRECATION")
                registerReceiver(receiver, filter)
            }
            try {
                val started = try {
                    device.fetchUuidsWithSdp()
                } catch (error: Exception) {
                    failures += "SDP start: ${describeBluetoothError(error)}"
                    false
                }
                if (!started) {
                    failures += "SDP start returned false"
                    return null
                }
                if (generation != connectGeneration.get()) return null
                if (!latch.await(8, TimeUnit.SECONDS)) {
                    failures += "SDP discovery timed out after 8s"
                }
                if (generation != connectGeneration.get()) return null
                val parcel = device.uuids
                    ?.firstOrNull {
                        if (preferredUuid != null) {
                            it.uuid == preferredUuid
                        } else {
                            it.uuid.toString().startsWith("00001101", ignoreCase = true)
                        }
                    }
                if (parcel == null) {
                    failures += "matching SDP UUID not found"
                    return null
                }
                return tryUuid(
                    device,
                    parcel.uuid,
                    generation,
                    failures,
                    "SDP UUID ${parcel.uuid}",
                )
            } finally {
                try {
                    unregisterReceiver(receiver)
                } catch (_: IllegalArgumentException) {
                }
            }
        }

        private fun describeBluetoothError(error: Throwable): String {
            val cause = if (error is java.lang.reflect.InvocationTargetException) {
                error.targetException ?: error
            } else {
                error
            }
            val message = cause.message?.replace('\n', ' ')?.trim()
            return if (message.isNullOrEmpty()) {
                cause.javaClass.simpleName
            } else {
                "${cause.javaClass.simpleName}: $message"
            }
        }

        private fun connectSocket(
            socket: BluetoothSocket,
            timeoutMs: Long,
            generation: Long,
        ): Boolean {
            synchronized(sppStateLock) {
                if (generation != connectGeneration.get()) {
                    socket.close()
                    return false
                }
                activeConnectingSockets += socket
            }
            val latch = CountDownLatch(1)
            val connected = AtomicReference(false)
            val failure = AtomicReference<Exception?>()
            val connector = Thread {
                try {
                    socket.connect()
                    connected.set(true)
                } catch (error: Exception) {
                    failure.set(error)
                } finally {
                    latch.countDown()
                }
            }
            connector.start()
            return try {
                val completed = latch.await(timeoutMs, TimeUnit.MILLISECONDS)
                if (!completed) {
                    throw IOException("connection timed out after ${timeoutMs}ms")
                }
                failure.get()?.let { throw it }
                val valid = connected.get() && generation == connectGeneration.get()
                if (!valid) socket.close()
                valid
            } catch (error: Exception) {
                runCatching { socket.close() }
                throw error
            } finally {
                synchronized(sppStateLock) {
                    activeConnectingSockets.remove(socket)
                }
            }
        }

        private fun startReadThread(socket: BluetoothSocket, generation: Long): Boolean {
            val connectedAt = SystemClock.elapsedRealtime()
            val thread = Thread {
                val buffer = ByteArray(1024)
                var failure: IOException? = null
                try {
                    val input = socket.inputStream
                    while (!Thread.currentThread().isInterrupted) {
                        val length = input.read(buffer)
                        if (length <= 0) break
                        val packet = buffer.copyOf(length)
                        mainHandler.post {
                            if (sppSocket === socket && generation == connectGeneration.get()) {
                                eventSink?.success(mapOf("event" to "data", "generation" to generation, "data" to packet))
                            }
                        }
                    }
                } catch (error: IOException) {
                    failure = error
                } finally {
                    val reason = if (failure == null) "read_eof" else "read_failed"
                    if (closeSppTransport(reason, socket, generation)) {
                        val event = mapOf(
                            "event" to "disconnected",
                            "generation" to generation,
                            "reason" to reason,
                            "connectionMs" to (SystemClock.elapsedRealtime() - connectedAt),
                            "error" to failure?.message,
                        )
                        mainHandler.post {
                            if (generation == connectGeneration.get()) eventSink?.success(event)
                        }
                    }
                }
            }
            synchronized(sppStateLock) {
                if (sppSocket !== socket || generation != connectGeneration.get()) {
                    socket.close()
                    return false
                }
                readThread = thread
            }
            thread.start()
            return true
        }

        fun disconnect(cancelConnect: Boolean = true, reason: String) {
            if (cancelConnect) connectGeneration.incrementAndGet()
            closeSppTransport(reason)
        }

        private fun closeSppTransport(
            reason: String,
            expectedSocket: BluetoothSocket? = null,
            expectedGeneration: Long? = null,
        ): Boolean {
            val detached = synchronized(sppStateLock) {
                if (expectedGeneration != null && expectedGeneration != connectGeneration.get()) return false
                if (expectedSocket != null && sppSocket !== expectedSocket) return false
                val currentThread = readThread
                readThread = null
                val currentSocket = sppSocket
                sppSocket = null
                val pending = activeConnectingSockets.toList()
                activeConnectingSockets.clear()
                val fields = mapOf(
                    "generation" to sppSocketGeneration,
                    "currentGeneration" to connectGeneration.get(),
                    "connectionMs" to if (sppConnectedAt == 0L) 0L else SystemClock.elapsedRealtime() - sppConnectedAt,
                    "pendingSockets" to pending.size,
                    "reason" to reason,
                )
                sppConnectedAt = 0
                Triple(currentThread, currentSocket, Pair(pending, fields))
            }
            val (thread, socket, extra) = detached
            val (sockets, fields) = extra
            if (thread != null || socket != null || sockets.isNotEmpty()) {
                diagnostic("INFO", "SPP transport closing", fields)
            }
            if (thread != null && thread != Thread.currentThread()) thread.interrupt()
            for (pending in sockets) { runCatching { pending.close() } }
            runCatching { socket?.close() }
            return socket != null
        }

    }
    private fun hasBluetoothConnectPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun requestBluetoothPermissions(result: MethodChannel.Result) {
        withBluetoothPermissions(result) { result.success(null) }
    }

    private fun withBluetoothPermissions(
        result: MethodChannel.Result,
        continuation: () -> Unit,
    ) {
        val required = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            listOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_CONNECT,
            )
        } else {
            listOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        val missing = required.filter {
            checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) {
            continuation()
            return
        }
        if (pendingBluetoothPermissionResult != null) {
            result.error(
                "PERMISSION_REQUEST_PENDING",
                "A Bluetooth permission request is already pending",
                null,
            )
            return
        }
        pendingBluetoothPermissionResult = result
        pendingBluetoothPermissionContinuation = continuation
        requestPermissions(missing.toTypedArray(), BLUETOOTH_PERMISSION_REQUEST)
    }

    private fun hasBluetoothScanPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
                PackageManager.PERMISSION_GRANTED
        }
    }

    private fun startPhoneFinder(oneShot: Boolean, onComplete: () -> Unit) {
        stopPhoneFinder()
        val ringtoneUri = RingtoneManager.getActualDefaultRingtoneUri(
            this,
            RingtoneManager.TYPE_ALARM,
        ) ?: RingtoneManager.getActualDefaultRingtoneUri(
            this,
            RingtoneManager.TYPE_RINGTONE,
        ) ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            ?: throw IOException("No default alarm sound is available")
        val player = MediaPlayer()
        try {
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            player.setDataSource(this, ringtoneUri)
            player.isLooping = !oneShot
            if (oneShot) player.setOnCompletionListener {
                if (phoneFinderPlayer === player) {
                    stopPhoneFinder()
                    onComplete()
                }
            }
            player.setOnErrorListener { _, what, extra ->
                writeNativeLog(
                    File(filesDir, "logs/phone-finder.log"),
                    "phone finder playback error what=$what extra=$extra\\n",
                )
                stopPhoneFinder()
                true
            }
            phoneFinderPlayer = player
            player.prepare()
            player.setVolume(1f, 1f)
            player.start()
        } catch (error: Exception) {
            phoneFinderPlayer = null
            runCatching { player.release() }
            throw error
        }

        val vibrator = getSystemService(Vibrator::class.java)
        if (vibrator?.hasVibrator() == true) {
            val pattern = longArrayOf(0, 500, 500)
            vibrator.vibrate(
                VibrationEffect.createWaveform(pattern, 0),
            )
            phoneFinderVibrator = vibrator
        }
    }

    private fun stopPhoneFinder() {
        phoneFinderPlayer?.let { player ->
            try {
                if (player.isPlaying) player.stop()
            } catch (_: IllegalStateException) {
                // The native callback can race with an audio error callback.
            } finally {
                try {
                    player.reset()
                } catch (_: IllegalStateException) {
                    // Already released by the competing callback.
                }
                try {
                    player.release()
                } catch (_: IllegalStateException) {
                    // Nothing left to release.
                }
            }
        }
        phoneFinderPlayer = null
        phoneFinderVibrator?.cancel()
        phoneFinderVibrator = null
    }

    private data class ConnectedSocket(
        val socket: BluetoothSocket,
        val channel: Int,
    )

    override fun onDestroy() {
        BackgroundTaskService.onTaskTimeout = null
        stopPhoneFinder()
        sppTransports.forEach { it.close() }
        sessionMarker?.let { marker ->
            if (isFinishing || isChangingConfigurations) marker.delete()
        }
        sessionMarker = null
        XmsWearableBridge.detach(xmsWearableChannel)
        xmsWearableChannel = null
        fileOpenChannel = null
        stopSppScan()
        wearableLogExecutor.shutdownNow()
        pendingWearableLogResult?.error("CANCELLED", "Activity destroyed", null)
        pendingWearableLogResult = null
        pendingWearableLogPermissionResult?.error(
            "CANCELLED",
            "Activity destroyed while requesting storage permission",
            null,
        )
        pendingWearableLogPermissionResult = null
        pendingBluetoothPermissionResult?.error(
            "CANCELLED",
            "Activity destroyed while requesting Bluetooth permission",
            null,
        )
        pendingBluetoothPermissionResult = null
        pendingBluetoothPermissionContinuation = null
        super.onDestroy()
        if (isFinishing && !isChangingConfigurations) {
            stopBackgroundServiceIfIdle()
            Process.killProcess(Process.myPid())
            exitProcess(0)
        }
    }
}
