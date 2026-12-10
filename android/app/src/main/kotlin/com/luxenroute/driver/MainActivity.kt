package com.luxenroute.driver

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

// FlutterFragmentActivity: the Stripe SDK needs the support fragment manager.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_INFO_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    SIGNING_CERT_SHA1 -> result.success(signingCertSha1())
                    else -> result.notImplemented()
                }
            }
    }

    /// SHA-1 of the signing certificate as uppercase hex without colons, the
    /// format Google expects in `X-Android-Cert`. Null if it can't be read.
    private fun signingCertSha1(): String? = try {
        val cert = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val info = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES,
            ).signingInfo
            if (info?.hasMultipleSigners() == true) {
                info.apkContentsSigners?.firstOrNull()
            } else {
                info?.signingCertificateHistory?.firstOrNull()
            }
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
                .signatures?.firstOrNull()
        }
        cert?.let { signature ->
            MessageDigest.getInstance("SHA-1").digest(signature.toByteArray())
                .joinToString("") { "%02X".format(it) }
        }
    } catch (_: Exception) {
        null
    }

    private companion object {
        const val APP_INFO_CHANNEL = "com.luxenroute.driver/app_info"
        const val SIGNING_CERT_SHA1 = "signingCertSha1"
    }
}
