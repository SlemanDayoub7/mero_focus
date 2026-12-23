package com.sleman.mero_focus

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var backupStorageChannel: BackupStorageChannel? = null

    @Suppress("DEPRECATION")
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        backupStorageChannel = BackupStorageChannel(
            this,
            flutterEngine.dartExecutor.binaryMessenger
        )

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

        // Installed version for the About card. Kept native so the app does not
        // depend on a plugin whose Kotlin build cache breaks when the Pub cache
        // and the project sit on different Windows drives.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mero_focus/app_info"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAppInfo" -> {
                    val packageInfo = packageManager.getPackageInfo(packageName, 0)
                    val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        packageInfo.longVersionCode
                    } else {
                        @Suppress("DEPRECATION")
                        packageInfo.versionCode.toLong()
                    }
                    // Flutter's --split-per-abi adds an ABI prefix in thousands
                    // (armv7 1xxx, arm64 2xxx, x86_64 4xxx) to versionCode. The
                    // update manifest publishes the base build number, so strip
                    // that prefix before comparing.
                    val build = (versionCode % 1000).toString()
                    result.success(
                        mapOf(
                            "version" to (packageInfo.versionName ?: ""),
                            "build" to build,
                            "abis" to Build.SUPPORTED_ABIS.toList()
                        )
                    )
                }
                else -> result.notImplemented()
            }
        }

        // External links from the About page open in the user's browser.
        // Dart builds the https URLs; native only handles the intent.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mero_focus/external_links"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                        result.success(true)
                    } catch (e: ActivityNotFoundException) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        backupStorageChannel?.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        backupStorageChannel?.dispose()
        backupStorageChannel = null
        super.onDestroy()
    }
}
