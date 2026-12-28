package com.doinikhisab.doinik_hisab

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.doinikhisab/native"
    private val DATA_FILE = "doinik_hisab_data.json"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "loadData" -> {
                        try {
                            val file = File(filesDir, DATA_FILE)
                            if (file.exists()) {
                                result.success(file.readText(Charsets.UTF_8))
                            } else {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("LOAD_ERROR", e.localizedMessage, null)
                        }
                    }

                    "saveData" -> {
                        try {
                            val json = call.argument<String>("json") ?: ""
                            val tmpFile = File(filesDir, "$DATA_FILE.tmp")
                            val targetFile = File(filesDir, DATA_FILE)
                            tmpFile.writeText(json, Charsets.UTF_8)
                            if (targetFile.exists()) {
                                targetFile.delete()
                            }
                            if (!tmpFile.renameTo(targetFile)) {
                                targetFile.writeText(json, Charsets.UTF_8)
                                tmpFile.delete()
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SAVE_ERROR", e.localizedMessage, null)
                        }
                    }

                    "shareText" -> {
                        try {
                            val text = call.argument<String>("text") ?: ""
                            val subject = call.argument<String>("subject") ?: "দৈনিক হিসাব রিপোর্ট"
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            val chooser = Intent.createChooser(intent, subject)
                            chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(chooser)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", e.localizedMessage, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
