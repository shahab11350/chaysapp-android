package com.shahab.shahab_studio

import android.os.Environment
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.shahab.shahab_studio/storage"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDocumentsDirectory" -> {
                    val directory = getExternalFilesDir(Environment.DIRECTORY_DOCUMENTS)
                        ?: applicationContext.filesDir
                    result.success(directory.absolutePath)
                }
                else -> result.notImplemented()
            }
        }
    }
}
