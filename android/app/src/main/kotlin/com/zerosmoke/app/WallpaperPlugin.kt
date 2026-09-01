package com.zerosmoke.app

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.IOException

class WallpaperPlugin : FlutterPlugin, MethodCallHandler {
    private var channel: MethodChannel? = null
    private var context: android.content.Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.zerosmoke.app/wallpaper")
        channel?.setMethodCallHandler(this)
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "setWallpaper" -> {
                val imageBytes = call.argument<ByteArray>("imageBytes")
                val applyToLockScreen = call.argument<Boolean>("applyToLockScreen") ?: true
                val applyToHomeScreen = call.argument<Boolean>("applyToHomeScreen") ?: false

                if (imageBytes != null) {
                    val success = setWallpaper(imageBytes, applyToLockScreen, applyToHomeScreen)
                    if (success) {
                        result.success(true)
                    } else {
                        result.error("UNAVAILABLE", "Could not set wallpaper", null)
                    }
                } else {
                    result.error("INVALID_ARGUMENT", "Image bytes were null", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun setWallpaper(imageBytes: ByteArray, applyToLockScreen: Boolean, applyToHomeScreen: Boolean): Boolean {
        val currentContext = context ?: return false
        val wallpaperManager = WallpaperManager.getInstance(currentContext)
        val bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size) ?: return false

        var flags = 0
        if (applyToLockScreen) flags = flags or WallpaperManager.FLAG_LOCK
        if (applyToHomeScreen) flags = flags or WallpaperManager.FLAG_SYSTEM

        if (flags == 0) return true // Should be handled by Flutter side, but safe check

        return try {
            wallpaperManager.setBitmap(bitmap, null, true, flags)
            true
        } catch (e: IOException) {
            e.printStackTrace()
            false
        }
    }
}
