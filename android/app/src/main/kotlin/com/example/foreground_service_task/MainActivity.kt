package com.example.foreground_service_task

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.foreground_service_task/service"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setServiceRunning" -> {
                    val isRunning = call.argument<Boolean>("isRunning") ?: false
                    setServiceRunningState(isRunning)
                    result.success(null)
                }
                "getServiceRunning" -> {
                    result.success(getServiceRunningState())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun setServiceRunningState(isRunning: Boolean) {
        val prefs = getSharedPreferences("overlay_service_prefs", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("service_was_running", isRunning).apply()
    }

    private fun getServiceRunningState(): Boolean {
        val prefs = getSharedPreferences("overlay_service_prefs", Context.MODE_PRIVATE)
        return prefs.getBoolean("service_was_running", false)
    }
}
