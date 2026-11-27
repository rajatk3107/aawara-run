package com.aawara.aawara_run

import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Hosts the `aawara/share` channel: send a file to one app (Instagram,
 * WhatsApp) or save it to the gallery. Every method returns false when the
 * target is missing, so Dart can fall back to the system share sheet.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/share")
            .setMethodCallHandler { call, result ->
                try {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("bad_args", "path is required", null)
                        return@setMethodCallHandler
                    }
                    when (call.method) {
                        "toPackage" -> result.success(
                            toPackage(
                                path,
                                call.argument<String>("package") ?: "",
                                call.argument<String>("mime") ?: "image/png",
                            )
                        )
                        "instagramStory" -> result.success(
                            instagramStory(
                                path,
                                call.argument<String>("appId") ?: "",
                                call.argument<Boolean>("sticker") ?: false,
                            )
                        )
                        "saveToGallery" -> result.success(
                            saveToGallery(path, call.argument<String>("name") ?: File(path).name)
                        )
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("share_failed", e.message, null)
                }
            }
    }

    private fun uriFor(path: String): Uri =
        FileProvider.getUriForFile(this, "$packageName.share", File(path))

    private fun isInstalled(pkg: String): Boolean = try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(pkg, 0)
        }
        true
    } catch (e: Exception) {
        false
    }

    private fun canHandle(intent: Intent): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.resolveActivity(intent, PackageManager.ResolveInfoFlags.of(0)) != null
        } else {
            @Suppress("DEPRECATION")
            packageManager.resolveActivity(intent, 0) != null
        }

    private fun toPackage(path: String, pkg: String, mime: String): Boolean {
        if (pkg.isEmpty() || !isInstalled(pkg)) return false
        val intent = Intent(Intent.ACTION_SEND).apply {
            type = mime
            putExtra(Intent.EXTRA_STREAM, uriFor(path))
            setPackage(pkg)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(intent)
        return true
    }

    private fun instagramStory(path: String, appId: String, sticker: Boolean): Boolean {
        val pkg = "com.instagram.android"
        if (!isInstalled(pkg)) return false
        if (appId.isNotEmpty()) {
            val uri = uriFor(path)
            val intent = Intent("com.instagram.share.ADD_TO_STORY").apply {
                putExtra("source_application", appId)
                if (sticker) {
                    type = "image/png"
                    putExtra("interactive_asset_uri", uri)
                    putExtra("top_background_color", "#1B2210")
                    putExtra("bottom_background_color", "#0B0C0E")
                } else {
                    setDataAndType(uri, "image/png")
                }
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            grantUriPermission(pkg, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            if (canHandle(intent)) {
                startActivity(intent)
                return true
            }
        }
        // Without an app id Instagram refuses the story intent; its own share
        // menu (Feed / Story / Reels / Messages) still accepts the image.
        return toPackage(path, pkg, "image/png")
    }

    private fun saveToGallery(path: String, name: String): Boolean {
        // Android 9 and older would need the storage permission; the share
        // sheet's "Save" covers those phones instead.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Aawara Run")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: return false
        val stream = contentResolver.openOutputStream(uri)
        if (stream == null) {
            contentResolver.delete(uri, null, null)
            return false
        }
        stream.use { it.write(File(path).readBytes()) }
        values.clear()
        values.put(MediaStore.Images.Media.IS_PENDING, 0)
        contentResolver.update(uri, values, null, null)
        return true
    }
}
