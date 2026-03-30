package com.example.comercial

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {

    private val EVENT_CHANNEL = "notifications_stream"
    private val METHOD_CHANNEL = "notification_settings"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // -------------------- EVENT CHANNEL (notifications) --------------------
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
    .setStreamHandler(object : EventChannel.StreamHandler {

        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
            // Assign sink
            MyNotificationListener.eventSink = events

            // Now we can safely log existing notifications
            val service = MyNotificationListener()
            service.logExistingNotifications()
        }

        override fun onCancel(arguments: Any?) {
            MyNotificationListener.eventSink = null
        }
    })

        // -------------------- METHOD CHANNEL (open settings) --------------------
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->

                if (call.method == "openNotificationSettings") {
                    try {
                        val intent = Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("ERROR", "Failed to open settings", e.message)
                    }
                } else {
                    result.notImplemented()
                }
            }

            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "notification_settings")
    .setMethodCallHandler { call, result ->
        when (call.method) {
            "openNotificationSettings" -> {
                try {
                    val intent = Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(null)
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to open settings", e.message)
                }
            }
            "getActiveNotifications" -> {
                val list = MyNotificationListener.getActiveNotifications()
                result.success(list)
            }
            else -> result.notImplemented()
        }
    }
    }
}