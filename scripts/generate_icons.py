"""Generates AMBULINK launcher icons (Android mipmaps + iOS AppIcon set) and
the splash logo from the brand mark. Run: python3 scripts/generate_icons.py"""
import json
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RED = (215, 38, 61, 255)
WHITE = (255, 255, 255, 255)


def mark(size: int, rounded: bool = True) -> Image.Image:
    s = size * 4  # supersample for smooth edges
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.26), fill=RED)
    else:
        d.rectangle([0, 0, s, s], fill=RED)
    c = s / 2
    arm, ln = s * 0.2, s * 0.56
    r = int(s * 0.04)
    d.rounded_rectangle([c - arm / 2, c - ln / 2, c + arm / 2, c + ln / 2], radius=r, fill=WHITE)
    d.rounded_rectangle([c - ln / 2, c - arm / 2, c + ln / 2, c + arm / 2], radius=r, fill=WHITE)
    y = s / 2
    pts = [(0.26, 0), (0.40, 0), (0.45, -0.12), (0.52, 0.14), (0.57, -0.05), (0.60, 0), (0.74, 0)]
    d.line([(s * x, y + s * dy) for x, dy in pts], fill=RED, width=int(s * 0.045), joint="curve")
    return img.resize((size, size), Image.LANCZOS)


def android():
    res = os.path.join(ROOT, "app/android/app/src/main/res")
    for folder, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        mark(px).save(os.path.join(res, f"mipmap-{folder}", "ic_launcher.png"))
    os.makedirs(os.path.join(res, "drawable-nodpi"), exist_ok=True)
    mark(288).save(os.path.join(res, "drawable-nodpi", "splash_logo.png"))


def ios():
    iconset = os.path.join(ROOT, "app/ios/Runner/Assets.xcassets/AppIcon.appiconset")
    contents = json.load(open(os.path.join(iconset, "Contents.json")))
    for img in contents["images"]:
        if "filename" not in img:
            continue
        base = float(img["size"].split("x")[0])
        scale = int(img["scale"].replace("x", ""))
        px = int(round(base * scale))
        # iOS icons must be opaque and square (the OS applies the mask).
        icon = Image.new("RGB", (px, px), RED[:3])
        icon.paste(mark(px, rounded=False), (0, 0), mark(px, rounded=False))
        icon.save(os.path.join(iconset, img["filename"]))


def flutter_asset():
    out = os.path.join(ROOT, "admin/public")
    os.makedirs(out, exist_ok=True)
    mark(512).save(os.path.join(out, "logo.png"))


if __name__ == "__main__":
    android()
    ios()
    flutter_asset()
    print("icons generated")
