package com.driveos.launcher

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "driveos/apps").setMethodCallHandler { call, result ->
      if (call.method == "launchApp") {
        val pkg = call.argument<String>("packageName")
        if (pkg.isNullOrBlank()) { result.error("BAD_PACKAGE", "Package ID is empty", null); return@setMethodCallHandler }
        val intent: Intent? = packageManager.getLaunchIntentForPackage(pkg)
        if (intent == null) result.error("NOT_FOUND", "App not installed or not launchable", null)
        else { intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK); startActivity(intent); result.success(true) }
      } else result.notImplemented()
    }
  }
}
