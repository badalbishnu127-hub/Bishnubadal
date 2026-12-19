#!/usr/bin/env python3
"""Generate android/ and ios/ for the Flutter app and add GPVC permissions.

Usage (from repo root):  python3 scripts/setup_platforms.py
Safe to run more than once.
"""
import re
import subprocess
import sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent / "app"


def run(cmd):
    print("+", " ".join(cmd))
    subprocess.run(cmd, cwd=APP, check=True)


def patch_android():
    manifest = APP / "android/app/src/main/AndroidManifest.xml"
    xml = manifest.read_text()
    perms = [
        "android.permission.INTERNET",
        "android.permission.ACCESS_FINE_LOCATION",
        "android.permission.ACCESS_COARSE_LOCATION",
        "android.permission.RECORD_AUDIO",
        "android.permission.VIBRATE",
        "android.permission.ACCESS_NETWORK_STATE",
        "android.permission.FOREGROUND_SERVICE",
        "android.permission.FOREGROUND_SERVICE_MICROPHONE",
        "android.permission.FOREGROUND_SERVICE_LOCATION",
        "android.permission.POST_NOTIFICATIONS",
        "android.permission.WAKE_LOCK",
    ]
    lines = "".join(f'    <uses-permission android:name="{p}"/>\n'
                    for p in perms if p not in xml)
    if lines:
        xml = re.sub(r"(<manifest[^>]*>\n)", r"\1" + lines, xml, count=1)

    intents = """
        <intent><action android:name="android.speech.RecognitionService"/></intent>
        <intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="sms"/></intent>
        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>"""
    if "android.speech.RecognitionService" not in xml:
        if "<queries>" in xml:
            xml = xml.replace("<queries>", "<queries>" + intents, 1)
        else:
            xml = xml.replace("</manifest>", f"    <queries>{intents}\n    </queries>\n</manifest>")
    xml = xml.replace('android:label="gpvc"', 'android:label="GPVC"')
    if "ProtectionService" not in xml:
        xml = xml.replace("</application>", """        <service
            android:name=".ProtectionService"
            android:exported="false"
            android:foregroundServiceType="microphone|location" />
    </application>""", 1)
    manifest.write_text(xml)
    write_kotlin()

    for name in ("build.gradle.kts", "build.gradle"):
        g = APP / "android/app" / name
        if g.exists():
            t = g.read_text()
            t = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", t)
            t = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 23", t)
            g.write_text(t)
    # Some plugins compile Java 1.8 next to Kotlin 17.
    props = APP / "android/gradle.properties"
    if props.exists():
        t = props.read_text()
        if "kotlin.jvm.target.validation.mode" not in t:
            props.write_text(t.rstrip("\n") + "\nkotlin.jvm.target.validation.mode=warning\n")
    # Android lint crashes on some plugins' sources (image_picker_android);
    # skip the release lint step for all modules.
    for name in ("build.gradle.kts", "build.gradle"):
        root = APP / "android" / name
        if root.exists():
            t = root.read_text()
            if "lintVital" not in t:
                t += ('\nsubprojects {\n    tasks.matching { it.name.contains("lintVital") }'
                      '.configureEach { enabled = false }\n}\n')
                root.write_text(t)
            break
    print("android patched")


MAIN_ACTIVITY = """package np.gpvc.gpvc

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gpvc/protection")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7001)
                        }
                        val i = Intent(this, ProtectionService::class.java)
                            .putExtra("title", call.argument<String>("title") ?: "GPVC")
                            .putExtra("text", call.argument<String>("text") ?: "")
                        try {
                            if (Build.VERSION.SDK_INT >= 26) startForegroundService(i) else startService(i)
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                    "stop" -> {
                        stopService(Intent(this, ProtectionService::class.java))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
"""

PROTECTION_SERVICE = """package np.gpvc.gpvc

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/** Keeps GPVC alive with a visible notification while protection is on. */
class ProtectionService : Service() {
    companion object {
        private const val CHANNEL = "gpvc_protection"
        private const val ID = 4511
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun granted(p: String) = checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val title = intent?.getStringExtra("title") ?: "GPVC"
        val text = intent?.getStringExtra("text") ?: ""
        val nm = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "GPVC protection", NotificationManager.IMPORTANCE_LOW)
            )
        }
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, CHANNEL)
        else Notification.Builder(this)
        val n = builder.setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .setContentIntent(open)
            .build()
        try {
            if (Build.VERSION.SDK_INT >= 30) {
                if (!granted(Manifest.permission.RECORD_AUDIO)) {
                    stopSelf()
                    return START_NOT_STICKY
                }
                var type = ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
                if (granted(Manifest.permission.ACCESS_FINE_LOCATION) ||
                    granted(Manifest.permission.ACCESS_COARSE_LOCATION)
                ) {
                    type = type or ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
                }
                startForeground(ID, n, type)
            } else {
                startForeground(ID, n)
            }
        } catch (e: Exception) {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }
}
"""


