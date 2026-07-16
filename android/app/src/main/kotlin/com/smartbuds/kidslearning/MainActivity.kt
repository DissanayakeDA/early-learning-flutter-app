package com.smartbuds.kidslearning

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Debug-only test hook, since UnityHostActivity is not exported:
        //   adb shell am start -n com.smartbuds.kidslearning/.MainActivity --ez launchToysLand true
        val debuggable = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
        if (debuggable && intent?.getBooleanExtra("launchToysLand", false) == true) {
            launchToysLand()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "smartbuds/unity")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "launchToysLand" -> {
                        launchToysLand()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun launchToysLand() {
        startActivity(Intent(this, UnityHostActivity::class.java))
    }
}
