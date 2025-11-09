package com.example.foreground_service_task

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import com.pravera.flutter_foreground_task.service.ForegroundService

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            "android.intent.action.QUICKBOOT_POWERON" -> {
                Log.d("BootReceiver", "Device booted, checking service status")

                // Check if service was running before reboot
                val prefs = context.getSharedPreferences("overlay_service_prefs", Context.MODE_PRIVATE)
                val wasRunning = prefs.getBoolean("service_was_running", false)

                if (wasRunning) {
                    Log.d("BootReceiver", "Restarting service after boot")
                    restartService(context)
                }
            }
        }
    }

    private fun restartService(context: Context) {
        try {
            val serviceIntent = Intent(context, ForegroundService::class.java).apply {
                action = "restart"
            }
            context.startForegroundService(serviceIntent)
        } catch (e: Exception) {
            Log.e("BootReceiver", "Failed to restart service: ${e.message}")
        }
    }
}
