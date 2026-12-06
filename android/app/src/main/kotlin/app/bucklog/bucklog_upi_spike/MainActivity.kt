package app.bucklog.bucklog_upi_spike

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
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
    private var capturedLink: String? = null
    private var capturedFrom: String? = null
    private var capturedDetail: String? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        capture(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        capture(intent)
    }

    /** Spike: keep any upi:// link another app sent us, plus who sent it. */
    private fun capture(i: Intent?) {
        val data = i?.dataString ?: return
        if (!data.lowercase().startsWith("upi://")) return
        capturedLink = data
        capturedFrom = referrer?.toString() ?: callingPackage ?: ""
        val extras = i.extras?.keySet()?.joinToString { k ->
            @Suppress("DEPRECATION")
            "$k=${i.extras?.get(k)}"
        } ?: ""
        capturedDetail = "action=${i.action}\ncategories=${i.categories}\nflags=0x${Integer.toHexString(i.flags)}" +
            "\ncallingPackage=${callingPackage ?: "none (plain startActivity)"}" +
            "\nreferrer=${referrer ?: "none"}\nextras=$extras"
        if (callingActivity != null) {
            // Caller used startActivityForResult: answer so it isn't left waiting.
            setResult(RESULT_CANCELED)
        }
    }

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
                    "launchPlain" -> launchPlain(
                        call.argument<String>("link")!!,
                        call.argument<String>("package"),
                        result,
                        call.argument<Boolean>("implicit") ?: false,
                    )
                    "takeCapturedLink" -> {
                        result.success(capturedLink?.let {
                            mapOf("link" to it, "from" to (capturedFrom ?: ""), "detail" to (capturedDetail ?: ""))
                        })
                        capturedLink = null
                    }
                    "canShareImage" -> result.success(
                        resolves(Intent(Intent.ACTION_SEND).setType("image/png").setPackage(call.argument<String>("package")!!)),
                    )
                    "saveToGallery" -> try {
                        result.success(saveToGallery(call.argument<String>("path")!!))
                    } catch (e: Exception) {
                        result.error("save_failed", e.toString(), null)
                    }
                    "shareImage" -> shareImage(
                        call.argument<String>("package")!!,
                        call.argument<String>("path")!!,
                        result,
                    )
                    "probeScanner" -> result.success(probeScanner(call.argument<String>("package")!!))
                    "launchProbe" -> launchProbe(
                        call.argument<String>("package")!!,
                        call.argument<String>("uri"),
                        call.argument<String>("component"),
                        call.argument<String>("action"),
                        result,
                    )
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

    // Guessed links that might open a UPI app's own QR scanner. None are
    // documented; the probe checks which ones the app actually answers.
    private val scannerGuesses = mapOf(
        "com.google.android.apps.nbu.paisa.user" to listOf(
            "tez://upi/scan", "tez://scan", "gpay://upi/scan", "tez://upi/qr",
        ),
        "com.phonepe.app" to listOf(
            "phonepe://scan", "phonepe://scanqr", "phonepe://native?id=scan",
        ),
        "net.one97.paytm" to listOf(
            "paytmmp://scan", "paytmmp://scan_qr", "paytmmp://paytmscan",
            "paytmmp://cash_wallet?featuretype=scanner",
        ),
        "in.org.npci.upiapp" to listOf("bhim://scan", "upi://scan"),
    )

    private fun buildProbe(pkg: String, uri: String?, component: String?, action: String?): Intent {
        val i = when {
            component != null -> Intent(action ?: Intent.ACTION_MAIN).setClassName(pkg, component)
            uri != null -> Intent(action ?: Intent.ACTION_VIEW, Uri.parse(uri)).setPackage(pkg)
            else -> Intent(action).setPackage(pkg)
        }
        return i
    }

    private fun resolves(i: Intent): Boolean =
        if (Build.VERSION.SDK_INT >= 33) {
            packageManager.resolveActivity(i, PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_ALL.toLong())) != null
        } else {
            @Suppress("DEPRECATION")
            packageManager.resolveActivity(i, PackageManager.MATCH_ALL) != null
        }

    /** Candidate ways to open [pkg]'s scanner, each with whether Android can resolve it. */
    private fun probeScanner(pkg: String): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        for (u in scannerGuesses[pkg].orEmpty()) {
            out.add(mapOf("kind" to "link", "uri" to u, "resolves" to resolves(buildProbe(pkg, u, null, null))))
        }
        val zxing = "com.google.zxing.client.android.SCAN"
        out.add(mapOf("kind" to "action", "action" to zxing, "resolves" to resolves(buildProbe(pkg, null, null, zxing))))
        // Exported activities whose class name suggests a scanner.
        val acts = try {
            if (Build.VERSION.SDK_INT >= 33) {
                packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(PackageManager.GET_ACTIVITIES.toLong())).activities
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(pkg, PackageManager.GET_ACTIVITIES).activities
            }
        } catch (e: Exception) { null }
        val pattern = Regex("scan|qr|camera|barcode", RegexOption.IGNORE_CASE)
        acts?.filter { it.exported && pattern.containsMatchIn(it.name) }?.forEach {
            out.add(mapOf("kind" to "activity", "component" to it.name, "resolves" to true))
        }
        return out
    }

    private fun launchProbe(pkg: String, uri: String?, component: String?, action: String?, result: MethodChannel.Result) {
        try {
            startActivity(buildProbe(pkg, uri, component, action))
            result.success(true)
        } catch (e: Exception) {
            result.error("launch_failed", e.toString(), null)
        }
    }

    /**
     * Plain startActivity (no result), like a browser or url_launcher would.
     * The UPI app then can't see which app called it.
     */
    private fun launchPlain(link: String, pkg: String?, result: MethodChannel.Result, implicit: Boolean = false) {
        val view = Intent(Intent.ACTION_VIEW, Uri.parse(link))
        // implicit: exactly what a camera/QR app does - no package, no chooser;
        // Android picks the default UPI app or shows its own picker.
        val intent = when {
            implicit -> view.addCategory(Intent.CATEGORY_BROWSABLE)
            pkg == null -> Intent.createChooser(view, "Pay with")
            else -> view.setPackage(pkg)
        }
        try {
            startActivity(intent)
            result.success(true)
        } catch (e: ActivityNotFoundException) {
            result.error("not_found", "That UPI app isn't installed or can't open this link", e.message)
        } catch (e: Exception) {
            result.error("launch_failed", e.toString(), null)
        }
    }

    /** Saves the QR PNG to Pictures/Bucklog so a UPI app's "upload from gallery" can pick it. */
    private fun saveToGallery(path: String): String {
        val values = android.content.ContentValues().apply {
            put(android.provider.MediaStore.Images.Media.DISPLAY_NAME, "bucklog_qr_${System.currentTimeMillis()}.png")
            put(android.provider.MediaStore.Images.Media.MIME_TYPE, "image/png")
            if (Build.VERSION.SDK_INT >= 29) {
                put(android.provider.MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Bucklog")
            }
        }
        val uri = contentResolver.insert(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IllegalStateException("MediaStore insert failed")
        contentResolver.openOutputStream(uri)!!.use { out -> java.io.File(path).inputStream().use { it.copyTo(out) } }
        return uri.toString()
    }

    /** Sends a QR image to the UPI app, like sharing it from the gallery. */
    private fun shareImage(pkg: String, path: String, result: MethodChannel.Result) {
        try {
            val uri = FileProvider.getUriForFile(this, "$packageName.qrprovider", java.io.File(path))
            val i = Intent(Intent.ACTION_SEND)
                .setType("image/png")
                .putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            if (pkg.isNotEmpty()) i.setPackage(pkg)
            i.clipData = android.content.ClipData.newRawUri("qr", uri)
            startActivity(if (pkg.isEmpty()) Intent.createChooser(i, "Send QR to") else i)
            result.success(true)
        } catch (e: ActivityNotFoundException) {
            result.error("not_found", "This app doesn't accept shared images", e.message)
        } catch (e: Exception) {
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
