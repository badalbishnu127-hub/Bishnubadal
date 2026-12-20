package com.netblock.netblock

import android.content.Context
import android.content.SharedPreferences

/** Kun app ko WiFi / Data block chha bhanne kura phone ma save garchha. */
object RulesStore {
    private const val PREFS = "netblock_rules"
    private const val KEY_WIFI = "wifi_blocked"
    private const val KEY_DATA = "data_blocked"
    private const val KEY_ENABLED = "enabled"

    private fun prefs(c: Context): SharedPreferences =
        c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun wifi(c: Context): Set<String> =
        HashSet(prefs(c).getStringSet(KEY_WIFI, emptySet()) ?: emptySet())

    fun data(c: Context): Set<String> =
        HashSet(prefs(c).getStringSet(KEY_DATA, emptySet()) ?: emptySet())

    fun enabled(c: Context): Boolean = prefs(c).getBoolean(KEY_ENABLED, false)

    fun save(c: Context, wifi: Collection<String>, data: Collection<String>) {
        prefs(c).edit()
            .putStringSet(KEY_WIFI, HashSet(wifi))
            .putStringSet(KEY_DATA, HashSet(data))
            .apply()
    }

    fun setEnabled(c: Context, on: Boolean) {
        prefs(c).edit().putBoolean(KEY_ENABLED, on).apply()
    }
}
