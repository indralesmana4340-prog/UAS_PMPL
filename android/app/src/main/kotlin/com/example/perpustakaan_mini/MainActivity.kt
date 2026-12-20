package com.example.perpustakaan_mini

import android.content.Context
import android.os.BatteryManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBatteryLevel" -> getBatteryLevel(result)
                "vibrateDevice" -> vibrateDevice(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun getBatteryLevel(result: MethodChannel.Result) {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as? BatteryManager
        if (batteryManager == null) {
            result.error("UNAVAILABLE", "Battery information is unavailable.", null)
            return
        }

        val batteryLevel = batteryManager.getIntProperty(
            BatteryManager.BATTERY_PROPERTY_CAPACITY,
        )
        if (batteryLevel !in 0..100) {
            result.error("UNAVAILABLE", "Battery level is unavailable.", null)
            return
        }

        result.success(batteryLevel)
    }

    private fun vibrateDevice(result: MethodChannel.Result) {
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        if (vibrator == null || !vibrator.hasVibrator()) {
            result.error("UNAVAILABLE", "This device does not support vibration.", null)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(
                VibrationEffect.createOneShot(
                    VIBRATION_DURATION_MILLIS,
                    VibrationEffect.DEFAULT_AMPLITUDE,
                ),
            )
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(VIBRATION_DURATION_MILLIS)
        }
        result.success(null)
    }

    companion object {
        private const val CHANNEL_NAME =
            "com.nim2411500034.perpustakaan_mini/native"
        private const val VIBRATION_DURATION_MILLIS = 100L
    }
}
