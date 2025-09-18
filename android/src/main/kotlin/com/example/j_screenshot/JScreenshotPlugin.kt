package com.example.j_screenshot

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.view.WindowManager.LayoutParams
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding

/** JScreenshotPlugin */
class JScreenshotPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private lateinit var channel: MethodChannel

    private lateinit var activity: Activity

    private lateinit var handler: Handler

    private var detector: ScreenshotDetector? = null

    private var applicationContext: Context? = null

    private var lastScreenshotName: String? = null

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        onAttachedToEngine(
            flutterPluginBinding.applicationContext,
            flutterPluginBinding.binaryMessenger
        )
    }

    private fun onAttachedToEngine(applicationContext: Context, messenger: BinaryMessenger) {
        this.applicationContext = applicationContext
        channel = MethodChannel(messenger, "j_screenshot")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        if (call.method == "initialize") {
            handler = Handler(Looper.getMainLooper())
            detector = applicationContext?.let {
                ScreenshotDetector(it) { screenshotName: String ->
                    if (screenshotName != lastScreenshotName) {
                        lastScreenshotName = screenshotName
                        handler.post {
                            channel.invokeMethod(
                                "onCallback",
                                null
                            )
                        }
                    }
                }
            }

            detector?.start()
            result.success("initialize")
        } else if (call.method == "dispose") {
            detector?.stop()
            detector = null
            lastScreenshotName = null
            result.success("dispose")
        } else if (call.method == "screenshotOff") {
            val value: Boolean = screenshotOff()
            result.success(value)
        } else if (call.method == "screenshotOn") {
            val value: Boolean = screenshotOn()
            result.success(value)
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromActivity() {}

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity;
    }

    override fun onDetachedFromActivityForConfigChanges() {}

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = null
        channel.setMethodCallHandler(null)
    }

    private fun screenshotOff(): Boolean {
        try {
            activity.window.addFlags(LayoutParams.FLAG_SECURE)
            return true
        } catch (e: Exception) {
            return false
        }
    }

    private fun screenshotOn() : Boolean{
        try {
            activity.window.clearFlags(LayoutParams.FLAG_SECURE)
            return true
        } catch (e: Exception) {
            return false
        }
    }
}
