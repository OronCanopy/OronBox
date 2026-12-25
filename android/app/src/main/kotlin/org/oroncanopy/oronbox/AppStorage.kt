package org.oroncanopy.oronbox

import android.app.usage.StorageStatsManager
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.os.storage.StorageManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

internal object AppStorage {
    fun register(context: Context, messenger: BinaryMessenger) {
        val channel = MethodChannel(messenger, "org.oroncanopy.oronbox/app_storage")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "paths" -> {
                    val roots = mutableListOf(context.dataDir.path)
                    if (Build.VERSION.SDK_INT >= 24) {
                        roots.add(context.createDeviceProtectedStorageContext().dataDir.path)
                    }
                    roots.addAll(context.getExternalFilesDirs(null).filterNotNull().map { it.path })
                    roots.addAll(context.externalCacheDirs.filterNotNull().map { it.path })
                    val device = context.createDeviceProtectedStorageContext()
                    result.success(mapOf(
                        "roots" to roots,
                        "runtimeCaches" to listOf(
                            context.codeCacheDir.path,
                            File(context.cacheDir, "oat_primary").path,
                            device.cacheDir.path,
                            device.codeCacheDir.path,
                        ),
                        "webviews" to listOf(
                            File(context.dataDir, "app_webview").path,
                            File(context.cacheDir, "WebView").path,
                        ),
                    ))
                }
                "summary" -> {
                    if (Build.VERSION.SDK_INT < 26) {
                        result.success(null)
                    } else {
                        Thread({
                            val value = try {
                                val manager = context.getSystemService(StorageStatsManager::class.java)
                                val stats = manager.queryStatsForPackage(
                                    context.applicationInfo.storageUuid ?: StorageManager.UUID_DEFAULT,
                                    context.packageName, Process.myUserHandle(),
                                )
                                mapOf("app" to stats.appBytes, "data" to stats.dataBytes, "cache" to stats.cacheBytes)
                            } catch (_: Exception) { null }
                            Handler(Looper.getMainLooper()).post { result.success(value) }
                        }, "oronbox-storage-summary").start()
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
