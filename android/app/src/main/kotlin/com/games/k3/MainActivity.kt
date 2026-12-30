package com.games.k3

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Build
import android.content.pm.PackageManager
import android.Manifest

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "k3/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "lightMode") {
                    val memory = getSystemService(android.app.ActivityManager::class.java)
                    result.success(memory.isLowRamDevice || memory.memoryClass <= 128 || Build.VERSION.SDK_INT <= 27)
                } else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "k3/reminders")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(DailyReminder.active(this))
                    "claimed" -> {
                        DailyReminder.claimed(this, (call.arguments as Number).toLong())
                        result.success(null)
                    }
                    "toggle" -> {
                        val on = call.arguments == true
                        if (on && Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            if (pending != null) {
                                result.error("busy", "Permintaan izin masih berlangsung", null)
                            } else {
                                pending = result
                                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 730)
                            }
                        } else result.success(DailyReminder.toggle(this, on))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 730) {
            pending?.success(DailyReminder.toggle(this, grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED))
            pending = null
        }
    }
}

