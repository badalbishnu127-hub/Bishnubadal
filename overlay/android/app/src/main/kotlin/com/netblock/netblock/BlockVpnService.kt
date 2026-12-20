package com.netblock.netblock

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.util.Log
import java.io.FileInputStream

/**
 * NetBlock ko block engine.
 *
 * Kasari kaam garchha: phone bhitra euta "local VPN" banauchha, tara tyo VPN ma
 * block gareko app haru matra halchha (addAllowedApplication). Tyo app haru ko
 * sabai packet yaha aauchha ra hami tyo packet lai fyakdinchhau, kahi pathaudainau.
 * Tyasaile tyo app ko internet chaldaina. Aru app haru VPN bhanda bahira chhan,
 * tiniharu ko internet normal chalchha. Data kahi pani bahira jadaina.
 *
 * WiFi ra Data chhuttai: phone ahile WiFi ma chha ki mobile data ma, tyo herera
 * tyai anusar ko block list lagauchha. Network badliyo bhane list pani badlinchha.
 */
class BlockVpnService : VpnService() {

    companion object {
        private const val TAG = "NetBlock"
        const val ACTION_START = "com.netblock.START"
        const val ACTION_RELOAD = "com.netblock.RELOAD"
        const val ACTION_STOP = "com.netblock.STOP"

        fun send(ctx: Context, action: String) {
            val i = Intent(ctx, BlockVpnService::class.java).setAction(action)
            ctx.startService(i)
        }
    }

    private enum class Net { WIFI, DATA, NONE }

    private var tun: ParcelFileDescriptor? = null
    private var drainThread: Thread? = null
    private var cm: ConnectivityManager? = null
    private var netCallback: ConnectivityManager.NetworkCallback? = null
    private var lastNet: Net? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopAll()
            return START_NOT_STICKY
        }
        // START, RELOAD, wa system le restart gareko (intent == null)
        registerNetworkWatcher()
        rebuild()
        return START_STICKY
    }

    /** User le Settings bata VPN off garyo bhane. */
    override fun onRevoke() {
        RulesStore.setEnabled(this, false)
        stopAll()
        super.onRevoke()
    }

    override fun onDestroy() {
        unregisterNetworkWatcher()
        closeTun()
        super.onDestroy()
    }

    // ---------------- Network (WiFi / Data) herne ----------------

    private fun registerNetworkWatcher() {
        if (netCallback != null) return
        val manager = getSystemService(ConnectivityManager::class.java) ?: return
        cm = manager
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) = onNetworkChanged()
            override fun onLost(network: Network) = onNetworkChanged()
            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) =
                onNetworkChanged()
        }
        try {
            if (Build.VERSION.SDK_INT >= 24) {
                manager.registerDefaultNetworkCallback(cb)
            } else {
                val req = NetworkRequest.Builder()
                    .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                    .build()
                manager.registerNetworkCallback(req, cb)
            }
            netCallback = cb
        } catch (e: Exception) {
            Log.w(TAG, "network watcher failed", e)
        }
    }

    private fun unregisterNetworkWatcher() {
        val cb = netCallback ?: return
        try {
            cm?.unregisterNetworkCallback(cb)
        } catch (ignored: Exception) {
        }
        netCallback = null
    }

    private fun onNetworkChanged() {
        val now = currentNet()
        if (now != lastNet) rebuild()
    }

    private fun netOf(caps: NetworkCapabilities?): Net? {
        if (caps == null) return null
        if (caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) return null
        return when {
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
                caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> Net.WIFI
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> Net.DATA
            else -> null
        }
    }

    @Suppress("DEPRECATION")
    private fun currentNet(): Net {
        val manager = cm ?: getSystemService(ConnectivityManager::class.java) ?: return Net.NONE
        // Yo app afai VPN bhanda bahira chha, tyasaile active network bhaneko asli network ho
        if (Build.VERSION.SDK_INT >= 23) {
            netOf(manager.getNetworkCapabilities(manager.activeNetwork))?.let { return it }
        }
        // Backup: sabai network herne, WiFi lai priority
        var found = Net.NONE
        for (n in manager.allNetworks) {
            when (netOf(manager.getNetworkCapabilities(n))) {
                Net.WIFI -> return Net.WIFI
                Net.DATA -> found = Net.DATA
                else -> {}
            }
        }
        return found
    }

    // ---------------- VPN banaune / badalne ----------------

    @Synchronized
    private fun rebuild() {
        if (!RulesStore.enabled(this)) {
            stopAll()
            return
        }
        val net = currentNet()
        lastNet = net

        val blocked = HashSet<String>()
        when (net) {
            Net.WIFI -> blocked.addAll(RulesStore.wifi(this))
            Net.DATA -> blocked.addAll(RulesStore.data(this))
            Net.NONE -> {}
        }
        blocked.remove(packageName)

        if (blocked.isEmpty()) {
            // Ahile ko network ma block garnu parne app chhaina
            closeTun()
            return
        }

        val builder = Builder()
            .setSession("NetBlock")
            .setBlocking(true)
            .addAddress("10.111.222.1", 32)
            .addRoute("0.0.0.0", 0)
        try {
            builder.addAddress("fd00:6e62:6c6b::1", 128)
            builder.addRoute("::", 0)
        } catch (ignored: Exception) {
        }
        if (Build.VERSION.SDK_INT >= 29) builder.setMetered(false)

        var added = 0
        for (pkg in blocked) {
            try {
                builder.addAllowedApplication(pkg)
                added++
            } catch (ignored: PackageManager.NameNotFoundException) {
                // App uninstall bhaisakeko
            }
        }
        if (added == 0) {
            closeTun()
            return
        }

        val newTun = try {
            builder.establish()
        } catch (e: Exception) {
            Log.e(TAG, "VPN establish failed", e)
            null
        }
        val old = tun
        tun = newTun
        startDrain(newTun)
        try {
            old?.close()
        } catch (ignored: Exception) {
        }
        Log.i(TAG, "Blocking ${added} app(s) on $net")
    }

    /** Block gareko app ko packet padhera fyakne (kahi pathaudaina). */
    private fun startDrain(pfd: ParcelFileDescriptor?) {
        drainThread?.interrupt()
        drainThread = null
        if (pfd == null) return
        val t = Thread {
            val input = FileInputStream(pfd.fileDescriptor)
            val buf = ByteArray(32767)
            try {
                while (!Thread.currentThread().isInterrupted) {
                    if (input.read(buf) < 0) break
                }
            } catch (ignored: Exception) {
                // tun close bhayo
            }
        }
        t.isDaemon = true
        t.name = "netblock-drain"
        t.start()
        drainThread = t
    }

    private fun closeTun() {
        drainThread?.interrupt()
        drainThread = null
        try {
            tun?.close()
        } catch (ignored: Exception) {
        }
        tun = null
    }

    private fun stopAll() {
        unregisterNetworkWatcher()
        closeTun()
        lastNet = null
        stopSelf()
    }
}
