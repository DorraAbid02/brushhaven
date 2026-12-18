package com.coloring.app.coloring_app

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("coloring_studio_prefs", Context.MODE_PRIVATE)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.coloring.app/storage"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getString" -> {
                    val key = call.argument<String>("key")
                    result.success(if (key != null) prefs.getString(key, null) else null)
                }
                "setString" -> {
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (key != null && value != null) {
                        prefs.edit().putString(key, value).commit()
                    }
                    result.success(true)
                }
                "remove" -> {
                    val key = call.argument<String>("key")
                    if (key != null) {
                        prefs.edit().remove(key).apply()
                    }
                    result.success(true)
                }
                "getFilesDir" -> {
                    result.success(filesDir.absolutePath)
                }
                "saveToPhoneGallery" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "BrushHaven_Art.png"
                    if (bytes == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(saveImageToPictures(bytes, fileName))
                }
                "shareArtwork" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "BrushHaven_Art.png"
                    val title = call.argument<String>("title") ?: "BrushHaven Artwork"
                    if (bytes == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(shareImageBytes(bytes, fileName, title))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun saveImageToPictures(bytes: ByteArray, fileName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                    put(
                        MediaStore.Images.Media.RELATIVE_PATH,
                        "${Environment.DIRECTORY_PICTURES}/BrushHaven"
                    )
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                val resolver = contentResolver
                val uri = resolver.insert(
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                    values
                ) ?: return false
                resolver.openOutputStream(uri)?.use { stream ->
                    stream.write(bytes)
                    stream.flush()
                } ?: return false
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
                true
            } else {
                @Suppress("DEPRECATION")
                val picturesDir = Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_PICTURES
                )
                val targetDir = File(picturesDir, "BrushHaven")
                if (!targetDir.exists()) {
                    targetDir.mkdirs()
                }
                val targetFile = File(targetDir, fileName)
                FileOutputStream(targetFile).use { stream ->
                    stream.write(bytes)
                    stream.flush()
                }
                MediaScannerConnection.scanFile(
                    this,
                    arrayOf(targetFile.absolutePath),
                    arrayOf("image/png"),
                    null
                )
                true
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun shareImageBytes(
        bytes: ByteArray,
        fileName: String,
        title: String
    ): Boolean {
        return try {
            val sharedDir = File(cacheDir, "shared_art")
            if (!sharedDir.exists()) {
                sharedDir.mkdirs()
            }
            val outFile = File(sharedDir, fileName)
            FileOutputStream(outFile).use { stream ->
                stream.write(bytes)
                stream.flush()
            }
            val contentUri = FileProvider.getUriForFile(
                this,
                "${packageName}.fileprovider",
                outFile
            )
            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, contentUri)
                putExtra(Intent.EXTRA_SUBJECT, title)
                putExtra(Intent.EXTRA_TEXT, "Created in BrushHaven")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            val chooser = Intent.createChooser(sendIntent, "Send $title")
            chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(chooser)
            true
        } catch (_: Exception) {
            false
        }
    }
}
