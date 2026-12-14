package org.paracalc.para_calc

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("calculator", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "para_calc/weight")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getString("kg", null))
                    "save" -> {
                        prefs.edit().putString("kg", call.arguments as String?).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
