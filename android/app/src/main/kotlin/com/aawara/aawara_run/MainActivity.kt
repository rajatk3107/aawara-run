package com.aawara.aawara_run

import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Hosts the `aawara/files` channel (Android's Save-as and Open pickers for
 * backups) and the `aawara/share` channel: send a file to one app (Instagram,
 * WhatsApp) or save it to the gallery. Every method returns false when the
 * target is missing, so Dart can fall back to the system share sheet.
 */
// FlutterFragmentActivity: Health Connect's permission screen needs it.
class MainActivity : FlutterFragmentActivity() {
    private var heartRate: HeartRateClient? = null
    private var encoder: Mp4Encoder? = null
    private var incomingChannel: MethodChannel? = null
    private var pendingIncoming: String? = null
    private var dartReady = false
    private val videoThread = java.util.concurrent.Executors.newSingleThreadExecutor()
    private var pendingFiles: MethodChannel.Result? = null
    private var pendingSavePath: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        incomingChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/incoming")
            .also { channel ->
                channel.setMethodCallHandler { call, result ->
                    if (call.method == "take") {
                        dartReady = true
                        result.success(pendingIncoming)
                        pendingIncoming = null
                    } else {
                        result.notImplemented()
                    }
                }
            }
        handleIncoming(intent)
        val hr = HeartRateClient(this).also { heartRate = it }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/hr")
            .setMethodCallHandler { call, result ->
                hr.onMethod(call.method, call.arguments as? Map<*, *>, result)
            }
        io.flutter.plugin.common.EventChannel(
            flutterEngine.dartExecutor.binaryMessenger, "aawara/hr/events",
        ).setStreamHandler(hr)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/video")
            .setMethodCallHandler { call, result -> onVideoCall(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "keepOn") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val flag = android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.argument<Boolean>("on") == true) window.addFlags(flag)
                else window.clearFlags(flag)
                result.success(null)
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "aawara/files")
            .setMethodCallHandler { call, result -> onFilesCall(call.method, call, result) }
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
                                call.argument<String>("mime") ?: "image/png",
                            )
                        )
                        "saveToGallery" -> result.success(
                            saveToGallery(
                                path,
                                call.argument<String>("name") ?: File(path).name,
                                call.argument<String>("mime") ?: "image/png",
                            )
                        )
                        "copyImage" -> result.success(copyImage(path))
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

    private fun instagramStory(path: String, appId: String, sticker: Boolean, mime: String): Boolean {
        val pkg = "com.instagram.android"
        if (!isInstalled(pkg)) return false
        if (appId.isNotEmpty()) {
            val uri = uriFor(path)
            val intent = Intent("com.instagram.share.ADD_TO_STORY").apply {
                putExtra("source_application", appId)
                if (sticker && mime.startsWith("image/")) {
                    type = mime
                    putExtra("interactive_asset_uri", uri)
                    putExtra("top_background_color", "#1B2210")
                    putExtra("bottom_background_color", "#0B0C0E")
                } else {
                    setDataAndType(uri, mime)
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
        // menu (Feed / Story / Reels / Messages) still accepts the file.
        return toPackage(path, pkg, mime)
    }

    private fun copyImage(path: String): Boolean {
        val clipboard = getSystemService(CLIPBOARD_SERVICE) as android.content.ClipboardManager
        clipboard.setPrimaryClip(
            android.content.ClipData.newUri(contentResolver, "Aawara Run", uriFor(path))
        )
        return true
    }

    private fun saveToGallery(path: String, name: String, mime: String): Boolean {
        // Android 9 and older would need the storage permission; the share
        // sheet's "Save" covers those phones instead.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val video = mime.startsWith("video/")
        val collection = if (video) MediaStore.Video.Media.EXTERNAL_CONTENT_URI
            else MediaStore.Images.Media.EXTERNAL_CONTENT_URI
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH,
                if (video) "Movies/Aawara Run" else "Pictures/Aawara Run")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(collection, values) ?: return false
        val stream = contentResolver.openOutputStream(uri)
        if (stream == null) {
            contentResolver.delete(uri, null, null)
            return false
        }
        stream.use { out -> File(path).inputStream().use { it.copyTo(out) } }
        values.clear()
        values.put(MediaStore.MediaColumns.IS_PENDING, 0)
        contentResolver.update(uri, values, null, null)
        return true
    }

    private fun onFilesCall(
        method: String,
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result,
    ) {
        if (pendingFiles != null) {
            result.error("busy", "Another picker is already open", null)
            return
        }
        when (method) {
            "saveAs" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("bad_args", "path is required", null)
                    return
                }
                pendingFiles = result
                pendingSavePath = path
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = call.argument<String>("mime") ?: "application/zip"
                    putExtra(Intent.EXTRA_TITLE, call.argument<String>("name") ?: File(path).name)
                }
                @Suppress("DEPRECATION")
                startActivityForResult(intent, REQUEST_SAVE)
            }
            "open" -> {
                pendingFiles = result
                val mimes = call.argument<List<String>>("mimes") ?: listOf("*/*")
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    putExtra(Intent.EXTRA_MIME_TYPES, mimes.toTypedArray())
                }
                @Suppress("DEPRECATION")
                startActivityForResult(intent, REQUEST_OPEN)
            }
            else -> result.notImplemented()
        }
    }

    @Deprecated("Activity result API is not used by FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_SAVE && requestCode != REQUEST_OPEN) return
        val result = pendingFiles ?: return
        pendingFiles = null
        val savePath = pendingSavePath
        pendingSavePath = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            result.success(if (requestCode == REQUEST_SAVE) false else null)
            return
        }
        // Copying a large backup must not block the UI thread.
        Thread {
            try {
                val reply: Any? = if (requestCode == REQUEST_SAVE) {
                    val out = try {
                        contentResolver.openOutputStream(uri, "wt")
                    } catch (e: Exception) {
                        contentResolver.openOutputStream(uri, "w")
                    }
                    out?.use { o -> File(savePath!!).inputStream().use { it.copyTo(o) } }
                    out != null
                } else {
                    copyToCache(uri, "restore")
                }
                runOnUiThread { result.success(reply) }
            } catch (e: Exception) {
                runOnUiThread { result.error("file_failed", e.message, null) }
            }
        }.start()
    }

    companion object {
        private const val REQUEST_SAVE = 7101
        private const val REQUEST_OPEN = 7102
    }

    /** Replay video encoding runs on its own thread, one call at a time. */
    private fun onVideoCall(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        videoThread.execute {
            try {
                when (call.method) {
                    "start" -> {
                        encoder?.release()
                        encoder = Mp4Encoder(
                            call.argument<String>("path")!!,
                            call.argument<Int>("width")!!,
                            call.argument<Int>("height")!!,
                            call.argument<Int>("fps")!!,
                            call.argument<Int>("bitrate") ?: 6_000_000,
                        )
                    }
                    "frame" -> encoder!!.addFrame(call.argument<ByteArray>("rgba")!!)
                    "finish" -> {
                        encoder?.finish()
                        encoder = null
                    }
                    "cancel" -> {
                        encoder?.release()
                        encoder = null
                    }
                    else -> {
                        runOnUiThread { result.notImplemented() }
                        return@execute
                    }
                }
                runOnUiThread { result.success(null) }
            } catch (e: Exception) {
                try { encoder?.release() } catch (_: Exception) {}
                encoder = null
                runOnUiThread { result.error("video_failed", e.message, null) }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIncoming(intent)
    }

    /** A GPX/FIT/TCX opened with, or shared to, the app. */
    private fun handleIncoming(intent: Intent?) {
        val uri: Uri = when (intent?.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_STREAM)
                }
            else -> null
        } ?: return
        // Handle it once, not again after a configuration change.
        intent?.action = null
        Thread {
            val path = try {
                copyToCache(uri, "incoming")
            } catch (e: Exception) {
                null
            } ?: return@Thread
            runOnUiThread {
                if (dartReady) incomingChannel?.invokeMethod("file", path)
                else pendingIncoming = path
            }
        }.start()
    }

    private fun displayName(uri: Uri): String? = try {
        contentResolver.query(
            uri, arrayOf(android.provider.OpenableColumns.DISPLAY_NAME), null, null, null,
        )?.use { c -> if (c.moveToFirst()) c.getString(0) else null }
    } catch (e: Exception) {
        null
    } ?: uri.lastPathSegment

    /** Copies [uri] into `<cache>/<folder>/` under its own name. */
    private fun copyToCache(uri: Uri, folder: String): String? {
        val dir = File(cacheDir, folder).apply {
            deleteRecursively()
            mkdirs()
        }
        val name = (displayName(uri) ?: "import").replace(Regex("[/\\\\]"), "_")
        val dest = File(dir, name)
        contentResolver.openInputStream(uri)?.use { input ->
            dest.outputStream().use { input.copyTo(it) }
        }
        return if (dest.exists()) dest.absolutePath else null
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        heartRate?.onPermissionResult(requestCode)
    }
}
