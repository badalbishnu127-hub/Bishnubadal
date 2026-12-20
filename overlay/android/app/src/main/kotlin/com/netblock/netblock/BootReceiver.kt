package com.netblock.netblock

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.VpnService

/** Phone restart bhaye pachhi, protection ON thiyo bhane feri suru garchha. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        if (!RulesStore.enabled(context)) return
        // VPN permission pahile nai diisakeko hunu parchha
        if (VpnService.prepare(context) != null) return
        try {
            BlockVpnService.send(context, BlockVpnService.ACTION_START)
        } catch (ignored: Exception) {
        }
    }
}
