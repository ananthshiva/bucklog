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
                    "openApp" -> openApp(call.argument<String>("package")!!, result)
                    else -> result.notImplemented()
                }
            }
    }

    private val knownUpiPackages = listOf(
        "com.google.android.apps.nbu.paisa.user", // GPay
        "com.phonepe.app",
        "net.one97.paytm",
        "in.org.npci.upiapp", // BHIM
    )

    private fun query(intent: Intent): List<android.content.pm.ResolveInfo> =
        if (Build.VERSION.SDK_INT >= 33) {
            packageManager.queryIntentActivities(
                intent, PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_ALL.toLong()))
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
        }

    private fun packageVersion(pkg: String): String? = try {
        if (Build.VERSION.SDK_INT >= 33) {
            packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0)).versionName ?: ""
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(pkg, 0).versionName ?: ""
        }
    } catch (e: PackageManager.NameNotFoundException) { null }

    private fun labelOf(pkg: String): String = try {
        packageManager.getApplicationLabel(packageManager.getApplicationInfo(pkg, 0)).toString()
    } catch (e: Exception) { pkg }

    /**
     * UPI apps on the phone, found two ways and merged:
     *  - apps whose activities answer a upi://pay link (needs the <queries> intent), and
     *  - the known UPI apps looked up by package name (needs the <queries> package entries).
     * Each row says which way found it, to diagnose detection on real phones.
     */
    private fun installedUpiApps(): List<Map<String, Any>> {
        val byLink = linkedSetOf<String>()
        for (probe in listOf("upi://pay?pa=test@upi&pn=Test&am=1.00&cu=INR", "upi://pay")) {
            val i = Intent(Intent.ACTION_VIEW, Uri.parse(probe)).addCategory(Intent.CATEGORY_BROWSABLE)
            query(i).forEach { byLink.add(it.activityInfo.packageName) }
            query(Intent(Intent.ACTION_VIEW, Uri.parse(probe))).forEach { byLink.add(it.activityInfo.packageName) }
        }
        val byPackage = knownUpiPackages.filter { packageVersion(it) != null }
        return (byPackage + byLink).distinct().map { pkg ->
            mapOf(
                "package" to pkg,
                "label" to labelOf(pkg),
                "version" to (packageVersion(pkg) ?: ""),
                "opensUpiLinks" to byLink.contains(pkg),
                "foundByPackage" to byPackage.contains(pkg),
            )
        }
    }

    /**
     * Fallback for QRs the UPI app refuses when handed a link: just open the
     * app normally, so the user can pay with its own scanner or by UPI ID.
     */
    private fun openApp(pkg: String, result: MethodChannel.Result) {
        val intent = packageManager.getLaunchIntentForPackage(pkg)
        if (intent == null) {
            result.error("not_found", "That UPI app isn't installed", null)
            return
        }
        if (pending != null) {
            result.error("busy", "A UPI app is already open", null)
            return
        }
        try {
            pending = result
            startActivityForResult(intent, requestCode)
        } catch (e: Exception) {
            pending = null
            result.error("launch_failed", e.toString(), null)
        }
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
