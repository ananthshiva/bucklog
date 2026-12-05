package app.bucklog

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * Platform side of Bucklog.
 *
 * `bucklog/upi`: finds installed UPI apps and opens them, either with a
 * upi://pay link or on their home screen (the fallback). The call completes
 * when the person comes back. The UPI app's own result is passed through for
 * diagnostics only; the app always asks the person whether it went through.
 *
 * `bucklog/window`: hides the app's content in the recent-apps view while
 * app lock is on.
 */
class MainActivity : FlutterFragmentActivity() {
    private val upiRequestCode = 4711
    private var pending: MethodChannel.Result? = null

    private val knownUpiPackages = listOf(
        "com.google.android.apps.nbu.paisa.user", // GPay
        "com.phonepe.app",
        "net.one97.paytm",
        "in.org.npci.upiapp", // BHIM
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "bucklog/upi").setMethodCallHandler { call, result ->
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
        MethodChannel(messenger, "bucklog/window").setMethodCallHandler { call, result ->
            when (call.method) {
                "setSecure" -> {
                    setSecure(call.argument<Boolean>("secure") ?: false)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun setSecure(secure: Boolean) {
        if (Build.VERSION.SDK_INT >= 33) {
            setRecentsScreenshotEnabled(!secure)
        } else if (secure) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private fun query(intent: Intent): List<ResolveInfo> =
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
    } catch (e: PackageManager.NameNotFoundException) {
        null
    }

    private fun labelOf(pkg: String): String = try {
        packageManager.getApplicationLabel(packageManager.getApplicationInfo(pkg, 0)).toString()
    } catch (e: Exception) {
        pkg
    }

    private fun iconPng(pkg: String): ByteArray? = try {
        val d = packageManager.getApplicationIcon(pkg)
        val size = 96
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        d.setBounds(0, 0, size, size)
        d.draw(canvas)
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        bmp.recycle()
        out.toByteArray()
    } catch (e: Exception) {
        null
    }

    /**
     * UPI apps on the phone: apps that answer a upi://pay link (needs the
     * <queries> intent) merged with the known UPI apps found by package name
     * (needs the <queries> package entries; some apps' link filters differ).
     */
    private fun installedUpiApps(): List<Map<String, Any?>> {
        val byLink = linkedSetOf<String>()
        for (probe in listOf("upi://pay?pa=test@upi&pn=Test&am=1.00&cu=INR", "upi://pay")) {
            val uri = Uri.parse(probe)
            query(Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE))
                .forEach { byLink.add(it.activityInfo.packageName) }
            query(Intent(Intent.ACTION_VIEW, uri)).forEach { byLink.add(it.activityInfo.packageName) }
        }
        byLink.remove(packageName)
        val byPackage = knownUpiPackages.filter { packageVersion(it) != null }
        return (byPackage + byLink).distinct().map { pkg ->
            mapOf(
                "package" to pkg,
                "label" to labelOf(pkg),
                "version" to (packageVersion(pkg) ?: ""),
                "icon" to iconPng(pkg),
                "opensUpiLinks" to byLink.contains(pkg),
            )
        }
    }

    private fun startForResult(intent: Intent, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "A UPI app is already open", null)
            return
        }
        try {
            pending = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, upiRequestCode)
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.error("not_found", "That UPI app isn't installed or can't open this payment", e.message)
        } catch (e: Exception) {
            pending = null
            result.error("launch_failed", "Couldn't open the UPI app", e.toString())
        }
    }

    private fun openApp(pkg: String, result: MethodChannel.Result) {
        val intent = packageManager.getLaunchIntentForPackage(pkg)
        if (intent == null) {
            result.error("not_found", "That UPI app isn't installed", null)
            return
        }
        startForResult(intent, result)
    }

    private fun launch(link: String, pkg: String?, result: MethodChannel.Result) {
        // Uri.parse keeps the string as-is: the QR text is not re-encoded.
        val view = Intent(Intent.ACTION_VIEW, Uri.parse(link))
        val intent = if (pkg == null) Intent.createChooser(view, "Pay with") else view.setPackage(pkg)
        startForResult(intent, result)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != upiRequestCode) return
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
            "extras" to extras,
        )
        pending?.success(out)
        pending = null
    }
}
