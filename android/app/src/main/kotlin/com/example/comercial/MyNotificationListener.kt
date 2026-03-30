package com.example.comercial

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import android.util.Log

class MyNotificationListener : NotificationListenerService() {

    companion object {
        var eventSink: EventChannel.EventSink? = null
        val queuedNotifications = mutableListOf<HashMap<String, Any?>>()

        fun getActiveNotifications(): List<HashMap<String, Any?>> {
            val service = instance ?: return emptyList()
            val active = service.activeNotifications ?: return emptyList()
            val result = mutableListOf<HashMap<String, Any?>>()

            for (sbn in active) {
                val extras = sbn.notification.extras
                val data = HashMap<String, Any?>()
                data["title"] = extras.getCharSequence("android.title")?.toString() ?: ""
                data["text"] = extras.getCharSequence("android.text")?.toString() ?: ""
                data["package"] = sbn.packageName
                data["time"] = sbn.postTime
                result.add(data)
            }
            return result
        }

        private var instance: MyNotificationListener? = null
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        instance = this
        logExistingNotifications()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val extras = sbn.notification.extras
        val data = HashMap<String, Any?>()
        data["title"] = extras.getCharSequence("android.title")?.toString() ?: ""
        data["text"] = extras.getCharSequence("android.text")?.toString() ?: ""
        data["package"] = sbn.packageName
        data["time"] = sbn.postTime

        eventSink?.success(data) ?: queuedNotifications.add(data)
        Log.d("NotificationListener", "New notification: $data")
    }

    fun logExistingNotifications() {
        val active = activeNotifications ?: return

        for (sbn in active) {
            val extras = sbn.notification.extras
            val data = HashMap<String, Any?>()
            data["title"] = extras.getCharSequence("android.title")?.toString() ?: ""
            data["text"] = extras.getCharSequence("android.text")?.toString() ?: ""
            data["package"] = sbn.packageName
            data["time"] = sbn.postTime

            eventSink?.success(data) ?: queuedNotifications.add(data)
            Log.d("NotificationListener", "Existing notification: $data")
        }
    }
}