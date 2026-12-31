package com.koinonia.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.GeneralSecurityException

/** The question for the fingerprint needs a FragmentActivity. */
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val guard = LockGuard(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.koinonia.app/lock")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "remember" -> result.success(guard.remember().let { true })
                        "changed" -> result.success(guard.changed())
                        "forget" -> result.success(guard.forget().let { true })
                        else -> result.notImplemented()
                    }
                } catch (failed: GeneralSecurityException) {
                    result.error("LOCK", failed.javaClass.simpleName, null)
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Without a channel of its own, Android delivers the notices in silence.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("avisos", "Avisos", NotificationManager.IMPORTANCE_HIGH),
            )
        }
    }
}
