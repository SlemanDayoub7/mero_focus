package com.sleman.miro_focus

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // The app's exit flow lives in Dart; this channel only performs the one
        // action Dart cannot express: send the task to the background without
        // finishing the activity, so the timer service and the floating window
        // stay alive.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mero_focus/lifecycle"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "moveToBackground" -> {
                    moveTaskToBack(true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
