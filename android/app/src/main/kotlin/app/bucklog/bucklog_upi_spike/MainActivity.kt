package app.bucklog.bucklog_upi_spike

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Spike-only UPI bridge. Launches the UPI link with startActivityForResult so
 * we can record whatever each UPI app sends back. The real app will ignore
 * this result (Architecture Plan: it is unreliable) and always ask the user.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "bucklog/upi"
    private val requestCode = 4711
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "installedUpiApps" -> result.success(installedUpiApps())
                    "launch" -> launch(
                        call.argument<String>("link")!!,
                        call.argument<String>("package"),
                        result,
                    )
                    else -> result.notImplemented()
                }
            }
    }

    /** Every app that answers upi://pay. Needs the <queries> entry in the manifest. */
    private fun installedUpiApps(): List<Map<String, String>> {
        val probe = Intent(Intent.ACTION_VIEW, Uri.parse("upi://pay"))
        val infos = if (Build.VERSION.SDK_INT >= 33) {
            packageManager.queryIntentActivities(probe, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(probe, 0)
        }
        return infos.map {
            val pkg = it.activityInfo.packageName
            val version = try {
                packageManager.getPackageInfo(pkg, 0).versionName ?: ""
            } catch (e: Exception) { "" }
            mapOf(
                "package" to pkg,
                "label" to it.loadLabel(packageManager).toString(),
                "version" to version,
            )
        }.distinctBy { it["package"] }
    }

    private fun launch(link: String, pkg: String?, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "A UPI app is already open", null)
            return
        }
        // Uri.parse keeps the string as-is: no re-encoding of the QR text.
        val view = Intent(Intent.ACTION_VIEW, Uri.parse(link))
        val intent = if (pkg == null) {
            Intent.createChooser(view, "Pay with")
        } else {
            view.setPackage(pkg)
        }
        try {
            pending = result
            startActivityForResult(intent, requestCode)
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.error("not_found", "That UPI app isn't installed or can't open this link", e.message)
        } catch (e: Exception) {
            pending = null
            result.error("launch_failed", e.toString(), null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(code: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(code, resultCode, data)
        if (code != requestCode) return
        val extras = mutableMapOf<String, String>()
        data?.extras?.let { b ->
            for (k in b.keySet()) {
                @Suppress("DEPRECATION")
                extras[k] = b.get(k)?.toString() ?: "null"
            }
        }
        val out = mapOf(
            "resultCode" to when (resultCode) {
                Activity.RESULT_OK -> "RESULT_OK"
                Activity.RESULT_CANCELED -> "RESULT_CANCELED"
                else -> resultCode.toString()
            },
            "hasData" to (data != null),
            "dataUri" to (data?.dataString ?: ""),
            "extras" to extras,
        )
        pending?.success(out)
        pending = null
    }
}
