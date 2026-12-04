// android/app/src/main/kotlin/com/marotoweb/kmemo/MainActivity.kt
package com.marotoweb.kmemo

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import java.io.File
import java.io.IOException
import java.util.UUID
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private companion object {
        const val CHANNEL = "com.marotoweb.kmemo/widget"
        const val SHARED_TEXT_KEY = "kmemo.shared_text"
        const val SHARED_IMAGES_KEY = "kmemo.shared_images"
        const val SHARED_IMAGES_TEXT_KEY = "kmemo.shared_images_text"

        /** Folder under the app cache that receives the shared images. */
        const val SHARED_IMAGES_DIR = "shared_images"

        /** A share can carry a few photos, not a photo library. */
        const val MAX_SHARED_IMAGES = 10
        const val MAX_SHARED_IMAGE_BYTES = 50L * 1024 * 1024
        const val MAX_SHARED_IMAGE_TOTAL_BYTES = 100L * 1024 * 1024
    }

    private var pendingNoteUuid: String? = null
    private var pendingCreateNote: Boolean = false
    private lateinit var sharedChannel: MethodChannel

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        sharedChannel = MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL)
        sharedChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getPendingNoteUuid" -> {
                    val uuid = pendingNoteUuid
                    if (uuid != null && uuid.isNotEmpty()) {
                        // Clear both copies, otherwise the next cold start
                        // reopens the note that was just handed to Flutter.
                        clearPendingNoteUuid()
                        Log.d("WIDGET_DEBUG", "getPendingNoteUuid: returning $uuid")
                        result.success(uuid)
                    } else {
                        // Fallback: try reading from SharedPreferences
                        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                        val savedUuid = prefs.getString("flutter.clicked_note_uuid", null)
                        if (savedUuid != null && savedUuid.isNotEmpty()) {
                            prefs.edit().putString("flutter.clicked_note_uuid", "").apply()
                            Log.d("WIDGET_DEBUG", "getPendingNoteUuid: returning from prefs $savedUuid")
                            result.success(savedUuid)
                        } else {
                            Log.d("WIDGET_DEBUG", "getPendingNoteUuid: no pending UUID")
                            result.success(null)
                        }
                    }
                }
                "getCreateNoteFlag" -> {
                    val flag = pendingCreateNote
                    if (flag) {
                        pendingCreateNote = false
                        Log.d("WIDGET_DEBUG", "getCreateNoteFlag: returning true")
                        result.success(true)
                    } else {
                        // Fallback: try reading from SharedPreferences
                        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                        val savedFlag = prefs.getBoolean("flutter.create_new_note", false)
                        if (savedFlag) {
                            prefs.edit().putBoolean("flutter.create_new_note", false).apply()
                            Log.d("WIDGET_DEBUG", "getCreateNoteFlag: returning from prefs true")
                            result.success(true)
                        } else {
                            Log.d("WIDGET_DEBUG", "getCreateNoteFlag: no pending create note flag")
                            result.success(false)
                        }
                    }
                }
                "onSharedTextReceived" -> {
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        Log.d("WIDGET_DEBUG", "=== MainActivity.onCreate ===")
        Log.d("WIDGET_DEBUG", "Intent action: ${intent.action}")
        Log.d("WIDGET_DEBUG", "Intent data: ${intent.data}")
        Log.d("WIDGET_DEBUG", "Intent note_uuid: ${intent.getStringExtra("note_uuid")}")
        // A re-created activity (rotation, process death, back from background)
        // receives the same intent again. Handling it twice would reopen the
        // note the widget launched, so only a fresh start is handled.
        if (savedInstanceState == null) {
            handleWidgetIntent(intent)
            handleSharedTextIntent(intent)
            handleSharedImagesIntent(intent)
        }
    }

    override fun onStop() {
        super.onStop()
        // The app is leaving the foreground: drop any pending widget record so
        // the note that was already shown is not reopened on the next start.
        clearPendingNoteUuid()
    }

    /**
     * Forgets the note uuid queued by the widget (both the in-memory value and
     * the SharedPreferences copy used as a cold-start fallback).
     */
    private fun clearPendingNoteUuid() {
        pendingNoteUuid = null
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        val saved = prefs.getString("flutter.clicked_note_uuid", null)
        if (!saved.isNullOrEmpty()) {
            prefs.edit().putString("flutter.clicked_note_uuid", "").apply()
            Log.d("WIDGET_DEBUG", "clearPendingNoteUuid: cleared $saved")
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        Log.d("WIDGET_DEBUG", "=== MainActivity.onNewIntent ===")
        Log.d("WIDGET_DEBUG", "Intent action: ${intent.action}")
        Log.d("WIDGET_DEBUG", "Intent data: ${intent.data}")
        Log.d("WIDGET_DEBUG", "Intent note_uuid: ${intent.getStringExtra("note_uuid")}")
        handleWidgetIntent(intent)
        handleSharedTextIntent(intent)
        handleSharedImagesIntent(intent)
    }

    private fun handleWidgetIntent(intent: Intent?) {
        intent?.let {
            val uuid = it.getStringExtra("note_uuid")
            val data = it.data
            val action = it.action
            Log.d("WIDGET_DEBUG", "handleWidgetIntent: action=$action, data=$data, uuid=$uuid")
            
            if (it.getBooleanExtra("open_home", false)) {
                // The "See more" row of the widget: bring the home screen to
                // the front instead of a note. Without an engine yet (cold
                // start) the app opens on the home screen anyway.
                Log.d("WIDGET_DEBUG", "Open home requested")
                try {
                    if (::sharedChannel.isInitialized) {
                        sharedChannel.invokeMethod("openHome", null)
                    }
                } catch (e: Exception) {
                    Log.d("WIDGET_DEBUG", "Failed to invoke openHome: ${e.message}")
                }
                return
            }

            if (action == "ACTION_CREATE_NOTE") {
                Log.d("WIDGET_DEBUG", "Create note action detected")
                pendingCreateNote = true
                val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                prefs.edit().putBoolean("flutter.create_new_note", true).apply()
                try {
                    if (::sharedChannel.isInitialized) {
                        sharedChannel.invokeMethod("createNewNote", null)
                    }
                } catch (e: Exception) {
                    Log.d("WIDGET_DEBUG", "Failed to invoke createNewNote: ${e.message}")
                }
                return
            }
            
            // Extract the UUID from the extra or the data URI
            var resolvedUuid: String? = uuid
            if (resolvedUuid.isNullOrEmpty() && data != null && data.scheme == "kmemo" && data.host == "note") {
                val pathSegments = data.pathSegments
                Log.d("WIDGET_DEBUG", "pathSegments: $pathSegments")
                if (pathSegments.size >= 2 && pathSegments[0] == "") {
                    resolvedUuid = pathSegments[1]
                    Log.d("WIDGET_DEBUG", "Extracted UUID from path[1]: $resolvedUuid")
                } else if (pathSegments.size >= 1) {
                    resolvedUuid = pathSegments[0]
                    Log.d("WIDGET_DEBUG", "Extracted UUID from path[0]: $resolvedUuid")
                }
            }
            
            if (!resolvedUuid.isNullOrEmpty()) {
                Log.d("WIDGET_DEBUG", "Saving UUID to instance variable: $resolvedUuid")
                pendingNoteUuid = resolvedUuid
                // Also save to SharedPreferences for persistence
                val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                prefs.edit().putString("flutter.clicked_note_uuid", resolvedUuid).apply()
                Log.d("WIDGET_DEBUG", "UUID saved successfully: $resolvedUuid")
                // Notify Flutter directly via MethodChannel (if the engine is available)
                try {
                    if (::sharedChannel.isInitialized) {
                        sharedChannel.invokeMethod("openNote", resolvedUuid)
                    } else {
                        Log.d("WIDGET_DEBUG", "sharedChannel not initialized yet - UUID saved to prefs for later retrieval")
                    }
                } catch (e: Exception) {
                    Log.d("WIDGET_DEBUG", "Failed to invoke openNote: ${e.message}")
                }
            } else {
                Log.d("WIDGET_DEBUG", "No UUID found in intent")
            }
        }
    }

    /**
     * Copies the images of a share to the app cache and tells Flutter about
     * them.
     *
     * The content URIs and their bytes come from another app, so they are
     * treated as untrusted: only shares with an image MIME type are read, at most
     * [MAX_SHARED_IMAGES] files, with a per-file and a total byte limit, and
     * every file goes to a random name inside the app private cache. The
     * extension is neutral because the bytes are validated by the image
     * pipeline after this point (JPEG or PNG only, size and pixel limits).
     */
    private fun handleSharedImagesIntent(intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) {
            return
        }
        val type = intent.type ?: return
        if (!type.startsWith("image/")) return

        val uris = LinkedHashSet<Uri>()
        if (action == Intent.ACTION_SEND) {
            val stream = if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(Intent.EXTRA_STREAM)
            }
            stream?.let { uris.add(it) }
        } else {
            val streams = if (Build.VERSION.SDK_INT >= 33) {
                intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM)
            }
            streams?.forEach { uris.add(it) }
        }
        // Some senders only set the clip data.
        intent.clipData?.let { clip ->
            for (index in 0 until clip.itemCount) {
                clip.getItemAt(index).uri?.let { uris.add(it) }
            }
        }
        if (uris.isEmpty()) return

        val dir = File(cacheDir, SHARED_IMAGES_DIR)
        // A new share starts from an empty folder; anything left from an
        // earlier one was already imported or abandoned.
        dir.listFiles()?.forEach { it.delete() }
        if (!dir.exists() && !dir.mkdirs()) return

        val saved = mutableListOf<String>()
        var total = 0L
        for (uri in uris.take(MAX_SHARED_IMAGES)) {
            val target = File(dir, "${UUID.randomUUID()}.img")
            var copied = 0L
            try {
                val input = contentResolver.openInputStream(uri) ?: continue
                input.use { source ->
                    target.outputStream().use { output ->
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            val read = source.read(buffer)
                            if (read <= 0) break
                            copied += read
                            if (copied > MAX_SHARED_IMAGE_BYTES ||
                                total + copied > MAX_SHARED_IMAGE_TOTAL_BYTES
                            ) {
                                throw IOException("shared image too large")
                            }
                            output.write(buffer, 0, read)
                        }
                    }
                }
                if (copied == 0L) {
                    target.delete()
                    continue
                }
                total += copied
                saved.add(target.absolutePath)
            } catch (e: Exception) {
                target.delete()
                // Never log the content or the URI itself.
                Log.d("SHARE_DEBUG", "shared image skipped: ${e.javaClass.simpleName}")
            }
        }
        if (saved.isEmpty()) return

        val caption = intent.getStringExtra(Intent.EXTRA_TEXT) ?: ""
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        // commit() and not apply(): Flutter reads the values right after the
        // method call and must see them on disk.
        prefs.edit()
            .putString("flutter.$SHARED_IMAGES_KEY", saved.joinToString("\n"))
            .putString("flutter.$SHARED_IMAGES_TEXT_KEY", caption)
            .commit()
        Log.d("SHARE_DEBUG", "shared images saved: ${saved.size}")
        sharedChannel.invokeMethod("onSharedImagesReceived", null)
    }

    private fun handleSharedTextIntent(intent: Intent?) {
        intent?.let {
            val action = it.action
            val type = it.type
            Log.d("SHARE_DEBUG", "handleSharedTextIntent: action=$action, type=$type")
            if (Intent.ACTION_SEND == action && type != null && type == "text/plain") {
                val sharedText = it.getStringExtra(Intent.EXTRA_TEXT)
                val sharedSubject = it.getStringExtra(Intent.EXTRA_SUBJECT)
                Log.d("SHARE_DEBUG", "Shared text: $sharedText, subject: $sharedSubject")
                if (sharedText.isNullOrEmpty() && sharedSubject.isNullOrEmpty()) return
                val content = if (sharedText.isNullOrEmpty()) sharedSubject else sharedText
                val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                prefs.edit().putString("flutter.$SHARED_TEXT_KEY", content).apply()
                Log.d("SHARE_DEBUG", "Shared text saved to SharedPreferences: $content")
                // Notify Flutter that new shared text is available
                sharedChannel.invokeMethod("onSharedTextReceived", null)
            }
        }
    }
}