def write_kotlin():
    kt = APP / "android/app/src/main/kotlin/np/gpvc/gpvc"
    kt.mkdir(parents=True, exist_ok=True)
    (kt / "MainActivity.kt").write_text(MAIN_ACTIVITY)
    (kt / "ProtectionService.kt").write_text(PROTECTION_SERVICE)
    # flutter create may also have written a Java MainActivity; keep only ours.
    java = APP / "android/app/src/main/java/np/gpvc/gpvc/MainActivity.java"
    if java.exists():
        java.unlink()


def patch_ios():
    plist = APP / "ios/Runner/Info.plist"
    t = plist.read_text()
    entries = {
        "NSMicrophoneUsageDescription":
            "GPVC listens for your emergency words only while voice protection is on. Audio never leaves your phone.",
        "NSSpeechRecognitionUsageDescription":
            "GPVC recognises emergency phrases such as \"GPVC help\" to alert your trusted contacts.",
        "NSCameraUsageDescription":
            "GPVC uses the camera for your profile photo and to confirm your document. Nothing is uploaded.",
        "NSPhotoLibraryUsageDescription":
            "Choose a profile photo. It stays encrypted on your phone.",
        "NSLocationWhenInUseUsageDescription":
            "Your location is shared with your trusted contacts only during an emergency.",
    }
    add = ""
    for k, v in entries.items():
        if k not in t:
            add += f"\t<key>{k}</key>\n\t<string>{v}</string>\n"
    if "UIBackgroundModes" not in t:
        add += ("\t<key>UIBackgroundModes</key>\n\t<array>\n"
                "\t\t<string>audio</string>\n\t\t<string>location</string>\n"
                "\t\t<string>remote-notification</string>\n\t</array>\n")
    if "NSLocationAlwaysAndWhenInUseUsageDescription" not in t:
        add += ("\t<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>\n"
                "\t<string>During an active emergency GPVC keeps sharing your location with your "
                "trusted contacts even if the screen is off.</string>\n")
    if "LSApplicationQueriesSchemes" not in t:
        add += ("\t<key>LSApplicationQueriesSchemes</key>\n\t<array>\n"
                "\t\t<string>sms</string>\n\t\t<string>tel</string>\n\t\t<string>https</string>\n"
                "\t</array>\n")
    if add:
        idx = t.rfind("</dict>")
        t = t[:idx] + add + t[idx:]
    t = t.replace("<string>Gpvc</string>", "<string>GPVC</string>")
    plist.write_text(t)

    ent = APP / "ios/Runner/Runner.entitlements"
    if not ent.exists():
        ent.write_text('''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>aps-environment</key>
	<string>development</string>
</dict>
</plist>
''')
    pbx = APP / "ios/Runner.xcodeproj/project.pbxproj"
    if pbx.exists():
        p = pbx.read_text()
        if "CODE_SIGN_ENTITLEMENTS" not in p:
            p = re.sub(r"(\n(\s*)PRODUCT_BUNDLE_IDENTIFIER = np\.gpvc\.gpvc;)",
                       r"\n\2CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;\1", p)
            pbx.write_text(p)

    podfile = APP / "ios/Podfile"
    if podfile.exists():
        p = podfile.read_text()
        p = re.sub(r"#\s*platform :ios, '[\d.]+'", "platform :ios, '15.0'", p)
        podfile.write_text(p)
    print("ios patched")


def main():
    if not (APP / "android").exists() or not (APP / "ios").exists():
        run(["flutter", "create", "--platforms=android,ios", "--org", "np.gpvc",
             "--project-name", "gpvc", "."])
        # flutter create adds a counter-app widget test that doesn't apply.
        default_test = APP / "test/widget_test.dart"
        if default_test.exists():
            default_test.unlink()
    patch_android()
    patch_ios()
    subprocess.run([sys.executable, str(Path(__file__).with_name("fetch_models.py"))], check=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
