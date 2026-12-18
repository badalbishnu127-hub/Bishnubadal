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
    manifest.write_text(xml)

    for name in ("build.gradle.kts", "build.gradle"):
        g = APP / "android/app" / name
        if g.exists():
            t = g.read_text()
            t = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", t)
            t = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 23", t)
            g.write_text(t)
    print("android patched")


def patch_ios():
    plist = APP / "ios/Runner/Info.plist"
    t = plist.read_text()
    entries = {
        "NSMicrophoneUsageDescription":
            "GPVC listens for your emergency words only while voice protection is on. Audio never leaves your phone.",
        "NSSpeechRecognitionUsageDescription":
            "GPVC recognises emergency phrases such as \"GPVC help\" to alert your trusted contacts.",
        "NSLocationWhenInUseUsageDescription":
            "Your location is shared with your trusted contacts only during an emergency.",
    }
    add = ""
    for k, v in entries.items():
        if k not in t:
            add += f"\t<key>{k}</key>\n\t<string>{v}</string>\n"
    if "LSApplicationQueriesSchemes" not in t:
        add += ("\t<key>LSApplicationQueriesSchemes</key>\n\t<array>\n"
                "\t\t<string>sms</string>\n\t\t<string>tel</string>\n\t\t<string>https</string>\n"
                "\t</array>\n")
    if add:
        idx = t.rfind("</dict>")
        t = t[:idx] + add + t[idx:]
    t = t.replace("<string>Gpvc</string>", "<string>GPVC</string>")
    plist.write_text(t)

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
    return 0


if __name__ == "__main__":
    sys.exit(main())
