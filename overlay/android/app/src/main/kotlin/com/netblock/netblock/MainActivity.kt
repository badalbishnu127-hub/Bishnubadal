package com.netblock.netblock

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.VpnService
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterFragmentActivity() {

    private val channelName = "netblock/engine"
    private val vpnRequestCode = 4242
    private var pendingStart: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getApps" -> Thread {
                        val list = try { loadApps() } catch (e: Exception) { emptyList() }
                        runOnUiThread { result.success(list) }
                    }.start()

                    "getRules" -> result.success(
                        mapOf(
                            "wifi" to RulesStore.wifi(this).toList(),
                            "data" to RulesStore.data(this).toList(),
                            "enabled" to RulesStore.enabled(this),
                        )
                    )

                    "setRules" -> {
                        val wifi = call.argument<List<String>>("wifi") ?: emptyList()
                        val data = call.argument<List<String>>("data") ?: emptyList()
                        RulesStore.save(this, wifi, data)
                        if (RulesStore.enabled(this)) {
                            BlockVpnService.send(this, BlockVpnService.ACTION_RELOAD)
                        }
                        result.success(true)
                    }

                    "start" -> {
                        val permIntent = VpnService.prepare(this)
                        if (permIntent != null) {
                            pendingStart?.success(false)
                            pendingStart = result
                            startActivityForResult(permIntent, vpnRequestCode)
                        } else {
                            enableAndStart()
                            result.success(true)
                        }
                    }

                    "stop" -> {
                        RulesStore.setEnabled(this, false)
                        BlockVpnService.send(this, BlockVpnService.ACTION_STOP)
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == vpnRequestCode) {
            val ok = resultCode == Activity.RESULT_OK
            if (ok) enableAndStart()
            pendingStart?.success(ok)
            pendingStart = null
        }
    }

    private fun enableAndStart() {
        RulesStore.setEnabled(this, true)
        BlockVpnService.send(this, BlockVpnService.ACTION_START)
    }

    /** Phone ma bhayeka (icon bhayeka) sabai app ko list. */
    private fun loadApps(): List<Map<String, Any>> {
        val pm = packageManager
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val seen = HashSet<String>()
        val out = ArrayList<Map<String, Any>>()
        for (ri in pm.queryIntentActivities(launcher, 0)) {
            val pkg = ri.activityInfo.packageName
            if (pkg == packageName || !seen.add(pkg)) continue
            val name = ri.loadLabel(pm).toString()
            val icon = try { iconBytes(ri.loadIcon(pm)) } catch (ignored: Exception) { ByteArray(0) }
            out.add(mapOf("package" to pkg, "name" to name, "icon" to icon))
        }
        out.sortBy { (it["name"] as String).lowercase() }
        return out
    }

    private fun iconBytes(d: Drawable): ByteArray {
        val size = 96
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        d.setBounds(0, 0, size, size)
        d.draw(canvas)
        val bos = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, bos)
        return bos.toByteArray()
    }
}
