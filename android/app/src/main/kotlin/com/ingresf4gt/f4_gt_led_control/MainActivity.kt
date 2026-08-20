package com.ingresf4gt.f4_gt_led_control

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Talks to the framework's PackageManager to list launchable apps for the
/// trigger "Launch app" action — this needs no root, just the MAIN/LAUNCHER
/// `<queries>` declared in the manifest, and gives us real display labels
/// that plain root shell (`pm list packages`) can't.
class MainActivity : FlutterActivity() {
    private val channel = "f4gt/apps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            if (call.method == "listLaunchableApps") {
                result.success(listLaunchableApps())
            } else {
                result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun listLaunchableApps(): List<Map<String, String>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).addCategory(Intent.CATEGORY_LAUNCHER)
        val apps = pm.queryIntentActivities(intent, 0)
            .mapNotNull { info ->
                val pkg = info.activityInfo?.packageName ?: return@mapNotNull null
                val label = info.loadLabel(pm)?.toString() ?: pkg
                mapOf("label" to label, "package" to pkg)
            }
            .distinctBy { it["package"] }
            .sortedBy { it["label"]?.lowercase() }
        return apps
    }
}
