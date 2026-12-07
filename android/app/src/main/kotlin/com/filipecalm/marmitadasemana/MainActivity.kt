package com.filipecalm.marmitadasemana

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "almeidatech/privacy")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.almeidatech.online/marmita-da-semana")))
                        result.success(null)
                    } catch (error: android.content.ActivityNotFoundException) {
                        result.error("NO_BROWSER", "Nenhum navegador disponível", null)
                    }
                } else result.notImplemented()
            }
    }
}